// iPhone文件发送器 v2.3.11 — SwiftUI, macOS 12+, Swift 5 mode
// v2.3.11 多巴胺配色换皮 + 去拥挤 + 去共享目录 + 5 套配色主题（用户确认
// 预览后定版）：全部多巴胺色系、明亮愉悦但柔和不刺眼。默认蜜桃粉
// （渐变 #ffb59e→#ff8fab），另有柠檬黄/薄荷绿/天空蓝/葡萄紫，每套含
// 深/浅两版（深色深炭带同色系微染，浅色奶油 pastel 浅底），标题栏
// 「配色」切换、
// @AppStorage 持久化即时生效；外观跟随系统/浅色/深色三档不变（仍由
// NSApp.appearance 驱动）。左右栏各一张细边卡片，顶部渐变细线，金色大
// 标题，选中分段强调色渐变底+深色字，发送键大号渐变带光泽，拖放区
// 虚线大框（约旧版 1.6 倍高）居中大图标，勾选框/行高亮/链接随主题。
// 左栏所有框同宽右边缘对齐：连接模式分段在「设备」标题行，刷新/扫描/
// 查看目录收进各自框内右侧作文字链接，「只看有文件」小开关贴「投递目标」
// 标题行右端；位置去掉「共享目录」（手机文件 App 里看不到），只剩
// App 共享 / App 容器 / LiveContainer 三项，默认 App 共享。去拥挤：删目标
// 长串行、计数合并到拖放框底一处、清除已发送/一键清理/选择文件收进
// 拖放框、次要操作全文字化、右栏行操作文字化（删除红）行距拉开。
// 功能与 v2.3.10 完全一致，无删减（media helper 代码保留，UI 入口撤）。
// v2.3.10 右栏手机文件多选（用户要求“右边的文件浏览支持多选删除或者
// 提取”）：每行左侧勾选框（点行也可切换，Shift 连选、Cmd 点选），选中
// 行高亮；当前行下方常驻批量工具栏（已选 N 项/文件大小/含文件夹数、
// 提取所选、删除所选、全选、取消选择），没选中时只留提示+全选、高度
// 不变列表不跳。批量提取只问一次保存位置，逐项提取（文件 afcget、
// 文件夹 afcgetdir 整树，续传/跳过规则同单项），单项失败不中断其余，
// 结束在卡片内报成功/失败汇总；批量删除一次确认（写明项数、名字、
// 文件夹连内容一起删），逐项删（文件夹 --recursive），删完清选择、
// 刷新列表、卡片内报汇总。选择只属于当前目录：进/出文件夹、换
// App/范围/客体即清空，刷新后按现存项修剪，绝不对过期项操作。
// v2.3.9 队列修复（用户实测反馈）：已发送的文件留在队列时，再添加新文件
// 点发送会把已发送的又发一遍。现每项带状态（待发送/发送中/已发送/失败
// 可续传），发送只跑待发送+失败项，已发送永不重复发送；同路径同大小同
// 修改时间重加不重复入队，改过的文件重新变待发送。队列列表移进虚线拖
// 放框内（框仍可拖放、列表框内滚动、高度有界），加一键清理（全部）与
// 清除已发送。发送按钮只数未发送项，全发完显示“已全部发送”并禁用。
// v2.3.8 两处位置调整（用户在 v2.3.7 深色截图上红框标注）：
// ①连接方式自动/USB/Wi-Fi 分段从设备选择器行挪到「设备」标题行右侧；
// ②位置由下拉改为横排分段，共享目录/App 共享目录/App 容器/LiveContainer
// 四项同时显示。其余布局与功能与 v2.3.7 完全一致。
// v2.3.7 按用户截图重排为左右分栏扁平布局（窗口默认 1080×680、最小 960×600）：
// 左栏=发送流程（设备 → 投递目标 → 拖放区/队列 → 发送按钮钉底），
// 右栏=手机文件管理器整高独立滚动，跟随左侧投递目标自动刷新；
// 对齐：标签列等宽、控件同高 28、右栏图标/大小/按钮列等宽右齐；
// 双击文件夹进入、空目录有空状态、位置行带项数与面包屑、发送进度带当前文件名；
// 设备连上自动扫描 App 并列出右侧目录。功能与 v2.3.6 完全一致，无删减。
// v2.3.6 横屏对齐布局 + 文件夹发送 + 修“查看目录”：
// ①横屏两栏（窗口默认 960×600、最小 880×540）：左=1 选择 iPhone +
// 2 发送到哪里，右=3 选择文件（发送按钮收进卡片底部）+ 手机文件；
// 左右同顶同底、上下两行卡片等高（LazyVGrid 行高），分段/输入框/按钮
// 同高，标签列等宽，浏览行图标/大小/按钮列等宽右对齐。
// ②文件夹发送：新增 afcputdir helper，拖放与选择器都收文件夹（可与文件
// 混排），整树发送到目的地/<文件夹名>/，含空子文件夹，逐文件断点续传、
// 已完整跳过，中断后队列标“可续传”再点发送继续。
// ④只看有文件的 App 开关（默认关，后台逐个 afcls 检查 Documents，进度可见可取消）；
// ⑤手机文件管理器：新建文件夹 afcmkdir、改名 afcmv(afc_rename_path)、
// 删除文件夹 afcrm --recursive、右键菜单，结果都显示在卡片内。
// ③“查看目录”改走自带 afcls（Process 参数数组，无 shell/afcclient），
// 结果直接显示在步骤 2 卡片内（列表 + 红字错误），不再只写隐藏日志。
// v2.3.5 断点续传 + 整文件夹导出；v2.3.4 手机文件状态进卡片、LC 读取改 helper。
// iPhone文件发送器 v2.3.4 — SwiftUI, macOS 12+, Swift 5 mode
// v2.3.4 修复“手机文件”区看着像死功能：①浏览的前提失败只写进默认隐藏的
// 日志，点刷新后卡片里什么都不变，现改为卡片内直接显示红字/灰字状态；
// ②浏览依赖步骤 2 手动“扫描 App”/“读取容器”，用户不做就永远没法浏览，
// 现改为切浏览范围或点刷新时自动跑缺失的前置步骤；③readLCContainers()
// 不再走 afcclient + shell（慢、Wi-Fi 下常超时、就是用户说的“读取不到”），
// 改走自带 afcls/afcget helper（Process 参数数组，无 shell），与浏览同路。
// v2.3.3 手机文件浏览/提取/删除：新增 afcls（列目录）/ afcget（提取到 Mac）/
// afcrm（三目标版）三个 C helper，全部走 Process 参数数组（无 shell），
// 中文文件名不经过 shell 不会乱码；App 里新增“手机文件”区：刷新列出当前
// 目的目录，每行可提取（存到 Mac ~/Downloads，默认原文件名）或删除
// （NSAlert 确认，删后刷新列表）。其余保持 v2.3.2：深色语义色、外观切换、
// 并排紧凑 760×480、Wi-Fi 自动/USB/Wi-Fi、日志默认隐藏。
// v2.3.2 深色模式修复：v2.3.1 的 Theme 只写死浅色（#f5f5f7 底/白卡/#1d1d1f 字），
// macOS 深色下系统控件（分段、菜单 Picker、标题栏）按深色渲染，浅色卡片 +
// 深色控件冲突，未选中的分段、App 菜单等看不见。改动：Theme 全部改成语义色
// （NSColor.windowBackgroundColor / controlBackgroundColor / labelColor /
// secondaryLabelColor / separatorColor / systemGreen / systemRed），跟随系统；
// 顶栏加 外观 切换（跟随系统/浅色/深色，@AppStorage 持久化，preferredColorScheme 生效）。
// v2.3.1 对齐修复：并排卡片在 640 宽窗口下溢出（第 2 张卡被推出
// 窗口外、标题被裁）。改动：并排阈值 640→720，默认窗口 640×480→
// 760×480（最小 680×440），两张卡等宽且等高顶对齐，卡内 Picker /
// 分段控件可收缩（长 App 名中间截断），设备选择器左对齐，错误
// 提示 11pt 带图标左对齐；Wi-Fi 模式下无网络设备但 USB 已连接时
// 提示可切回「自动 / USB」先用线传。其余保持 v2.3：Wi-Fi 传输、
// 并排紧凑、浅色、蓝色 #0071e3、圆角 12、密度舒适、日志默认隐藏。
// 功能与原版 v1.0 一致：idevice_id 枚举设备、applist 扫描 App、
// afcput 经 house_arrest AFC 发送、afcclient 读取 LiveContainer 客体容器。
// 关键：设备名/UDID、App 列表、文件、日志全部来自真机实时读取，绝不写死。

import SwiftUI
import AppKit
import UniformTypeIdentifiers

// MARK: - 主题（v2.3.11：5 套多巴胺配色，每套深/浅两版；动态色随外观切换）
// 配色：蜜桃粉（默认）/ 柠檬黄 / 薄荷绿 / 天空蓝 / 葡萄紫。底色微染同色系，
// 强调色渐变（accentBright→accent）用于选中分段、发送键、勾选、链接、
// 行高亮、拖放虚线、细边。Theme.current 由标题栏「配色」选择驱动
// （@AppStorage 持久化，切换时 ContentView 以 .id 重建界面即时生效）。
enum Palette: String, CaseIterable, Identifiable {
    case peach = "蜜桃粉"
    case lemon = "柠檬黄"
    case mint = "薄荷绿"
    case sky = "天空蓝"
    case grape = "葡萄紫"
    var id: String { rawValue }

    struct Spec {
        let bgDark, cardDark, fieldDark, textDark, subDark: UInt32
        let bgLight, cardLight, fieldLight, textLight, subLight: UInt32
        let accentDark, accentLight, accentBright: UInt32
        let onAccent: UInt32
    }
    // 渐变 = accentBright → accentDark（用户定值）；浅色版链接/文字用
    // accentLight（同色系加深，保证奶油底上可读），选中态仍是原渐变。
    var spec: Spec {
        switch self {
        case .peach: // #ffb59e → #ff8fab
            return Spec(bgDark: 0x1C1417, cardDark: 0x261B20, fieldDark: 0x312228, textDark: 0xFBEFEA, subDark: 0xC4A6AD,
                        bgLight: 0xFFF6F1, cardLight: 0xFFFDFB, fieldLight: 0xFFFFFF, textLight: 0x3A242A, subLight: 0x96707B,
                        accentDark: 0xFF8FAB, accentLight: 0xD95D84, accentBright: 0xFFB59E, onAccent: 0x3A1522)
        case .lemon: // #ffe066 → #ffc93c
            return Spec(bgDark: 0x1A1710, cardDark: 0x242017, fieldDark: 0x2E2A1E, textDark: 0xFBF3DC, subDark: 0xC2B28C,
                        bgLight: 0xFFFBEF, cardLight: 0xFFFDF6, fieldLight: 0xFFFFFF, textLight: 0x38300F, subLight: 0x8F8256,
                        accentDark: 0xFFC93C, accentLight: 0xB8860B, accentBright: 0xFFE066, onAccent: 0x3A2C05)
        case .mint: // #8ce8c3 → #3ecf8e
            return Spec(bgDark: 0x101A16, cardDark: 0x18261F, fieldDark: 0x203329, textDark: 0xE8F7EF, subDark: 0x9DBFA9,
                        bgLight: 0xF2FBF6, cardLight: 0xFAFEFC, fieldLight: 0xFFFFFF, textLight: 0x173327, subLight: 0x62816E,
                        accentDark: 0x3ECF8E, accentLight: 0x1FA873, accentBright: 0x8CE8C3, onAccent: 0x07301C)
        case .sky: // #8ecbff → #4aa8ff
            return Spec(bgDark: 0x10161F, cardDark: 0x18222E, fieldDark: 0x202E3D, textDark: 0xEAF3FC, subDark: 0x9FB6CC,
                        bgLight: 0xF2F8FF, cardLight: 0xFAFCFF, fieldLight: 0xFFFFFF, textLight: 0x1B2C40, subLight: 0x647E99,
                        accentDark: 0x4AA8FF, accentLight: 0x2B84E0, accentBright: 0x8ECBFF, onAccent: 0x0A2745)
        case .grape: // #c3a6ff → #9b6bff
            return Spec(bgDark: 0x16121F, cardDark: 0x201A2E, fieldDark: 0x2A223D, textDark: 0xF1EBFC, subDark: 0xB3A4CC,
                        bgLight: 0xF8F4FF, cardLight: 0xFCFAFF, fieldLight: 0xFFFFFF, textLight: 0x2C2145, subLight: 0x7C6D9E,
                        accentDark: 0x9B6BFF, accentLight: 0x7E4FE0, accentBright: 0xC3A6FF, onAccent: 0x24104D)
        }
    }
}

enum Theme {
    static var current: Palette = Palette(rawValue: UserDefaults.standard.string(forKey: "palette") ?? "") ?? .peach

    private static func ns(_ hex: UInt32, alpha: CGFloat = 1) -> NSColor {
        NSColor(red: CGFloat((hex >> 16) & 0xFF) / 255,
                green: CGFloat((hex >> 8) & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255, alpha: alpha)
    }
    /// 深/浅动态色：跟随 NSApp.appearance（跟随系统/浅色/深色三档）。
    private static func dyn(light: UInt32, dark: UInt32, alpha: CGFloat = 1) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
                ? ns(dark, alpha: alpha) : ns(light, alpha: alpha)
        })
    }

    static var bg: Color { dyn(light: current.spec.bgLight, dark: current.spec.bgDark) }
    static var card: Color { dyn(light: current.spec.cardLight, dark: current.spec.cardDark) }
    static var field: Color { dyn(light: current.spec.fieldLight, dark: current.spec.fieldDark) }
    static var text: Color { dyn(light: current.spec.textLight, dark: current.spec.textDark) }
    static var sub: Color { dyn(light: current.spec.subLight, dark: current.spec.subDark) }
    static var accent: Color { dyn(light: current.spec.accentLight, dark: current.spec.accentDark) }
    static var accentBright: Color { Color(nsColor: ns(current.spec.accentBright)) }
    static var onAccent: Color { Color(nsColor: ns(current.spec.onAccent)) }
    static var line: Color { dyn(light: current.spec.accentLight, dark: current.spec.accentDark, alpha: 0.35) }
    static var accentGradient: LinearGradient {
        LinearGradient(colors: [accentBright, Color(nsColor: ns(current.spec.accentDark))],
                       startPoint: .topLeading, endPoint: .bottomTrailing)
    }
    static let success = Color(nsColor: .systemGreen)
    static let danger = Color(nsColor: .systemRed)
}

// MARK: - 外观模式（v2.3.2：跟随系统 / 浅色 / 深色，@AppStorage 持久化）
// v2.3.8 修“跟随系统不跟随”：旧版用 .preferredColorScheme(nil) 表示跟随
// 系统，但 macOS 上一旦强制过浅/深色，再切回 nil 不能可靠清除窗口的强制
// 外观，窗口停在旧外观上。改直接驱动 NSApp.appearance：跟随系统 = nil
// （AppKit 实时跟随系统设置，运行中改系统外观即时生效），浅色 = .aqua，
// 深色 = .darkAqua。窗口边框、系统控件、Theme 语义色一并跟随。
enum AppearanceMode: String, CaseIterable, Identifiable {
    case system = "跟随系统"
    case light = "浅色"
    case dark = "深色"
    var id: String { rawValue }
    var nsAppearance: NSAppearance? {
        switch self {
        case .system: return nil
        case .light: return NSAppearance(named: .aqua)
        case .dark: return NSAppearance(named: .darkAqua)
        }
    }
    func apply() {
        NSApp.appearance = nsAppearance
    }
}

// MARK: - 数据模型
struct Device: Identifiable, Hashable {
    let udid: String
    let name: String
    let isNetwork: Bool  // v2.3：true = 仅通过 Wi-Fi（网络）发现，未走 USB
    var id: String { udid }
    var shortUDID: String { String(udid.suffix(8)) }
    var label: String { "\(name) · \(shortUDID)" }
    var transportLabel: String { isNetwork ? "Wi-Fi" : "USB" }
}

/// v2.3 连接模式：自动（优先 USB，无 USB 时走 Wi-Fi）/ 仅 USB / 仅 Wi-Fi
enum ConnectionMode: String, CaseIterable, Identifiable {
    case auto = "自动"
    case usb = "USB"
    case wifi = "Wi-Fi"
    var id: String { rawValue }
}

struct SharedAppInfo: Identifiable, Hashable {
    let bundleID: String
    let name: String
    let fileSharing: Bool
    var id: String { bundleID }
    var label: String { "\(name) · \(bundleID)" }
}

struct GuestContainer: Identifiable, Hashable {
    let uuid: String
    let bundleID: String
    let displayName: String
    var id: String { uuid }
    var label: String { "\(displayName) · \(bundleID)" }
    var sublabel: String { String(uuid.prefix(8)) + "…" + String(uuid.suffix(4)) }
}

struct RemoteFile: Identifiable, Hashable {
    let name: String
    let size: Int64
    let isDir: Bool
    var id: String { name }
}

enum QueueState: Hashable {
    case pending   // 待发送
    case sending   // 发送中
    case sent      // 已发送（不再重复发送）
    case failed    // 失败/中断，可续传重试
    var label: String {
        switch self {
        case .pending: return "待发送"
        case .sending: return "发送中"
        case .sent: return "已发送"
        case .failed: return "可续传"
        }
    }
}

struct QueuedFile: Identifiable, Hashable {
    let id = UUID()
    let url: URL
    var name: String { url.lastPathComponent }
    // v2.3.6：文件夹发送——入队时统计文件数与总大小
    var isDirectory = false
    var dirFileCount = 0
    var dirTotalSize: Int64 = 0
    var modifiedAt: Date? = nil  // 文件 mtime；文件夹为内部最新文件 mtime
    // v2.3.9：队列状态机。已发送项留在队列里只作记录，永不进发送集。
    var state: QueueState = .pending
    var sent: Bool { state == .sent }
    var failed: Bool { state == .failed }
    // 发送成功那一刻的指纹：同路径重加时比对，未改动不重复入队，
    // 大小/mtime（文件夹另比文件数）变了才重新变待发送。
    var sentSize: Int64? = nil
    var sentModifiedAt: Date? = nil
    var sentDirFileCount: Int? = nil
    var size: Int64 {
        if isDirectory { return dirTotalSize }
        return (try? FileManager.default.attributesOfItem(atPath: url.path)[.size] as? Int64) ?? 0
    }

