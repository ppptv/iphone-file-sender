/* afcputdir — 整文件夹发送到 iPhone（v2.3.6），保持目录结构。
 *
 * 用法：afcputdir <udid> [--network|--network-only] <documents:<id>|container:<id>|-> <localDir> <remoteDir>
 *   documents:<id>  → house_arrest VendDocuments（App 共享目录）
 *   container:<id>  → house_arrest VendContainer（App 容器根）
 *   -               → 普通 AFC（媒体根，例：/Downloads/xxx）
 * 先统计本地树，输出 TOTAL <文件数> <总字节>，再逐文件上传：
 *   FILE <远端路径>            （开始下一个文件）
 *   PROGRESS <已传累计> <总数> （绝对累计字节，含已跳过/已续传部分）
 *   DONE <新传文件数> <跳过文件数> <总字节>
 * 断点续传（与 afcput 同规则）：远端大小 == 本地大小且首尾校验一致 →
 *   跳过不重传；0 < 远端 < 本地 → 校验首尾后从远端大小处继续写；
 *   远端更大或校验不符 → 从头重写。只按大小 + 首尾 256KB 校验判定，
 *   不整文件重读校验。不写 .afc-resume 记录（避免污染用户文件夹）。
 * 空子文件夹也会在远端建出来。跳过 .DS_Store 与 *.afc-resume。
 * 失败时向 stderr 打印 "ERROR: ..." 并以非 0 退出；已传完的文件保留在
 * 手机上，再跑一次会跳过它们、从断点继续。
 * 本地/远端路径均走 argv（UTF-8，不经过 shell），中文名不乱码。
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <dirent.h>
#include <sys/stat.h>
#include <sys/types.h>
#include <libimobiledevice/libimobiledevice.h>
#include <libimobiledevice/lockdown.h>
#include <libimobiledevice/afc.h>
#include <libimobiledevice/house_arrest.h>
#include <plist/plist.h>

#define CHUNK_SIZE (256 * 1024)
#define VERIFY_CHUNK (256 * 1024)

static afc_client_t g_afc;
static int g_failed = 0;
static int64_t g_total_files = 0;
static int64_t g_total_bytes = 0;
static int64_t g_sent_files = 0;
static int64_t g_skipped_files = 0;
static int64_t g_sent = 0; /* 累计已传字节（含跳过/续传已有部分） */

static void die(const char *msg) {
    fprintf(stderr, "ERROR: %s\n", msg);
    exit(1);
}

static int64_t info_size(char **info) {
    if (!info) return -1;
    for (int i = 0; info[i] && info[i + 1]; i += 2) {
        if (strcmp(info[i], "st_size") == 0) return atoll(info[i + 1]);
    }
    return -1;
}

static void free_info(char **info) {
    if (!info) return;
    for (int i = 0; info[i]; i++) free(info[i]);
    free(info);
}

static void join_path(char *out, size_t outsz, const char *a, const char *b) {
    size_t la = strlen(a);
    if (la > 0 && a[la - 1] == '/') snprintf(out, outsz, "%s%s", a, b);
    else snprintf(out, outsz, "%s/%s", a, b);
}

static int skip_name(const char *name) {
    if (strcmp(name, ".") == 0 || strcmp(name, "..") == 0) return 1;
    if (strcmp(name, ".DS_Store") == 0) return 1;
    size_t n = strlen(name);
    const char *suf = ".afc-resume";
    size_t s = strlen(suf);
    if (n > s && strcmp(name + n - s, suf) == 0) return 1;
    return 0;
}

