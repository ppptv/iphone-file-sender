/* applist — 列出设备上已安装的用户 App（重建版，v2.3）
 *
 * 用法：applist <udid> [--network]
 * 输出：每行 "bundleID\t显示名\t文件共享标志(0/1)"
 *   标志为 1 当且仅当 UIFileSharingEnabled 或
 *   LSSupportsOpeningDocumentsInPlace 任一为真。
 * 不带 --network 时只走 USB（与 v1.0/v2.0 行为一致）；
 * 带 --network 时同时查找 USB 与网络（Wi-Fi 同步）设备。
 * 失败时向 stderr 打印 "ERROR: ..." 并以非 0 退出。
 *
 * 原版 v1.0 只有二进制，未保留源码；本文件按其可观测行为
 * （usage、输出格式、installation_proxy 调用）重建。
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <strings.h>
#include <libimobiledevice/libimobiledevice.h>
#include <libimobiledevice/lockdown.h>
#include <libimobiledevice/installation_proxy.h>
#include <plist/plist.h>

static void die(const char *msg) {
    fprintf(stderr, "ERROR: %s\n", msg);
    exit(1);
}

static const char *dict_string(plist_t dict, const char *key) {
    plist_t node = plist_dict_get_item(dict, key);
    if (!node || plist_get_node_type(node) != PLIST_STRING) return NULL;
    const char *val = NULL;
    char *tmp = NULL;
    plist_get_string_val(node, &tmp);
    val = tmp;
    return val;
}

static int dict_bool(plist_t dict, const char *key) {
    plist_t node = plist_dict_get_item(dict, key);
    if (!node || plist_get_node_type(node) != PLIST_BOOLEAN) return 0;
    uint8_t v = 0;
    plist_get_bool_val(node, &v);
    return v != 0;
}

typedef struct {
    char *bundle_id;
    char *name;
    int sharing;
} AppEntry;

static int cmp_app(const void *a, const void *b) {
    const AppEntry *x = (const AppEntry *)a;
    const AppEntry *y = (const AppEntry *)b;
    return strcasecmp(x->name, y->name);
}

int main(int argc, char **argv) {
    const char *udid = NULL;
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
        } else {
            fprintf(stderr, "Usage: applist <udid> [--network]\n");
            return 1;
        }
    }
    if (!udid) {
        fprintf(stderr, "Usage: applist <udid> [--network]\n");
        return 1;
    }

    /* 注意：libimobiledevice 1.4.0 + iOS 26 实测，服务端按 ApplicationType
     * 过滤会返回空列表（传 "User"/"Any"/数组均为空），因此不在请求里
     * 加 ApplicationType 过滤，改为请求全部 App 再在本地按每项的
     * ApplicationType == "User" 过滤。实测：全部 339 项中 User 恰为
     * 74 项，与原版 v1.0 输出逐行一致；另 31 项是系统自带可删 App
     *（App Store、健康、地图等，ApplicationType 为 System）。 */
    enum idevice_options lookup = network_only ? IDEVICE_LOOKUP_NETWORK
        : network ? (IDEVICE_LOOKUP_USBMUX | IDEVICE_LOOKUP_NETWORK)
                  : IDEVICE_LOOKUP_USBMUX;
    idevice_t device = NULL;
    idevice_error_t derr = idevice_new_with_options(
        &device, udid, lookup);
    if (derr != IDEVICE_E_SUCCESS || !device) die("无法连接设备");

    lockdownd_client_t lockdown = NULL;
    if (lockdownd_client_new_with_handshake(device, &lockdown, "applist") != LOCKDOWN_E_SUCCESS) {
        idevice_free(device);
        die("无法连接设备");
    }

    lockdownd_service_descriptor_t service = NULL;
    if (lockdownd_start_service(lockdown, INSTPROXY_SERVICE_NAME, &service) != LOCKDOWN_E_SUCCESS || !service) {
        lockdownd_client_free(lockdown);
        idevice_free(device);
        die("无法启动 installation_proxy 服务");
    }

    instproxy_client_t ipc = NULL;
    if (instproxy_client_new(device, service, &ipc) != INSTPROXY_E_SUCCESS) {
        lockdownd_service_descriptor_free(service);
        lockdownd_client_free(lockdown);
        idevice_free(device);
        die("无法连接 installation_proxy");
    }

    plist_t options = instproxy_client_options_new();
    instproxy_client_options_set_return_attributes(options,
        "CFBundleIdentifier", "CFBundleDisplayName", "CFBundleName",
        "UIFileSharingEnabled", "LSSupportsOpeningDocumentsInPlace",
        "ApplicationType", NULL);

    plist_t result = NULL;
    if (instproxy_browse(ipc, options, &result) != INSTPROXY_E_SUCCESS || !result) {
        instproxy_client_options_free(options);
        instproxy_client_free(ipc);
        lockdownd_service_descriptor_free(service);
        lockdownd_client_free(lockdown);
        idevice_free(device);
        die("枚举已安装 App 失败");
    }
    instproxy_client_options_free(options);

    AppEntry *apps = NULL;
    size_t count = 0, cap = 0;
    if (plist_get_node_type(result) == PLIST_ARRAY) {
        uint32_t n = plist_array_get_size(result);
        for (uint32_t i = 0; i < n; i++) {
            plist_t item = plist_array_get_item(result, i);
            if (!item || plist_get_node_type(item) != PLIST_DICT) continue;
            const char *bid = dict_string(item, "CFBundleIdentifier");
            if (!bid || !*bid) continue;
            /* 本地过滤：只留用户 App（见上文注释） */
            const char *apptype = dict_string(item, "ApplicationType");
            if (!apptype || strcmp(apptype, "User") != 0) continue;
            const char *name = dict_string(item, "CFBundleDisplayName");
            if (!name || !*name) name = dict_string(item, "CFBundleName");
            if (!name || !*name) name = bid;
            int sharing = dict_bool(item, "UIFileSharingEnabled") ||
                          dict_bool(item, "LSSupportsOpeningDocumentsInPlace");
            if (count == cap) {
                cap = cap ? cap * 2 : 64;
                apps = realloc(apps, cap * sizeof(AppEntry));
                if (!apps) die("内存不足");
            }
            apps[count].bundle_id = strdup(bid);
            apps[count].name = strdup(name);
            apps[count].sharing = sharing;
            count++;
        }
    }
    plist_free(result);

    qsort(apps, count, sizeof(AppEntry), cmp_app);
    for (size_t i = 0; i < count; i++) {
        printf("%s\t%s\t%d\n", apps[i].bundle_id, apps[i].name, apps[i].sharing);
        free(apps[i].bundle_id);
        free(apps[i].name);
    }
    fflush(stdout);
    free(apps);

    instproxy_client_free(ipc);
    lockdownd_service_descriptor_free(service);
    lockdownd_client_free(lockdown);
    idevice_free(device);
    return 0;
}
