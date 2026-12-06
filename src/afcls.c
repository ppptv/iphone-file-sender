/* afcls - list a remote AFC directory on the iPhone (v2.3.3).
 *
 * Usage: afcls <udid> [--network|--network-only] <documents:<id>|container:<id>|-> <remoteDir>
 *   documents:<id>  -> house_arrest VendDocuments (App container root)
 *   container:<id>  -> house_arrest VendContainer (App container root)
 *   -               -> plain AFC (media root, e.g. /Downloads)
 * Output: one line per entry:  name<TAB>size<TAB>isDir
 *   size is bytes (0 for directories); isDir is 1 for directories, 0 for files.
 *   "." and ".." are skipped. Names are printed as raw UTF-8; callers must
 *   read stdout as UTF-8 and must NOT pass names through a shell (CJK names
 *   would be mangled - see the afcclient rm lesson, 2026-12-06).
 * Failure: "ERROR: ..." on stderr, non-zero exit.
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

/* afc_get_file_info returns a NULL-terminated array of key/value strings
 * ("st_size", "43", "st_ifmt", "S_IFREG", ..., NULL) - NOT a plist dict.
 * (Passing a plist_t* here crashes: SIGSEGV/SIGBUS, confirmed 2026-12-06.) */
static int64_t info_int(char **info, const char *key) {
    if (!info) return 0;
    for (int i = 0; info[i] && info[i + 1]; i += 2) {
        if (strcmp(info[i], key) == 0) return atoll(info[i + 1]);
    }
    return 0;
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

int main(int argc, char **argv) {
    const char *udid = NULL;
    const char *target = NULL;
    const char *remote_dir = NULL;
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
        } else if (!remote_dir) {
            remote_dir = argv[i];
        } else {
            fprintf(stderr, "Usage: afcls <udid> [--network] <documents:<id>|container:<id>|-> <remoteDir>\n");
            return 1;
        }
    }
    if (!udid || !target || !remote_dir) {
        fprintf(stderr, "Usage: afcls <udid> [--network] <documents:<id>|container:<id>|-> <remoteDir>\n");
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
    if (lockdownd_client_new_with_handshake(device, &lockdown, "afcls") != LOCKDOWN_E_SUCCESS) {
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

    char dir[4096];
    if (remote_dir[0] == '/') snprintf(dir, sizeof(dir), "%s", remote_dir);
    else snprintf(dir, sizeof(dir), "/%s", remote_dir);

    char **list = NULL;
    if (afc_read_directory(afc, dir, &list) != AFC_E_SUCCESS || !list) {
        afc_client_free(afc);
        idevice_free(device);
        die("无法读取远端目录（目录可能不存在）");
    }
    for (int i = 0; list[i] != NULL; i++) {
        const char *name = list[i];
        if (strcmp(name, ".") == 0 || strcmp(name, "..") == 0) continue;
        char path[8192];
        size_t dl = strlen(dir);
        if (dl > 0 && dir[dl - 1] == '/') snprintf(path, sizeof(path), "%s%s", dir, name);
        else snprintf(path, sizeof(path), "%s/%s", dir, name);
        int64_t size = 0;
        int is_dir = 0;
        char **info = NULL;
        if (afc_get_file_info(afc, path, &info) == AFC_E_SUCCESS && info) {
            size = info_int(info, "st_size");
            is_dir = info_is_dir(info);
            free_info(info);
        }
        printf("%s\t%lld\t%d\n", name, (long long)(is_dir ? 0 : size), is_dir);
    }
    /* afc_read_directory allocates the list; free it the libimobiledevice way */
    for (int i = 0; list[i] != NULL; i++) free(list[i]);
    free(list);
    afc_client_free(afc);
    idevice_free(device);
    return 0;
}
