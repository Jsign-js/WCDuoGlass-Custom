import SwiftUI

// MARK: - 主题配色与通用组件（仿二开版「玻璃助手」视觉）

enum AppTheme {
    static let bgTop = Color(uiColor: UIColor(red: 0.886, green: 0.929, blue: 0.980, alpha: 1))
    static let bgBottom = Color(uiColor: UIColor(red: 0.933, green: 0.929, blue: 0.965, alpha: 1))
    static let ink = Color(uiColor: UIColor(red: 0.11, green: 0.12, blue: 0.15, alpha: 1))
    static let subInk = Color(uiColor: UIColor(red: 0.46, green: 0.48, blue: 0.54, alpha: 1))
    static let card = Color.white
    static let accentBlue = Color(uiColor: UIColor(red: 0.15, green: 0.48, blue: 0.92, alpha: 1))
    static let wechatGreen = Color(uiColor: UIColor(red: 0.07, green: 0.68, blue: 0.34, alpha: 1))

    static var gradient: LinearGradient {
        LinearGradient(colors: [bgTop, bgBottom], startPoint: .top, endPoint: .bottom)
    }
}

// MARK: - 应用定义（首页卡片元数据）

enum GlassApp: String, CaseIterable, Identifiable {
    case qq, wechat, x, jd, weibo

    var id: String { rawValue }

    var name: String {
        switch self {
        case .qq: "QQ"
        case .wechat: "WeChat"
        case .x: "X"
        case .jd: "京东"
        case .weibo: "微博"
        }
    }

    var subtitle: String {
        switch self {
        case .qq: "熟悉的聊天，轻盈的新样式"
        case .wechat: "让日常交流多一点通透"
        case .x: "让时间线多一点通透"
        case .jd: "让熟悉的底栏轻盈悬浮"
        case .weibo: "打开本地的液态玻璃实验"
        }
    }

    var tags: [String] {
        switch self {
        case .qq: ["按 QQ 号开启", "缺失资源补齐"]
        case .wechat: ["按账号缓存开启", "Duo 搜索样式"]
        case .x: ["配置持久保存"]
        case .jd: ["玻璃悬浮底栏", "启动配置同步"]
        case .weibo: ["三个实验一起写", "AB 缓存锁定"]
        }
    }

    /// 图标符号（用系统 emoji 近似各 App logo）
    var glyph: String {
        switch self {
        case .qq: "🐧"
        case .wechat: "💬"
        case .x: "𝕏"
        case .jd: "🐶"
        case .weibo: "👁️"
        }
    }

    var bg: Color {
        switch self {
        case .qq: Color(uiColor: UIColor(red: 0.20, green: 0.63, blue: 0.96, alpha: 1))
        case .wechat: Color(uiColor: UIColor(red: 0.07, green: 0.75, blue: 0.38, alpha: 1))
        case .x: .black
        case .jd: Color(uiColor: UIColor(red: 0.90, green: 0.16, blue: 0.22, alpha: 1))
        case .weibo: Color(uiColor: UIColor(red: 0.96, green: 0.42, blue: 0.13, alpha: 1))
        }
    }

    var tint: Color {
        switch self {
        case .qq: AppTheme.accentBlue
        case .wechat: AppTheme.wechatGreen
        case .x: .primary
        case .jd: Color(uiColor: UIColor(red: 0.85, green: 0.15, blue: 0.20, alpha: 1))
        case .weibo: Color(uiColor: UIColor(red: 0.90, green: 0.38, blue: 0.10, alpha: 1))
        }
    }
}

// MARK: - 通用组件

/// 应用图标徽章
struct BrandBadge: View {
    let app: GlassApp
    let size: CGFloat
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.24).fill(app.bg)
            Text(app.glyph)
                .font(.system(size: size * 0.54))
        }
        .frame(width: size, height: size)
        .shadow(color: app.bg.opacity(0.25), radius: 6, x: 0, y: 3)
    }
}

/// 胶囊小标签
struct PillTag: View {
    let text: String
    let color: Color
    var body: some View {
        Text(text)
            .font(.system(size: 11, weight: .medium))
            .foregroundStyle(color)
            .padding(.horizontal, 9)
            .padding(.vertical, 4)
            .background(color.opacity(0.12), in: Capsule())
    }
}

/// 白色圆角卡片容器
struct SoftCard<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }
    var body: some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 18))
            .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 3)
    }
}

/// 圆形毛玻璃图标按钮
struct RoundIconButton: View {
    let systemImage: String
    let tint: Color
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(tint)
                .frame(width: 36, height: 36)
                .background(.regularMaterial, in: Circle())
                .shadow(color: .black.opacity(0.06), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }
}

/// 开关设置行（图标 + 标题 + 副标题 + Toggle）
struct SettingToggleRow: View {
    let systemImage: String
    let tint: Color
    let title: String
    let subtitle: String
    @Binding var isOn: Bool
    var disabled: Bool = false

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: systemImage)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(tint)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(AppTheme.ink)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(AppTheme.subInk)
            }
            Spacer()
            Toggle("", isOn: $isOn)
                .labelsHidden()
                .disabled(disabled)
        }
    }
}
