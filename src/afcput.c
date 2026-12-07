/* afcput — 经 AFC / House Arrest 向 iPhone 发送一个文件（重建版，v2.3）
 *
 * 用法：afcput <udid> [--network] <documents:<id>|container:<id>|-> <local> <remote>
 *   documents:<id>  → house_arrest VendDocuments（App 共享目录）
 *   container:<id>  → house_arrest VendContainer（App 容器根）
 *   -               → 普通 AFC（媒体根，例：/Downloads/xxx）
 * 不带 --network 时只走 USB（与 v1.0/v2.0 行为一致）；
 * 带 --network 时同时查找 USB 与网络（Wi-Fi 同步）设备。
 * 进度输出到 stdout：
 *   PROGRESS 0 <total>
 *   PROGRESS <sent> <total>   （每写一块）
 *   DONE <total>              （成功）
 * 失败时向 stderr 打印 "ERROR: ..." 并以非 0 退出。
 *
 * 远端路径：按原样写（只补开头的 /）。实测 VendDocuments 返回的
 *   AFC 根是 App 容器根，远端 "Documents/<文件>" 即容器内
 *   Documents/<文件>，与 Swift 端 remotePath 的构造一致。
 *
 * 断点续传（v2.3.5）：默认开启（--resume，可用 --no-resume 强制从头重写）。
 *   发送前用 afc_get_file_info 查远端已有大小（字符串数组形式，见 afcls.c）：
 *   - 远端不存在：从 0 写（与旧版相同）。
 *   - 0 < 远端 < 本地：校验远端已有部分（开头 + 末尾各 256KB 与本地同偏移
 *     字节一致）后，从远端大小处继续写；PROGRESS 报绝对偏移，总进度不回 0。
 *   - 远端 == 本地：校验通过后直接 DONE，不重写（只按大小 + 首尾校验判定，
 *     不整文件重读校验——GB 文件重读校验太慢）。
 *   - 远端 > 本地：远端是旧的/错的文件，从头重写。
 *   - 本地文件变了（大小/mtime 与上次记录不符）：从头重写。
 *   校验记录：本地文件旁的 `<本地文件>.afc-resume`（内容：大小 mtime），
 *   写完即删；记录不存在时仍可凭首尾校验续传（兼容旧版发了一半的文件）。
 *   输出新增：RESUME <已传> <总数>、RESUMED-COMPLETE <总数>、RESTART <原因>。
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <libimobiledevice/libimobiledevice.h>
#include <libimobiledevice/lockdown.h>
#include <libimobiledevice/afc.h>
#include <libimobiledevice/house_arrest.h>
#include <plist/plist.h>

#define CHUNK_SIZE (256 * 1024)
#define VERIFY_CHUNK (256 * 1024)

static void die(const char *msg) {
    fprintf(stderr, "ERROR: %s\n", msg);
    exit(1);
}

/* 从 afc_get_file_info 返回的字符串数组里取 st_size（-1 = 无此文件/无大小） */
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

/* 校验远端已有部分与本地同偏移内容一致：开头一块 + 末尾一块（各 ≤256KB）。
 * 远端读不到/不一致返回 0。 */