    /// 重新统计大小/mtime（文件夹整树统计，跳过 .DS_Store 与 *.afc-resume）
    mutating func refreshStats() {
        isDirectory = (try? url.resourceValues(forKeys: [.isDirectoryKey]))?.isDirectory == true
        if isDirectory {
            let st = QueuedFile.folderStats(url)
            dirFileCount = st.count
            dirTotalSize = st.bytes
            modifiedAt = st.latest
        } else {
            modifiedAt = (try? url.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate
        }
    }

    /// 与发送成功时指纹比对：大小、mtime（文件夹另加文件数）全同 = 没改过
    func matchesSentFingerprint() -> Bool {
        var probe = self
        probe.refreshStats()
        if let ss = sentSize, probe.size != ss { return false }
        if isDirectory, let sc = sentDirFileCount, probe.dirFileCount != sc { return false }
        if let sm = sentModifiedAt, let pm = probe.modifiedAt, pm != sm { return false }
        return true
    }

    mutating func markSent() {
        refreshStats()
        state = .sent
        sentSize = size
        sentModifiedAt = modifiedAt
        sentDirFileCount = isDirectory ? dirFileCount : nil
    }

    /// 统计文件夹内文件数、总字节与最新 mtime（与 afcputdir 跳过规则一致）
    static func folderStats(_ url: URL) -> (count: Int, bytes: Int64, latest: Date?) {
        var count = 0
        var bytes: Int64 = 0
        var latest: Date? = nil
        guard let en = FileManager.default.enumerator(at: url, includingPropertiesForKeys: [.isRegularFileKey, .fileSizeKey, .contentModificationDateKey]) else { return (0, 0, nil) }
        for case let f as URL in en {
            if f.lastPathComponent == ".DS_Store" || f.lastPathComponent.hasSuffix(".afc-resume") { continue }
            let v = try? f.resourceValues(forKeys: [.isRegularFileKey, .fileSizeKey, .contentModificationDateKey])
            if v?.isRegularFile == true {
                count += 1
                bytes += Int64(v?.fileSize ?? 0)
                if let m = v?.contentModificationDate, latest == nil || m > latest! { latest = m }
            }
        }
        return (count, bytes, latest)
    }
}

enum LogKind { case info, ok, error }
struct LogLine: Identifiable {
    let id = UUID()
    let time: String
    let text: String
    let kind: LogKind
}

enum Target: String, CaseIterable, Identifiable {
    // v2.3.11：共享目录 UI 入口已撤（手机「文件」App 里看不到）；case 保留
    // 仅为兼容内部逻辑，界面只出 uiCases 三项，默认 App 共享。
    case media = "共享目录"
    case appDocuments = "App 共享目录"
    case appContainer = "App 容器"
    case liveContainer = "LiveContainer"
    var id: String { rawValue }
    static let uiCases: [Target] = [.appDocuments, .appContainer, .liveContainer]
    var shortLabel: String {
        switch self {
        case .media: return "共享目录"
        case .appDocuments: return "App 共享"
        case .appContainer: return "App 容器"
        case .liveContainer: return "LiveContainer"
        }
    }
}

/// v2.3.3 浏览范围：与发送目标相互独立，可浏览全部已开启文件共享的 App，
/// 而不只限于步骤 2 里选中的那一个。未开启文件共享的 App 不在此列
/// （iOS 沙盒不允许，见 browseCard 下方的说明）。
enum BrowseScope: String, CaseIterable, Identifiable {
    case media = "共享目录 /Downloads"
    case appDocuments = "App 共享目录"
    case appContainer = "App 容器"
    case liveContainer = "LiveContainer 客体"
    var id: String { rawValue }
}

// MARK: - Shell 工具
func shellQuote(_ s: String) -> String {
    "'" + s.replacingOccurrences(of: "'", with: "'\\''") + "'"
}

/// 经 /bin/zsh -c 执行命令，返回 (stdout+stderr, 退出码)
func runShell(_ command: String) -> (String, Int32) {
    let p = Process()
    p.executableURL = URL(fileURLWithPath: "/bin/zsh")
    p.arguments = ["-c", command]
    let pipe = Pipe()
    p.standardOutput = pipe
    p.standardError = pipe
    do { try p.run() } catch { return ("启动失败：\(error.localizedDescription)", -1) }
    let data = pipe.fileHandleForReading.readDataToEndOfFile()
    p.waitUntilExit()
    return (String(data: data, encoding: .utf8) ?? "", p.terminationStatus)
}

func stripANSI(_ s: String) -> String {
    s.replacingOccurrences(of: "\u{1B}\\[[0-9;]*m", with: "", options: .regularExpression)
}

func homebrewBin(_ name: String) -> String {
    for base in ["/opt/homebrew/bin", "/usr/local/bin"] {
        let p = base + "/" + name
        if FileManager.default.isExecutableFile(atPath: p) { return p }
    }
    return name
}

func bundledHelper(_ name: String) -> String {
    let bundleDir = Bundle.main.bundlePath + "/Contents/MacOS/" + name
    if FileManager.default.isExecutableFile(atPath: bundleDir) { return bundleDir }
    if let exe = Bundle.main.executableURL {
        let alt = exe.deletingLastPathComponent().appendingPathComponent(name).path
        if FileManager.default.isExecutableFile(atPath: alt) { return alt }
    }
    return homebrewBin(name)
}

func formatBytes(_ n: Int64) -> String {
    let f = ByteCountFormatter()
    f.countStyle = .file
    return f.string(fromByteCount: n)
}

func nowTime() -> String {
    let f = DateFormatter()
    f.dateFormat = "HH:mm:ss"
    return f.string(from: Date())
}

// MARK: - SenderModel
final class SenderModel: ObservableObject {
    @Published var devices: [Device] = []
    @Published var selectedUDID: String? = nil
    @Published var refreshingDevices = false
    @Published var connectionMode: ConnectionMode = .auto  // v2.3
    @Published var usbDevicePresent = false  // v2.3.1：未过滤的发现结果里是否有 USB 设备（Wi-Fi 模式下无网络设备时提示切回 USB 用）

    @Published var target: Target = .appDocuments
    @Published var destDir: String = "Documents"
    @Published var sharedApps: [SharedAppInfo] = []
    @Published var sharedAppID: String? = nil
    @Published var scanningApps = false
    @Published var scannedOnce = false
    // v2.3.6：只看有文件的 App（扫描到 39 个可共享 App，但很多 Documents
    // 是空的、文件 App 里根本不显示）。开关持久化，默认关；步骤 2 与
    // 手机文件共用同一状态与同一过滤列表。计数按扫描缓存，重新扫描失效。
    @Published var onlyAppsWithFiles: Bool = UserDefaults.standard.bool(forKey: "onlyAppsWithFiles") {
        didSet { UserDefaults.standard.set(onlyAppsWithFiles, forKey: "onlyAppsWithFiles") }
    }
    @Published var appFileCounts: [String: Int] = [:]
    @Published var checkingAppFiles = false
    @Published var appCheckDone = 0
    @Published var appCheckTotal = 0
    private var appCheckGeneration = 0
    /// 过滤后的 App 列表（开关关 = 全部可共享 App）
    var filteredSharedApps: [SharedAppInfo] {
        guard onlyAppsWithFiles else { return sharedApps }
        return sharedApps.filter { (appFileCounts[$0.bundleID] ?? 0) > 0 }
    }
    var appFilterSummary: String? {
        guard onlyAppsWithFiles, scannedOnce else { return nil }
        if checkingAppFiles {
            return "正在检查 App 文件… \(appCheckDone)/\(appCheckTotal)（Wi-Fi 下较慢，关掉开关可取消，不影响发送/浏览）"
        }
        guard !sharedApps.isEmpty else { return nil }
        return "已过滤：\(sharedApps.count) 个可共享 App 中 \(filteredSharedApps.count) 个有文件"
    }
    func appPickerLabel(_ a: SharedAppInfo) -> String {
        if let n = appFileCounts[a.bundleID] { return "\(a.name)（\(n) 项）· \(a.bundleID)" }
        return a.label
    }
    /// 开关变化：开 → 没计数就后台逐个检查；关 → 取消正在跑的检查。
    func onlyAppsWithFilesChanged() {
        if onlyAppsWithFiles {
            if sharedApps.isEmpty {
                if selectedDevice != nil && !scanningApps {
                    scanApps { self.checkAppFilesIfNeeded() }
                }
            } else {
                checkAppFilesIfNeeded()
            }
        } else {
            appCheckGeneration += 1 // 取消后台检查
            checkingAppFiles = false
        }
    }
    /// 后台逐个用 afcls 数每个可共享 App 的 Documents 项数（不阻塞界面，
    /// 一次一个连接；Wi-Fi 下 39 个连接会慢，进度行可见，关开关即取消）。
    func checkAppFilesIfNeeded() {
        guard onlyAppsWithFiles, let udid = selectedUDID, !sharedApps.isEmpty else { return }
        let missing = sharedApps.filter { appFileCounts[$0.bundleID] == nil }
        guard !missing.isEmpty else { adjustSelectionsAfterFilter(); return }
        guard !checkingAppFiles else { return }
        checkingAppFiles = true
        appCheckTotal = sharedApps.count
        appCheckDone = sharedApps.count - missing.count
        appCheckGeneration += 1
        let generation = appCheckGeneration
        let netFlag = helperNetworkFlag
        let apps = missing
        log("正在检查 \(apps.count) 个 App 的 Documents 是否有文件…")
        DispatchQueue.global(qos: .utility).async {
            let afcls = bundledHelper("afcls")
            for app in apps {
                if generation != self.appCheckGeneration { return } // 已取消
                var args = [udid]
                if let f = netFlag { args.append(f) }
                args += ["documents:\(app.bundleID)", "Documents"]
                let (out, code) = self.runHelper(afcls, args: args)
                var count = 0
                if code == 0 {
                    count = out.split(separator: "\n").filter { $0.contains("\t") }.count
                }
                DispatchQueue.main.async {
                    guard generation == self.appCheckGeneration else { return }
                    self.appFileCounts[app.bundleID] = count
                    self.appCheckDone += 1
                    if self.appCheckDone >= self.appCheckTotal {
                        self.checkingAppFiles = false
                        self.log("App 文件检查完成：\(self.sharedApps.count) 个可共享 App 中 \(self.filteredSharedApps.count) 个有文件", kind: .ok)
                        self.adjustSelectionsAfterFilter()
                    }
                }
            }
        }
    }
    /// 当前选中的 App 被过滤掉时，移到第一个剩下的；一个不剩则清空并说明。
    func adjustSelectionsAfterFilter() {
        guard onlyAppsWithFiles, !checkingAppFiles else { return }
        let filtered = filteredSharedApps
        if let id = sharedAppID, !filtered.contains(where: { $0.bundleID == id }) {
            sharedAppID = filtered.first?.bundleID
        }
        if let id = browseAppID, !filtered.contains(where: { $0.bundleID == id }) {
            browseAppID = filtered.first?.bundleID
            browsePathStack = []
            remoteFiles = []
            clearBrowseSelection()
            browsedOnce = false
        }
        if filtered.isEmpty && !sharedApps.isEmpty {
            setBrowseStatus("过滤后没有 App 了：扫到的 App 的 Documents 都是空的，关掉“只看有文件的 App”可看全部", isError: true)
        }
    }

    @Published var lcHostID: String? = nil
    @Published var lcGuests: [GuestContainer] = []
    @Published var lcGuestUUID: String? = nil
    @Published var readingLC = false

    // v2.3.6：“查看目录”结果直接显示在步骤 2 卡片内（旧版只写隐藏日志，看着像没反应）
    @Published var destDirEntries: [RemoteFile] = []
    @Published var destDirStatus: String? = nil
    @Published var destDirStatusIsError = false
    @Published var viewingDestDir = false

    @Published var files: [QueuedFile] = []
    @Published var queueNote: String? = nil  // v2.3.9：重加已发送/已修改等提示，显示在拖放框内
    @Published var isDropTargeted = false

    @Published var sending = false
    @Published var currentSendName = ""  // v2.3.7：发送进度行显示当前文件名
    @Published var progress: Double = 0
    @Published var progressVisible = false
    @Published var toast: String? = nil
    @Published var logExpanded = true
    @Published var showLog = false  // v2.2：日志默认隐藏，靠底部“显示日志”切换

    @Published var logLines: [LogLine] = []

    // MARK: 手机文件浏览（v2.3.3）
    @Published var remoteFiles: [RemoteFile] = []
    @Published var browsing = false
    @Published var browsedOnce = false
    @Published var extractingFile: String? = nil
    @Published var deletingFile: String? = nil
    // v2.3.10：右栏多选。选择只属于当前浏览目录（按名字记），进/出
    // 文件夹、换 App/范围/客体时清空，刷新后按现存项修剪。
    @Published var browseSelection: Set<String> = []
    private var browseSelectionAnchor: String? = nil
    @Published var batchBusy = false  // 批量提取/删除进行中
    var selectedRemoteFiles: [RemoteFile] {
        remoteFiles.filter { browseSelection.contains($0.name) }
    }
    /// 已选文件（不含文件夹）的已知总大小；文件夹大小不预先统计，不报假数。
    var selectedFileBytes: Int64 {
        selectedRemoteFiles.filter { !$0.isDir }.reduce(0) { $0 + $1.size }
    }
    var selectedFolderCount: Int { selectedRemoteFiles.filter { $0.isDir }.count }
    var browseBusy: Bool {
        browsing || extractingFile != nil || deletingFile != nil || managingFile != nil || batchBusy
    }
    func clearBrowseSelection() {
        browseSelection = []
        browseSelectionAnchor = nil
    }
    func pruneBrowseSelection() {
        let names = Set(remoteFiles.map { $0.name })
        browseSelection.formIntersection(names)
        if let a = browseSelectionAnchor, !names.contains(a) { browseSelectionAnchor = nil }
    }
    func setBrowseSelected(_ file: RemoteFile, _ selected: Bool) {
        if selected { browseSelection.insert(file.name) } else { browseSelection.remove(file.name) }
        browseSelectionAnchor = file.name
    }
    /// 点行切换选择；extendRange（Shift 点击）从上次点选处连选到这一行。
    func toggleBrowseSelection(_ file: RemoteFile, extendRange: Bool = false) {
        if extendRange, let anchor = browseSelectionAnchor,
           let a = remoteFiles.firstIndex(where: { $0.name == anchor }),
           let b = remoteFiles.firstIndex(where: { $0.name == file.name }) {
            for i in min(a, b)...max(a, b) { browseSelection.insert(remoteFiles[i].name) }
            return
        }
        setBrowseSelected(file, !browseSelection.contains(file.name))
    }
    func selectAllRemoteFiles() {
        browseSelection = Set(remoteFiles.map { $0.name })
        browseSelectionAnchor = remoteFiles.first?.name
    }
    // v2.3.4：卡片内直接显示的状态（日志默认隐藏，前置失败只写日志等于没说）
    @Published var browseStatus: String? = nil
    @Published var browseStatusIsError = false
    func setBrowseStatus(_ text: String?, isError: Bool = false) {
        browseStatus = text
        browseStatusIsError = isError
        if let t = text { log(t, kind: isError ? .error : .info) }
    }
    // 浏览范围独立于步骤 2 的发送目标：可切到任意已共享 App
    @Published var browseScope: BrowseScope = .appDocuments
    @Published var browseAppID: String? = nil
    @Published var browseGuestUUID: String? = nil

    var browseApp: SharedAppInfo? { sharedApps.first { $0.bundleID == browseAppID } }
    var browseGuest: GuestContainer? { lcGuests.first { $0.uuid == browseGuestUUID } }
    func browseTargetArg() -> String {
        switch browseScope {
        case .media: return "-"
        case .appDocuments: return "documents:\(browseAppID ?? "")"
        case .appContainer: return "container:\(browseAppID ?? "")"
        case .liveContainer: return "container:\(lcHostID ?? "")"
        }
    }
    // v2.3.5：浏览路径栈（文件夹导航）。browseDir() = 范围根目录 + 栈；
    // 切范围 / 切 App / 切客体时清空栈。
    @Published var browsePathStack: [String] = []
    func browseRootDir() -> String {
        switch browseScope {
        case .media: return "/Downloads"
        case .appDocuments: return "Documents"
        case .appContainer: return "/"
        case .liveContainer:
            if let g = browseGuest { return "Documents/Data/Application/\(g.uuid)/Documents" }
            return "Documents/Data/Application/"
        }
    }
    func browseDir() -> String {
        let root = browseRootDir()
        guard !browsePathStack.isEmpty else { return root }
        let tail = browsePathStack.joined(separator: "/")
        if root.hasSuffix("/") { return root + tail }
        return root + "/" + tail
    }
    func browseLabel() -> String {
        let base: String
        switch browseScope {
        case .media: base = "共享目录 /Downloads"
        case .appDocuments: base = "\(browseApp?.name ?? browseAppID ?? "未选 App") 的 Documents"
        case .appContainer: base = "\(browseApp?.name ?? browseAppID ?? "未选 App") 的容器根目录"
        case .liveContainer: base = "客体 \(browseGuest?.displayName ?? browseGuestUUID ?? "未选容器") 的 Documents"
        }
        guard !browsePathStack.isEmpty else { return base }
        return base + " / " + browsePathStack.joined(separator: " / ")
    }
    /// 进入子文件夹；返回上级。
    func enterFolder(_ file: RemoteFile) {
        guard file.isDir, !batchBusy else { return }
        clearBrowseSelection() // v2.3.10：选择只属于当前目录
        browsePathStack.append(file.name)
        browseDirectory()
    }
    func goUpOneLevel() {
        guard !browsePathStack.isEmpty, !batchBusy else { return }
        clearBrowseSelection()
        browsePathStack.removeLast()
        browseDirectory()
    }

