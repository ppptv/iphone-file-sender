/* afcmv — 在 iPhone 同一目标内改名/移动文件或文件夹（v2.3.6）。
 *
 * 用法：afcmv <udid> [--network|--network-only] <documents:<id>|container:<id>|-> <remoteFrom> <remoteTo>
 * 用 libimobiledevice 的 afc_rename_path（头文件有声明）。目标已存在时
 * 明确报错、不覆盖。成功打印 RENAMED <from> -> <to>。
 * 路径走 argv（UTF-8，不经过 shell），中文名不乱码。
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

static void normalize(char *out, size_t outsz, const char *remote) {
    if (remote[0] == '/') snprintf(out, outsz, "%s", remote);
    else snprintf(out, outsz, "/%s", remote);
    size_t n = strlen(out);
    while (n > 1 && out[n - 1] == '/') out[--n] = '\0';
}

int main(int argc, char **argv) {
    const char *udid = NULL;
    const char *target = NULL;
    const char *from = NULL;
    const char *to = NULL;
    int network = 0;
    int network_only = 0;
    for (int i = 1; i < argc; i++) {
        if (strcmp(argv[i], "--network") == 0 || strcmp(argv[i], "-n") == 0) network = 1;
        else if (strcmp(argv[i], "--network-only") == 0) { network = 1; network_only = 1; }
        else if (!udid) udid = argv[i];
        else if (!target) target = argv[i];
        else if (!from) from = argv[i];
        else if (!to) to = argv[i];
        else { fprintf(stderr, "Usage: afcmv <udid> [--network] <documents:<id>|container:<id>|-> <remoteFrom> <remoteTo>\n"); return 1; }
    }
    if (!udid || !target || !from || !to) {
        fprintf(stderr, "Usage: afcmv <udid> [--network] <documents:<id>|container:<id>|-> <remoteFrom> <remoteTo>\n");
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
    if (lockdownd_client_new_with_handshake(device, &lockdown, "afcmv") != LOCKDOWN_E_SUCCESS) {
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

    char from_path[4096], to_path[4096];
    normalize(from_path, sizeof(from_path), from);
    normalize(to_path, sizeof(to_path), to);
    /* 目标已存在：明确报错，不覆盖（改名撞名） */
    char **info = NULL;
    if (afc_get_file_info(afc, to_path, &info) == AFC_E_SUCCESS && info) {
        for (int i = 0; info[i]; i++) free(info[i]);
        free(info);
        afc_client_free(afc);
        idevice_free(device);
        fprintf(stderr, "ERROR: 目标已存在，不覆盖：%s\n", to_path);
        return 1;
    }
    afc_error_t err = afc_rename_path(afc, from_path, to_path);
    afc_client_free(afc);
    idevice_free(device);
    if (err != AFC_E_SUCCESS) {
        fprintf(stderr, "ERROR: 改名失败 code %d：%s -> %s\n", (int)err, from_path, to_path);
        return 1;
    }
    printf("RENAMED %s -> %s\n", from_path, to_path);
    return 0;
}
