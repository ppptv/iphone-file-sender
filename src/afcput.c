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
 * 原版 v1.0 只有二进制，未保留源码；本文件按其可观测行为
 * （usage、PROGRESS/DONE 输出、house_arrest 调用）重建。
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

static void die(const char *msg) {
    fprintf(stderr, "ERROR: %s\n", msg);
    exit(1);
}

int main(int argc, char **argv) {
    const char *udid = NULL;
    const char *target = NULL;
    const char *local = NULL;
    const char *remote = NULL;
    int network = 0;
    int network_only = 0; /* 测试用：只走网络，不走 USB */
    for (int i = 1; i < argc; i++) {
        if (strcmp(argv[i], "--network") == 0 || strcmp(argv[i], "-n") == 0) {
            network = 1;
        } else if (strcmp(argv[i], "--network-only") == 0) {
            network = 1;
            network_only = 1;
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

    printf("PROGRESS 0 %lld\n", (long long)total);
    fflush(stdout);

    uint64_t handle = 0;
    if (afc_file_open(afc, remote_path, AFC_FOPEN_WRONLY, &handle) != AFC_E_SUCCESS) {
        fclose(fp);
        afc_client_free(afc);
        idevice_free(device);
        die("无法在手机上创建远端文件");
    }

    char *buf = malloc(CHUNK_SIZE);
    if (!buf) {
        afc_file_close(afc, handle);
        fclose(fp);
        afc_client_free(afc);
        idevice_free(device);
        die("内存不足");
    }
    int64_t sent = 0;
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
    printf("DONE %lld\n", (long long)total);
    fflush(stdout);
    return 0;
}