    var selectedDevice: Device? { devices.first { $0.udid == selectedUDID } }
    /// 当前选中设备是否走无线：网络设备，或连接模式强制 Wi-Fi 时
    var useNetwork: Bool {
        guard let d = selectedDevice else { return false }
        return d.isNetwork || connectionMode == .wifi
    }
    /// 传给 applist/afcput 的网络参数：Wi-Fi 模式下用 --network-only
    /// 强制走无线（否则 USB 与网络同时在线时可能仍走 USB）；自动模式
    /// 下网络设备用 --network（USB|网络查找，仅网络可用时即走 Wi-Fi）。
    var helperNetworkFlag: String? {
        guard useNetwork else { return nil }
        if connectionMode == .wifi { return "--network-only" }
        return "--network"
    }
    /// afcclient 的网络参数（Wi-Fi 时加 -n）
    var afcClientNetworkFlag: String { useNetwork ? " -n" : "" }
    /// Wi-Fi 时 afcclient 建立连接很慢（实测约 35~45 秒），放宽超时
    var afcTimeout: Int { useNetwork ? 90 : 25 }
    var selectedApp: SharedAppInfo? { sharedApps.first { $0.bundleID == sharedAppID } }
    var lcHosts: [SharedAppInfo] { sharedApps.filter { $0.bundleID.hasPrefix("com.kdt.livecontainer") } }
    var selectedGuest: GuestContainer? { lcGuests.first { $0.uuid == lcGuestUUID } }
    // v2.3.9：发送集只含待发送+失败（可续传）项，已发送永不重复发送
    var pendingFiles: [QueuedFile] { files.filter { $0.state == .pending || $0.state == .failed } }
    var sentCount: Int { files.filter { $0.state == .sent }.count }
    var canSend: Bool { selectedDevice != nil && !pendingFiles.isEmpty && !sending }
    var totalBytes: Int64 { files.reduce(0) { $0 + $1.size } }
    var pendingBytes: Int64 { pendingFiles.reduce(0) { $0 + $1.size } }

    init() {
        log("iPhone文件发送器 v2.3.9 已启动", kind: .info)
        log("请连接 iPhone（USB 或同一 Wi-Fi）并解锁、信任此电脑", kind: .info)
    }

    // MARK: 日志
    func log(_ text: String, kind: LogKind = .info) {
        DispatchQueue.main.async {
            self.logLines.append(LogLine(time: nowTime(), text: text, kind: kind))
            if self.logLines.count > 500 { self.logLines.removeFirst(self.logLines.count - 500) }
        }
    }
    func clearLog() { logLines = [] }
    func copyLog() {
        let text = logLines.map { "[\($0.time)] \($0.text)" }.joined(separator: "\n")
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
        showToast("日志已复制")
    }
    func showToast(_ text: String) {
        DispatchQueue.main.async {
            self.toast = text
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                if self.toast == text { self.toast = nil }
            }
        }
    }

    // MARK: 设备（v2.3：USB + Wi-Fi 一起扫，按 UDID 合并；同时在线算 USB）
    func refreshDevices() {
        guard !refreshingDevices else { return }
        refreshingDevices = true
        let mode = connectionMode  // 主线程先取，避免后台线程读 @Published
        DispatchQueue.global(qos: .userInitiated).async {
            let ideviceID = homebrewBin("idevice_id")
            // USB 列表
            let (usbOut, usbCode) = runShell("\(shellQuote(ideviceID)) -l")
            var usbUDIDs: [String] = []
            if usbCode == 0 {
                for line in usbOut.split(separator: "\n") {
                    let udid = line.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !udid.isEmpty { usbUDIDs.append(udid) }
                }
            }
            // 网络（Wi-Fi）列表，行格式为 "UDID (Network)" 或 "UDID (USB)"
            let (netOut, netCode) = runShell("\(shellQuote(ideviceID)) -l -n")
            var netUDIDs: [String] = []
            if netCode == 0 {
                for line in netOut.split(separator: "\n") {
                    var t = line.trimmingCharacters(in: .whitespacesAndNewlines)
                    if t.hasSuffix("(Network)") {
                        t = String(t.dropLast("(Network)".count)).trimmingCharacters(in: .whitespaces)
                        if !t.isEmpty { netUDIDs.append(t) }
                    }
                }
            }
            // 合并：USB 优先；仅在网络列表里的才是 Wi-Fi 设备
            var allUDIDs: [(String, Bool)] = []  // (udid, isNetwork)
            for u in usbUDIDs { allUDIDs.append((u, false)) }
            for u in netUDIDs where !usbUDIDs.contains(u) { allUDIDs.append((u, true)) }
            var found: [Device] = []
            for (udid, isNet) in allUDIDs {
                var name = ""
                let idevicename = homebrewBin("idevicename")
                let netFlag = isNet ? " -n" : ""
                let (nOut, nCode) = runShell("\(shellQuote(idevicename))\(netFlag) -u \(shellQuote(udid))")
                if nCode == 0 { name = nOut.trimmingCharacters(in: .whitespacesAndNewlines) }
                if name.isEmpty {
                    let ideviceinfo = homebrewBin("ideviceinfo")
                    let (iOut, iCode) = runShell("\(shellQuote(ideviceinfo))\(netFlag) -u \(shellQuote(udid)) -k DeviceName")
                    if iCode == 0 { name = iOut.trimmingCharacters(in: .whitespacesAndNewlines) }
                }
                if name.isEmpty { name = "iPhone · \(String(udid.suffix(8)))" }
                found.append(Device(udid: udid, name: name, isNetwork: isNet))
            }
            // 连接模式过滤：USB 只留 USB 设备，Wi-Fi 只留网络设备，自动全留
            let visible: [Device]
            switch mode {
            case .usb: visible = found.filter { !$0.isNetwork }
            case .wifi: visible = found.filter { $0.isNetwork }
            case .auto: visible = found
            }
            DispatchQueue.main.async {
                self.refreshingDevices = false
                self.usbDevicePresent = found.contains { !$0.isNetwork }  // v2.3.1：不过滤的原始结果
                let previous = self.selectedUDID
                self.devices = visible
                if let prev = previous, visible.contains(where: { $0.udid == prev }) {
                    self.selectedUDID = prev
                } else {
                    // 自动模式优先选 USB 设备
                    self.selectedUDID = visible.first(where: { !$0.isNetwork })?.udid ?? visible.first?.udid
                }
                if visible.isEmpty {
                    if found.isEmpty {
                        self.log("未发现 iPhone：请插线连接，或确认手机与 Mac 在同一 Wi-Fi 且已开 Wi-Fi 同步、解锁并信任此电脑", kind: .error)
                    } else {
                        self.log("当前连接模式（\(mode.rawValue)）下没有设备", kind: .error)
                    }
                } else {
                    for d in visible {
                        self.log("已发现设备：\(d.name)（\(d.udid)，\(d.transportLabel)）", kind: .ok)
                    }
                    // v2.3.7：设备一连上就自动扫描 App 并列出右侧目录，
                    // 不用再手动点扫描/刷新（只在还没扫过时跑一次）
                    if !self.scannedOnce && !self.scanningApps {
                        self.scanApps { self.syncBrowseToTarget(refresh: true) }
                    }
                }
            }
        }
    }

    // MARK: 扫描 App
    /// completion 在主线程调用，无论成功失败（供浏览区自动补前置步骤时串联）。
    func scanApps(completion: (() -> Void)? = nil) {
        guard let udid = selectedUDID else {
            setBrowseStatus("请先在左侧选择 iPhone（插线或同一 Wi-Fi，解锁并信任）", isError: true)
            completion?()
            return
        }
        guard !scanningApps else { return }
        scanningApps = true
        let netFlag = helperNetworkFlag.map { " \($0)" } ?? ""  // 主线程先取
        let wifiSuffix = useNetwork ? "（Wi-Fi）" : ""
        log("正在扫描手机内已安装 App 的共享目录…\(wifiSuffix)")
        DispatchQueue.global(qos: .userInitiated).async {
            let applist = bundledHelper("applist")
            let (out, code) = runShell("\(shellQuote(applist)) \(shellQuote(udid))\(netFlag)")
            var apps: [SharedAppInfo] = []
            if code == 0 {
                for line in out.split(separator: "\n") {
                    let parts = line.split(separator: "\t", maxSplits: 2).map(String.init)
                    guard parts.count == 3 else { continue }
                    let flag = parts[2].trimmingCharacters(in: .whitespacesAndNewlines)
                    apps.append(SharedAppInfo(bundleID: parts[0], name: parts[1], fileSharing: flag == "1" || flag.lowercased() == "true"))
                }
            }
            let sharing = apps.filter { $0.fileSharing }.sorted { $0.name.localizedCompare($1.name) == .orderedAscending }
            DispatchQueue.main.async {
                self.scanningApps = false
                self.scannedOnce = true
                if code != 0 {
                    self.log("枚举已安装 App 失败（退出码 \(code)）", kind: .error)
                    self.setBrowseStatus("扫描 App 失败（退出码 \(code)），请确认手机亮屏、已解锁，再点刷新重试", isError: true)
                    completion?()
                    return
                }
                self.sharedApps = sharing
                self.appFileCounts = [:] // v2.3.6：新扫描使文件计数缓存失效
                self.appCheckGeneration += 1
                self.checkingAppFiles = false
                self.log("已安装 \(apps.count) 个 App，其中 \(sharing.count) 个声明了文件共享", kind: .ok)
                for a in sharing { self.log("  \(a.name)（\(a.bundleID)）→ Documents", kind: .info) }
                if self.sharedAppID == nil || !sharing.contains(where: { $0.bundleID == self.sharedAppID }) {
                    self.sharedAppID = sharing.first?.bundleID
                }
                // v2.3.3：浏览范围默认跟第一个可共享 App，之后用户可在“手机文件”里切到任意一个
                if self.browseAppID == nil || !sharing.contains(where: { $0.bundleID == self.browseAppID }) {
                    self.browseAppID = sharing.first?.bundleID
                }
                if self.lcHostID == nil || !self.lcHosts.contains(where: { $0.bundleID == self.lcHostID }) {
                    self.lcHostID = self.lcHosts.first?.bundleID
                }
                if self.onlyAppsWithFiles { self.checkAppFilesIfNeeded() }
                self.syncBrowseToTarget(refresh: true)
                completion?()
            }
        }
    }

    // MARK: 目标
    func targetArg() -> String {
        switch target {
        case .media: return "-"
        case .appDocuments: return "documents:\(sharedAppID ?? "")"
        case .appContainer: return "container:\(sharedAppID ?? "")"
        case .liveContainer: return "container:\(lcHostID ?? "")"
        }
    }

    func remotePath(for file: QueuedFile) -> String {
        var dir = destDir.trimmingCharacters(in: .whitespacesAndNewlines)
        if dir.isEmpty { dir = "/" }
        if dir == "/" { return "/" + file.name }
        if dir.hasSuffix("/") { return dir + file.name }
        return dir + "/" + file.name
    }

    func computedLine() -> String {
        // v2.3.9：目标行只说待发送项，已发送的不再算进“等 N 项”
        let pending = pendingFiles
        if pending.isEmpty {
            if files.isEmpty {
                return "目标：\(targetArg()) → \(destDir.isEmpty ? "/" : destDir)/〈文件名〉"
            }
            return "目标：\(targetArg()) → \(destDir.isEmpty ? "/" : destDir)/（队列已全部发送，添加新文件再发）"
        }
        return "目标：\(targetArg()) → \(remotePath(for: pending[0]))" + (pending[0].isDirectory ? "/（整文件夹）" : "") + (pending.count > 1 ? "（等 \(pending.count) 项）" : "")
    }

    func applyDefaultDestDir() {
        switch target {
        case .media: destDir = "/Downloads"
        case .appDocuments: destDir = "Documents"
        case .appContainer: destDir = "/"
        case .liveContainer:
            if let g = selectedGuest {
                destDir = "Documents/Data/Application/\(g.uuid)/Documents"
            } else {
                destDir = "Documents/Data/Application/"
            }
        }
    }

    // MARK: LiveContainer 客体容器
    func afcClientList(udid: String, hostID: String, path: String) -> [String] {
        let afc = homebrewBin("afcclient")
        let cmd = "printf 'ls \(shellQuote(path))\nquit\n' | timeout \(afcTimeout) \(shellQuote(afc))\(afcClientNetworkFlag) -u \(shellQuote(udid)) --documents \(shellQuote(hostID))"
        let (out, _) = runShell(cmd)
        let clean = stripANSI(out)
        var items: [String] = []
        for line in clean.split(separator: "\n") {
            let t = line.trimmingCharacters(in: .whitespacesAndNewlines)
            if t.isEmpty || t.hasPrefix("afc:") || t.hasPrefix("Available") || t.contains("commands:") { continue }
            if t.hasPrefix("Error:") { continue }
            items.append(t)
        }
        return items
    }

    func afcClientGet(udid: String, hostID: String, remote: String, local: String) -> Bool {
        let afc = homebrewBin("afcclient")
        let cmd = "printf 'get \(shellQuote(remote)) \(shellQuote(local))\nquit\n' | timeout \(afcTimeout) \(shellQuote(afc))\(afcClientNetworkFlag) -u \(shellQuote(udid)) --documents \(shellQuote(hostID))"
        let (_, code) = runShell(cmd)
        return code == 0 && FileManager.default.fileExists(atPath: local)
    }

