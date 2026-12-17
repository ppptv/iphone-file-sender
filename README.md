# iPhone文件发送器（原 AFC 文件发送器）

源码仓库：https://github.com/ppptv/iphone-file-sender（公开，默认分支 main）

# AFC 文件发送器 v2.0（生产版源码）

确认版规格（来自预览，用户已确认“就这个版本”）：
- 布局：卡片流 — 1 选择 iPhone / 2 发送到哪里 / 3 选择文件，全宽发送按钮，运行日志卡片在下；窗口约 760px 宽
- 浅色：背景 #f5f5f7，卡片 #ffffff，文字 #1d1d1f，次要 #86868b，分割线 #e8e8ed
- 主色：蓝色 #0071e3；卡片圆角 16；舒适密度（外边距 18、卡片间距 14、卡内边距 16）
- 发送按钮全宽、高 52、圆角 13，无文件时禁用（透明度 .45）；进度条高 6，发送时才显示；日志卡片最高约 170px，带时间戳、按类型着色，有 清空日志 / 复制日志；发送完成有 toast
- 功能与 v1.0 一致：idevice_id 枚举设备、applist 扫描 App、afcput 发送、afcclient 读取 LiveContainer 客体容器（UUID → LCContainerInfo.plist 的 appIdentifier）
- 绝不写死设备名/UDID、App、文件、日志；全部来自真机实时读取

## 构建（在 Mac 上，无需完整 Xcode，只有 Command Line Tools 即可）
```
cd afc-v2-build && ./build.sh
```
产物：`build/AFC文件发送器.app`（内含原版复用的 afcput / applist）

## 文件
- `src/App.swift` — 全部 SwiftUI 源码（单文件，Swift 5 模式，macOS 12+）
- `src/Info.plist` — bundle id local.workbuddy.afc-file-sender，版本 2.0
- `src/afcput` / `src/applist` — 原版 v1.0 内置 helper，原样复用
- `icon.iconset/` — 新图标（蓝渐变 + 白文件夹 + 粗上箭头），build.sh 用 iconutil 生成 .icns
- `build.sh` — Mac 构建脚本

## v2.1 紧凑自适应（2026-12-06）
针对“v2.0 界面太高太大，要拉很高才显示完整”重做：
- 窗口：默认 640x480、最小 600x440，可拉大/缩小；全部内容在 ScrollView 内滚动，短屏也不用拉高窗口找发送按钮/日志
- 自适应：宽 ≥680 时步骤 1（设备）+ 步骤 2（目的地）并排一行，步骤 3 全宽在下；宽 <680 时单列堆叠
- 密度：外边距 18→12，卡片间距 14→10，卡内边距 16→12，卡片内 VStack 间距 12→10
- 顶栏：图标 44→32，标题 20→16pt，副标题 12→11pt，状态胶囊同行收紧
- 拖放区：上下内边距 18→10，图标 22→18，标题 14→13，副标题 12→11；文件行名字 13→12、大小 12→11
- 发送按钮：高 52→40，字 15→14，圆角 13→10；进度条 6→4px
- 日志：默认高 90（原最高 170），带 展开/收起 切换，收起约 3 行（44px）；不再把窗口顶高
- 不变：浅色主题、主色 #0071e3、卡片圆角 16、3 个编号步骤、全部 v2.0 功能（实时扫设备/applist/afcput 发送/LiveContainer 客体发现、多文件队列、禁用态、时间戳日志、toast）
- 构建：同 v2.0，`./build.sh`；产物 `build/AFC文件发送器.app`，版本 2.1