static int verify_remote_prefix(afc_client_t afc, const char *remote_path,
                                const char *local, int64_t size) {
    if (size <= 0) return 1;
    uint64_t handle = 0;
    if (afc_file_open(afc, remote_path, AFC_FOPEN_RDONLY, &handle) != AFC_E_SUCCESS) return 0;
    FILE *fp = fopen(local, "rb");
    if (!fp) { afc_file_close(afc, handle); return 0; }
    char *rbuf = malloc(VERIFY_CHUNK);
    char *lbuf = malloc(VERIFY_CHUNK);
    if (!rbuf || !lbuf) {
        free(rbuf); free(lbuf); fclose(fp); afc_file_close(afc, handle);
        return 0;
    }
    int ok = 1;
    /* 开头一块 */
    int64_t first = size < VERIFY_CHUNK ? size : VERIFY_CHUNK;
    uint32_t nread = 0;
    if (afc_file_read(afc, handle, rbuf, (uint32_t)first, &nread) != AFC_E_SUCCESS ||
        (int64_t)nread != first ||
        fread(lbuf, 1, (size_t)first, fp) != (size_t)first ||
        memcmp(rbuf, lbuf, (size_t)first) != 0) {
        ok = 0;
    }
    /* 末尾一块 */
    if (ok && size > VERIFY_CHUNK) {
        int64_t off = size - VERIFY_CHUNK;
        if (afc_file_seek(afc, handle, off, SEEK_SET) != AFC_E_SUCCESS) ok = 0;
        else {
            nread = 0;
            if (afc_file_read(afc, handle, rbuf, VERIFY_CHUNK, &nread) != AFC_E_SUCCESS ||
                nread != VERIFY_CHUNK) ok = 0;
            else if (fseeko(fp, off, SEEK_SET) != 0 ||
                     fread(lbuf, 1, VERIFY_CHUNK, fp) != VERIFY_CHUNK ||
                     memcmp(rbuf, lbuf, VERIFY_CHUNK) != 0) ok = 0;
        }
    }
    free(rbuf); free(lbuf); fclose(fp); afc_file_close(afc, handle);
    return ok;
}

