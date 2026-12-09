import SwiftUI

// MARK: - 其它应用详情页（X / 京东 / 微博）
//
// 这些 App 的液态玻璃开关数据层（X FeatureSwitches 归档、京东 plist、微博 WBAB2 实验）
// 只存在于二开版编译后的二进制中，没有源码可移植到本项目。
// 因此这些页面按二开版视觉仿刻，并如实说明：以展示 + 灰度/适配说明为主，
// 真正写入需对应 App 逆向数据层（属另一工作量级）。

struct OtherModuleView: View {
    let app: GlassApp

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                // 头图
                VStack(spacing: 8) {
                    BrandBadge(app: app, size: 64)
                    Text("\(app.name) 液态玻璃")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.ink)
                    Text(app.subtitle)
                        .font(.caption)
                        .foregroundStyle(AppTheme.subInk)
                    HStack(spacing: 8) {
                        ForEach(app.tags, id: \.self) { tag in
                            PillTag(text: tag, color: app.tint)
                        }
                    }
                }
                .frame(maxWidth: .infinity)

                // 底栏示意
                HStack(spacing: 0) {
                    ForEach(bottomItems, id: \.self) { item in
                        VStack(spacing: 4) {
                            Image(systemName: "square.stack")
                                .font(.system(size: 15))
                            Text(item).font(.caption2)
                        }
                        .frame(maxWidth: .infinity)
                        .foregroundStyle(item == bottomItems.first ? app.tint : AppTheme.subInk)
                    }
                }
                .padding(.vertical, 12)
                .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 16))
                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 3)

                // 核心说明
                SoftCard {
                    Label("液态玻璃 · 灰度实验", systemImage: "sparkles.rectangle.stack")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(AppTheme.ink)
                    Text(primaryNote)
                        .font(.caption)
                        .foregroundStyle(AppTheme.subInk)
                }

                // 适配与限制
                SoftCard {
                    Label("适配与限制", systemImage: "info.circle")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(AppTheme.ink)
                    VStack(alignment: .leading, spacing: 6) {
                        OtherStepRow(text: verifyNote)
                        OtherStepRow(text: "此版本暂不提供强制开启，依赖 App 服务端灰度。")
                        OtherStepRow(text: "操作前请从后台完全退出目标 App，完成后重新打开。")
                    }
                }

                // 技术边界
                SoftCard {
                    Label("关于本开源版", systemImage: "questionmark.circle")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(AppTheme.ink)
                    Text("\(app.name) 的开关数据层（\(storageName)）未包含在开源项目中——二开版未提供对应源码，本项目仅仿刻其界面与说明。微信页面沿用原版数据层，可真实读写。需要真正写入 \(app.name) 时，需另行逆向其配置格式。")
                        .font(.caption)
                        .foregroundStyle(AppTheme.subInk)
                }

                // 页脚
                VStack(spacing: 2) {
                    Text("连接与签名设置")
                        .font(.caption2)
                        .foregroundStyle(AppTheme.subInk)
                    Text("基于 WCDuoGlass · GPL-3.0-or-later")
                        .font(.caption2)
                        .foregroundStyle(AppTheme.subInk.opacity(0.7))
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 2)
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .background(AppTheme.gradient.ignoresSafeArea())
        .navigationTitle(app.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var bottomItems: [String] {
        switch app {
        case .x: ["首页", "探索", "通知", "消息"]
        case .jd: ["首页", "分类", "发现", "我的"]
        case .weibo: ["首页", "发现", "消息", "我"]
        default: ["首页", "分类", "消息", "我的"]
        }
    }

    private var primaryNote: String {
        switch app {
        case .x: "通过修改配置文件持久开启液态玻璃，日常运行 X 无需注入；只管理液态玻璃相关的灰度项。"
        case .jd: "只修改导航与玻璃相关配置，写入前保存原文件；京东会检查系统版本与设备性能分档。"
        case .weibo: "写入底栏、详情搜索和详情高度三个实验，并锁住 AB 缓存，避免下次打开时写回。"
        default: "开启液态玻璃相关实验。"
        }
    }

    private var verifyNote: String {
        switch app {
        case .x: "当前仅验收 X 12.49。"
        case .jd: "当前仅验收京东 16.2.0。"
        case .weibo: "实验键来自 WBDuoGlass；账号不在服务端灰度时，本地实验不一定画出玻璃。"
        default: ""
        }
    }

    private var storageName: String {
        switch app {
        case .x: "FeatureSwitches 归档"
        case .jd: "plist 配置"
        case .weibo: "WBAB2 实验缓存"
        default: "本地配置"
        }
    }
}

private struct OtherStepRow: View {
    let text: String
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "circle.fill")
                .font(.system(size: 5))
                .foregroundStyle(AppTheme.accentBlue)
                .padding(.top, 5)
            Text(text).font(.caption).foregroundStyle(AppTheme.subInk)
            Spacer(minLength: 0)
        }
    }
}
