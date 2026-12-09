import SwiftUI

// MARK: - 首页（仿二开版 AppHubView）
//
// 结构：顶部大标题 + 右上角 ⓘ 关于按钮 →「多一点通透」头图 → 选择应用卡片列表 → 操作提示。
// 每个应用卡片点击进入对应的详情/功能页。

struct AppHubView: View {
    @ObservedObject var model: AppModel
    @State private var showAbout = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // 顶部标题栏
                    HStack {
                        Text("玻璃助手")
                            .font(.system(size: 30, weight: .bold, design: .rounded))
                            .foregroundStyle(AppTheme.ink)
                        Spacer()
                        RoundIconButton(systemImage: "info.circle", tint: AppTheme.accentBlue) {
                            showAbout = true
                        }
                        .accessibilityLabel("关于")
                    }

                    // 头图区
                    VStack(spacing: 10) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 22)
                                .fill(LinearGradient(
                                    colors: [Color.white, Color(uiColor: UIColor(red: 0.93, green: 0.96, blue: 1, alpha: 1))],
                                    startPoint: .topLeading, endPoint: .bottomTrailing))
                            Image(systemName: "square.stack.3d.up.fill")
                                .font(.system(size: 42))
                                .foregroundStyle(AppTheme.accentBlue)
                        }
                        .frame(width: 84, height: 84)
                        .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 6)

                        Text("多一点通透")
                            .font(.system(size: 25, weight: .bold, design: .rounded))
                            .foregroundStyle(AppTheme.ink)
                        Text("为熟悉的应用，开启液态玻璃")
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.subInk)

                        HStack(spacing: 14) {
                            Label("各应用独立管理", systemImage: "app.badge.checkmark")
                            Label("支持恢复设置", systemImage: "arrow.counterclockwise")
                        }
                        .font(.caption2)
                        .foregroundStyle(AppTheme.subInk)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)

                    // 应用列表标题
                    HStack {
                        Text("选择应用")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(AppTheme.ink)
                        Spacer()
                        Text("\(GlassApp.allCases.count) 个应用")
                            .font(.caption)
                            .foregroundStyle(AppTheme.subInk)
                    }

                    // 应用卡片
                    VStack(spacing: 12) {
                        ForEach(GlassApp.allCases) { app in
                            NavigationLink {
                                destination(for: app)
                            } label: {
                                AppCard(app: app)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("\(app.name)：\(app.subtitle)")
                        }
                    }

                    // 操作提示
                    SoftCard {
                        Label("操作前，先退出目标 App", systemImage: "hand.raised.forward")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(AppTheme.ink)
                        Text("完成设置后，重新打开对应应用即可。每个应用的设置单独管理。")
                            .font(.caption)
                            .foregroundStyle(AppTheme.subInk)
                    }

                    // 页脚
                    VStack(spacing: 2) {
                        Text("玻璃助手 1.5.2 · 基于 WCDuoGlass")
                            .font(.caption2)
                            .foregroundStyle(AppTheme.subInk)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 2)
                }
                .padding(.horizontal, 18)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .background(AppTheme.gradient.ignoresSafeArea())
            .navigationBarHidden(true)
            .sheet(isPresented: $showAbout) {
                AboutView()
            }
        }
    }

    @ViewBuilder
    private func destination(for app: GlassApp) -> some View {
        switch app {
        case .wechat:
            WeChatModuleView(model: model)
        case .qq:
            QQModuleView()
        case .x:
            OtherModuleView(app: .x)
        case .jd:
            OtherModuleView(app: .jd)
        case .weibo:
            OtherModuleView(app: .weibo)
        }
    }
}

// MARK: - 应用卡片

private struct AppCard: View {
    let app: GlassApp

    var body: some View {
        SoftCard {
            HStack(spacing: 14) {
                BrandBadge(app: app, size: 52)
                VStack(alignment: .leading, spacing: 5) {
                    Text(app.name)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(AppTheme.ink)
                    Text(app.subtitle)
                        .font(.caption)
                        .foregroundStyle(AppTheme.subInk)
                    HStack(spacing: 6) {
                        ForEach(app.tags, id: \.self) { tag in
                            PillTag(text: tag, color: app.tint)
                        }
                    }
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AppTheme.subInk.opacity(0.6))
            }
        }
    }
}