    /// LiveContainer 客体容器（v2.3.4：改走自带 afcls/afcget helper，不再用
    /// afcclient + shell。afcclient 每客体要 2 次连接，USB 下每次几秒、Wi-Fi
    /// 下 35~45 秒/次还常超时，就是用户说的“读取不到”。）
    /// completion 在主线程调用，无论成功失败。
    func readLCContainers(then completion: (() -> Void)? = nil) {
        guard let udid = selectedUDID else {
            setBrowseStatus("请先在左侧选择 iPhone（插线或同一 Wi-Fi，解锁并信任）", isError: true)
            completion?()
            return
        }
        guard let hostID = lcHostID else {
            setBrowseStatus("还没找到 LiveContainer 宿主：请先在左侧扫描 App，宿主出现后再点刷新", isError: true)
            completion?()
            return
        }
        guard !readingLC else { return }
        readingLC = true
        setBrowseStatus("正在读取 LiveContainer 客体容器…", isError: false)
        if useNetwork { log("Wi-Fi 下读取容器较慢，请保持手机亮屏、不要锁屏", kind: .info) }
        DispatchQueue.global(qos: .userInitiated).async {
            let netFlag = self.helperNetworkFlag
            let target = "container:\(hostID)"
            func helperArgs(_ extra: [String]) -> [String] {
                var a = [udid]
                if let f = netFlag { a.append(f) }
                return a + extra
            }
            // ① 列出客体 UUID
            let afcls = bundledHelper("afcls")
            let (listOut, listCode) = self.runHelper(afcls, args: helperArgs([target, "Documents/Data/Application"]))
            var uuids: [String] = []
            if listCode == 0 {
                for line in listOut.split(separator: "\n") {
                    let name = line.split(separator: "\t", maxSplits: 1).first.map(String.init) ?? ""
                    if name.count == 36 && name.contains("-") { uuids.append(name) }
                }
            }
            var guests: [GuestContainer] = []
            if listCode == 0 && !uuids.isEmpty {
                let tmpDir = FileManager.default.temporaryDirectory.appendingPathComponent("afc-v2-lc", isDirectory: true)
                try? FileManager.default.createDirectory(at: tmpDir, withIntermediateDirectories: true)
                let afcget = bundledHelper("afcget")
                for (idx, uuid) in uuids.enumerated() {
                    DispatchQueue.main.async { self.log("正在读取容器 \(idx + 1)/\(uuids.count)：\(uuid)") }
                    let plistPath = tmpDir.appendingPathComponent(uuid + ".plist").path
                    try? FileManager.default.removeItem(atPath: plistPath)
                    var bundleID = ""
                    let (_, getCode) = self.runHelper(afcget, args: helperArgs([target, "Documents/Data/Application/\(uuid)/LCContainerInfo.plist", plistPath]))
                    if getCode == 0,
                       let data = try? Data(contentsOf: URL(fileURLWithPath: plistPath)),
                       let dict = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any] {
                        bundleID = dict["appIdentifier"] as? String ?? ""
                    }
                    guard !bundleID.isEmpty else { continue }
                    var displayName = bundleID
                    let infoPath = tmpDir.appendingPathComponent(uuid + "-info.plist").path
                    try? FileManager.default.removeItem(atPath: infoPath)
                    let (_, infoCode) = self.runHelper(afcget, args: helperArgs([target, "Documents/Applications/\(bundleID).app/Info.plist", infoPath]))
                    if infoCode == 0,
                       let data = try? Data(contentsOf: URL(fileURLWithPath: infoPath)),
                       let dict = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any] {
                        displayName = (dict["CFBundleDisplayName"] as? String)
                            ?? (dict["CFBundleName"] as? String)
                            ?? bundleID
                    }
                    guests.append(GuestContainer(uuid: uuid, bundleID: bundleID, displayName: displayName))
                }
            }
            guests.sort { $0.displayName.localizedCompare($1.displayName) == .orderedAscending }
            DispatchQueue.main.async {
                self.readingLC = false
                self.lcGuests = guests
                if guests.isEmpty {
                    let msg = listCode != 0
                        ? "读取 LiveContainer 客体失败（afcls 退出码 \(listCode)），请确认手机亮屏、已解锁，点刷新重试"
                        : "未读取到客体容器。请确认 LiveContainer 已导入 App，且容器内有 LCContainerInfo.plist。"
                    self.setBrowseStatus(msg, isError: true)
                } else {
                    self.log("已读取 \(guests.count) 个客体容器", kind: .ok)
                    for g in guests { self.log("  \(g.displayName)（\(g.bundleID)）→ \(g.uuid)") }
                    if self.lcGuestUUID == nil || !guests.contains(where: { $0.uuid == self.lcGuestUUID }) {
                        self.lcGuestUUID = guests.first?.uuid
                    }
                    if self.browseGuestUUID == nil || !guests.contains(where: { $0.uuid == self.browseGuestUUID }) {
                        self.browseGuestUUID = guests.first?.uuid
                    }
                    if self.target == .liveContainer { self.applyDefaultDestDir() }
                    if self.browseScope == .liveContainer { self.setBrowseStatus(nil) }
                }
                completion?()
            }
        }
    }

    /// 补齐 LiveContainer 浏览的前提（宿主 → 客体列表），缺什么跑什么。
    /// completion 在主线程调用，无论成功失败。
    func ensureLCPrereq(then completion: (() -> Void)? = nil) {
        if lcHostID == nil {
            if sharedApps.isEmpty {
                if scanningApps { return }  // 已在扫，等它跑完；用户再点刷新即可
                scanApps {
                    self.ensureLCPrereq(then: completion)
                }
                return
            }
            if let host = lcHosts.first?.bundleID {
                lcHostID = host
            } else {
                setBrowseStatus("没有找到 LiveContainer 宿主：手机里没装 LiveContainer，或它没开启文件共享", isError: true)
                completion?()
                return
            }
        }
        if lcGuests.isEmpty {
            if readingLC { return }
            readLCContainers(then: completion)
            return
        }
        if browseGuestUUID == nil || !lcGuests.contains(where: { $0.uuid == browseGuestUUID }) {
            browseGuestUUID = lcGuests.first?.uuid
        }
        completion?()
    }

    /// v2.3.7：右侧文件管理器跟随左侧投递目标（截图布局：左选 App，
    /// 右边直接是那个 App 的 Documents，不再有第二套范围/App 选择器）。
    /// 换目标/App/客体时回根目录并刷新；目标还没选好（没扫到 App、
    /// 没读到客体）时只同步范围、不刷新，等前置步骤跑完再列。
    func syncBrowseToTarget(refresh: Bool) {
        switch target {
        case .media:
            browseScope = .media
        case .appDocuments:
            browseScope = .appDocuments
            browseAppID = sharedAppID
        case .appContainer:
            browseScope = .appContainer
            browseAppID = sharedAppID
        case .liveContainer:
            browseScope = .liveContainer
            browseGuestUUID = lcGuestUUID
        }
        browsePathStack = []
        remoteFiles = []
        clearBrowseSelection() // v2.3.10：换目标不带旧选择
        browsedOnce = false
        setBrowseStatus(nil)
        guard refresh, selectedDevice != nil else { return }
        switch target {
        case .media:
            browseDirectory()
        case .appDocuments, .appContainer:
            if sharedAppID != nil { browseDirectory() }
        case .liveContainer:
            if lcGuestUUID != nil { browseDirectory() }
        }
    }

    /// 切浏览范围时自动补前置步骤（v2.3.4）：切到 App 档没扫过就扫，
    /// 切到 LiveContainer 档没读过客体就读；不自动点刷新，只把选择器备好。
    func browseScopeChanged() {
        browsePathStack = [] // v2.3.5：切范围回到根目录
        remoteFiles = []
        clearBrowseSelection()
        browsedOnce = false
        setBrowseStatus(nil)
        switch browseScope {
        case .appDocuments, .appContainer:
            if sharedApps.isEmpty && selectedDevice != nil && !scanningApps {
                setBrowseStatus("正在扫描手机里的 App…", isError: false)
                scanApps()
            }
        case .liveContainer:
            if selectedDevice != nil && lcGuests.isEmpty {
                setBrowseStatus("正在读取 LiveContainer 客体…", isError: false)
                ensureLCPrereq()
            }
        case .media:
            break
        }
    }

    // MARK: 查看目录（v2.3.6：改走自带 afcls，结果显示在步骤 2 卡片内）
    // 旧版走 afcclient + shell，且结果只写进默认隐藏的日志，用户点了看着
    // 就像没效果。现与浏览同路：afcls + Process 参数数组，列表/错误直接
    // 显示在目录行下方，不用展开日志。
    func viewDirectory() {
        guard let udid = selectedUDID else {
            destDirEntries = []
            destDirStatus = "还没选 iPhone：请先在左侧连接（插线或同一 Wi-Fi，解锁并信任）"
            destDirStatusIsError = true
            log("查看目录：请先选择 iPhone", kind: .error)
            return
        }
        // 当前步骤 2 目的地 → afcls 目标参数 + 要列的目录
        let targetArg: String
        var dir = destDir.trimmingCharacters(in: .whitespacesAndNewlines)
        switch target {
        case .media:
            targetArg = "-"
            if dir.isEmpty { dir = "/Downloads" }
        case .appDocuments, .appContainer:
            guard let appID = sharedAppID else {
                destDirEntries = []
                destDirStatus = "还没选 App：请先点“扫描 App 共享目录”，选一个 App 再查看目录"
                destDirStatusIsError = true
                log("查看目录：请先扫描并选择 App", kind: .error)
                return
            }
            targetArg = (target == .appDocuments ? "documents:" : "container:") + appID
            if dir.isEmpty { dir = target == .appDocuments ? "Documents" : "/" }
        case .liveContainer:
            guard let hostID = lcHostID else {
                destDirEntries = []
                destDirStatus = "还没找到 LiveContainer 宿主：请先扫描 App，宿主出现后再查看目录"
                destDirStatusIsError = true
                log("查看目录：请先选择 LiveContainer 宿主", kind: .error)
                return
            }
            targetArg = "container:" + hostID
            if dir.isEmpty { dir = "Documents/Data/Application/" }
        }
        guard !viewingDestDir else { return }
        viewingDestDir = true
        destDirStatus = "正在查看目录：\(dir)…"
        destDirStatusIsError = false
        let netFlag = helperNetworkFlag
        log("正在查看目录：\(targetArg) → \(dir)…")
        DispatchQueue.global(qos: .userInitiated).async {
            let afcls = bundledHelper("afcls")
            var args = [udid]
            if let f = netFlag { args.append(f) }
            args += [targetArg, dir]
            let (out, code) = self.runHelper(afcls, args: args)
            var files: [RemoteFile] = []
            if code == 0 {
                for line in out.split(separator: "\n") {
                    let parts = line.split(separator: "\t", maxSplits: 2).map(String.init)
                    guard parts.count == 3 else { continue }
                    let size = Int64(parts[1].trimmingCharacters(in: .whitespacesAndNewlines)) ?? 0
                    let isDir = parts[2].trimmingCharacters(in: .whitespacesAndNewlines) == "1"
                    files.append(RemoteFile(name: parts[0], size: size, isDir: isDir))
                }
                files.sort {
                    if $0.isDir != $1.isDir { return $0.isDir && !$1.isDir }
                    return $0.name.localizedCompare($1.name) == .orderedAscending
                }
            }
            DispatchQueue.main.async {
                self.viewingDestDir = false
                if code != 0 {
                    self.destDirEntries = []
                    let msg = out.split(separator: "\n").last.map(String.init) ?? "退出码 \(code)"
                    self.destDirStatus = "看不了这个目录（\(dir)）：\(msg)。目录可能还不存在，发送一次后会自动建；或确认手机亮屏、已解锁再试。"
                    self.destDirStatusIsError = true
                    self.log("查看目录失败：\(dir)（\(msg)）", kind: .error)
                    return
                }
                self.destDirEntries = files
                if files.isEmpty {
                    self.destDirStatus = "目录 \(dir) 是空的（发送后文件会出现在这里）"
                    self.destDirStatusIsError = false
                    self.log("目录为空：\(dir)", kind: .info)
                } else {
                    self.destDirStatus = "目录 \(dir)：共 \(files.count) 项"
                    self.destDirStatusIsError = false
                    self.log("目录 \(dir)（\(files.count) 项）", kind: .ok)
                    for it in files.prefix(40) { self.log("  \(it.name)\(it.isDir ? "/" : "")") }
                    if files.count > 40 { self.log("  …还有 \(files.count - 40) 项") }
                }
            }
        }
    }

    // MARK: 手机文件浏览 / 提取 / 删除（v2.3.3）
    /// 通用 helper 调用：Process 参数数组，无 shell，中文文件名不乱码。
    /// 返回 (stdout+stderr 合并文本, 退出码)。
    private func runHelper(_ helper: String, args: [String]) -> (String, Int32) {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: helper)
        p.arguments = args
        let pipe = Pipe()
        p.standardOutput = pipe
        p.standardError = pipe
        do { try p.run() } catch { return ("启动失败：\(error.localizedDescription)", -1) }
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        p.waitUntilExit()
        return (String(data: data, encoding: .utf8) ?? "", p.terminationStatus)
    }

    func browseRemotePath(for file: RemoteFile) -> String {
        let dir = browseDir()
        if dir.hasSuffix("/") { return dir + file.name }
        return dir + "/" + file.name
    }

    /// 列出当前浏览范围的目录（afcls）。浏览范围独立于步骤 2，可切到
    /// 任意已开启文件共享的 App；未开启共享的 App 不在列表里。
    /// v2.3.4：前置步骤缺失时不再只写隐藏日志就返回，而是先自动跑缺失的
    /// 步骤（扫 App / 读 LC 客体），跑完再列目录；仍缺失才在卡片内红字说明。
    /// afterPrereq=true 表示已跑过一轮前置步骤，别再循环跑。
    func browseDirectory(afterPrereq: Bool = false, completion: ((Bool) -> Void)? = nil) {
        guard let udid = selectedUDID else {
            setBrowseStatus("请先在左侧选择 iPhone（插线或同一 Wi-Fi，解锁并信任）", isError: true)
            return
        }
        switch browseScope {
        case .appDocuments, .appContainer:
            if browseAppID == nil {
                if sharedApps.isEmpty {
                    if scanningApps {
                        setBrowseStatus("正在扫描手机里的 App，请稍候再点刷新", isError: false)
                        return
                    }
                    if afterPrereq {
                        setBrowseStatus("没有可共享的 App：扫描后仍是空的，请确认手机已解锁、App 已装好，再点刷新重试", isError: true)
                        return
                    }
                    setBrowseStatus("正在扫描手机里的 App…", isError: false)
                    scanApps { self.browseDirectory(afterPrereq: true) }
                    return
                }
                if onlyAppsWithFiles && checkingAppFiles {
                    setBrowseStatus("正在检查 App 文件… \(appCheckDone)/\(appCheckTotal)，稍候再点刷新", isError: false)
                    return
                }
                browseAppID = filteredSharedApps.first?.bundleID
                if browseAppID == nil {
                    setBrowseStatus("过滤后没有有文件的 App，关掉“只看有文件的 App”可看全部", isError: true)
                    return
                }
            }
        case .liveContainer:
            if lcHostID == nil || lcGuests.isEmpty || browseGuestUUID == nil {
                if readingLC || scanningApps {
                    setBrowseStatus("正在读取 LiveContainer 客体，请稍候再点刷新", isError: false)
                    return
                }
                if afterPrereq {
                    setBrowseStatus("还是没读到 LiveContainer 客体：请确认手机里装了 LiveContainer、已导入游戏，手机亮屏解锁后点刷新重试", isError: true)
                    return
                }
                setBrowseStatus("正在读取 LiveContainer 客体…", isError: false)
                ensureLCPrereq { self.browseDirectory(afterPrereq: true) }
                return
            }
        case .media: break
        }
        guard !browsing else { return }
        browsing = true
        let targetArg = browseTargetArg()
        let dir = browseDir()
        let label = browseLabel()
        let netFlag = helperNetworkFlag
        let wifiSuffix = useNetwork ? "（Wi-Fi）" : ""
        setBrowseStatus("正在浏览手机：\(label)\(wifiSuffix)…", isError: false)
        DispatchQueue.global(qos: .userInitiated).async {
            let afcls = bundledHelper("afcls")
            var args = [udid]
            if let f = netFlag { args.append(f) }
            args += [targetArg, dir]
            let (out, code) = self.runHelper(afcls, args: args)
            var files: [RemoteFile] = []
            if code == 0 {
                for line in out.split(separator: "\n") {
                    let parts = line.split(separator: "\t", maxSplits: 2).map(String.init)
                    guard parts.count == 3 else { continue }
                    let size = Int64(parts[1].trimmingCharacters(in: .whitespacesAndNewlines)) ?? 0
                    let isDir = parts[2].trimmingCharacters(in: .whitespacesAndNewlines) == "1"
                    files.append(RemoteFile(name: parts[0], size: size, isDir: isDir))
                }
                // 文件夹在前，文件在后，各按名字排序
                files.sort {
                    if $0.isDir != $1.isDir { return $0.isDir && !$1.isDir }
                    return $0.name.localizedCompare($1.name) == .orderedAscending
                }
            }
            DispatchQueue.main.async {
                self.browsing = false
                self.browsedOnce = true
                if code != 0 {
                    self.remoteFiles = []
                    self.clearBrowseSelection()
                    let msg = out.split(separator: "\n").last.map(String.init) ?? "退出码 \(code)"
                    self.setBrowseStatus("浏览失败：\(msg)，请确认手机亮屏、已解锁，再点刷新重试", isError: true)
                    completion?(false)
                    return
                }
                self.remoteFiles = files
                self.pruneBrowseSelection() // v2.3.10：刷新后只留现存项的选择
                if files.isEmpty {
                    self.setBrowseStatus(nil)
                    self.log("目录为空：\(label)", kind: .info)
                } else {
                    self.setBrowseStatus(nil)
                    self.log("已列出 \(files.count) 项：\(label)", kind: .ok)
                }
                completion?(true)
            }
        }
    }

    /// 提取一个文件到 Mac（afcget）。保存面板在主线程弹出，默认 ~/Downloads、原文件名。
    func extractFile(_ file: RemoteFile) {
        guard let udid = selectedUDID else {
            setBrowseStatus("请先在左侧选择 iPhone（插线或同一 Wi-Fi，解锁并信任）", isError: true)
            return
        }
        guard !file.isDir else {
            // v2.3.5：文件夹整包导出（afcgetdir），不再禁用
            extractFolder(file)
            return
        }
        guard extractingFile == nil, !batchBusy else { return }
        let panel = NSSavePanel()
        panel.directoryURL = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Downloads")
        panel.nameFieldStringValue = file.name
        panel.canCreateDirectories = true
        panel.title = "提取到 Mac"
        guard panel.runModal() == .OK, let destURL = panel.url else { return }
        let remote = browseRemotePath(for: file)
        let targetArg = browseTargetArg()
        let netFlag = helperNetworkFlag
        let localPath = destURL.path
        let total = file.size
        extractingFile = file.name
        progressVisible = true
        progress = 0
        log("正在提取：\(file.name)（\(formatBytes(total))）→ \(localPath)\(useNetwork ? "（Wi-Fi）" : "")…")
        DispatchQueue.global(qos: .userInitiated).async {
            let afcget = bundledHelper("afcget")
            var args = [udid]
            if let f = netFlag { args.append(f) }
            args.append("--resume") // v2.3.5：提取断点续传默认开
            args += [targetArg, remote, localPath]
            let p = Process()
            p.executableURL = URL(fileURLWithPath: afcget)
            p.arguments = args
            let pipe = Pipe()
            p.standardOutput = pipe
            p.standardError = pipe
            var output = ""
            var sawDone = false
            var resumeLogged = false
            let handle = pipe.fileHandleForReading
            handle.readabilityHandler = { h in
                let data = h.availableData
                guard !data.isEmpty, let chunk = String(data: data, encoding: .utf8) else { return }
                output += chunk
                for line in chunk.split(separator: "\n") {
                    let parts = line.split(separator: " ")
                    if parts.count == 3 && parts[0] == "PROGRESS",
                       let got = Int64(parts[1]), let tot = Int64(parts[2]), tot > 0 {
                        DispatchQueue.main.async { self.progress = min(max(Double(got) / Double(tot), 0), 1) }
                    }
                    if parts.count == 3 && parts[0] == "RESUME",
                       let off = Int64(parts[1]), let tot = Int64(parts[2]), tot > 0, !resumeLogged {
                        resumeLogged = true
                        DispatchQueue.main.async {
                            self.progress = min(max(Double(off) / Double(tot), 0), 1)
                            self.log("检测到本地已有部分文件：已下 \(formatBytes(off)) / \(formatBytes(tot))，断点续传…", kind: .info)
                        }
                    }
                    if line.hasPrefix("RESUMED-COMPLETE") && !resumeLogged {
                        resumeLogged = true
                        DispatchQueue.main.async { self.log("本地已有完整文件，无需重下", kind: .ok) }
                    }
                    if line.hasPrefix("DONE") { sawDone = true }
                }
            }
            do { try p.run() } catch {
                DispatchQueue.main.async {
                    self.extractingFile = nil
                    self.progressVisible = false
                    self.log("启动提取组件失败：\(error.localizedDescription)", kind: .error)
                }
                return
            }
            p.waitUntilExit()
            handle.readabilityHandler = nil
            let rest = handle.readDataToEndOfFile()
            if let tail = String(data: rest, encoding: .utf8), !tail.isEmpty { output += tail }
            let ok = p.terminationStatus == 0 && sawDone
            let localSize = (try? FileManager.default.attributesOfItem(atPath: localPath)[.size] as? Int64) ?? -1
            DispatchQueue.main.async {
                self.extractingFile = nil
                self.progressVisible = false
                self.progress = ok ? 1 : self.progress
                if ok && (total <= 0 || localSize == total) {
                    self.setBrowseStatus(nil)
                    self.log("已提取到 Mac：\(localPath)（\(formatBytes(localSize))）", kind: .ok)
                    self.showToast("已提取：\(file.name)")
                } else if ok {
                    self.setBrowseStatus("提取完成但大小不符：本地 \(formatBytes(localSize))，手机 \(formatBytes(total))，请核对文件", isError: true)
                } else {
                    let msg = output.split(separator: "\n").last.map(String.init) ?? "退出码 \(p.terminationStatus)"
                    self.setBrowseStatus("提取失败：\(msg)，请确认手机亮屏、已解锁，再试一次", isError: true)
                }
            }
        }
    }

    /// 整文件夹导出（v2.3.5，afcgetdir）：先 --probe 统计，再确认框 + 选保存位置，最后导出。
    /// 中断后可再点一次，已下完的文件按大小跳过、不会重下（文件夹删除本版不做）。
    func extractFolder(_ file: RemoteFile) {
        guard let udid = selectedUDID else {
            setBrowseStatus("请先在左侧选择 iPhone（插线或同一 Wi-Fi，解锁并信任）", isError: true)
            return
        }
        guard file.isDir else { return }
        guard extractingFile == nil, !batchBusy else { return }
        let remote = browseRemotePath(for: file)
        let targetArg = browseTargetArg()
        let netFlag = helperNetworkFlag
        extractingFile = file.name
        setBrowseStatus("正在统计文件夹“\(file.name)”…", isError: false)
        DispatchQueue.global(qos: .userInitiated).async {
            let afcgetdir = bundledHelper("afcgetdir")
            var probeArgs = [udid]
            if let f = netFlag { probeArgs.append(f) }
            probeArgs += [targetArg, remote, FileManager.default.temporaryDirectory.path, "--probe"]
            let (probeOut, probeCode) = self.runHelper(afcgetdir, args: probeArgs)
            var totalFiles: Int64 = 0
            var totalBytes: Int64 = 0
            for line in probeOut.split(separator: "\n") {
                let parts = line.split(separator: " ")
                if parts.count == 3 && parts[0] == "TOTAL",
                   let n = Int64(parts[1]), let b = Int64(parts[2]) {
                    totalFiles = n
                    totalBytes = b
                }
            }
            guard probeCode == 0 else {
                let msg = probeOut.split(separator: "\n").last.map(String.init) ?? "退出码 \(probeCode)"
                DispatchQueue.main.async {
                    self.extractingFile = nil
                    self.setBrowseStatus("统计文件夹失败：\(msg)，请确认手机亮屏、已解锁，再试一次", isError: true)
                }
                return
            }
            guard totalFiles > 0 else {
                DispatchQueue.main.async {
                    self.extractingFile = nil
                    self.setBrowseStatus("文件夹“\(file.name)”是空的，没有可导出的文件", isError: true)
                }
                return
            }
            DispatchQueue.main.async {
                let alert = NSAlert()
                alert.messageText = "导出文件夹“\(file.name)”？"
                alert.informativeText = "共 \(totalFiles) 个文件，约 \(formatBytes(totalBytes))，将保存到你选的文件夹里（原名 \(file.name)）。大文件夹传得慢，中断后可再点一次续传，已下完的文件不会重下。"
                alert.alertStyle = .informational
                alert.addButton(withTitle: "导出")
                alert.addButton(withTitle: "取消")
                guard alert.runModal() == .alertFirstButtonReturn else {
                    self.extractingFile = nil
                    return
                }
                let panel = NSOpenPanel()
                panel.canChooseDirectories = true
                panel.canChooseFiles = false
                panel.canCreateDirectories = true
                panel.prompt = "选择保存位置"
                panel.directoryURL = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Downloads")
                guard panel.runModal() == .OK, let parentURL = panel.url else {
                    self.extractingFile = nil
                    return
                }
                let destDir = parentURL.appendingPathComponent(file.name).path
                self.progressVisible = true
                self.progress = 0
                self.log("正在导出文件夹：\(file.name)（\(totalFiles) 个文件，\(formatBytes(totalBytes))）→ \(destDir)\(self.useNetwork ? "（Wi-Fi）" : "")…")
                DispatchQueue.global(qos: .userInitiated).async {
                    var args = [udid]
                    if let f = netFlag { args.append(f) }
                    args += [targetArg, remote, destDir]
                    let p = Process()
                    p.executableURL = URL(fileURLWithPath: afcgetdir)
                    p.arguments = args
                    let pipe = Pipe()
                    p.standardOutput = pipe
                    p.standardError = pipe
                    var output = ""
                    var sawDone = false
                    var doneDownloaded: Int64 = 0
                    var doneSkipped: Int64 = 0
                    let handle = pipe.fileHandleForReading
                    handle.readabilityHandler = { h in
                        let data = h.availableData
                        guard !data.isEmpty, let chunk = String(data: data, encoding: .utf8) else { return }
                        output += chunk
                        for line in chunk.split(separator: "\n") {
                            let parts = line.split(separator: " ")
                            if parts.count == 3 && parts[0] == "PROGRESS",
                               let got = Int64(parts[1]), let tot = Int64(parts[2]), tot > 0 {
                                DispatchQueue.main.async { self.progress = min(max(Double(got) / Double(tot), 0), 1) }
                            }
                            if parts.count == 4 && parts[0] == "DONE",
                               let d = Int64(parts[1]), let s = Int64(parts[2]) {
                                sawDone = true
                                doneDownloaded = d
                                doneSkipped = s
                            }
                        }
                    }
                    do { try p.run() } catch {
                        DispatchQueue.main.async {
                            self.extractingFile = nil
                            self.progressVisible = false
                            self.setBrowseStatus("启动导出组件失败：\(error.localizedDescription)", isError: true)
                        }
                        return
                    }
                    p.waitUntilExit()
                    handle.readabilityHandler = nil
                    let rest = handle.readDataToEndOfFile()
                    if let tail = String(data: rest, encoding: .utf8), !tail.isEmpty { output += tail }
                    let ok = p.terminationStatus == 0 && sawDone
                    DispatchQueue.main.async {
                        self.extractingFile = nil
                        self.progressVisible = false
                        self.progress = ok ? 1 : self.progress
                        if ok {
                            self.setBrowseStatus(nil)
                            self.log("已导出文件夹：\(destDir)（新下 \(doneDownloaded) 个，跳过已完整 \(doneSkipped) 个，共 \(formatBytes(totalBytes))）", kind: .ok)
                            self.showToast("已导出：\(file.name)")
                        } else {
                            let msg = output.split(separator: "\n").last.map(String.init) ?? "退出码 \(p.terminationStatus)"
                            self.setBrowseStatus("导出失败：\(msg)。已下完的文件已保留在 \(destDir)，再点一次提取会跳过它们、从断点继续", isError: true)
                        }
                    }
                }
            }
        }
    }

    // MARK: 手机文件管理（v2.3.6：新建文件夹 / 改名 / 删除文件夹）
    @Published var managingFile: String? = nil

    private func validRemoteName(_ name: String) -> String? {
        let n = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if n.isEmpty { return "名字不能为空" }
        if n.contains("/") { return "名字里不能有 /" }
        if n == "." || n == ".." { return "这个名字不能用" }
        return nil
    }
    private func joinRemote(_ dir: String, _ name: String) -> String {
        if dir.hasSuffix("/") { return dir + name }
        return dir + "/" + name
    }
    private func promptName(title: String, message: String, initial: String, confirm: String) -> String? {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = message
        alert.alertStyle = .informational
        let field = NSTextField(frame: NSRect(x: 0, y: 0, width: 260, height: 24))
        field.stringValue = initial
        alert.accessoryView = field
        alert.addButton(withTitle: confirm)
        alert.addButton(withTitle: "取消")
        alert.window.initialFirstResponder = field
        guard alert.runModal() == .alertFirstButtonReturn else { return nil }
        return field.stringValue
    }

    /// 在当前浏览目录新建文件夹（afcmkdir），结果显示在卡片内，建完刷新。
    func createFolder() {
        guard let udid = selectedUDID else {
            setBrowseStatus("请先在左侧选择 iPhone（插线或同一 Wi-Fi，解锁并信任）", isError: true)
            return
        }
        guard managingFile == nil, !batchBusy else { return }
        guard let raw = promptName(title: "新建文件夹", message: "在“\(browseLabel())”里创建：", initial: "未命名文件夹", confirm: "创建") else { return }
        if let err = validRemoteName(raw) {
            setBrowseStatus("建不了：\(err)", isError: true)
            return
        }
        let name = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if remoteFiles.contains(where: { $0.name == name }) {
            setBrowseStatus("建不了：已有同名文件或文件夹“\(name)”", isError: true)
            return
        }
        let remote = joinRemote(browseDir(), name)
        let targetArg = browseTargetArg()
        let netFlag = helperNetworkFlag
        managingFile = name
        setBrowseStatus("正在创建文件夹“\(name)”…", isError: false)
        DispatchQueue.global(qos: .userInitiated).async {
            var args = [udid]
            if let f = netFlag { args.append(f) }
            args += [targetArg, remote]
            let (out, code) = self.runHelper(bundledHelper("afcmkdir"), args: args)
            DispatchQueue.main.async {
                self.managingFile = nil
                if code == 0 {
                    self.log("已创建文件夹：\(remote)", kind: .ok)
                    self.showToast("已创建：\(name)")
                    self.browseDirectory()
                } else {
                    let msg = out.split(separator: "\n").last.map(String.init) ?? "退出码 \(code)"
                    self.setBrowseStatus("创建文件夹失败：\(msg)", isError: true)
                }
            }
        }
    }

    /// 改名（afcmv / afc_rename_path），同目录内改，撞名报错不覆盖，改完刷新。
    func renameRemoteFile(_ file: RemoteFile) {
        guard let udid = selectedUDID else {
            setBrowseStatus("请先在左侧选择 iPhone（插线或同一 Wi-Fi，解锁并信任）", isError: true)
            return
        }
        guard managingFile == nil, !batchBusy else { return }
        guard let raw = promptName(title: "改名", message: "把“\(file.name)”改成：", initial: file.name, confirm: "改名") else { return }
        if let err = validRemoteName(raw) {
            setBrowseStatus("改不了：\(err)", isError: true)
            return
        }
        let name = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if name == file.name { return }
        if remoteFiles.contains(where: { $0.name == name }) {
            setBrowseStatus("改不了：已有同名文件或文件夹“\(name)”，不会覆盖", isError: true)
            return
        }
        let from = browseRemotePath(for: file)
        let to = joinRemote(browseDir(), name)
        let targetArg = browseTargetArg()
        let netFlag = helperNetworkFlag
        managingFile = file.name
        setBrowseStatus("正在改名：“\(file.name)” → “\(name)”…", isError: false)
        DispatchQueue.global(qos: .userInitiated).async {
            var args = [udid]
            if let f = netFlag { args.append(f) }
            args += [targetArg, from, to]
            let (out, code) = self.runHelper(bundledHelper("afcmv"), args: args)
            DispatchQueue.main.async {
                self.managingFile = nil
                if code == 0 {
                    self.log("已改名：\(from) → \(to)", kind: .ok)
                    self.showToast("已改名：\(name)")
                    self.browseDirectory()
                } else {
                    let msg = out.split(separator: "\n").last.map(String.init) ?? "退出码 \(code)"
                    self.setBrowseStatus("改名失败：\(msg)", isError: true)
                }
            }
        }
    }

    /// 删除（afcrm）：文件直接删；文件夹先统计项数、确认后递归删整树。
    func deleteRemoteFile(_ file: RemoteFile) {
        guard let udid = selectedUDID else {
            setBrowseStatus("请先在左侧选择 iPhone（插线或同一 Wi-Fi，解锁并信任）", isError: true)
            return
        }
        guard deletingFile == nil, managingFile == nil, !batchBusy else { return }
        let remote = browseRemotePath(for: file)
        let targetArg = browseTargetArg()
        let netFlag = helperNetworkFlag
        if file.isDir {
            // 先用 afcgetdir --probe 数一下里面有多少项，确认框里写明
            managingFile = file.name
            setBrowseStatus("正在统计文件夹“\(file.name)”…", isError: false)
            DispatchQueue.global(qos: .userInitiated).async {
                var probeArgs = [udid]
                if let f = netFlag { probeArgs.append(f) }
                probeArgs += [targetArg, remote, FileManager.default.temporaryDirectory.path, "--probe"]
                let (probeOut, probeCode) = self.runHelper(bundledHelper("afcgetdir"), args: probeArgs)
                var count: Int64 = -1
                var bytes: Int64 = 0
                for line in probeOut.split(separator: "\n") {
                    let parts = line.split(separator: " ")
                    if parts.count == 3 && parts[0] == "TOTAL",
                       let n = Int64(parts[1]), let b = Int64(parts[2]) { count = n; bytes = b }
                }
                DispatchQueue.main.async {
                    self.managingFile = nil
                    self.setBrowseStatus(nil)
                    let alert = NSAlert()
                    alert.messageText = "确定删除文件夹“\(file.name)”吗？"
                    alert.informativeText = (probeCode == 0 && count >= 0)
                        ? "将从手机的 \(self.browseLabel()) 里永久删除这个文件夹和里面全部内容（共 \(count) 个文件，约 \(formatBytes(bytes))），此操作无法恢复。"
                        : "将从手机的 \(self.browseLabel()) 里永久删除这个文件夹和里面全部内容，此操作无法恢复。"
                    alert.alertStyle = .warning
                    alert.addButton(withTitle: "删除整个文件夹")
                    alert.addButton(withTitle: "取消")
                    guard alert.runModal() == .alertFirstButtonReturn else { return }
                    self.deletingFile = file.name
                    self.log("正在删除文件夹：\(file.name)（整树）…")
                    DispatchQueue.global(qos: .userInitiated).async {
                        var args = [udid]
                        if let f = netFlag { args.append(f) }
                        args.append("--recursive")
                        args += [targetArg, remote]
                        let (out, code) = self.runHelper(bundledHelper("afcrm"), args: args)
                        var delFiles: Int64 = 0
                        var delDirs: Int64 = 0
                        for line in out.split(separator: "\n") {
                            let parts = line.split(separator: " ")
                            if parts.count >= 3 && parts[0] == "DELETED-RECURSIVE",
                               let a = Int64(parts[1]), let b = Int64(parts[2]) { delFiles = a; delDirs = b }
                        }
                        DispatchQueue.main.async {
                            self.deletingFile = nil
                            if code == 0 {
                                self.setBrowseStatus(nil)
                                self.log("已删除文件夹：\(file.name)（\(delFiles) 个文件、\(delDirs) 个文件夹）", kind: .ok)
                                self.showToast("已删除文件夹：\(file.name)")
                                self.browseDirectory()
                            } else {
                                let msg = out.split(separator: "\n").last.map(String.init) ?? "退出码 \(code)"
                                self.setBrowseStatus("删除文件夹失败：\(msg)，请确认手机亮屏、已解锁，再试一次", isError: true)
                            }
                        }
                    }
                }
            }
            return
        }
        let alert = NSAlert()
        alert.messageText = "确定删除“\(file.name)”吗？"
        alert.informativeText = "将从手机的 \(browseLabel()) 里永久删除，此操作无法恢复。"
        alert.alertStyle = .warning
        alert.addButton(withTitle: "删除")
        alert.addButton(withTitle: "取消")
        guard alert.runModal() == .alertFirstButtonReturn else { return }
        deletingFile = file.name
        log("正在删除手机文件：\(file.name)…")
        DispatchQueue.global(qos: .userInitiated).async {
            var args = [udid]
            if let f = netFlag { args.append(f) }
            args += [targetArg, remote]
            let (out, code) = self.runHelper(bundledHelper("afcrm"), args: args)
            DispatchQueue.main.async {
                self.deletingFile = nil
                if code == 0 {
                    self.setBrowseStatus(nil)
                    self.log("已删除：\(file.name)", kind: .ok)
                    self.showToast("已删除：\(file.name)")
                    self.browseDirectory()
                } else {
                    let msg = out.split(separator: "\n").last.map(String.init) ?? "退出码 \(code)"
                    self.setBrowseStatus("删除失败：\(msg)，请确认手机亮屏、已解锁，再试一次", isError: true)
                }
            }
        }
    }

    // MARK: 手机文件多选批量操作（v2.3.10：批量提取 / 批量删除）
    /// 流式跑 helper 并报当前项内进度（0~1，解析 PROGRESS 行）；
    /// 返回 (合并输出, 退出码, 是否见到 DONE 行)。
    private func runHelperStreaming(_ helper: String, args: [String],
                                    onFraction: ((Double) -> Void)? = nil) -> (String, Int32, Bool) {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: helper)
        p.arguments = args
        let pipe = Pipe()
        p.standardOutput = pipe
        p.standardError = pipe
        var output = ""
        var sawDone = false
        let handle = pipe.fileHandleForReading
        handle.readabilityHandler = { h in
            let data = h.availableData
            guard !data.isEmpty, let chunk = String(data: data, encoding: .utf8) else { return }
            output += chunk
            for line in chunk.split(separator: "\n") {
                let parts = line.split(separator: " ")
                if parts.count == 3 && parts[0] == "PROGRESS",
                   let got = Int64(parts[1]), let tot = Int64(parts[2]), tot > 0 {
                    onFraction?(min(max(Double(got) / Double(tot), 0), 1))
                }
                if line.hasPrefix("DONE") { sawDone = true }
            }
        }
        do { try p.run() } catch {
            handle.readabilityHandler = nil
            return ("启动失败：\(error.localizedDescription)", -1, false)
        }
        p.waitUntilExit()
        handle.readabilityHandler = nil
        let rest = handle.readDataToEndOfFile()
        if let tail = String(data: rest, encoding: .utf8), !tail.isEmpty {
            output += tail
            if tail.contains("\nDONE") || tail.hasPrefix("DONE") { sawDone = true }
        }
        return (output, p.terminationStatus, sawDone)
    }

    /// 批量提取所选：只问一次 Mac 保存位置，逐项提取到该文件夹下
    /// （文件 afcget --resume，文件夹 afcgetdir 整树、原名保留），
    /// 单项失败不中断其余，结束在卡片内报成功/失败汇总。
    func extractSelectedRemoteFiles() {
        guard let udid = selectedUDID else {
            setBrowseStatus("请先在左侧选择 iPhone（插线或同一 Wi-Fi，解锁并信任）", isError: true)
            return
        }
        guard !browseBusy else { return }
        let items = selectedRemoteFiles
        guard !items.isEmpty else { return }
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.canCreateDirectories = true
        panel.prompt = "提取到这里"
        panel.title = "提取所选 \(items.count) 项到 Mac"
        panel.directoryURL = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Downloads")
        guard panel.runModal() == .OK, let destParent = panel.url else { return }
        // 快照当前目录/目标：批量进行中左侧切换目标也不影响本轮操作对象
        let dir = browseDir()
        let targetArg = browseTargetArg()
        let netFlag = helperNetworkFlag
        let destPath = destParent.path
        batchBusy = true
        progressVisible = true
        progress = 0
        log("批量提取 \(items.count) 项 → \(destPath)\(useNetwork ? "（Wi-Fi）" : "")…")
        DispatchQueue.global(qos: .userInitiated).async {
            var okCount = 0
            var failures: [String] = []
            for (i, item) in items.enumerated() {
                DispatchQueue.main.async {
                    self.browseStatus = "正在提取所选 \(i + 1)/\(items.count)：\(item.name)…"
                    self.browseStatusIsError = false
                    self.progress = Double(i) / Double(items.count)
                }
                let remote = self.joinRemote(dir, item.name)
                let localPath = destParent.appendingPathComponent(item.name).path
                var args = [udid]
                if let f = netFlag { args.append(f) }
                let helper: String
                if item.isDir {
                    helper = bundledHelper("afcgetdir")
                    args += [targetArg, remote, localPath]
                } else {
                    helper = bundledHelper("afcget")
                    args.append("--resume") // 续传/跳过规则同单项提取
                    args += [targetArg, remote, localPath]
                }
                let (out, code, sawDone) = self.runHelperStreaming(helper, args: args) { frac in
                    DispatchQueue.main.async {
                        self.progress = (Double(i) + frac) / Double(items.count)
                    }
                }
                var ok = code == 0 && sawDone
                if ok && !item.isDir && item.size > 0 {
                    let localSize = (try? FileManager.default.attributesOfItem(atPath: localPath)[.size] as? Int64) ?? -1
                    if localSize != item.size { ok = false }
                }
                if ok {
                    okCount += 1
                } else {
                    let msg = out.split(separator: "\n").last.map(String.init) ?? "退出码 \(code)"
                    failures.append("\(item.name)（\(msg)）")
                    DispatchQueue.main.async { self.log("批量提取失败：\(item.name)（\(msg)）", kind: .error) }
                }
            }
            DispatchQueue.main.async {
                self.batchBusy = false
                self.progressVisible = false
                self.progress = failures.isEmpty ? 1 : self.progress
                if failures.isEmpty {
                    self.setBrowseStatus("批量提取完成：成功 \(okCount) 项 → \(destPath)", isError: false)
                    self.showToast("已提取所选 \(okCount) 项")
                } else {
                    self.setBrowseStatus("批量提取完成：成功 \(okCount) 项，失败 \(failures.count) 项：\(failures.joined(separator: "；"))。已下完的保留在 \(destPath)，再提取会跳过/续传", isError: true)
                }
            }
        }
    }

    /// 批量删除所选：一次确认（项数+名字+文件夹连内容），逐项删除
    /// （文件夹 afcrm --recursive），单项失败不中断其余；删完清选择、
    /// 刷新列表，汇总显示在卡片内。
    func deleteSelectedRemoteFiles() {
        guard let udid = selectedUDID else {
            setBrowseStatus("请先在左侧选择 iPhone（插线或同一 Wi-Fi，解锁并信任）", isError: true)
            return
        }
        guard !browseBusy else { return }
        let items = selectedRemoteFiles
        guard !items.isEmpty else { return }
        let dir = browseDir()
        let targetArg = browseTargetArg()
        let netFlag = helperNetworkFlag
        let label = browseLabel()
        let folderCount = items.filter { $0.isDir }.count
        let fileBytes = items.filter { !$0.isDir }.reduce(Int64(0)) { $0 + $1.size }
        let names = items.prefix(5).map { $0.name }.joined(separator: "、")
            + (items.count > 5 ? " 等 \(items.count) 项" : "")
        let alert = NSAlert()
        alert.messageText = "确定删除所选 \(items.count) 项吗？"
        var info = "将从手机的 \(label) 里永久删除：\(names)。"
        if folderCount > 0 {
            info += "其中 \(folderCount) 个文件夹会连同里面全部内容一起删除。"
        }
        if fileBytes > 0 {
            info += "文件共约 \(formatBytes(fileBytes))（不含文件夹内）。"
        }
        info += "此操作无法恢复。"
        alert.informativeText = info
        alert.alertStyle = .warning
        alert.addButton(withTitle: "删除所选")
        alert.addButton(withTitle: "取消")
        guard alert.runModal() == .alertFirstButtonReturn else { return }
        batchBusy = true
        progressVisible = true
        progress = 0
        log("批量删除 \(items.count) 项：\(names)…")
        DispatchQueue.global(qos: .userInitiated).async {
            var okCount = 0
            var failures: [String] = []
            for (i, item) in items.enumerated() {
                DispatchQueue.main.async {
                    self.browseStatus = "正在删除所选 \(i + 1)/\(items.count)：\(item.name)…"
                    self.browseStatusIsError = false
                    self.progress = Double(i + 1) / Double(items.count)
                }
                var args = [udid]
                if let f = netFlag { args.append(f) }
                if item.isDir { args.append("--recursive") }
                args += [targetArg, self.joinRemote(dir, item.name)]
                let (out, code) = self.runHelper(bundledHelper("afcrm"), args: args)
                if code == 0 {
                    okCount += 1
                } else {
                    let msg = out.split(separator: "\n").last.map(String.init) ?? "退出码 \(code)"
                    failures.append("\(item.name)（\(msg)）")
                    DispatchQueue.main.async { self.log("批量删除失败：\(item.name)（\(msg)）", kind: .error) }
                }
            }
            DispatchQueue.main.async {
                self.batchBusy = false
                self.progressVisible = false
                self.clearBrowseSelection()
                let summary = failures.isEmpty
                    ? "批量删除完成：已删除 \(okCount) 项"
                    : "批量删除完成：成功 \(okCount) 项，失败 \(failures.count) 项：\(failures.joined(separator: "；"))"
                // 先刷新列表，汇总在刷新后显示，不被浏览状态盖掉
                self.browseDirectory { refreshed in
                    self.setBrowseStatus(refreshed ? summary : summary + "（列表刷新失败，点刷新重试）",
                                         isError: !failures.isEmpty || !refreshed)
                    if failures.isEmpty { self.showToast("已删除所选 \(okCount) 项") }
                }
            }
        }
    }

    // MARK: 发送
    func addFiles(_ urls: [URL]) {
        var added = 0
        var notes: [String] = []
        for url in urls {
            let path = url.standardizedFileURL.path
            if let i = files.firstIndex(where: { $0.url.standardizedFileURL.path == path }) {
                // v2.3.9：已在队列。已发送且没改过 → 不重复入队、不重复发送；
                // 已发送但改过（大小/mtime 变）→ 原地变回待发送；
                // 待发送/失败/发送中 → 本来就在队列里，不重复加。
                if files[i].state == .sent {
                    if files[i].matchesSentFingerprint() {
                        notes.append("已发送过，未重复加入：\(files[i].name)")
                    } else {
                        files[i].refreshStats()
                        files[i].state = .pending
                        files[i].sentSize = nil
                        files[i].sentModifiedAt = nil
                        files[i].sentDirFileCount = nil
                        added += 1
                        notes.append("文件已修改，重新待发送：\(files[i].name)")
                    }
                } else {
                    notes.append("已在队列中：\(files[i].name)")
                }
                continue
            }
            var q = QueuedFile(url: url)
            q.refreshStats()  // 文件夹认出并统计文件数/总大小/最新 mtime
            files.append(q)
            added += 1
        }
        queueNote = notes.isEmpty ? nil : notes.joined(separator: "；")
        for n in notes { log(n) }
        if added > 0 {
            log("已加入 \(added) 项（待发送 \(pendingFiles.count) 项 · \(formatBytes(pendingBytes))\(sentCount > 0 ? "，已发送 \(sentCount) 项不会重复发送" : "")）")
        }
    }

    /// v2.3.9：一键清理整个队列（只清列表，不删 Mac/手机上的任何文件）
    func clearQueue() {
        guard !sending, !files.isEmpty else { return }
        let n = files.count
        files = []
        queueNote = nil
        log("已一键清理队列（\(n) 项）")
    }

    /// v2.3.9：只清掉已发送项，待发送/失败的保留
    func clearSent() {
        guard !sending, sentCount > 0 else { return }
        let n = sentCount
        files.removeAll { $0.state == .sent }
        if files.isEmpty { queueNote = nil }
        log("已清除已发送项（\(n) 项），待发送 \(pendingFiles.count) 项保留")
    }

    func pickFiles() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = true
        panel.canChooseDirectories = true // v2.3.6：文件夹也能选，与文件可混选
        panel.canChooseFiles = true
        panel.prompt = "加入发送队列"
        panel.message = "选择要发送到手机的文件或文件夹（可多选，文件夹整包发送）"
        if panel.runModal() == .OK { addFiles(panel.urls) }
    }

    func send() {
        guard let udid = selectedUDID else { log("请先选择 iPhone", kind: .error); return }
        guard !sending else { return }
        // v2.3.9：只发送待发送+失败项；已发送的留在队列里作记录，永不重发
        let queue = pendingFiles
        guard !queue.isEmpty else {
            if files.isEmpty {
                log("请先选择要发送的文件", kind: .error)
            } else {
                queueNote = "队列里都已发送，不会重复发送；添加新文件或一键清理后再发"
                log("队列里 \(files.count) 项都已发送，不重复发送", kind: .ok)
            }
            return
        }
        let skippedSent = sentCount
        let targetArg = self.targetArg()
        let dest = self.destDir
        let netFlag = self.helperNetworkFlag  // 主线程先取（Wi-Fi 时为 --network/--network-only）
        let wifiSuffix = self.useNetwork ? "（Wi-Fi）" : ""
        sending = true
        progressVisible = true
        progress = 0
        queueNote = nil
        log("开始发送 \(queue.count) 项到 \(targetArg) → \(dest)\(wifiSuffix)\(skippedSent > 0 ? "（跳过已发送 \(skippedSent) 项，不重复发送）" : "")…")
        DispatchQueue.global(qos: .userInitiated).async {
            let afcput = bundledHelper("afcput")
            var okCount = 0
            var failCount = 0
            var sentBytes: Int64 = 0
            let total = queue.reduce(Int64(0)) { $0 + $1.size }  // 进度只算本轮发送集
            for (idx, file) in queue.enumerated() {
                let remote = self.remotePath(for: file)
                let kindText = file.isDirectory ? "文件夹，\(file.dirFileCount) 个文件，" : ""
                DispatchQueue.main.async {
                    if let i = self.files.firstIndex(where: { $0.id == file.id }) { self.files[i].state = .sending }
                    self.currentSendName = file.name
                    self.log("正在发送 \(idx + 1)/\(queue.count)：\(file.name)（\(kindText)\(formatBytes(file.size))）→ \(remote)")
                }
                // v2.3.6：文件夹走 afcputdir 整树发送，文件走 afcput；都带断点续传
                let (done, sent) = file.isDirectory
                    ? self.runAfcputDir(udid: udid, target: targetArg,
                                        local: file.url.path, remote: remote,
                                        baseSent: sentBytes, total: total, netFlag: netFlag)
                    : self.runAfcput(afcput: afcput, udid: udid, target: targetArg,
                                     local: file.url.path, remote: remote,
                                     baseSent: sentBytes, total: total, netFlag: netFlag)
                if done {
                    okCount += 1
                    sentBytes += file.size
                    DispatchQueue.main.async {
                        if let i = self.files.firstIndex(where: { $0.id == file.id }) {
                            self.files[i].markSent()  // 记指纹，之后永不重复发送
                        }
                        self.log("已发送：\(file.name)", kind: .ok)
                    }
                } else {
                    failCount += 1
                    sentBytes += sent
                    // v2.3.5：中断的文件留在队列、标“可续传”，再点发送从断点续传
                    DispatchQueue.main.async {
                        if let i = self.files.firstIndex(where: { $0.id == file.id }) {
                            self.files[i].state = .failed
                        }
                        self.log("发送失败：\(file.name)，已传部分保留在手机上，再点“发送”从断点续传（已完整的文件会跳过），不用重新选", kind: .error)
                    }
                }
                DispatchQueue.main.async { self.progress = total > 0 ? Double(sentBytes) / Double(total) : 0 }
            }
            DispatchQueue.main.async {
                self.sending = false
                self.currentSendName = ""
                self.progress = failCount == 0 ? 1 : self.progress
                if failCount == 0 {
                    self.log("发送完成：本轮 \(okCount) 项\(skippedSent > 0 ? "（已发送的 \(skippedSent) 项未重复发送）" : "")", kind: .ok)
                    self.showToast("发送完成 · \(okCount) 项")
                } else {
                    self.log("发送结束：成功 \(okCount) 项，失败 \(failCount) 项", kind: .error)
                    self.showToast("发送结束 · 成功 \(okCount) 项，失败 \(failCount) 项")
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    if !self.sending { self.progressVisible = false }
                }
            }
        }
    }

    /// 运行一次 afcput，解析 PROGRESS 行更新进度。返回 (成功, 本文件已发送字节)。
    private func runAfcput(afcput: String, udid: String, target: String, local: String, remote: String,
                           baseSent: Int64, total: Int64, netFlag: String? = nil) -> (Bool, Int64) {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: afcput)
        var args = [udid]
        if let f = netFlag { args.append(f) }
        args.append("--resume") // v2.3.5：断点续传默认开
        args += [target, local, remote]
        p.arguments = args
        let pipe = Pipe()
        p.standardOutput = pipe
        p.standardError = pipe
        var lastSent: Int64 = 0
        var sawDone = false
        var output = ""
        var resumeLogged = false
        let handle = pipe.fileHandleForReading
        handle.readabilityHandler = { h in
            let data = h.availableData
            guard !data.isEmpty, let chunk = String(data: data, encoding: .utf8) else { return }
            output += chunk
            for line in chunk.split(separator: "\n") {
                let parts = line.split(separator: " ")
                if parts.count == 3 && parts[0] == "PROGRESS",
                   let sent = Int64(parts[1]), let tot = Int64(parts[2]), tot > 0 {
                    lastSent = sent
                    let frac = total > 0 ? Double(baseSent + sent) / Double(total) : 0
                    DispatchQueue.main.async { self.progress = min(max(frac, 0), 1) }
                }
                // v2.3.5：断点续传状态行
                if parts.count == 3 && parts[0] == "RESUME",
                   let off = Int64(parts[1]), let tot = Int64(parts[2]), tot > 0, !resumeLogged {
                    resumeLogged = true
                    lastSent = off
                    let frac = total > 0 ? Double(baseSent + off) / Double(total) : 0
                    DispatchQueue.main.async {
                        self.progress = min(max(frac, 0), 1)
                        self.log("检测到未传完：已传 \(formatBytes(off)) / \(formatBytes(tot))，断点续传…", kind: .info)
                    }
                }
                if line.hasPrefix("RESUMED-COMPLETE") && !resumeLogged {
                    resumeLogged = true
                    DispatchQueue.main.async { self.log("远端已有完整文件，无需重传", kind: .ok) }
                }
                if line.hasPrefix("DONE") { sawDone = true }
            }
        }
        do { try p.run() } catch {
            DispatchQueue.main.async { self.log("启动上传组件失败：\(error.localizedDescription)", kind: .error) }
            return (false, 0)
        }
        p.waitUntilExit()
        handle.readabilityHandler = nil
        let rest = handle.readDataToEndOfFile()
        if let tail = String(data: rest, encoding: .utf8), !tail.isEmpty { output += tail }
        if p.terminationStatus != 0 {
            let msg = output.split(separator: "\n").last.map(String.init) ?? "退出码 \(p.terminationStatus)"
            DispatchQueue.main.async { self.log("afcput 失败：\(msg)", kind: .error) }
            return (false, lastSent)
        }
        return (sawDone || p.terminationStatus == 0, lastSent)
    }

    /// 运行一次 afcputdir（整文件夹发送，v2.3.6），解析 TOTAL/FILE/PROGRESS/DONE。
    /// 返回 (成功, 本文件夹已发送字节)。进度为绝对累计（含跳过/续传已有部分）。
    private func runAfcputDir(udid: String, target: String, local: String, remote: String,
                              baseSent: Int64, total: Int64, netFlag: String? = nil) -> (Bool, Int64) {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: bundledHelper("afcputdir"))
        var args = [udid]
        if let f = netFlag { args.append(f) }
        args.append("--resume")
        args += [target, local, remote]
        p.arguments = args
        let pipe = Pipe()
        p.standardOutput = pipe
        p.standardError = pipe
        var lastSent: Int64 = 0
        var sawDone = false
        var doneSent: Int64 = 0
        var doneSkipped: Int64 = 0
        var output = ""
        let handle = pipe.fileHandleForReading
        handle.readabilityHandler = { h in
            let data = h.availableData
            guard !data.isEmpty, let chunk = String(data: data, encoding: .utf8) else { return }
            output += chunk
            for line in chunk.split(separator: "\n") {
                let parts = line.split(separator: " ")
                if parts.count == 3 && parts[0] == "PROGRESS",
                   let sent = Int64(parts[1]), parts[2] != "0" {
                    lastSent = sent
                    let frac = total > 0 ? Double(baseSent + sent) / Double(total) : 0
                    DispatchQueue.main.async { self.progress = min(max(frac, 0), 1) }
                }
                if parts.count == 4 && parts[0] == "DONE",
                   let a = Int64(parts[1]), let b = Int64(parts[2]) {
                    sawDone = true
                    doneSent = a
                    doneSkipped = b
                }
            }
        }
        do { try p.run() } catch {
            DispatchQueue.main.async { self.log("启动文件夹发送组件失败：\(error.localizedDescription)", kind: .error) }
            return (false, 0)
        }
        p.waitUntilExit()
        handle.readabilityHandler = nil
        let rest = handle.readDataToEndOfFile()
        if let tail = String(data: rest, encoding: .utf8), !tail.isEmpty {
            output += tail
            for line in tail.split(separator: "\n") {
                let parts = line.split(separator: " ")
                if parts.count == 4 && parts[0] == "DONE",
                   let a = Int64(parts[1]), let b = Int64(parts[2]) {
                    sawDone = true
                    doneSent = a
                    doneSkipped = b
                }
            }
        }
        if p.terminationStatus != 0 {
            let msg = output.split(separator: "\n").last.map(String.init) ?? "退出码 \(p.terminationStatus)"
            DispatchQueue.main.async { self.log("afcputdir 失败：\(msg)", kind: .error) }
            return (false, lastSent)
        }
        DispatchQueue.main.async {
            self.log("文件夹发送完成：新传 \(doneSent) 个文件，跳过已完整 \(doneSkipped) 个", kind: .ok)
        }
        return (sawDone || p.terminationStatus == 0, lastSent)
    }
}