int main(int argc, char **argv) {
    const char *udid = NULL;
    const char *target = NULL;
    const char *local = NULL;
    const char *remote = NULL;
    int network = 0;
    int network_only = 0; /* 测试用：只走网络，不走 USB */
    int resume = 1; /* v2.3.5：断点续传默认开；--no-resume 强制从头 */
    for (int i = 1; i < argc; i++) {
        if (strcmp(argv[i], "--network") == 0 || strcmp(argv[i], "-n") == 0) {
            network = 1;
        } else if (strcmp(argv[i], "--network-only") == 0) {
            network = 1;
            network_only = 1;
        } else if (strcmp(argv[i], "--resume") == 0) {
            resume = 1;
        } else if (strcmp(argv[i], "--no-resume") == 0) {
            resume = 0;
        } else if (!udid) {
            udid = argv[i];
        } else if (!target) {
            target = argv[i];
        } else if (!local) {
            local = argv[i];
        } else if (!remote) {
            remote = argv[i];
        } else {
            fprintf(stderr, "Usage: afcput <udid> [--network] <documents:<id>|container:<id>|-> <local> <remote>\n");
            return 1;
        }
    }
    if (!udid || !target || !local || !remote) {
        fprintf(stderr, "Usage: afcput <udid> [--network] <documents:<id>|container:<id>|-> <local> <remote>\n");
        return 1;
    }

    /* 解析目标 */
    int mode = 0; /* 0=media, 1=documents, 2=container */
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
        fprintf(stderr, "Usage: afcput <udid> [--network] <documents:<id>|container:<id>|-> <local> <remote>\n");
        return 1;
    }
    if ((mode == 1 || mode == 2) && (!appid || !*appid)) die("缺少 App Bundle ID");

    /* 本地文件 */
    FILE *fp = fopen(local, "rb");
    if (!fp) die("无法打开本地文件");
    struct stat st;
    if (stat(local, &st) != 0) {
        fclose(fp);
        die("无法读取本地文件");
    }
    int64_t total = (int64_t)st.st_size;

    /* 连接设备 */
    idevice_t device = NULL;
    idevice_error_t derr = idevice_new_with_options(
        &device, udid,
        network_only ? IDEVICE_LOOKUP_NETWORK
        : network ? (IDEVICE_LOOKUP_USBMUX | IDEVICE_LOOKUP_NETWORK)
                  : IDEVICE_LOOKUP_USBMUX);
    if (derr != IDEVICE_E_SUCCESS || !device) {
        fclose(fp);
        die("无法连接设备");
    }

    lockdownd_client_t lockdown = NULL;
    if (lockdownd_client_new_with_handshake(device, &lockdown, "afcput") != LOCKDOWN_E_SUCCESS) {
        fclose(fp);
        idevice_free(device);
        die("无法连接设备");
    }

    afc_client_t afc = NULL;
    if (mode == 0) {
        lockdownd_service_descriptor_t service = NULL;
        if (lockdownd_start_service(lockdown, "com.apple.afc", &service) != LOCKDOWN_E_SUCCESS || !service) {
            fclose(fp);
            lockdownd_client_free(lockdown);
            idevice_free(device);
            die("无法启动 AFC 服务");
        }
        if (afc_client_new(device, service, &afc) != AFC_E_SUCCESS) {
            fclose(fp);
            lockdownd_service_descriptor_free(service);
            lockdownd_client_free(lockdown);
            idevice_free(device);
            die("无法连接 AFC 服务");
        }
        lockdownd_service_descriptor_free(service);
    } else {
        lockdownd_service_descriptor_t service = NULL;
        if (lockdownd_start_service(lockdown, HOUSE_ARREST_SERVICE_NAME, &service) != LOCKDOWN_E_SUCCESS || !service) {
            fclose(fp);
            lockdownd_client_free(lockdown);
            idevice_free(device);
            die("无法启动 house_arrest 服务");
        }
        house_arrest_client_t ha = NULL;
        if (house_arrest_client_new(device, service, &ha) != HOUSE_ARREST_E_SUCCESS) {
            fclose(fp);
            lockdownd_service_descriptor_free(service);
            lockdownd_client_free(lockdown);
            idevice_free(device);
            die("无法连接 house_arrest 服务");
        }
        lockdownd_service_descriptor_free(service);
        const char *cmd = (mode == 1) ? "VendDocuments" : "VendContainer";
        if (house_arrest_send_command(ha, cmd, appid) != HOUSE_ARREST_E_SUCCESS) {
            fclose(fp);
            house_arrest_client_free(ha);
            lockdownd_client_free(lockdown);
            idevice_free(device);
            die("house_arrest 请求被拒绝");
        }
        plist_t result = NULL;
        if (house_arrest_get_result(ha, &result) != HOUSE_ARREST_E_SUCCESS || !result) {
            fclose(fp);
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
            fclose(fp);
            house_arrest_client_free(ha);
            lockdownd_client_free(lockdown);
            idevice_free(device);
            die("house_arrest 未授权该 App（请确认 App 声明了文件共享）");
        }
        if (afc_client_new_from_house_arrest_client(ha, &afc) != AFC_E_SUCCESS) {
            fclose(fp);
            house_arrest_client_free(ha);
            lockdownd_client_free(lockdown);
            idevice_free(device);
            die("无法建立 AFC 连接");
        }
        /* afc_client_new_from_house_arrest_client 后 ha 由 afc 接管；
         * 按头文件注释，之后不要再单独 free ha。 */
    }
    lockdownd_client_free(lockdown);

    /* 远端路径归一化：只保证以 / 开头，其余按原样写。
     * 实测（2026-12-06，真机）：house_arrest VendDocuments 返回的
     * AFC 根是 App 容器根，远端 "Documents/<文件>" 实际落在容器内
     * Documents/<文件>（用 afcclient get 验证过）；旧版 afcput 也是
     * 原样写，v2.0 亦如此验证。切勿去掉 "Documents/" 前缀——
     * 那会把文件错写到容器根目录。container:/媒体目标同理。 */
    char remote_path[4096];
    if (remote[0] == '/') snprintf(remote_path, sizeof(remote_path), "%s", remote);
    else snprintf(remote_path, sizeof(remote_path), "/%s", remote);

    /* ---- 断点续传 v2.3.5：决定起始偏移 ---- */
    char sidecar_path[4112];
    snprintf(sidecar_path, sizeof(sidecar_path), "%s.afc-resume", local);
    int64_t offset = 0;
    int64_t remote_size = -1;
    if (resume) {
        char **info = NULL;
        if (afc_get_file_info(afc, remote_path, &info) == AFC_E_SUCCESS && info) {
            remote_size = info_size(info);
            free_info(info);
        }
        if (remote_size > total) {
            printf("RESTART remote larger (%lld) than local (%lld), rewriting from 0\n",
                   (long long)remote_size, (long long)total);
            fflush(stdout);
            remote_size = -1;
        } else if (remote_size >= 0) {
            /* 本地文件是否变了：与上次记录的大小/mtime 比对 */
            int sidecar_ok = 1;
            FILE *sf = fopen(sidecar_path, "r");
            if (sf) {
                long long ss = -1, sm = -1;
                if (fscanf(sf, "%lld %lld", &ss, &sm) != 2 ||
                    ss != total || sm != (long long)st.st_mtime) sidecar_ok = 0;
                fclose(sf);
            }
            if (!sidecar_ok) {
                printf("RESTART local file changed since last attempt, rewriting from 0\n");
                fflush(stdout);
                remote_size = -1;
            } else if (remote_size == total) {
                if (verify_remote_prefix(afc, remote_path, local, total)) {
                    printf("RESUMED-COMPLETE %lld\n", (long long)total);
                    printf("DONE %lld\n", (long long)total);
                    fflush(stdout);
                    remove(sidecar_path);
                    afc_client_free(afc);
                    idevice_free(device);
                    fclose(fp);
                    return 0;
                }
                printf("RESTART remote content differs from local, rewriting from 0\n");
                fflush(stdout);
                remote_size = -1;
            } else if (remote_size > 0) {
                if (verify_remote_prefix(afc, remote_path, local, remote_size)) {
                    offset = remote_size;
                    printf("RESUME %lld %lld\n", (long long)offset, (long long)total);
                    fflush(stdout);
                } else {
                    printf("RESTART remote content differs from local, rewriting from 0\n");
                    fflush(stdout);
                    remote_size = -1;
                }
            }
        }
        /* 记录本次本地文件大小/mtime，供下次比对；写不进（如源文件在只读目录）也不影响续传 */
        FILE *sf = fopen(sidecar_path, "w");
        if (sf) { fprintf(sf, "%lld %lld\n", (long long)total, (long long)st.st_mtime); fclose(sf); }
    }

    printf("PROGRESS %lld %lld\n", (long long)offset, (long long)total);
    fflush(stdout);

    uint64_t handle = 0;
    /* 续传：RW 打开（不截断）+ seek 到断点；从头：WRONLY（截断） */
    afc_file_mode_t open_mode = offset > 0 ? AFC_FOPEN_RW : AFC_FOPEN_WRONLY;
    if (afc_file_open(afc, remote_path, open_mode, &handle) != AFC_E_SUCCESS) {
        fclose(fp);
        afc_client_free(afc);
        idevice_free(device);
        die("无法在手机上创建远端文件");
    }
    if (offset > 0) {
        if (afc_file_seek(afc, handle, offset, SEEK_SET) != AFC_E_SUCCESS) {
            afc_file_close(afc, handle);
            fclose(fp);
            afc_client_free(afc);
            idevice_free(device);
            die("无法定位到断点位置");
        }
        if (fseeko(fp, offset, SEEK_SET) != 0) {
            afc_file_close(afc, handle);
            fclose(fp);
            afc_client_free(afc);
            idevice_free(device);
            die("无法定位本地文件到断点位置");
        }
    }

    char *buf = malloc(CHUNK_SIZE);
    if (!buf) {
        afc_file_close(afc, handle);
        fclose(fp);
        afc_client_free(afc);
        idevice_free(device);
        die("内存不足");
    }
    int64_t sent = offset;
    int failed = 0;
    size_t nread;
    while ((nread = fread(buf, 1, CHUNK_SIZE, fp)) > 0) {
        uint32_t written = 0;
        if (afc_file_write(afc, handle, buf, (uint32_t)nread, &written) != AFC_E_SUCCESS ||
            written != nread) {
            failed = 1;
            break;
        }
        sent += (int64_t)written;
        printf("PROGRESS %lld %lld\n", (long long)sent, (long long)total);
        fflush(stdout);
    }
    free(buf);
    afc_file_close(afc, handle);
    fclose(fp);
    afc_client_free(afc);
    idevice_free(device);

    if (failed) die("写入手机时失败");
    remove(sidecar_path);
    printf("DONE %lld\n", (long long)total);
    fflush(stdout);
    return 0;
}
