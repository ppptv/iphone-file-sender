/* afcrm - delete one file/directory from the iPhone via AFC (v2.3.3).
 *
 * Usage: afcrm <udid> [--network|--network-only] <documents:<id>|container:<id>|-> <remotePath>
 *   documents:<id>  -> house_arrest VendDocuments (App container root)
 *   container:<id>  -> house_arrest VendContainer (App container root)
 *   -               -> plain AFC (media root, e.g. /Downloads/xxx)
 * Prints DELETED <path> on success, "ERROR: ..." on stderr, non-zero exit.
 *
 * Legacy form (v2.3.2, kept working): afcrm <udid> <pathfile>
 *   where pathfile is a local file whose contents are the remote path
 *   (media root). The v2.3.3 Swift app always uses the new form.
 *
 * CJK safety: the remote path is passed as an argv element (Process argument
 * array, no shell), never through afcclient's interactive shell, which
 * mangled CJK filenames (2026-12-06: 巫师3-狂猎-重制版-中文版 became
 * "3----v1.0.ipa", Not found). The legacy pathfile form exists for the
 * same reason: the path is read from a file as raw UTF-8 bytes.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <libimobiledevice/libimobiledevice.h>
#include <libimobiledevice/lockdown.h>
#include <libimobiledevice/afc.h>
#include <libimobiledevice/house_arrest.h>
#include <plist/plist.h>

static void die(const char *msg) {
    fprintf(stderr, "ERROR: %s\n", msg);
    exit(1);
}

int main(int argc, char **argv) {
    const char *udid = NULL;
    const char *target = NULL;
    const char *remote = NULL;
    int network = 0;
    int network_only = 0;
    int legacy = 0;

    /* Legacy: afcrm <udid> <pathfile> - pathfile is a readable local file
     * whose first line is the remote path (starts with '/'). */
    if (argc == 3) {
        FILE *pf = fopen(argv[2], "rb");
        if (pf) {
            char buf[4096];
            size_t n = fread(buf, 1, sizeof(buf) - 1, pf);
            fclose(pf);
            while (n > 0 && (buf[n-1] == '\n' || buf[n-1] == '\r')) n--;
            buf[n] = '\0';
            if (n > 0 && buf[0] == '/') {
                udid = argv[1];
                target = "-";
                static char legacy_path[4096];
                snprintf(legacy_path, sizeof(legacy_path), "%s", buf);
                remote = legacy_path;
                legacy = 1;
            }
        }
    }
    if (!legacy) {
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
            } else {
                fprintf(stderr, "Usage: afcrm <udid> [--network] <documents:<id>|container:<id>|-> <remotePath>\n");
                return 1;
            }
        }
    }
    if (!udid || !target || !remote) {
        fprintf(stderr, "Usage: afcrm <udid> [--network] <documents:<id>|container:<id>|-> <remotePath>\n");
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
    if (lockdownd_client_new_with_handshake(device, &lockdown, "afcrm") != LOCKDOWN_E_SUCCESS) {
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

    afc_error_t err = afc_remove_path(afc, remote_path);
    afc_client_free(afc);
    idevice_free(device);
    if (err != AFC_E_SUCCESS) {
        fprintf(stderr, "ERROR: afc_remove_path failed code %d for %s\n", (int)err, remote_path);
        return 1;
    }
    printf("DELETED %s\n", remote_path);
    return 0;
}