## v2.2 最终定稿（2026-12-06，用户复制的选择）
- 选择原文：布局=并排紧凑，外观=浅色，主色=蓝色(#0071e3)，圆角=12px，密度=舒适，日志=隐藏，编号=显示；app 名字改成 iPhone文件发送器
- 改名：显示名/窗口标题/Bundle 名均为“iPhone文件发送器”（CFBundleName + CFBundleDisplayName），bundle id `local.workbuddy.afc-file-sender` 不变，可干净替换 v2.1；可执行文件仍为 AFCFileSender；图标不变（蓝渐变 + 白文件夹 + 粗上箭头，无文字）
- 布局=并排紧凑：步骤 1（设备）+ 步骤 2（目的地）并排一行，步骤 3 全宽在下，然后是发送按钮；并排阈值由 680 降到 640，这样默认 640 宽窗口一打开就是并排，<640（最小 600）时单列堆叠
- 圆角=12px：卡片 16→12，拖放区 12 不变，发送按钮 10→9
- 密度=舒适：保持 v2.1 的外边距 12、卡片间距 10、卡内边距 12，不回退 v2.0 的 18/14/16，也不进一步收紧；省高度靠并排布局
- 日志=隐藏：启动默认不显示日志卡片；发送按钮下方有一行小字按钮“显示日志/隐藏日志”（附日志条数），日志卡片内也有“隐藏”按钮；日志仍在后台记录，发送完成 toast 仍出现
- 编号=显示：步骤编号 1/2/3 圆圈保留；窗口默认 640x480、最小 600x440，内容在 ScrollView 内滚动
- 不变：浅色主题、主色 #0071e3、发送按钮全宽 40 高、无文件时禁用、进度条 4px、全部功能（实时扫设备/applist/afcput 发送/LiveContainer 客体发现、多文件拖放队列、时间戳日志）
- 构建：同 v2.1，`./build.sh`；产物 `build/iPhone文件发送器.app`，版本 2.2

## v2.3 Wi-Fi（无线）传输（2026-12-06）
- 新功能：不用插线也能发。步骤 1 增加连接模式分段：自动 / USB / Wi-Fi（默认自动，优先 USB、无 USB 时走 Wi-Fi）；设备列表同时扫 USB（`idevice_id -l`）与网络（`idevice_id -l -n`），按 UDID 合并，同时在线算 USB；每台设备旁有 USB / Wi-Fi 徽标；选 Wi-Fi 设备时下方提示“Wi-Fi 传输较慢，请保持手机亮屏、同一 Wi-Fi，传大文件建议插线”。
- 底层修复：原版 helper 只走 USB（`idevice_new`），对网络设备报“无法连接设备”。v2.3 把 `applist` / `afcput` 按 C 源码重建（`src/applist.c` / `src/afcput.c`，首次保留源码），用 `idevice_new_with_options(..., IDEVICE_LOOKUP_USBMUX | IDEVICE_LOOKUP_NETWORK)`；`applist <udid> [--network]`、`afcput <udid> [--network] <目标> <本地> <远端>`，另有 `--network-only`（只走网络，供测试与 Wi-Fi 模式强制走无线）。Swift 端按选中设备传参，`afcclient` 读 LiveContainer / 查看目录时加 `-n`。
- 实测（2026-12-06，真机 Nokia 16 Pro，UDID 00008140-001259C61489801C，Wi-Fi 直连、无 USB 时）：`applist --network-only` 列出 74 个用户 App，与旧版 USB 输出集合完全一致；`afcput --network-only` 发 15 字节测试文件到媒体 `/Downloads/` 约 1.2 秒 DONE，`documents:` 发 25 字节到 Blackmagic Cam 的 Documents 约 8 秒 DONE，文件位置用 `afcclient get` 验证无误，测试文件已删干净。另有一次 `documents:` 走网络时 68 秒后报无法连接（后重试成功），疑似手机休眠/网络抖动，Wi-Fi 下请保持手机亮屏。
- 重要发现 1：libimobiledevice 1.4.0 + iOS 26 下，服务端按 ApplicationType 过滤返回空列表（"User"/"Any"/数组均为空），v2.3 改为不带该过滤、请求全部 339 个 App 后在本地按每项 `ApplicationType == "User"` 过滤（恰为 74 项；另 31 项是 App Store、健康、地图等系统自带可删 App，ApplicationType 为 System）。
- 重要发现 2：`afcclient -n` 建立连接很慢（实测约 35~45 秒/次），而 `afcput`/`applist` 走网络直连只需 1~8 秒。因此 Wi-Fi 下 Swift 端 `afcclient` 超时由 25 秒放宽到 90 秒；LiveContainer 客体发现（每容器 2 次 afcclient 调用）在 Wi-Fi 下会比较慢，介意的话插线用 USB。
- 重要发现 3：house_arrest VendDocuments 返回的 AFC 根是 App 容器根，远端 "Documents/<文件>" 即容器内 Documents/<文件>（已验证），afcput 按原样写，勿去 "Documents/" 前缀。
- 前置条件：手机与 Mac 同一 Wi-Fi；手机上开过 Wi-Fi 同步；之前至少用线连过一次、点过信任此电脑（配对）；传输时手机亮屏、别锁屏太久。大文件、LiveContainer 大包仍建议插线。
- 限制：Wi-Fi 速度低于 USB；手机休眠、Wi-Fi 切换、路由器隔离（AP 隔离）都会断连；`afcclient` 官方把 `-n` 标注为 "not recommended"。
- 不变：v2.2 全部定稿（并排紧凑、浅色、蓝色 #0071e3、圆角 12、密度舒适、日志默认隐藏、编号显示、窗口 640x480、发送按钮 40 高、bundle id `local.workbuddy.afc-file-sender` 不变）。
- 构建：同 v2.1/v2.2，`./build.sh`（v2.3 起先编 C helper 再编 Swift）；产物 `build/iPhone文件发送器.app`，版本 2.3。
- 源码包：只含 `src/App.swift`、`src/applist.c`、`src/afcput.c`、`src/Info.plist`、`build.sh`、`README.md`、`icon.iconset/`、`.gitignore`，不含编译好的 .app、二进制 helper 与旧版 zip，可直接推到上述 GitHub 仓库。

## v2.3.1 对齐修复（2026-12-06，用户截图反馈“这里 ui 没对齐，不美观”）
- 问题：640 宽窗口下步骤 1 + 步骤 2 并排时，第 2 张卡被推出窗口外，标题“发送到哪里”只剩“发送到”、分段“共享目录”被裁；设备选择器居中、红色错误提示换行别扭。
- 根因：并排阈值 640 太低，两张卡各 `maxWidth: .infinity`，但第 2 张卡内 Picker/分段控件固有宽度大、不收缩，HStack 溢出而不是换行。
- 修复：并排阈值 640→720，默认窗口 640×480→760×480（最小 680×440）；760 宽时每张卡 (760-24-10)/2=363，卡内 339；720 阈值处每张卡 343、卡内 319，仍够放收缩后的内容；<720 单列。两张卡等宽（minWidth: 0 + maxWidth: .infinity + layoutPriority 0）且等高顶对齐（maxHeight: .infinity）。
- 卡内可收缩：分段控件 `.controlSize(.small)` + `fixedSize(horizontal: false)`；所有菜单 Picker 左对齐（`frame(maxWidth: .infinity, alignment: .leading)`）、长 App 名中间截断（`lineLimit(1)` + `truncationMode(.middle)`）；徽标与“刷新”按钮 `.fixedSize()` 不被压缩；扫描按钮文案缩短为“扫描 App 共享目录”；目录 TextField `minWidth: 0`。
- 错误提示：11pt、左对齐、带警告图标、按内容换行；Wi-Fi 模式下无网络设备、但 USB 已连接时，另起一行提示“USB 已连接，可切回「自动 / USB」先用线传。”（不把 USB 设备冒充成 Wi-Fi 设备）。“重新扫描”本来就同时重跑 `idevice_id -l` 与 `-l -n`。
- Wi-Fi 识别说明：系统层面 Wi-Fi 本来就能识别（`idevice_id -l -n` 有 Network 项），但网络广播不稳定——v2.3 构建期间手机曾一度从 USB 和网络列表同时消失，几分钟后只回 USB、无 Network 项；截图当时用户选了 Wi-Fi 模式（只过滤网络设备），网络项正好没了，所以显示“未发现设备”，而 USB 明明插着。v2.3.1 的提示就是针对这种情况。
- 不变：v2.3 全部功能与定稿（Wi-Fi 传输、并排紧凑、浅色、蓝色 #0071e3、圆角 12、密度舒适、日志默认隐藏、编号显示、发送按钮 40 高）。
- 构建：同 v2.3，`./build.sh`；产物 `build/iPhone文件发送器.app`，版本 2.3.1。

## v2.3.2 深色模式修复（2026-12-06，用户截图反馈“暗色模式，不会变色，部分菜单也看不到”）
- 问题：macOS 深色下 App 完全不变色，还是浅色卡片；标题栏文字发白看不清；步骤 1 分段 自动/USB/Wi-Fi 只剩选中的蓝色 pill、未选中的两段看不见；步骤 2 分段“App 共享目录”同样只剩选中项；步骤 2 的 App 选择器整个看不见。
- 根因：`Theme` 只写死浅色值（底 #f5f5f7、白卡、字 #1d1d1f、次 #86868b、线 #e8e8ed），而 macOS 深色下窗口 chrome 与 SwiftUI 的分段/Menu Picker 按深色渲染，浅色卡片 + 深色控件冲突，未选中分段、菜单 Picker 变成浅字浅底/深字深底而消失。
- 修复：Theme 全部改成语义色——底 `NSColor.windowBackgroundColor`、卡片 `NSColor.controlBackgroundColor`（两模式下都与底色区分）、字 `labelColor`、次 `secondaryLabelColor`、线 `separatorColor`、成功/危险 `systemGreen`/`systemRed`（深色下系统自动提亮）；主色保持 #0071e3。卡片另加 0.5pt 分隔线描边（深色下阴影几乎看不见，描边保证卡片边界）。拖放区底色由写死的 #f5f5f7 改为语义底色；toast 改成 labelColor 底 + windowBackgroundColor 字（浅色黑底白字、深色白底黑字）。
- 代码审计：修完后 `Color(red:` 只剩主色 #0071e3 与顶栏蓝渐变（#0A84FF→#0057D9，同属主色系）；`Color.white` 填充 0 处；`.foregroundColor(.white)` 只剩 3 处，且都在蓝色底上（步骤圆圈、顶栏图标、发送按钮白字）。
- 外观切换：顶栏设备状态旁新增 外观 菜单（跟随系统 / 浅色 / 深色），`@AppStorage("appearanceMode")` 持久化，根视图 `.preferredColorScheme(...)` 生效（跟随系统 = nil）。默认跟随系统。
- 验证（Mac mini）：构建一次通过，codesign 通过；浅色启动存活；系统切深色后重启动存活；系统浅色 + 手动写 `appearanceMode=深色` 重启动存活；随后已恢复系统浅色 + 外观跟随系统并重启动。SSH 截屏已知失败（could not create image from display），界面渲染未目视核对，请用户在深色、浅色下各看一眼分段、菜单与标题栏。
- 不变：v2.3.1 全部功能与定稿（Wi-Fi 传输、并排紧凑 760×480、圆角 12、密度舒适、日志默认隐藏、编号显示、发送按钮 40 高）。
- 构建：同 v2.3，`./build.sh`；产物 `build/iPhone文件发送器.app`，版本 2.3.2。

## v2.3.3 手机文件浏览 / 提取 / 删除（2026-12-06，用户要求“增加提取删除和提取这些共享文件夹数据的功能”，后追问“能不能提取任意 App 的数据”）
- 新功能：发送按钮下方新增“手机文件”区。点“刷新”列出当前浏览位置里的文件（名字 + 大小，文件夹在前），每行有“提取”和“删除”两个按钮。提取：弹保存面板，默认存到 Mac 的 ~/Downloads、文件名不变，afcget 传回 Mac，进度条显示进度，完成后核对本地文件大小并在日志里写明本地路径；删除：先弹 NSAlert 确认（写明文件名与位置，提示无法恢复），确认后 afcrm 删除，删完自动刷新列表。
- 浏览范围：独立于步骤 2 的发送目标。位置菜单有四档——共享目录 /Downloads、App 共享目录、App 容器、LiveContainer 客体。App 两档里的 App 选择器列出的是扫描到的全部已开启文件共享的 App（applist 的 fileSharingFlag=1，扫描后按名字排序），不是只限步骤 2 选中的那一个；切 App 后点刷新即可浏览它的 Documents（或容器根目录）。LiveContainer 客体档沿用步骤 2 的“读取容器”结果，可切到任意客体容器的 Documents。
- 新增 helper（src/，与 afcput 同一套连接逻辑，均支持 --network / --network-only）：
  - `afcls <udid> [--network] <documents:<id>|container:<id>|-> <remoteDir>`：列目录，每行 `名字<TAB>大小<TAB>是否文件夹`，用 afc_read_directory + afc_get_file_info（st_size / st_ifmt）。
  - `afcget <udid> [--network] <documents:<id>|container:<id>|-> <远端路径> <本地路径>`：下载单个文件，输出 PROGRESS / DONE（与 afcput 同形）。
  - `afcrm <udid> [--network] <documents:<id>|container:<id>|-> <远端路径>`：删除（afc_remove_path）。v2.3.2 的媒体版 afcrm（只走 com.apple.afc、路径从文件读）已升级为三目标版；旧的三参数形式 `afcrm <udid> <pathfile>` 仍兼容。
- 中文文件名：全部 helper 调用都走 Swift Process 参数数组，不经过 shell；删除不再走 afcclient 的交互式 rm。教训（2026-12-06 真机验证）：afcclient 的 `rm /Downloads/巫师3-狂猎-重制版-中文版-v1.0.ipa` 会把中文名认成“3----v1.0.ipa”报 Not found；改用 afcrm（UTF-8 路径）后一次删掉，afcclient ls 复查确认已消失。
- 限制（App 内与此处都如实写明）：只有开启了文件共享的 App 才能在这里浏览和提取。没开共享的 App，iOS 沙盒不让任何 App（包括本发送器）读它的数据，这是 iOS 的限制，不是发送器漏了它；本版不做任何绕过 house_arrest / 沙盒的尝试（非越狱机上没有公开接口，做不成，硬试只会失败）。
- 没开共享的 App 的数据的另一条合法路（仅说明，本版不做）：Mac 上 Finder / iTunes 的整机备份里有各 App 的数据，备份文件夹里的 Manifest.db 可按 AppDomain 查到每个 App 的文件清单，再把备份里的散列文件拷出来改回原名。这是 Mac 端的备份解析工作流，与本发送器在手机上走 AFC 不是一回事，本版不内置备份解析器；如需这条路，以后单独立项、真机备份上验证后再做。
- 不变：v2.3.2 全部功能与定稿（深色语义色、外观切换、Wi-Fi 传输、并排紧凑 760×480、圆角 12、密度舒适、日志默认隐藏、编号显示、发送按钮 40 高）。构建：`./build.sh` 现编 5 个 helper（applist / afcput / afcls / afcget / afcrm）并逐个 codesign；产物 `build/iPhone文件发送器.app`，版本 2.3.3。
- 构建中修掉的一个真 bug：`afc_get_file_info` 的签名是 `char ***`（返回 “键、值、键、值 … NULL” 的字符串数组），不是 plist dict；初版 afcls/afcget 按 plist 读，全部大小读成 0 且随机崩溃（Mac 上留了 afcls/afcget 的崩溃报告，21:32）。已改成按字符串数组解析，复测 20/20 通过。另注意 LiveContainer 宿主 Bundle ID 带团队后缀（本机为 `com.kdt.livecontainer.SBZAVA97ZG`），house_arrest 必须传完整 ID，App 里扫描到的就是完整 ID，不用手动拼。

## v2.3.4 “手机文件”区看着像死功能 + LC 客体读取不到（2026-12-06，用户反馈“新增的手机文件浏览提取删除也没有对应的功能有什么用？”、“LC 里面我已经安装了巫师 3 游戏，却读取不到客体”）
- 问题 1：浏览的前提失败只写进日志，而日志默认是隐藏的。用户没扫过 App、没读过 LC 容器时点“刷新”，卡片里什么都不变，看着就像功能不存在。helper 本身是好的（真机上 afcls 列 /Downloads、列 LC 客体 Documents 都正常）。
- 修复 1：状态直接显示在“手机文件”卡片里——红字报错 / 灰字进度都写在刷新按钮下方，不用展开日志也能看到。提取失败、删除失败、大小不符也一样在卡片里显示。
- 修复 2：点刷新或切浏览范围时，缺失的前置步骤自动跑，不用用户先去步骤 2 手动做：切到 App 档、还没扫过 App 就自动扫；切到 LiveContainer 档、还没读过客体就自动读；点刷新时前提缺失也一样自动补，补完再列目录；补完仍缺失才在卡片里红字说明原因（只跑一轮，不循环）。LiveContainer 行另加“读取客体”按钮，可手动重读。
- 问题 2：readLCContainers() 走 afcclient + shell，每客体要 2 次 afcclient 连接，USB 下每次几秒、Wi-Fi 下 35~45 秒/次还常超时——就是用户说的“读取不到”。同时用户找的巫师 3 客体其实一直在：LC 里唯一客体 0F811351-A92B-4E8D-8EF0-7FD8246BCEC3 的 Info.plist 显示名就是“巫师3：狂猎 重制版”（CFBundleDisplayName，bundle id org.nxnative.040012f028bc2000），之前按 Switch 程序 ID 去认才以为它不是巫师 3。
- 修复 3：readLCContainers() 改走自带 afcls/afcget helper（Process 参数数组，无 shell），与浏览同路：afcls `container:<宿主完整 ID> Documents/Data/Application` 列客体 UUID，afcget 取每客体的 LCContainerInfo.plist（appIdentifier），再取 `Documents/Applications/<bundleID>.app/Info.plist`（CFBundleDisplayName，取不到则退回 CFBundleName / bundleID）。步骤 2 的“查看目录”仍走 afcclient，本版没动它。
- 验证（2026-12-06，真机 Nokia 16 Pro，UDID 00008140-001259C61489801C，USB）：构建一次通过，codesign 通过，版本 2.3.4，启动存活。按新 readLCContainers 的调用形状在 helper 层复跑：afcls 列出唯一客体 0F811351-A92B-4E8D-8EF0-7FD8246BCEC3；afcget 取回 LCContainerInfo.plist，appIdentifier org.nxnative.040012f028bc2000；afcget 取回 Info.plist，CFBundleDisplayName “巫师3：狂猎 重制版”；afcls 列该客体 Documents 得 temp、log.txt（562）、log.prev.txt（562）、save，与浏览目标一致。SSH 截屏已知失败，App 内按钮点击未目视验证；用户自测：打开 v2.3.4 → “手机文件” → 位置选“LiveContainer 客体” → 点“刷新”，应先显示“正在读取 LiveContainer 客体…”，随后客体选择器出现“巫师3：狂猎 重制版”，列表出现 temp、log.txt、log.prev.txt、save。
- 不变：v2.3.3 全部功能与定稿（深色语义色、外观切换、Wi-Fi 自动/USB/Wi-Fi、并排紧凑 760×480、圆角 12、密度舒适、日志默认隐藏、编号显示、发送按钮 40 高、浏览/提取/删除 helper 与 UTF-8 参数数组调用、仅共享 App 可浏览的限制说明）。构建：`./build.sh` 不变；产物 `build/iPhone文件发送器.app`，版本 2.3.4。

## v2.3.5 断点续传 + 整文件夹导出（2026-12-08，用户要求“传送数据要支持断点续传”，后追问整文件夹导出）
- 断点续传（发送 afcput / 提取 afcget，默认开启，App 固定传 --resume；命令行可用 --no-resume 强制从头重写）：
  - 发送前用 afc_get_file_info 查远端已有大小（字符串数组形式，见 afcls.c 的说明，plist 形式会崩）。远端不存在 → 从 0 写；0 < 远端 < 本地 → 校验后从远端大小处继续写；远端 == 本地 → 校验通过直接 DONE 不重写；远端 > 本地 → 从头重写。
  - 校验（防同名不同文件续错）：续传前比对远端已有部分的开头 + 末尾各 256KB 是否与本地同偏移一致；另在本地文件旁写 `<本地文件>.afc-resume` 记录（大小 + mtime），本地文件变了（大小/mtime 与记录不符）就从头重写。记录写完即删；记录不存在时仍可凭首尾校验续传（兼容旧版发了一半的文件）。
  - 校验只是大小 + 首尾 256KB，不整文件重读校验——GB 文件重读校验太慢；同名不同文件且恰好首尾 256KB 相同的极端情况不在 v1 的防范范围，怀疑文件被换过请手动删远端文件再发。
  - 实现：续传时远端以 AFC_FOPEN_RW 打开（不截断）+ afc_file_seek(handle, offset, SEEK_SET) 定位（afc_file_seek 在头文件里有声明，libimobiledevice 1.4.0）；本地 fseeko 到同一偏移。PROGRESS 报绝对偏移，进度条从断点处继续，不回 0。新增输出行：RESUME <已传> <总数>、RESUMED-COMPLETE <总数>、RESTART <原因>。
  - App 界面：发送时检测到未传完会记日志“检测到未传完：已传 X / Y，断点续传…”，进度条从已传比例开始；中断的文件留在队列、标“可续传”，再点“发送”即从断点继续，不用重新选文件。提取同理，日志记“检测到本地已有部分文件：已下 X / Y，断点续传…”。
- 整文件夹导出（新 helper afcgetdir + 浏览区文件夹导航）：
  - 新 helper `afcgetdir <udid> [--network] <documents:<id>|container:<id>|-> <远端目录> <本地目录> [--probe]`：先统计 walk 得 TOTAL <文件数> <总字节>，再逐文件下载（FILE / PROGRESS 绝对累计 / DONE <新下数> <跳过数> <总字节>），保持目录结构（含空文件夹）。--probe 只统计不下载。
  - 文件夹续传与 afcget 同规则：本地文件大小 == 远端大小 → 跳过不重下；0 < 本地 < 远端 → 校验首尾后续下；更大或校验不符 → 从头重下。中断后重跑一次，已完整的文件全部跳过。
  - App 界面：文件夹行的“提取”不再禁用，点后先统计，再弹确认框（共 N 个文件、约 X 字节），确认后选 Mac 上的保存位置，文件夹以原名建在所选位置里；导出中进度条显示总体进度，完成后日志写新下/跳过数与本地路径。文件夹行另有“进入”按钮，点进子文件夹查看，卡片顶部有“返回上级”与面包屑（当前路径）；切范围 / 切 App / 切客体回到根目录。文件夹删除本版不做（只导出）。
  - 不变：v2.3.4 全部功能与定稿（深色语义色、外观切换、Wi-Fi 自动/USB/Wi-Fi、并排紧凑 760×480、圆角 12、密度舒适、日志默认隐藏、编号显示、发送按钮 40 高、浏览/提取/删除 helper 与 UTF-8 参数数组调用、仅共享 App 可浏览的限制说明）。构建：`./build.sh` 现编 6 个 helper（applist / afcput / afcls / afcget / afcrm / afcgetdir）并逐个 codesign；产物 `build/iPhone文件发送器.app`，版本 2.3.5。

## v2.3.6 横屏对齐布局 + 文件夹发送 + 修“查看目录”（2026-12-16）
- 横屏两栏布局：窗口默认 960×600、最小 880×540，不再竖长。左栏 = 1 选择 iPhone + 2 发送到哪里；右栏 = 3 选择文件（发送按钮收进卡片底部、全卡宽）+ 手机文件。顶栏在上，日志切换在页脚，日志仍默认隐藏。
- 模块对齐：左右两栏同顶同底，上下两行卡片等高（LazyVGrid 行高 + 卡片撑满格子）；四张卡标题同一基线高度；分段控件、输入框、按钮同高（30）；标签列（设备/宿主/容器/目录/位置/App）固定宽 40，输入框左边缘齐平；浏览与队列行图标/大小/按钮列等宽、右边缘齐平，文件行与文件夹行的按钮列对齐（留等宽空位）。深色语义色、外观切换、圆角 12、蓝 #0071e3 不变。
- 文件夹发送（新 helper afcputdir）：步骤 3 的拖放区和选择器都收文件夹，可与文件混选混排；队列里文件夹显示名字、文件数、总大小。发送时在目的地建 `<目的地>/<文件夹名>/`，整树上传（含空子文件夹、中文名），保持结构。逐文件断点续传与 afcput 同规则：远端大小 == 本地且首尾 256KB 校验一致 → 跳过；0 < 远端 < 本地 → 校验后续传；远端更大或校验不符 → 从头重写。不写 `.afc-resume` 记录（避免污染用户文件夹），跳过 `.DS_Store` 与 `*.afc-resume`。输出 TOTAL / FILE / PROGRESS（绝对累计）/ DONE <新传数> <跳过数> <总字节>。中断后队列标“可续传”，再点发送跳过已完整文件、从断点继续。
  - `afcputdir <udid> [--network] <documents:<id>|container:<id>|-> <本地文件夹> <远端目录>`
- 修“查看目录点击没有效果”：旧版 viewDirectory() 走 afcclient + shell，且结果只写进默认隐藏的日志，点了看着像没反应。现改走自带 afcls（Process 参数数组，无 shell/afcclient），按当前步骤 2 目的地（共享目录 / App Documents / App 容器 / LiveContainer 客体 + 目录字段）列目录；结果直接显示在步骤 2 卡片内目录行下方（状态行 + 列表，文件夹/文件标记与大小），目录不存在、没选设备/App/宿主时也在卡片内红字说明，不用展开日志。日志仍同步记录。
- 不变：v2.3.5 全部功能（断点续传、整文件夹导出、浏览/提取/删除、LC 客体读取、Wi-Fi 自动/USB/Wi-Fi、仅共享 App 可浏览的限制说明）。构建：`./build.sh` 现编 9 个 helper（applist / afcput / afcls / afcget / afcrm / afcgetdir / afcputdir / afcmv / afcmkdir）并逐个 codesign；产物 `build/iPhone文件发送器.app`，版本 2.3.6。
- 只看有文件的 App 开关：扫描能找到几十个开启文件共享的 App（2026-12-16 真机实测 45 个），但手机“文件”App 里显示的少得多——很多 App 的 Documents 是空的（文件 App 会隐藏空的），还有些只声明了旧式 iTunes 文件共享。步骤 2 与手机文件共用一个“只看有文件的 App”开关（持久化，默认关，关时是完整列表）。打开时在后台逐个用 afcls 检查每个 App 的 Documents 是否有内容（一次一个连接，不阻塞发送/浏览），卡片里显示进度“正在检查 App 文件… 12/45”，Wi-Fi 下逐个连接会慢，关掉开关即取消；检查完列表只剩有文件的 App，选择器里带项数（如“Chrome（12 项）”），下方一行汇总“已过滤：45 个可共享 App 中 23 个有文件”（2026-12-16 真机实测）。计数按一次扫描缓存，开关来回切不重查，重新扫描 App 后失效重查。当前选中的 App 被过滤掉时自动移到第一个剩下的，一个不剩则清空并在卡片里说明。
- 手机文件管理器：浏览区工具栏有“新建文件夹”（在当前目录创建，afcmkdir，已有同名明确报错）；每行（文件和文件夹都有）可提取、改名、删除，文件夹另可进入；改名走 afcmv（libimobiledevice 的 afc_rename_path，头文件有声明），同目录改名、撞名报错不覆盖，中文名走参数数组不乱码；删除文件夹先统计项数、确认框写明“删除整个文件夹和里面全部内容（共 N 个文件，约 X）”，确认后 afcrm --recursive 自底向上整树删除并报删掉的文件/文件夹数；非递归删非空文件夹会干净失败、什么都不删。右键行也有同样的菜单（进入/提取/改名/删除），可见按钮保留不藏。所有操作结果都显示在卡片内（成功行或红字错误），操作完自动刷新列表。

## v2.3.7 左右分栏布局（照用户截图优化，2026-12-16）
- 布局：窗口默认 1080×680、最小 960×600。顶栏：图标 + iPhone文件发送器 + “通过 USB / Wi-Fi 把文件发到 iPhone”，右侧外观选择（跟随系统/浅色/深色）+ 已连接设备胶囊。左栏是发送流程（设备 → 投递目标 → 拖放区/队列 → 选择文件/文件夹… → 大蓝发送到手机按钮钉在左栏底部）；右栏是手机文件管理器整高（新建文件夹/刷新在右上，当前目录行，文件列表独立滚动）；底栏左侧“日志 N 条”、右侧“显示日志”，日志默认隐藏，展开时在底栏下方出日志面板，不顶动左右两栏。
- 右侧跟随左侧：不再有第二套浏览范围/App/客体选择器。左侧位置/App/LiveContainer 客体一变，右侧自动切到对应目录并刷新（App 共享目录→该 App 的 Documents，App 容器→容器根，LiveContainer→客体 Documents，共享目录→/Downloads）；换要看的 App 就在左侧换。设备连上后自动扫描 App 并列出右侧目录，不用手动点扫描/刷新（只在还没扫过时跑一次，手动扫描按钮保留）。
- 对齐：左栏标签列（位置/App/宿主/容器/目录）固定宽 44，控件左边缘齐平；位置/App/容器选择器同宽 260；所有选择器、输入框、按钮同高 28；设备行里设备选择器+刷新+自动/USB/Wi-Fi 分段同高对齐；右栏行高 40，图标列 20、大小列 64 右对齐、进入/提取/改名/删除按钮等宽 54（文件行留等宽空位），右边缘齐平，删除按钮红色；分区标题同字号同高；间距统一 8/10/12/16，分隔线满栏宽。
- 右栏优化：列表独立滚动，左栏和顶/底栏不动；进子文件夹后位置行出现“返回上级”+面包屑路径（当前：<App> 的 Documents / 子目录 · N 项）；双击文件夹进入（按钮和右键菜单保留）；空目录显示空状态（图标+说明+下一步提示），不再一片空白；读取中、出错状态直接显示在位置行下方。
- 左栏优化：队列显示在拖放区下方独立小滚动区（名字、文件夹文件数、可续传标记、大小、移除按钮），再长也不把发送按钮顶出屏幕；发送时进度条+“正在发送：<当前文件名> · 百分比”显示在发送按钮上方；没排文件或没连设备时发送按钮明显变淡禁用，悬停说明原因。
- 不变：v2.3.6 全部功能——文件夹发送+逐文件续传/跳过、查看目录结果显示在投递目标下方、只看有文件的 App 开关（检查进度/汇总/选中被过滤自动移位）、文件管理器提取/改名/新建文件夹/删文件夹确认/右键菜单、深色语义色、Wi-Fi 自动/USB/Wi-Fi、LC 客体读取、仅开启文件共享的 App 可浏览的限制。构建：`./build.sh` 现编 9 个 helper 并逐个 codesign；产物 `build/iPhone文件发送器.app`，版本 2.3.7。

## v2.3.8 两处控件位置调整（2026-12-16，用户在 v2.3.7 深色截图上红框标注）
- 连接方式放「设备」后面：自动 / USB / Wi-Fi 分段从设备选择器行挪到「设备」分区标题行右侧，与标题同一行、右对齐；设备行只剩设备选择器 + 刷新按钮，选择器占满腾出的宽度（设备名不再被截断得那么厉害）。「已连接 N 台设备」状态行位置不变，分区总高度不变。
- 位置横排显示：位置由下拉菜单改为横排分段控件，共享目录 / App 共享目录 / App 容器 / LiveContainer 四项同时显示、选中项蓝色高亮，一眼看清当前在哪一档，不用点开下拉。标签列与下方 App/宿主/容器/目录行仍对齐（标签固定宽 44，控件左边缘齐平），分段占满标签右侧整行宽。切换行为与下拉时完全一致：下方行随位置切换（共享目录只有目录行；App 共享目录/App 容器出 App 选择器+扫描+只看有文件的 App 开关；LiveContainer 出宿主/容器/读取容器），右侧文件管理器跟随刷新，目标行同步更新。
- 不变：v2.3.7 其余全部（左右分栏 1080×680/最小 960×600、文件夹发送+续传、查看目录内联结果、只看有文件的 App、文件管理器提取/改名/新建/删文件夹/右键、深色语义色、LC 客体）。构建：`./build.sh` 现编 9 个 helper 并逐个 codesign；产物 `build/iPhone文件发送器.app`，版本 2.3.8。
- 修“跟随系统不跟随”：旧版外观用 SwiftUI 的 `.preferredColorScheme(...)`，跟随系统传 nil。但 macOS 上一旦强制过浅色/深色，再切回 nil 不能可靠清除窗口的强制外观，选了跟随系统窗口仍停在之前强制的外观上，系统改外观也不跟着变。v2.3.8 改直接驱动 AppKit 的 `NSApp.appearance`：跟随系统设 nil（AppKit 实时跟随系统设置，App 运行中改系统外观即时切换、不用重启），浅色设 `.aqua`，深色设 `.darkAqua`；启动时按上次选择先设好，顶栏切换即时生效，选择仍用 @AppStorage 持久化。窗口边框、系统控件和 Theme 语义色一并跟随。

## v2.3.9 队列修复：已发送不重复发送 + 队列进拖放框 + 一键清理（2026-12-17，用户实测反馈）
- 问题：发送过的文件留在队列里不清理，再添加新文件点发送，会把已发送的文件又发一遍（旧版发送时拿整个队列重跑，只靠 afcput 的续传校验跳过完整文件，仍逐个连接、逐个核对，队列计数也把已发送的算进去）。
- 修复（队列状态机）：每项带状态——待发送 / 发送中 / 已发送 / 失败（可续传）。点发送只跑待发送+失败项，已发送项留在队列里只作记录（绿色对勾+“已发送”标记、名字变灰），永不进发送集；发送进度与目标行也只算本轮待发送项。发送按钮只数未发送项（“发送到手机（N 项）”），全发完按钮禁用并显示“已全部发送”。
- 重加规则：同路径文件已发送且大小、修改时间都没变（文件夹另比文件数与内部最新修改时间），再拖进来不重复入队，拖放框内提示“已发送过，未重复加入”；文件改过（大小或修改时间变了）则原地变回待发送，提示“文件已修改，重新待发送”。添加新文件不会把已发送项带回发送集。
- 队列进拖放框：添加的文件直接显示在虚线拖放框内（框顶一行“继续拖文件或文件夹到这里添加 · 待发送 N · 已发送 M”，每行状态图标/标记、名字、大小、移除按钮）；框在有项时仍是拖放目标，列表在框内滚动（最多露 5 行），框高有界，发送按钮钉在左栏底部不被顶出。队列空时回到原来的占位提示。
- 一键清理：队列下方有“一键清理”按钮，一点清空整个队列（只清列表，不删 Mac/手机上任何文件，无需确认）；另有“清除已发送”只清已发送项、保留待发送。队列为空时两按钮不显示，发送中禁用。
- 不变：v2.3.8 其余全部（左右分栏、连接方式在设备标题行、位置横排、跟随系统外观、文件夹发送+逐文件续传/跳过、只看有文件的 App、文件管理器提取/改名/新建/删文件夹/右键、LC 客体）。构建：`./build.sh` 现编 9 个 helper 并逐个 codesign；产物 `build/iPhone文件发送器.app`，版本 2.3.9。