// MARK: - UI 组件（v2.3.11：多巴胺配色换皮，左右各一张细边卡片）

/// 分区标题：金色小竖条 + 标题（设备 / 投递目标 / 手机文件同一基线）。
struct PaneTitle: View {
    let title: String
    var body: some View {
        HStack(spacing: 7) {
            RoundedRectangle(cornerRadius: 2)
                .fill(Theme.accentGradient)
                .frame(width: 4, height: 16)
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(Theme.text)
        }
        .frame(height: 22, alignment: .leading)
    }
}

/// 金色分段（选中金渐变底 + 深色字；原生 segmented 做不到这个配色，
/// 且宽度不可控会破坏左栏右边缘对齐，故自绘）。
struct GoldSegmented<T: Hashable>: View {
    let items: [(T, String)]
    @Binding var selection: T
    var height: CGFloat = 34
    var body: some View {
        HStack(spacing: 3) {
            ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                Button {
                    selection = item.0
                } label: {
                    Text(item.1)
                        .font(.system(size: 13, weight: selection == item.0 ? .semibold : .regular))
                        .foregroundColor(selection == item.0 ? Theme.onAccent : Theme.sub)
                        .lineLimit(1)
                        .frame(maxWidth: .infinity)
                        .frame(height: height - 6)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(selection == item.0 ? AnyShapeStyle(Theme.accentGradient) : AnyShapeStyle(Color.clear))
                        )
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(3)
        .frame(height: height)
        .background(RoundedRectangle(cornerRadius: 10).fill(Theme.field))
        .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(Theme.line, lineWidth: 1))
    }
}

