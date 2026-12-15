/* afcgetdir — 从 iPhone 整文件夹导出到 Mac（v2.3.5），保持目录结构。
 *
 * 用法：afcgetdir <udid> [--network|--network-only] <documents:<id>|container:<id>|-> <remoteDir> <localDir> [--probe]
 *   documents:<id>  → house_arrest VendDocuments（App 共享目录）
 *   container:<id>  → house_arrest VendContainer（App 容器根）
 *   -               → 普通 AFC（媒体根，例：/Downloads/xxx）
 *   --probe：只统计不下载，输出 TOTAL <文件数> <总字节> 后退出。
 * 正常导出先做一次统计 walk，输出 TOTAL <文件数> <总字节>，再逐文件下载：
 *   FILE <远端路径>            （开始下一个文件）
 *   PROGRESS <已下累计> <总数> （绝对累计字节）
 *   DONE <已下载文件数> <跳过文件数> <总字节>
 * 断点续传（与 afcget 同规则）：本地文件大小 == 远端大小 → 跳过不重下；
 *   0 < 本地 < 远端 → 校验首尾后从本地大小处续下；本地更大或校验不符 →
 *   从头重下。只按大小 + 首尾校验判定，不整文件重读校验。
 * 失败时向 stderr 打印 "ERROR: ..." 并以非 0 退出。
 * 远端/本地路径均走 argv（UTF-8，不经过 shell），中文名不乱码。
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <sys/types.h>
#include <errno.h>
#include <libimobiledevice/libimobiledevice.h>
#include <libimobiledevice/lockdown.h>
#include <libimobiledevice/afc.h>
#include <libimobiledevice/house_arrest.h>
#include <plist/plist.h>

#define CHUNK_SIZE (256 * 1024)
#define VERIFY_CHUNK (256 * 1024)

static afc_client_t g_afc;
static int g_probe = 0;
static int g_failed = 0;
static int64_t g_total_files = 0;
static int64_t g_total_bytes = 0;
static int64_t g_downloaded_files = 0;
static int64_t g_skipped_files = 0;
static int64_t g_got = 0;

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

static int info_is_dir(char **info) {
    if (!info) return 0;
    for (int i = 0; info[i] && info[i + 1]; i += 2) {
        if (strcmp(info[i], "st_ifmt") == 0) return strstr(info[i + 1], "DIR") != NULL;
    }
    return 0;
}

static void free_info(char **info) {
    if (!info) return;
    for (int i = 0; info[i]; i++) free(info[i]);
    free(info);
}

/* mkdir -p（本地路径） */
static void mkdir_p(const char *path) {
    char tmp[4096];
    snprintf(tmp, sizeof(tmp), "%s", path);
    for (char *p = tmp + 1; *p; p++) {
        if (*p == '/') {
            *p = '\0';
            mkdir(tmp, 0755);
            *p = '/';
        }
    }
    mkdir(tmp, 0755);
}

static void join_path(char *out, size_t outsz, const char *a, const char *b) {
    size_t la = strlen(a);
    if (la > 0 && a[la - 1] == '/') snprintf(out, outsz, "%s%s", a, b);
    else snprintf(out, outsz, "%s/%s", a, b);
}