/* 校验远端已有部分与本地同偏移一致：开头 + 末尾各 ≤256KB。 */
static int verify_remote_prefix(const char *remote_path, const char *local, int64_t size) {
    if (size <= 0) return 1;
    uint64_t handle = 0;
    if (afc_file_open(g_afc, remote_path, AFC_FOPEN_RDONLY, &handle) != AFC_E_SUCCESS) return 0;
    FILE *fp = fopen(local, "rb");
    if (!fp) { afc_file_close(g_afc, handle); return 0; }
    char *rbuf = malloc(VERIFY_CHUNK);
    char *lbuf = malloc(VERIFY_CHUNK);
    if (!rbuf || !lbuf) {
        free(rbuf); free(lbuf); fclose(fp); afc_file_close(g_afc, handle);
        return 0;
    }
    int ok = 1;
    int64_t first = size < VERIFY_CHUNK ? size : VERIFY_CHUNK;
    uint32_t nread = 0;
    if (afc_file_read(g_afc, handle, rbuf, (uint32_t)first, &nread) != AFC_E_SUCCESS ||
        (int64_t)nread != first ||
        fread(lbuf, 1, (size_t)first, fp) != (size_t)first ||
        memcmp(rbuf, lbuf, (size_t)first) != 0) {
        ok = 0;
    }
    if (ok && size > VERIFY_CHUNK) {
        int64_t off = size - VERIFY_CHUNK;
        nread = 0;
        if (afc_file_seek(g_afc, handle, off, SEEK_SET) != AFC_E_SUCCESS ||
            afc_file_read(g_afc, handle, rbuf, VERIFY_CHUNK, &nread) != AFC_E_SUCCESS ||
            nread != VERIFY_CHUNK) ok = 0;
        else if (fseeko(fp, off, SEEK_SET) != 0 ||
                 fread(lbuf, 1, VERIFY_CHUNK, fp) != VERIFY_CHUNK ||
                 memcmp(rbuf, lbuf, VERIFY_CHUNK) != 0) ok = 0;
    }
    free(rbuf); free(lbuf); fclose(fp); afc_file_close(g_afc, handle);
    return ok;
}

/* 上传单个文件（带断点续传）。返回 0 成功、1 跳过（已完整）、-1 失败。 */
static int upload_file(const char *local_path, const char *remote_path, int64_t total) {
    int64_t offset = 0;
    int64_t remote_size = -1;
    char **info = NULL;
    if (afc_get_file_info(g_afc, remote_path, &info) == AFC_E_SUCCESS && info) {
        remote_size = info_size(info);
        free_info(info);
    }
    if (remote_size == total && total >= 0) {
        if (verify_remote_prefix(remote_path, local_path, total)) return 1;
        /* 校验不符：从头重写 */
    } else if (remote_size > 0 && remote_size < total) {
        if (verify_remote_prefix(remote_path, local_path, remote_size)) offset = remote_size;
    }
    /* remote_size > total 或校验不符：offset=0，从头重写（WRONLY 截断） */

    FILE *fp = fopen(local_path, "rb");
    if (!fp) {
        fprintf(stderr, "ERROR: 无法打开本地文件 %s\n", local_path);
        return -1;
    }
    uint64_t handle = 0;
    afc_file_mode_t mode = offset > 0 ? AFC_FOPEN_RW : AFC_FOPEN_WRONLY;
    if (afc_file_open(g_afc, remote_path, mode, &handle) != AFC_E_SUCCESS) {
        fclose(fp);
        fprintf(stderr, "ERROR: 无法在手机上创建远端文件 %s\n", remote_path);
        return -1;
    }
    if (offset > 0 &&
        (afc_file_seek(g_afc, handle, offset, SEEK_SET) != AFC_E_SUCCESS ||
         fseeko(fp, offset, SEEK_SET) != 0)) {
        fclose(fp);
        afc_file_close(g_afc, handle);
        fprintf(stderr, "ERROR: 无法定位到断点 %s\n", remote_path);
        return -1;
    }
    g_sent += offset; /* 已在手机上的部分计入累计进度，进度条不回 0 */
    printf("PROGRESS %lld %lld\n", (long long)g_sent, (long long)g_total_bytes);
    fflush(stdout);
    char *buf = malloc(CHUNK_SIZE);
    if (!buf) {
        fclose(fp);
        afc_file_close(g_afc, handle);
        return -1;
    }
    int failed = 0;
    int64_t sent_file = offset;
    size_t nread;
    while ((nread = fread(buf, 1, CHUNK_SIZE, fp)) > 0) {
        uint32_t written = 0;
        if (afc_file_write(g_afc, handle, buf, (uint32_t)nread, &written) != AFC_E_SUCCESS ||
            written != nread) {
            failed = 1;
            break;
        }
        g_sent += (int64_t)written;
        sent_file += (int64_t)written;
        printf("PROGRESS %lld %lld\n", (long long)g_sent, (long long)g_total_bytes);
        fflush(stdout);
    }
    free(buf);
    fclose(fp);
    afc_file_close(g_afc, handle);
    if (!failed && sent_file < total) failed = 1;
    if (failed) {
        fprintf(stderr, "ERROR: 写入手机时失败 %s（已传 %lld / %lld，再跑一次从断点继续）\n",
                remote_path, (long long)sent_file, (long long)total);
        return -1;
    }
    return 0;
}