/// 次要操作：金色文字链接，不用方框按钮（删除类传 danger）。
struct GoldTextButton: View {
    let title: String
    var danger = false
    var disabled = false
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(danger ? Theme.danger : Theme.accent)
                .lineLimit(1)
                .fixedSize()
        }
        .buttonStyle(.plain)
        .disabled(disabled)
        .opacity(disabled ? 0.4 : 1)
    }
}

/// 左栏统一字段框：同宽、同高、右边缘一条线；框内右侧放金色文字链接。
struct GoldField<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        HStack(spacing: 8) { content }
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity)
            .frame(height: 36)
            .background(RoundedRectangle(cornerRadius: 10).fill(Theme.field))
            .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(Theme.line, lineWidth: 1))
    }
}

/// 字段框内的下拉菜单（设备 / App / 宿主 / 容器共用样式）。
struct GoldMenuField: View {
    let text: String
    var placeholder = false
    var disabled = false
    let items: [(String, () -> Void)]
    var body: some View {
        Menu {
            ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                Button(item.0, action: item.1)
            }
        } label: {
            HStack(spacing: 6) {
                Text(text)
                    .font(.system(size: 13))
                    .foregroundColor(placeholder ? Theme.sub : Theme.text)
                    .lineLimit(1)
                    .truncationMode(.middle)
                Spacer()
                Image(systemName: "chevron.up.chevron.down")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(Theme.accent)
            }
            .contentShape(Rectangle())
        }
        .menuStyle(.borderlessButton)
        .menuIndicator(.hidden)
        .disabled(disabled || items.isEmpty)
        .frame(maxWidth: .infinity)
    }
}