/* 校验本地已有部分与远端同偏移一致：开头 + 末尾各 ≤256KB。handle 为已打开的远端句柄。 */
static int verify_local_prefix(uint64_t handle, const char *local, int64_t size) {
    if (size <= 0) return 1;
    FILE *fp = fopen(local, "rb");
    if (!fp) return 0;
    char *rbuf = malloc(VERIFY_CHUNK);
    char *lbuf = malloc(VERIFY_CHUNK);
    if (!rbuf || !lbuf) { free(rbuf); free(lbuf); fclose(fp); return 0; }
    int ok = 1;
    int64_t first = size < VERIFY_CHUNK ? size : VERIFY_CHUNK;
    uint32_t nread = 0;
    if (afc_file_seek(g_afc, handle, 0, SEEK_SET) != AFC_E_SUCCESS ||
        afc_file_read(g_afc, handle, rbuf, (uint32_t)first, &nread) != AFC_E_SUCCESS ||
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
    free(rbuf); free(lbuf); fclose(fp);
    return ok;
}

/* 下载单个文件（带断点续传）。返回 0 成功、1 跳过（已完整）、-1 失败。 */
static int download_file(const char *remote_path, const char *local_path, int64_t total) {
    uint64_t handle = 0;
    if (afc_file_open(g_afc, remote_path, AFC_FOPEN_RDONLY, &handle) != AFC_E_SUCCESS) {
        fprintf(stderr, "ERROR: 无法打开远端文件 %s\n", remote_path);
        return -1;
    }
    int64_t offset = 0;
    struct stat lst;
    int64_t local_size = -1;
    if (stat(local_path, &lst) == 0) local_size = (int64_t)lst.st_size;
    if (local_size == total && total >= 0) {
        int ok = verify_local_prefix(handle, local_path, total);
        afc_file_close(g_afc, handle);
        if (ok) return 1; /* 已完整，跳过 */
        /* 校验不符：从头重下 */
    } else if (local_size > 0 && local_size < total) {
        if (verify_local_prefix(handle, local_path, local_size)) offset = local_size;
    } else if (local_size > total) {
        offset = 0; /* 本地更大，从头重下 */
    }
    FILE *fp = fopen(local_path, offset > 0 ? "ab" : "wb");
    if (!fp) {
        afc_file_close(g_afc, handle);
        fprintf(stderr, "ERROR: 无法创建本地文件 %s\n", local_path);
        return -1;
    }
    if (offset > 0 &&
        afc_file_seek(g_afc, handle, offset, SEEK_SET) != AFC_E_SUCCESS) {
        fclose(fp);
        afc_file_close(g_afc, handle);
        fprintf(stderr, "ERROR: 无法定位到断点 %s\n", remote_path);
        return -1;
    }
    /* 已在本机的部分计入累计进度，进度条不回 0 */
    g_got += offset;
    printf("PROGRESS %lld %lld\n", (long long)g_got, (long long)g_total_bytes);
    fflush(stdout);
    char *buf = malloc(CHUNK_SIZE);
    if (!buf) {
        fclose(fp);
        afc_file_close(g_afc, handle);
        return -1;
    }
    int64_t got = offset;
    int failed = 0;
    for (;;) {
        uint32_t nread = 0;
        if (afc_file_read(g_afc, handle, buf, CHUNK_SIZE, &nread) != AFC_E_SUCCESS) { failed = 1; break; }
        if (nread == 0) break;
        if (fwrite(buf, 1, nread, fp) != nread) { failed = 1; break; }
        got += (int64_t)nread;
        g_got += (int64_t)nread;
        printf("PROGRESS %lld %lld\n", (long long)g_got, (long long)g_total_bytes);
        fflush(stdout);
        if (total > 0 && got >= total) break;
    }
    free(buf);
    fclose(fp);
    afc_file_close(g_afc, handle);
    /* 设备中途掉线时 afc_file_read 可能返回成功但读到 0（假 EOF）：
     * 没读满 total 一律算失败，保留已下部分，再跑一次从断点续下。 */
    if (!failed && total > 0 && got < total) failed = 1;
    return failed ? -1 : 0;
}

/* 统计 walk：只数文件和字节，不下载。 */
static void count_walk(const char *remote_dir, const char *local_dir) {
    (void)local_dir;
    char **list = NULL;
    if (afc_read_directory(g_afc, remote_dir, &list) != AFC_E_SUCCESS || !list) {
        fprintf(stderr, "ERROR: 无法读取远端目录 %s\n", remote_dir);
        g_failed = 1;
        return;
    }
    for (int i = 0; list[i]; i++) {
        const char *name = list[i];
        if (strcmp(name, ".") == 0 || strcmp(name, "..") == 0) continue;
        char child_remote[4096], child_local[4096];
        join_path(child_remote, sizeof(child_remote), remote_dir, name);
        join_path(child_local, sizeof(child_local), local_dir, name);
        char **info = NULL;
        if (afc_get_file_info(g_afc, child_remote, &info) != AFC_E_SUCCESS || !info) continue;
        int is_dir = info_is_dir(info);
        int64_t sz = info_size(info);
        free_info(info);
        if (is_dir) count_walk(child_remote, child_local);
        else {
            g_total_files++;
            if (sz > 0) g_total_bytes += sz;
        }
        if (g_failed) break;
    }
    for (int i = 0; list[i]; i++) free(list[i]);
    free(list);
}

/* 导出 walk：建本地目录、逐文件下载。 */
static void export_walk(const char *remote_dir, const char *local_dir) {
    mkdir_p(local_dir);
    char **list = NULL;
    if (afc_read_directory(g_afc, remote_dir, &list) != AFC_E_SUCCESS || !list) {
        fprintf(stderr, "ERROR: 无法读取远端目录 %s\n", remote_dir);
        g_failed = 1;
        return;
    }
    for (int i = 0; list[i]; i++) {
        const char *name = list[i];
        if (strcmp(name, ".") == 0 || strcmp(name, "..") == 0) continue;
        char child_remote[4096], child_local[4096];
        join_path(child_remote, sizeof(child_remote), remote_dir, name);
        join_path(child_local, sizeof(child_local), local_dir, name);
        char **info = NULL;
        if (afc_get_file_info(g_afc, child_remote, &info) != AFC_E_SUCCESS || !info) continue;
        int is_dir = info_is_dir(info);
        int64_t sz = info_size(info);
        free_info(info);
        if (is_dir) {
            export_walk(child_remote, child_local);
        } else {
            printf("FILE %s\n", child_remote);
            fflush(stdout);
            int r = download_file(child_remote, child_local, sz);
            if (r == 1) {
                g_skipped_files++;
                g_got += sz; /* 已完整的文件计入累计进度 */
                printf("PROGRESS %lld %lld\n", (long long)g_got, (long long)g_total_bytes);
                fflush(stdout);
            }
            else if (r == 0) g_downloaded_files++;
            else g_failed = 1;
        }
        if (g_failed) break;
    }
    for (int i = 0; list[i]; i++) free(list[i]);
    free(list);
}

int main(int argc, char **argv) {
    const char *udid = NULL;
    const char *target = NULL;
    const char *remote = NULL;
    const char *local = NULL;
    int network = 0;
    int network_only = 0;
    for (int i = 1; i < argc; i++) {
        if (strcmp(argv[i], "--network") == 0 || strcmp(argv[i], "-n") == 0) {
            network = 1;
        } else if (strcmp(argv[i], "--network-only") == 0) {
            network = 1;
            network_only = 1;
        } else if (strcmp(argv[i], "--probe") == 0) {
            g_probe = 1;
        } else if (!udid) {
            udid = argv[i];
        } else if (!target) {
            target = argv[i];
        } else if (!remote) {
            remote = argv[i];
        } else if (!local) {
            local = argv[i];
        } else {
            fprintf(stderr, "Usage: afcgetdir <udid> [--network] <documents:<id>|container:<id>|-> <remoteDir> <localDir> [--probe]\n");
            return 1;
        }
    }
    if (!udid || !target || !remote || !local) {
        fprintf(stderr, "Usage: afcgetdir <udid> [--network] <documents:<id>|container:<id>|-> <remoteDir> <localDir> [--probe]\n");
        return 1;
    }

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
    if (lockdownd_client_new_with_handshake(device, &lockdown, "afcgetdir") != LOCKDOWN_E_SUCCESS) {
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

    /* 先统计：文件数 + 总字节（不下载） */
    count_walk(remote_path, local);
    if (g_failed) {
        afc_client_free(afc);
        idevice_free(device);
        return 1;
    }
    printf("TOTAL %lld %lld\n", (long long)g_total_files, (long long)g_total_bytes);
    fflush(stdout);
    if (g_probe) {
        afc_client_free(afc);
        idevice_free(device);
        return 0;
    }

    export_walk(remote_path, local);
    afc_client_free(afc);
    idevice_free(device);
    if (g_failed) {
        fprintf(stderr, "ERROR: 导出中途失败（已下载 %lld 个文件，跳过 %lld 个）\n",
                (long long)g_downloaded_files, (long long)g_skipped_files);
        return 1;
    }
    printf("DONE %lld %lld %lld\n",
           (long long)g_downloaded_files, (long long)g_skipped_files, (long long)g_total_bytes);
    fflush(stdout);
    return 0;
}
