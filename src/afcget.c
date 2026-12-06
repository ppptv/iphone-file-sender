/* afcget - download one file from the iPhone to the Mac (v2.3.3).
 *
 * Usage: afcget <udid> [--network|--network-only] <documents:<id>|container:<id>|-> <remotePath> <localPath>
 *   documents:<id>  -> house_arrest VendDocuments (App container root)
 *   container:<id>  -> house_arrest VendContainer (App container root)
 *   -               -> plain AFC (media root, e.g. /Downloads/xxx)
 * Progress output to stdout (same shape as afcput):
 *   PROGRESS 0 <total>
 *   PROGRESS <got> <total>
 *   DONE <total>
 * Failure: "ERROR: ..." on stderr, non-zero exit. Remote/local paths are
 * passed as argv (UTF-8, no shell) so CJK filenames survive intact.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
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
        } else if (!udid) {
            udid = argv[i];
        } else if (!target) {
            target = argv[i];
        } else if (!remote) {
            remote = argv[i];
        } else if (!local) {
            local = argv[i];
        } else {
            fprintf(stderr, "Usage: afcget <udid> [--network] <documents:<id>|container:<id>|-> <remotePath> <localPath>\n");
            return 1;
        }
    }
    if (!udid || !target || !remote || !local) {
        fprintf(stderr, "Usage: afcget <udid> [--network] <documents:<id>|container:<id>|-> <remotePath> <localPath>\n");
        return 1;
    }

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
    if (lockdownd_client_new_with_handshake(device, &lockdown, "afcget") != LOCKDOWN_E_SUCCESS) {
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

    char remote_path[4096];
    if (remote[0] == '/') snprintf(remote_path, sizeof(remote_path), "%s", remote);
    else snprintf(remote_path, sizeof(remote_path), "/%s", remote);

    uint64_t handle = 0;
    if (afc_file_open(afc, remote_path, AFC_FOPEN_RDONLY, &handle) != AFC_E_SUCCESS) {
        afc_client_free(afc);
        idevice_free(device);
        die("无法在手机上打开远端文件");
    }

    int64_t total = 0;
    /* afc_get_file_info returns a NULL-terminated key/value string array,
     * not a plist dict (see afcls.c note - plist_t* here crashes). */
    char **info = NULL;
    if (afc_get_file_info(afc, remote_path, &info) == AFC_E_SUCCESS && info) {
        for (int i = 0; info[i] && info[i + 1]; i += 2) {
            if (strcmp(info[i], "st_size") == 0) total = atoll(info[i + 1]);
        }
        for (int i = 0; info[i]; i++) free(info[i]);
        free(info);
    }

    FILE *fp = fopen(local, "wb");
    if (!fp) {
        afc_file_close(afc, handle);
        afc_client_free(afc);
        idevice_free(device);
        die("无法在 Mac 上创建本地文件");
    }

    printf("PROGRESS 0 %lld\n", (long long)total);
    fflush(stdout);

    char *buf = malloc(CHUNK_SIZE);
    if (!buf) {
        fclose(fp);
        afc_file_close(afc, handle);
        afc_client_free(afc);
        idevice_free(device);
        die("内存不足");
    }
    int64_t got = 0;
    int failed = 0;
    for (;;) {
        uint32_t nread = 0;
        if (afc_file_read(afc, handle, buf, CHUNK_SIZE, &nread) != AFC_E_SUCCESS) { failed = 1; break; }
        if (nread == 0) break;
        if (fwrite(buf, 1, nread, fp) != nread) { failed = 1; break; }
        got += (int64_t)nread;
        printf("PROGRESS %lld %lld\n", (long long)got, (long long)total);
        fflush(stdout);
        if (total > 0 && got >= total) break;
    }
    free(buf);
    fclose(fp);
    afc_file_close(afc, handle);
    afc_client_free(afc);
    idevice_free(device);

    if (failed) die("从手机读取时失败");
    printf("DONE %lld\n", (long long)got);
    fflush(stdout);
    return 0;
}