/// 右栏行内文字操作：固定宽列右对齐；删除红色，其余金色。
struct RowActionButton: View {
    let title: String
    var danger = false
    var disabled = false
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(danger ? Theme.danger : Theme.accent)
                .frame(width: 44, height: 26)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .frame(width: 48, height: 26)
        .disabled(disabled)
        .opacity(disabled ? 0.4 : 1)
    }
}

/// 卡片容器：深炭/暖白卡底 + 细金边 + 柔和阴影。
struct GoldCard<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        content
            .background(RoundedRectangle(cornerRadius: 16).fill(Theme.card))
            .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(Theme.line, lineWidth: 1))
            .shadow(color: Color.black.opacity(0.18), radius: 10, x: 0, y: 4)
    }
}

private struct GoldDivider: View {
    var body: some View {
        Rectangle().fill(Theme.line.opacity(0.6)).frame(height: 1)
    }
}

// MARK: - ContentView（左=发送流程，右=手机文件管理器整高；v2.3.11 多巴胺配色）
struct ContentView: View {
    @StateObject private var model = SenderModel()
    @AppStorage("appearanceMode") private var appearanceRaw = AppearanceMode.system.rawValue
    @AppStorage("palette") private var paletteRaw = Palette.peach.rawValue
    private var appearance: AppearanceMode { AppearanceMode(rawValue: appearanceRaw) ?? .system }

    var body: some View {
        ZStack(alignment: .bottom) {
            VStack(spacing: 0) {
                // 顶部金渐变细线
                Rectangle()
                    .fill(LinearGradient(colors: [Theme.accentBright, Theme.accent, Theme.accentBright],
                                         startPoint: .leading, endPoint: .trailing))
                    .frame(height: 2)
                header
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                HStack(alignment: .top, spacing: 12) {
                    GoldCard {
                        leftColumn
                            .frame(minWidth: 448, idealWidth: 500, maxWidth: 528)
                            .frame(maxHeight: .infinity, alignment: .topLeading)
                    }
                    GoldCard {
                        rightColumn
                            .frame(minWidth: 408, maxWidth: .infinity)
                            .frame(maxHeight: .infinity, alignment: .topLeading)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 4)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                footer
                if model.showLog { logPanel }
            }
            .background(Theme.bg)
            .id(paletteRaw) // 切配色即时重建界面（model 不重建，状态不丢）
            if let toast = model.toast {
                Text(toast)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Theme.onAccent)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(Theme.accentGradient)
                    .cornerRadius(20)
                    .padding(.bottom, 44)
                    .transition(.opacity)
            }
        }
        .frame(minWidth: 960, minHeight: 600)
        // v2.3.8：不用 .preferredColorScheme（切回 nil 清不掉强制外观），
        // 外观由 NSApp.appearance 驱动，见 AppearanceMode.apply()
        .onAppear {
            Theme.current = Palette(rawValue: paletteRaw) ?? .peach
            appearance.apply()
            // v2.3.11：共享目录入口已撤；若旧状态停在共享目录，迁回 App 共享
            if model.target == .media { model.target = .appDocuments }
            model.refreshDevices()
            // 默认窗口 1080×680，最小 960×600
            DispatchQueue.main.async {
                if let window = NSApp.windows.first {
                    window.setContentSize(NSSize(width: 1080, height: 680))
                    window.minSize = NSSize(width: 960, height: 600)
                }
            }
        }
        .onChange(of: appearanceRaw) { _ in
            appearance.apply()
        }
        .onChange(of: paletteRaw) { _ in
            Theme.current = Palette(rawValue: paletteRaw) ?? .peach
        }
        .onChange(of: model.target) { _ in
            model.applyDefaultDestDir()
            model.destDirEntries = []
            model.destDirStatus = nil
            // 右侧文件管理器跟随左侧投递目标，切换即刷新对应目录
            model.syncBrowseToTarget(refresh: true)
        }
        .onChange(of: model.sharedAppID) { _ in
            if model.target == .appDocuments || model.target == .appContainer {
                model.applyDefaultDestDir()
                model.destDirEntries = []
                model.destDirStatus = nil
                model.syncBrowseToTarget(refresh: true)
            }
        }
        .onChange(of: model.lcGuestUUID) { _ in
            if model.target == .liveContainer {
                model.applyDefaultDestDir()
                model.syncBrowseToTarget(refresh: true)
            }
        }
    }