/* 统计 walk：只数本地文件和字节。 */
static void count_walk(const char *local_dir) {
    DIR *d = opendir(local_dir);
    if (!d) {
        fprintf(stderr, "ERROR: 无法读取本地文件夹 %s\n", local_dir);
        g_failed = 1;
        return;
    }
    struct dirent *e;
    while ((e = readdir(d)) != NULL) {
        if (skip_name(e->d_name)) continue;
        char child[4096];
        join_path(child, sizeof(child), local_dir, e->d_name);
        struct stat st;
        if (stat(child, &st) != 0) continue;
        if (S_ISDIR(st.st_mode)) count_walk(child);
        else if (S_ISREG(st.st_mode)) {
            g_total_files++;
            g_total_bytes += (int64_t)st.st_size;
        }
        if (g_failed) break;
    }
    closedir(d);
}

/* 发送 walk：远端建目录、逐文件上传（含空子文件夹）。 */
static void send_walk(const char *local_dir, const char *remote_dir) {
    /* 已存在时 afc_make_directory 会报错，忽略即可 */
    afc_make_directory(g_afc, remote_dir);
    DIR *d = opendir(local_dir);
    if (!d) {
        fprintf(stderr, "ERROR: 无法读取本地文件夹 %s\n", local_dir);
        g_failed = 1;
        return;
    }
    struct dirent *e;
    while ((e = readdir(d)) != NULL) {
        if (skip_name(e->d_name)) continue;
        char child_local[4096], child_remote[4096];
        join_path(child_local, sizeof(child_local), local_dir, e->d_name);
        join_path(child_remote, sizeof(child_remote), remote_dir, e->d_name);
        struct stat st;
        if (stat(child_local, &st) != 0) continue;
        if (S_ISDIR(st.st_mode)) {
            send_walk(child_local, child_remote);
        } else if (S_ISREG(st.st_mode)) {
            printf("FILE %s\n", child_remote);
            fflush(stdout);
            int r = upload_file(child_local, child_remote, (int64_t)st.st_size);
            if (r == 1) {
                g_skipped_files++;
                g_sent += (int64_t)st.st_size;
                printf("PROGRESS %lld %lld\n", (long long)g_sent, (long long)g_total_bytes);
                fflush(stdout);
            } else if (r == 0) g_sent_files++;
            else g_failed = 1;
        }
        if (g_failed) break;
    }
    closedir(d);
}

