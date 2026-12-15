/* afcrm - delete one file/directory from the iPhone via AFC (v2.3.3).
 *
 * Usage: afcrm <udid> [--network|--network-only] <documents:<id>|container:<id>|-> <remotePath>
 *   documents:<id>  -> house_arrest VendDocuments (App container root)
 *   container:<id>  -> house_arrest VendContainer (App container root)
 *   -               -> plain AFC (media root, e.g. /Downloads/xxx)
 * Prints DELETED <path> on success, "ERROR: ..." on stderr, non-zero exit.
 *
 * v2.3.6: --recursive deletes a folder tree bottom-up (files then dirs)
 * and prints DELETED-RECURSIVE <fileCount> <dirCount> <path>. Without
 * --recursive, a non-empty folder fails cleanly and deletes nothing.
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

static afc_client_t g_afc;
static int64_t g_deleted_files = 0;
static int64_t g_deleted_dirs = 0;
static int g_rm_failed = 0;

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
/* 是否目录：1=目录 0=文件 -1=不存在/读不到 */
static int remote_is_dir(const char *path) {
    char **info = NULL;
    if (afc_get_file_info(g_afc, path, &info) != AFC_E_SUCCESS || !info) return -1;
    int d = info_is_dir(info);
    free_info(info);
    return d;
}
/* 递归删除：先删子项、最后删自己。 */
static void delete_recursive(const char *path) {
    int is_dir = remote_is_dir(path);
    if (is_dir == 1) {
        char **list = NULL;
        if (afc_read_directory(g_afc, path, &list) != AFC_E_SUCCESS || !list) {
            fprintf(stderr, "ERROR: 无法读取远端目录 %s\n", path);
            g_rm_failed = 1;
            return;
        }
        for (int i = 0; list[i]; i++) {
            if (strcmp(list[i], ".") == 0 || strcmp(list[i], "..") == 0) continue;
            char child[4096];
            size_t lp = strlen(path);
            if (lp > 0 && path[lp - 1] == '/') snprintf(child, sizeof(child), "%s%s", path, list[i]);
            else snprintf(child, sizeof(child), "%s/%s", path, list[i]);
            delete_recursive(child);
            if (g_rm_failed) break;
        }
        for (int i = 0; list[i]; i++) free(list[i]);
        free(list);
        if (g_rm_failed) return;
        if (afc_remove_path(g_afc, path) != AFC_E_SUCCESS) {
            fprintf(stderr, "ERROR: 删除文件夹失败 %s\n", path);
            g_rm_failed = 1;
            return;
        }
        g_deleted_dirs++;
    } else {
        if (afc_remove_path(g_afc, path) != AFC_E_SUCCESS) {
            fprintf(stderr, "ERROR: 删除文件失败 %s\n", path);
            g_rm_failed = 1;
            return;
        }
        g_deleted_files++;
    }
}

int main(int argc, char **argv) {
    const char *udid = NULL;
    const char *target = NULL;
    const char *remote = NULL;
    int network = 0;
    int network_only = 0;
    int legacy = 0;
    int recursive = 0;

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
            } else if (strcmp(argv[i], "--recursive") == 0 || strcmp(argv[i], "-r") == 0) {
                recursive = 1;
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
    size_t rl = strlen(remote_path);
    while (rl > 1 && remote_path[rl - 1] == '/') remote_path[--rl] = '\0';
    g_afc = afc;

    int is_dir = remote_is_dir(remote_path);
    if (is_dir < 0) {
        afc_client_free(afc);
        idevice_free(device);
        fprintf(stderr, "ERROR: 远端不存在或读不到：%s\n", remote_path);
        return 1;
    }
    if (is_dir == 1 && !recursive) {
        /* 非递归删非空文件夹：干净失败，什么都不删 */
        char **list = NULL;
        int entries = 0;
        if (afc_read_directory(afc, remote_path, &list) == AFC_E_SUCCESS && list) {
            for (int i = 0; list[i]; i++) {
                if (strcmp(list[i], ".") != 0 && strcmp(list[i], "..") != 0) entries++;
                free(list[i]);
            }
            free(list);
        }
        if (entries > 0) {
            afc_client_free(afc);
            idevice_free(device);
            fprintf(stderr, "ERROR: 文件夹非空（%d 项），未删除任何内容；整文件夹删除请用 --recursive：%s\n",
                    entries, remote_path);
            return 1;
        }
    }
    if (recursive && is_dir == 1) {
        delete_recursive(remote_path);
        afc_client_free(afc);
        idevice_free(device);
        if (g_rm_failed) return 1;
        printf("DELETED-RECURSIVE %lld %lld %s\n",
               (long long)g_deleted_files, (long long)g_deleted_dirs, remote_path);
        return 0;
    }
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