    // MARK: 顶栏
    private var header: some View {
        HStack(spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 9)
                    .fill(Theme.accentGradient)
                    .frame(width: 36, height: 36)
                Image(systemName: "paperplane.fill")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(Theme.onAccent)
            }
            VStack(alignment: .leading, spacing: 1) {
                Text("iPhone文件发送器")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(Theme.accent)
                Text("通过 USB / Wi-Fi 把文件发到 iPhone")
                    .font(.system(size: 11))
                    .foregroundColor(Theme.sub)
            }
            Spacer()
            Picker("", selection: $paletteRaw) {
                ForEach(Palette.allCases) { p in Text(p.rawValue).tag(p.rawValue) }
            }
            .labelsHidden()
            .pickerStyle(.menu)
            .controlSize(.small)
            .tint(Theme.accent)
            .frame(width: 96, height: 28)
            .help("配色：蜜桃粉 / 柠檬黄 / 薄荷绿 / 天空蓝 / 葡萄紫")
            Picker("", selection: $appearanceRaw) {
                ForEach(AppearanceMode.allCases) { m in Text(m.rawValue).tag(m.rawValue) }
            }
            .labelsHidden()
            .pickerStyle(.menu)
            .controlSize(.small)
            .tint(Theme.accent)
            .frame(width: 108, height: 28)
            .help("外观：跟随系统 / 浅色 / 深色")
            if let dev = model.selectedDevice {
                Label(dev.name, systemImage: "iphone")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Theme.success)
                    .padding(.horizontal, 10)
                    .frame(height: 28)
                    .background(Theme.success.opacity(0.12))
                    .cornerRadius(20)
                    .fixedSize()
            } else {
                Label("未连接", systemImage: "iphone.slash")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Theme.danger)
                    .padding(.horizontal, 10)
                    .frame(height: 28)
                    .background(Theme.danger.opacity(0.1))
                    .cornerRadius(20)
                    .fixedSize()
            }
        }
        .frame(height: 40)
    }

    // MARK: 左栏（发送流程；所有框同宽、右边缘一条线）
    private var leftColumn: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    deviceSection
                    targetSection
                    dropZone  // 队列列表就在拖放框内
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            // 进度 + 发送按钮钉在左栏底部，队列再长也不顶出屏幕
            VStack(alignment: .leading, spacing: 8) {
                if model.progressVisible {
                    VStack(alignment: .leading, spacing: 4) {
                        ProgressView(value: model.progress)
                            .progressViewStyle(.linear)
                            .tint(Theme.accent)
                        Text(model.sending
                             ? "正在发送：\(model.currentSendName) · \(Int(model.progress * 100))%"
                             : "发送完成")
                            .font(.system(size: 11))
                            .foregroundColor(Theme.sub)
                            .lineLimit(1)
                            .truncationMode(.middle)
                    }
                }
                Button {
                    model.send()
                } label: {
                    HStack(spacing: 6) {
                        if model.sending {
                            ProgressView().scaleEffect(0.7).tint(Theme.onAccent)
                        }
                        Text(model.sending ? "正在发送…"
                             : model.files.isEmpty ? "发送到手机"
                             : model.pendingFiles.isEmpty ? "已全部发送"
                             : "发送到手机（\(model.pendingFiles.count) 项）")
                            .font(.system(size: 15, weight: .semibold))
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .foregroundColor(Theme.onAccent)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Theme.accentGradient)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(LinearGradient(colors: [Color.white.opacity(0.35), Color.white.opacity(0)],
                                                         startPoint: .top, endPoint: .center))
                            )
                    )
                }
                .buttonStyle(.plain)
                .disabled(!model.canSend)
                .opacity(model.canSend ? 1 : 0.45)
                .keyboardShortcut(.defaultAction)
                .help(model.canSend ? "只发送待发送/失败项，已发送的不会重复发送"
                                    : (model.selectedDevice == nil ? "先连接 iPhone"
                                       : (!model.files.isEmpty && model.pendingFiles.isEmpty
                                          ? "队列里都已发送，添加新文件或一键清理后再发"
                                          : "先把文件或文件夹拖进来")))
            }
            .padding(.horizontal, 16)
            .padding(.top, 4)
            .padding(.bottom, 16)
        }
    }

    private var deviceSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            // 连接方式分段在「设备」标题行，右边缘与下面所有框齐平
            HStack(spacing: 8) {
                PaneTitle(title: "设备")
                Spacer()
                GoldSegmented(items: ConnectionMode.allCases.map { ($0, $0.rawValue) },
                              selection: Binding(get: { model.connectionMode },
                                                 set: { model.connectionMode = $0; model.refreshDevices() }),
                              height: 30)
                    .frame(width: 216)
            }
            .frame(height: 30)
            GoldField {
                GoldMenuField(
                    text: model.selectedDevice.map { "\($0.label) · \($0.transportLabel)" } ?? "未发现设备",
                    placeholder: model.selectedDevice == nil,
                    disabled: model.devices.isEmpty,
                    items: model.devices.map { d in
                        ("\(d.label) · \(d.transportLabel)", { model.selectedUDID = d.udid })
                    })
                GoldTextButton(title: model.refreshingDevices ? "刷新中" : "刷新",
                               disabled: model.refreshingDevices) { model.refreshDevices() }
            }
            if model.devices.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .top, spacing: 6) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 11))
                            .foregroundColor(Theme.danger)
                        Text("未发现 iPhone：请插线连接，或确认手机与 Mac 在同一 Wi-Fi 且已开 Wi-Fi 同步、解锁并信任此电脑。")
                            .font(.system(size: 11))
                            .foregroundColor(Theme.danger)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if model.connectionMode == .wifi && model.usbDevicePresent {
                        HStack(alignment: .top, spacing: 6) {
                            Image(systemName: "link")
                                .font(.system(size: 11))
                                .foregroundColor(Theme.accent)
                            Text("USB 已连接，可切回「自动 / USB」先用线传。")
                                .font(.system(size: 11))
                                .foregroundColor(Theme.accent)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            } else {
                Text("已连接 \(model.devices.count) 台设备" + (model.useNetwork ? " · Wi-Fi 传输较慢，大文件建议插线" : ""))
                    .font(.system(size: 11))
                    .foregroundColor(Theme.sub)
                    .lineLimit(1)
            }
        }
    }

    private var targetSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            // 「只看有文件」小开关贴投递目标标题行右端，不再单独占一行
            HStack(spacing: 8) {
                PaneTitle(title: "投递目标")
                Spacer()
                Text("只看有文件")
                    .font(.system(size: 12))
                    .foregroundColor(Theme.sub)
                Toggle("", isOn: Binding(
                    get: { model.onlyAppsWithFiles },
                    set: { model.onlyAppsWithFiles = $0; model.onlyAppsWithFilesChanged() }))
                    .labelsHidden()
                    .toggleStyle(.switch)
                    .controlSize(.small)
                    .tint(Theme.accent)
                    .help("只看有文件的 App：隐藏 Documents 为空的 App")
            }
            .frame(height: 24)
            // v2.3.11：位置只剩三项横排（共享目录已撤，手机文件 App 里看不到）
            GoldSegmented(items: Target.uiCases.map { ($0, $0.shortLabel) },
                          selection: $model.target,
                          height: 36)

            switch model.target {
            case .media:
                // 入口已撤，此分支仅作兜底（onAppear 会迁回 App 共享）
                Text("共享目录已移除，请选 App 共享 / App 容器 / LiveContainer。")
                    .font(.system(size: 11))
                    .foregroundColor(Theme.sub)
            case .appDocuments, .appContainer:
                GoldField {
                    GoldMenuField(
                        text: model.selectedApp.map { model.appPickerLabel($0) }
                            ?? (model.scannedOnce ? (model.onlyAppsWithFiles ? "没有有文件的 App" : "没有可共享的 App") : "正在扫描 App…"),
                        placeholder: model.selectedApp == nil,
                        disabled: model.filteredSharedApps.isEmpty,
                        items: model.filteredSharedApps.map { a in
                            (model.appPickerLabel(a), { model.sharedAppID = a.bundleID })
                        })
                    GoldTextButton(title: model.scanningApps ? "扫描中…" : "扫描",
                                   disabled: model.scanningApps || model.selectedDevice == nil) { model.scanApps() }
                }
                if let summary = model.appFilterSummary {
                    Text(summary)
                        .font(.system(size: 11))
                        .foregroundColor(Theme.sub)
                        .fixedSize(horizontal: false, vertical: true)
                }
            case .liveContainer:
                GoldField {
                    GoldMenuField(
                        text: model.lcHosts.first { $0.bundleID == model.lcHostID }?.label
                            ?? (model.scannedOnce ? "未找到 LiveContainer" : "正在扫描 App…"),
                        placeholder: model.lcHostID == nil,
                        disabled: model.lcHosts.isEmpty,
                        items: model.lcHosts.map { h in
                            (h.label, { model.lcHostID = h.bundleID })
                        })
                }
                GoldField {
                    GoldMenuField(
                        text: model.selectedGuest.map { "\($0.displayName)（\($0.sublabel)）" } ?? "请先点“读取容器”",
                        placeholder: model.selectedGuest == nil,
                        disabled: model.lcGuests.isEmpty,
                        items: model.lcGuests.map { g in
                            ("\(g.displayName)（\(g.sublabel)）", { model.lcGuestUUID = g.uuid })
                        })
                    GoldTextButton(title: model.readingLC ? "读取中…" : "读取容器",
                                   disabled: model.readingLC || model.lcHostID == nil) { model.readLCContainers() }
                }
                if let g = model.selectedGuest {
                    Text("客体 App：\(g.bundleID)")
                        .font(.system(size: 11))
                        .foregroundColor(Theme.sub)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
            }

            GoldField {
                TextField("目录", text: $model.destDir)
                    .textFieldStyle(.plain)
                    .font(.system(size: 13))
                    .foregroundColor(Theme.text)
                    .frame(maxWidth: .infinity)
                GoldTextButton(title: model.viewingDestDir ? "查看中…" : "查看目录",
                               disabled: model.viewingDestDir) { model.viewDirectory() }
            }
            // 查看目录结果直接显示在目录框下方，不用展开日志
            if model.viewingDestDir {
                HStack(spacing: 6) {
                    ProgressView().scaleEffect(0.7).tint(Theme.accent)
                    Text("正在查看目录…")
                        .font(.system(size: 11))
                        .foregroundColor(Theme.sub)
                }
                .frame(height: 20)
            } else if let st = model.destDirStatus {
                HStack(alignment: .top, spacing: 4) {
                    Image(systemName: model.destDirStatusIsError ? "exclamationmark.triangle.fill" : "info.circle.fill")
                        .font(.system(size: 11))
                    Text(st)
                        .font(.system(size: 11))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .foregroundColor(model.destDirStatusIsError ? Theme.danger : Theme.sub)
            }
            if !model.destDirEntries.isEmpty {
                ScrollView {
                    VStack(spacing: 0) {
                        ForEach(model.destDirEntries) { f in
                            HStack(spacing: 8) {
                                Image(systemName: f.isDir ? "folder.fill" : "doc.fill")
                                    .foregroundColor(f.isDir ? Theme.accent : Theme.sub)
                                    .frame(width: 18)
                                Text(f.name)
                                    .font(.system(size: 12))
                                    .foregroundColor(Theme.text)
                                    .lineLimit(1)
                                    .truncationMode(.middle)
                                Spacer()
                                Text(f.isDir ? "文件夹" : formatBytes(f.size))
                                    .font(.system(size: 11))
                                    .foregroundColor(Theme.sub)
                                    .frame(width: 62, alignment: .trailing)
                            }
                            .frame(height: 26)
                        }
                    }
                }
                .frame(maxHeight: 78)
                .padding(8)
                .background(RoundedRectangle(cornerRadius: 10).fill(Theme.field))
                .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(Theme.line, lineWidth: 1))
            }
        }
    }

    // 队列直接显示在金色虚线拖放框内（v2.3.11 加高约 1.6 倍）：
    // 空时居中大图标+提示、右上「选择文件…」；有项时框顶一行、
    // 列表框内滚动（最多露 5 行）、框底计数（合并一处）+ 清理文字链接。
    private var dropZone: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14)
                .strokeBorder(model.isDropTargeted ? Theme.accentBright : Theme.accent.opacity(0.55),
                              style: StrokeStyle(lineWidth: 1.5, dash: [7, 5]))
                .background(RoundedRectangle(cornerRadius: 14)
                    .fill(model.isDropTargeted ? Theme.accent.opacity(0.10) : Theme.field.opacity(0.55)))
            if model.files.isEmpty {
                VStack(spacing: 0) {
                    HStack {
                        Spacer()
                        GoldTextButton(title: "＋ 选择文件…", disabled: model.sending) { model.pickFiles() }
                    }
                    .frame(height: 24)
                    .padding(.horizontal, 12)
                    Spacer()
                    VStack(spacing: 7) {
                        Image(systemName: "folder")
                            .font(.system(size: 40))
                            .foregroundColor(Theme.accent)
                        Text("把文件或文件夹拖到这里")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(Theme.text)
                        Text("可多选，文件夹整包发送，发过的不重复发")
                            .font(.system(size: 11))
                            .foregroundColor(Theme.sub)
                    }
                    Spacer()
                }
                .padding(.vertical, 8)
            } else {
                VStack(spacing: 0) {
                    HStack(spacing: 6) {
                        Image(systemName: "folder")
                            .font(.system(size: 11))
                            .foregroundColor(Theme.accent)
                        Text("继续拖文件或文件夹到这里添加")
                            .font(.system(size: 11))
                            .foregroundColor(Theme.sub)
                            .lineLimit(1)
                        Spacer()
                        GoldTextButton(title: "＋ 选择文件…", disabled: model.sending) { model.pickFiles() }
                    }
                    .frame(height: 28)
                    .padding(.horizontal, 12)
                    GoldDivider().padding(.horizontal, 12)
                    queueList
                    if let note = model.queueNote {
                        Text(note)
                            .font(.system(size: 11))
                            .foregroundColor(Theme.accent)
                            .lineLimit(1)
                            .truncationMode(.middle)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .frame(height: 20)
                            .padding(.horizontal, 12)
                    }
                    GoldDivider().padding(.horizontal, 12)
                    HStack(spacing: 12) {
                        Text(queueSummary)
                            .font(.system(size: 11))
                            .foregroundColor(Theme.sub)
                            .lineLimit(1)
                            .truncationMode(.middle)
                        Spacer()
                        if model.sentCount > 0 {
                            GoldTextButton(title: "清除已发送", disabled: model.sending) { model.clearSent() }
                                .help("只清掉队列里已发送的项，待发送的保留")
                        }
                        GoldTextButton(title: "一键清理", disabled: model.sending) { model.clearQueue() }
                            .help("清空整个发送队列（只清列表，不删任何文件）")
                    }
                    .frame(height: 28)
                    .padding(.horizontal, 12)
                }
            }
        }
        .frame(height: dropZoneHeight)
        .onDrop(of: [.fileURL], isTargeted: $model.isDropTargeted) { providers in
            var urls: [URL] = []
            let group = DispatchGroup()
            for p in providers {
                group.enter()
                p.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { item, _ in
                    defer { group.leave() }
                    if let data = item as? Data, let url = URL(dataRepresentation: data, relativeTo: nil) {
                        urls.append(url)
                    } else if let url = item as? URL {
                        urls.append(url)
                    }
                }
            }
            group.notify(queue: .main) { model.addFiles(urls) }
            return true
        }
    }

    private var queueSummary: String {
        if model.sentCount > 0 {
            return "待发送 \(model.pendingFiles.count) · 已发送 \(model.sentCount) · \(formatBytes(model.pendingBytes))"
        }
        return "已选 \(model.files.count) 项 · \(formatBytes(model.totalBytes))"
    }

    private var dropZoneHeight: CGFloat {
        if model.files.isEmpty { return 190 }
        let rows = CGFloat(min(model.files.count, 5)) * 32
        return 28 + 1 + rows + 4 + (model.queueNote == nil ? 0 : 20) + 1 + 28
    }

    private var queueList: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(model.files) { f in
                    HStack(spacing: 8) {
                        if f.state == .sending {
                            ProgressView().scaleEffect(0.55).tint(Theme.accent)
                                .frame(width: 18, height: 18)
                        } else {
                            Image(systemName: f.state == .sent ? "checkmark.circle.fill"
                                  : f.state == .failed ? "exclamationmark.circle.fill"
                                  : (f.isDirectory ? "folder.fill" : "doc.fill"))
                                .foregroundColor(f.state == .sent ? Theme.success
                                                 : f.state == .failed ? Theme.danger : Theme.accent)
                                .frame(width: 18)
                        }
                        Text(f.name)
                            .font(.system(size: 12))
                            .foregroundColor(f.state == .sent ? Theme.sub : Theme.text)
                            .lineLimit(1)
                            .truncationMode(.middle)
                        Spacer()
                        if f.isDirectory {
                            Text("\(f.dirFileCount) 个文件")
                                .font(.system(size: 11))
                                .foregroundColor(Theme.sub)
                                .fixedSize()
                        }
                        Text(f.state.label)
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(f.state == .sent ? Theme.success
                                             : f.state == .failed ? Theme.danger
                                             : f.state == .sending ? Theme.accent : Theme.sub)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background((f.state == .sent ? Theme.success
                                         : f.state == .failed ? Theme.danger
                                         : f.state == .sending ? Theme.accent : Theme.sub).opacity(0.12))
                            .cornerRadius(20)
                            .fixedSize()
                        Text(formatBytes(f.size))
                            .font(.system(size: 11))
                            .foregroundColor(Theme.sub)
                            .frame(width: 72, alignment: .trailing)
                        Button {
                            model.files.removeAll { $0.id == f.id }
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(Theme.sub)
                        }
                        .buttonStyle(.plain)
                        .frame(width: 20)
                        .disabled(model.sending)
                        .help("从队列移除")
                    }
                    .frame(height: 32)
                    .padding(.horizontal, 12)
                    GoldDivider().padding(.horizontal, 12)
                }
            }
        }
        .frame(height: CGFloat(min(model.files.count, 5)) * 32 + 4)
    }

    // MARK: 右栏（手机文件管理器，整高独立滚动）
    private var rightColumn: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 7) {
                Image(systemName: "folder.fill")
                    .font(.system(size: 15))
                    .foregroundColor(Theme.accent)
                Text("手机文件")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Theme.text)
                Text("浏览 · 提取 · 改名 · 删除")
                    .font(.system(size: 11))
                    .foregroundColor(Theme.sub)
                Spacer()
                GoldTextButton(title: "新建文件夹",
                               disabled: model.browsing || model.managingFile != nil || model.batchBusy || model.selectedDevice == nil) {
                    model.createFolder()
                }
                GoldTextButton(title: model.browsing ? "浏览中…" : "刷新",
                               disabled: model.browsing || model.batchBusy || model.selectedDevice == nil) {
                    model.browseDirectory()
                }
            }
            .frame(height: 28)
            HStack(spacing: 8) {
                if !model.browsePathStack.isEmpty {
                    GoldTextButton(title: "‹ 返回上级",
                                   disabled: model.browsing || model.batchBusy) { model.goUpOneLevel() }
                }
                Text("当前：\(model.browseLabel())" + (model.browsedOnce ? " · \(model.remoteFiles.count) 项" : ""))
                    .font(.system(size: 12))
                    .foregroundColor(Theme.text)
                    .lineLimit(1)
                    .truncationMode(.middle)
                Spacer()
            }
            .frame(height: 24)
            if !model.remoteFiles.isEmpty {
                batchToolbar
            }
            if let s = model.browseStatus {
                HStack(alignment: .top, spacing: 4) {
                    if model.browsing {
                        ProgressView().scaleEffect(0.65).tint(Theme.accent)
                    } else {
                        Image(systemName: model.browseStatusIsError ? "exclamationmark.triangle.fill" : "info.circle.fill")
                            .font(.system(size: 11))
                    }
                    Text(s)
                        .font(.system(size: 11))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .foregroundColor(model.browseStatusIsError ? Theme.danger : Theme.sub)
            }
            GoldDivider()
            if model.remoteFiles.isEmpty {
                VStack(spacing: 8) {
                    Spacer()
                    Image(systemName: model.browsing ? "arrow.triangle.2.circlepath" : "folder")
                        .font(.system(size: 30))
                        .foregroundColor(Theme.accent.opacity(0.7))
                    Text(model.browsing ? "正在读取手机目录…"
                         : (model.browsedOnce ? "这个目录是空的"
                            : (model.selectedDevice == nil ? "先在左侧连接 iPhone"
                               : "点右上角“刷新”，列出当前目标目录里的文件")))
                        .font(.system(size: 12))
                        .foregroundColor(Theme.sub)
                        .multilineTextAlignment(.center)
                    if model.browsedOnce && !model.browsing {
                        Text("可以用“新建文件夹”建一个，或在左侧把文件发到这里")
                            .font(.system(size: 11))
                            .foregroundColor(Theme.sub)
                    }
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    VStack(spacing: 0) {
                        ForEach(model.remoteFiles) { f in
                            remoteRow(f)
                            GoldDivider()
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            Text("只有开启了文件共享的 App 能在这里浏览和提取；没开共享的 App，系统不允许任何 App 读它的数据。右侧跟随左侧投递目标，换 App 在左侧选。")
                .font(.system(size: 10))
                .foregroundColor(Theme.sub)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
    }

    /// 批量工具栏：常驻一行（高 28），没选中时只留提示+全选，
    /// 选中后出已选计数与提取/删除/全选/取消，列表位置不跳。
    private var batchToolbar: some View {
        HStack(spacing: 14) {
            if model.browseSelection.isEmpty {
                Text("勾选可多选，批量提取 / 删除")
                    .font(.system(size: 11))
                    .foregroundColor(Theme.sub)
                    .lineLimit(1)
                Spacer()
                GoldTextButton(title: "全选", disabled: model.browseBusy) { model.selectAllRemoteFiles() }
            } else {
                Text(batchSelectionSummary)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(Theme.text)
                    .lineLimit(1)
                    .truncationMode(.tail)
                Spacer()
                GoldTextButton(title: "提取所选", disabled: model.browseBusy) { model.extractSelectedRemoteFiles() }
                GoldTextButton(title: "删除所选", danger: true, disabled: model.browseBusy) { model.deleteSelectedRemoteFiles() }
                GoldTextButton(title: "全选",
                               disabled: model.browseBusy || model.browseSelection.count == model.remoteFiles.count) {
                    model.selectAllRemoteFiles()
                }
                GoldTextButton(title: "取消选择", disabled: model.batchBusy) { model.clearBrowseSelection() }
            }
        }
        .frame(height: 28)
    }

    private var batchSelectionSummary: String {
        var text = "已选 \(model.browseSelection.count) 项"
        if model.selectedFileBytes > 0 {
            text += " · 文件共 \(formatBytes(model.selectedFileBytes))"
        }
        if model.selectedFolderCount > 0 {
            text += "（含 \(model.selectedFolderCount) 个文件夹）"
        }
        return text
    }

    private func remoteRow(_ f: RemoteFile) -> some View {
        let selected = model.browseSelection.contains(f.name)
        return HStack(spacing: 8) {
            // 多选勾选框（金色，固定宽列，与图标/大小/按钮列一起对齐）
            Toggle("", isOn: Binding(
                get: { model.browseSelection.contains(f.name) },
                set: { model.setBrowseSelected(f, $0) }
            ))
            .labelsHidden()
            .toggleStyle(.checkbox)
            .tint(Theme.accent)
            .frame(width: 18)
            .disabled(model.batchBusy)
            .help("勾选后可批量提取 / 删除（Shift 点击行可连选）")
            Image(systemName: f.isDir ? "folder.fill" : "doc.fill")
                .foregroundColor(f.isDir ? Theme.accent : Theme.sub)
                .font(.system(size: 15))
                .frame(width: 20)
            Text(f.name)
                .font(.system(size: 13))
                .foregroundColor(Theme.text)
                .lineLimit(1)
                .truncationMode(.middle)
            Spacer()
            Text(f.isDir ? "文件夹" : formatBytes(f.size))
                .font(.system(size: 11))
                .foregroundColor(Theme.sub)
                .frame(width: 64, alignment: .trailing)
            if f.isDir {
                RowActionButton(title: "进入", disabled: model.browsing || model.batchBusy) { model.enterFolder(f) }
            } else {
                Spacer().frame(width: 48, height: 26)
            }
            RowActionButton(title: "提取", disabled: model.extractingFile != nil || model.batchBusy) { model.extractFile(f) }
            RowActionButton(title: "改名", disabled: model.managingFile != nil || model.batchBusy) { model.renameRemoteFile(f) }
            RowActionButton(title: "删除", danger: true, disabled: model.deletingFile != nil || model.batchBusy) { model.deleteRemoteFile(f) }
        }
        .frame(height: 46)
        .padding(.horizontal, 4)
        .background(selected ? Theme.accent.opacity(0.14) : Color.clear)
        .cornerRadius(8)
        .contentShape(Rectangle())
        .onTapGesture(count: 2) {
            if f.isDir { model.enterFolder(f) }
        }
        .onTapGesture {
            // 点行切换选择（按钮/勾选框是控件，不会触发到这里）；
            // Shift 点击连选，Cmd 点击与普通点击一样切换。
            // 双击文件夹时两次点选互相抵消、选择不变，照常进入。
            if !model.batchBusy {
                model.toggleBrowseSelection(f, extendRange: NSEvent.modifierFlags.contains(.shift))
            }
        }
        .contextMenu {
            if selected && model.browseSelection.count > 1 {
                Button("提取所选 \(model.browseSelection.count) 项") { model.extractSelectedRemoteFiles() }
                Button("删除所选 \(model.browseSelection.count) 项", role: .destructive) { model.deleteSelectedRemoteFiles() }
                Divider()
            }
            if f.isDir {
                Button("进入") { model.enterFolder(f) }
            }
            Button(f.isDir ? "提取整个文件夹" : "提取") { model.extractFile(f) }
            Button("改名") { model.renameRemoteFile(f) }
            Divider()
            Button(f.isDir ? "删除整个文件夹" : "删除", role: .destructive) { model.deleteRemoteFile(f) }
        }
        .help(f.isDir ? "双击进入这个文件夹；单击勾选多选" : f.name)
    }

    // MARK: 底栏 + 日志
    private var footer: some View {
        HStack(spacing: 8) {
            Text("日志 \(model.logLines.count) 条")
                .font(.system(size: 11))
                .foregroundColor(Theme.sub)
            Spacer()
            GoldTextButton(title: model.showLog ? "隐藏日志" : "显示日志") {
                withAnimation { model.showLog.toggle() }
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 32)
    }

    private var logPanel: some View {
        VStack(alignment: .leading, spacing: 6) {
            GoldDivider()
            HStack(spacing: 12) {
                Text("运行日志")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(Theme.text)
                Spacer()
                GoldTextButton(title: "复制日志", disabled: model.logLines.isEmpty) { model.copyLog() }
                GoldTextButton(title: "清空日志", disabled: model.logLines.isEmpty) { model.clearLog() }
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 2) {
                    ForEach(model.logLines) { line in
                        HStack(alignment: .top, spacing: 6) {
                            Text("[\(line.time)]")
                                .foregroundColor(Theme.sub)
                            Text(line.text)
                                .foregroundColor(line.kind == .error ? Theme.danger : (line.kind == .ok ? Theme.success : Theme.text))
                        }
                        .font(.system(size: 11, design: .monospaced))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(height: 110)
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 10)
        .background(Theme.card.opacity(0.6))
    }
}


// MARK: - App 入口
@main
struct AFCFileSenderApp: App {
    // 注意：不能在 App init 里碰 NSApp（此时 NSApp 还是 nil，会崩）；
    // 外观在 ContentView.onAppear 里按上次选择设，切换时 onChange 设。
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .windowStyle(.titleBar)
        .commands {
            CommandGroup(replacing: .newItem) {}
        }
    }
}