int main(int argc, char **argv) {
    const char *udid = NULL;
    const char *target = NULL;
    const char *local = NULL;
    const char *remote = NULL;
    int network = 0;
    int network_only = 0;
    for (int i = 1; i < argc; i++) {
        if (strcmp(argv[i], "--network") == 0 || strcmp(argv[i], "-n") == 0) {
            network = 1;
        } else if (strcmp(argv[i], "--network-only") == 0) {
            network = 1;
            network_only = 1;
        } else if (strcmp(argv[i], "--resume") == 0) {
            /* 与 afcput 同形，续传默认开，接受但无需处理 */
        } else if (!udid) {
            udid = argv[i];
        } else if (!target) {
            target = argv[i];
        } else if (!local) {
            local = argv[i];
        } else if (!remote) {
            remote = argv[i];
        } else {
            fprintf(stderr, "Usage: afcputdir <udid> [--network] <documents:<id>|container:<id>|-> <localDir> <remoteDir>\n");
            return 1;
        }
    }
    if (!udid || !target || !local || !remote) {
        fprintf(stderr, "Usage: afcputdir <udid> [--network] <documents:<id>|container:<id>|-> <localDir> <remoteDir>\n");
        return 1;
    }
    struct stat lst;
    if (stat(local, &lst) != 0 || !S_ISDIR(lst.st_mode)) die("本地路径不是文件夹");

    int mode = 0;
    const char *appid = NULL;
    if (strcmp(target, "-") == 0) {
        mode = 0;
    } else if (strncmp(target, "documents:", 10) == 0) {
        mode = 1;
        appid = target + 10;
    } else if (strncmp(target, "container:", 10) == 0) {
        mode = 2;
        appid = target + 10;
    } else {
        die("目标参数无效，应为 - 或 documents:<id> 或 container:<id>");
    }
    if ((mode == 1 || mode == 2) && (!appid || !*appid)) die("缺少 App Bundle ID");

    idevice_t device = NULL;
    if (idevice_new_with_options(&device, udid,
            network_only ? IDEVICE_LOOKUP_NETWORK
            : network ? (IDEVICE_LOOKUP_USBMUX | IDEVICE_LOOKUP_NETWORK)
                      : IDEVICE_LOOKUP_USBMUX) != IDEVICE_E_SUCCESS || !device) {
        die("无法连接设备");
    }
    lockdownd_client_t lockdown = NULL;
    if (lockdownd_client_new_with_handshake(device, &lockdown, "afcputdir") != LOCKDOWN_E_SUCCESS) {
        idevice_free(device);
        die("无法连接设备");
    }

    afc_client_t afc = NULL;
    if (mode == 0) {
        lockdownd_service_descriptor_t service = NULL;
        if (lockdownd_start_service(lockdown, "com.apple.afc", &service) != LOCKDOWN_E_SUCCESS || !service) {
            lockdownd_client_free(lockdown);
            idevice_free(device);
            die("无法启动 AFC 服务");
        }
        if (afc_client_new(device, service, &afc) != AFC_E_SUCCESS) {
            lockdownd_service_descriptor_free(service);
            lockdownd_client_free(lockdown);
            idevice_free(device);
            die("无法连接 AFC 服务");
        }
        lockdownd_service_descriptor_free(service);
    } else {
        lockdownd_service_descriptor_t service = NULL;
        if (lockdownd_start_service(lockdown, HOUSE_ARREST_SERVICE_NAME, &service) != LOCKDOWN_E_SUCCESS || !service) {
            lockdownd_client_free(lockdown);
            idevice_free(device);
            die("无法启动 house_arrest 服务");
        }
        house_arrest_client_t ha = NULL;
        if (house_arrest_client_new(device, service, &ha) != HOUSE_ARREST_E_SUCCESS) {
            lockdownd_service_descriptor_free(service);
            lockdownd_client_free(lockdown);
            idevice_free(device);
            die("无法连接 house_arrest 服务");
        }
        lockdownd_service_descriptor_free(service);
        const char *cmd = (mode == 1) ? "VendDocuments" : "VendContainer";
        if (house_arrest_send_command(ha, cmd, appid) != HOUSE_ARREST_E_SUCCESS) {
            house_arrest_client_free(ha);
            lockdownd_client_free(lockdown);
            idevice_free(device);
            die("house_arrest 请求被拒绝");
        }
        plist_t result = NULL;
        if (house_arrest_get_result(ha, &result) != HOUSE_ARREST_E_SUCCESS || !result) {
            house_arrest_client_free(ha);
            lockdownd_client_free(lockdown);
            idevice_free(device);
            die("house_arrest 无响应");
        }
        int ok = 0;
        plist_t status = plist_dict_get_item(result, "Status");
        if (status && plist_get_node_type(status) == PLIST_STRING) {
            char *s = NULL;
            plist_get_string_val(status, &s);
            if (s && strcmp(s, "Complete") == 0) ok = 1;
        }
        plist_free(result);
        if (!ok) {
            house_arrest_client_free(ha);
            lockdownd_client_free(lockdown);
            idevice_free(device);
            die("house_arrest 未授权该 App（请确认 App 声明了文件共享）");
        }
        if (afc_client_new_from_house_arrest_client(ha, &afc) != AFC_E_SUCCESS) {
            house_arrest_client_free(ha);
            lockdownd_client_free(lockdown);
            idevice_free(device);
            die("无法建立 AFC 连接");
        }
    }
    lockdownd_client_free(lockdown);
    g_afc = afc;

    char remote_path[4096];
    if (remote[0] == '/') snprintf(remote_path, sizeof(remote_path), "%s", remote);
    else snprintf(remote_path, sizeof(remote_path), "/%s", remote);
    /* 去掉尾部斜杠（根目录 "/" 除外），免得 join 出双斜杠 */
    size_t rl = strlen(remote_path);
    while (rl > 1 && remote_path[rl - 1] == '/') remote_path[--rl] = '\0';

    /* 先统计：文件数 + 总字节 */
    count_walk(local);
    if (g_failed) {
        afc_client_free(afc);
        idevice_free(device);
        return 1;
    }
    printf("TOTAL %lld %lld\n", (long long)g_total_files, (long long)g_total_bytes);
    fflush(stdout);

    send_walk(local, remote_path);
    afc_client_free(afc);
    idevice_free(device);
    if (g_failed) {
        fprintf(stderr, "ERROR: 发送中途失败（已传 %lld 个文件，跳过 %lld 个），再跑一次会跳过已完整文件、从断点继续\n",
                (long long)g_sent_files, (long long)g_skipped_files);
        return 1;
    }
    printf("DONE %lld %lld %lld\n",
           (long long)g_sent_files, (long long)g_skipped_files, (long long)g_total_bytes);
    fflush(stdout);
    return 0;
}
