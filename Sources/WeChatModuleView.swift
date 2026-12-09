import SwiftUI

// MARK: - 微信详情页（仿二开版 WeChatModuleView）
//
// 账号缓存列表（每个缓存一个开关状态）+ 液态玻璃 / Duo 搜索样式两个真实开关
// + 重新打开生效说明 + 操作日志。数据层沿用原版 PBCoder 实验缓存接口。

struct WeChatModuleView: View {
    @ObservedObject var model: AppModel

    @State private var liquidOn = false
    @State private var duoOn = false
    @State private var liquidStatus = "尚未读取状态"
    @State private var duoStatus = "尚未读取状态"
    @State private var showLog = false

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                // 头图
                VStack(spacing: 8) {
                    BrandBadge(app: .wechat, size: 64)
                    Text("WeChat")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.ink)
                    Text("让日常交流多一点通透")
                        .font(.caption)
                        .foregroundStyle(AppTheme.subInk)
                    HStack(spacing: 8) {
                        PillTag(text: "按账号缓存开启", color: AppTheme.wechatGreen)
                        PillTag(text: "Duo 搜索样式", color: AppTheme.wechatGreen)
                    }
                }
                .frame(maxWidth: .infinity)

                // 账号缓存列表卡
                SoftCard {
                    Label("账号缓存", systemImage: "person.2.fill")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(AppTheme.ink)

                    if model.exptDirectories.isEmpty {
                        Button {
                            Task { await model.locateDirectories() }
                        } label: {
                            Label("定位微信账号缓存", systemImage: "magnifyingglass")
                                .font(.footnote)
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        .disabled(model.busy)
                    } else {
                        ForEach(model.exptDirectories, id: \.self) { dir in
                            let selected = model.selectedDirectory == dir
                            Button {
                                model.selectedDirectory = dir
                                refreshStates()
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: "person.crop.circle.fill")
                                        .font(.system(size: 24))
                                        .foregroundStyle(AppTheme.wechatGreen.opacity(0.75))
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(displayName(for: dir))
                                            .font(.system(size: 14, weight: .semibold))
                                            .foregroundStyle(AppTheme.ink)
                                        Text(shortID(for: dir))
                                            .font(.caption2)
                                            .foregroundStyle(AppTheme.subInk)
                                    }
                                    Spacer()
                                    Text(selected ? "已选中" : "未开启")
                                        .font(.caption2)
                                        .foregroundStyle(selected ? AppTheme.wechatGreen : AppTheme.subInk)
                                    Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                                        .foregroundStyle(selected ? AppTheme.wechatGreen : AppTheme.subInk.opacity(0.4))
                                }
                                .padding(.vertical, 6)
                            }
                            .buttonStyle(.plain)
                        }
                        Text("以本地缓存目录区分账号，短标识不代表微信号")
                            .font(.caption2)
                            .foregroundStyle(AppTheme.subInk)
                    }
                }

                // 液态玻璃开关（真实）
                SoftCard {
                    SettingToggleRow(
                        systemImage: "sparkles.rectangle.stack",
                        tint: AppTheme.wechatGreen,
                        title: "液态玻璃",
                        subtitle: "悬浮标签栏与玻璃控件",
                        isOn: Binding(
                            get: { liquidOn },
                            set: { newValue in
                                liquidOn = newValue
                                Task {
                                    let r = await model.setState(for: .liquidGlass, on: newValue)
                                    liquidOn = r.on
                                    liquidStatus = r.status
                                }
                            }
                        ),
                        disabled: model.busy || model.selectedDirectory == nil
                    )
                    if model.selectedDirectory != nil {
                        Text(liquidStatus)
                            .font(.caption2)
                            .foregroundStyle(AppTheme.subInk)
                    }
                }

                // Duo 搜索样式开关（真实，第二 key）
                SoftCard {
                    SettingToggleRow(
                        systemImage: "magnifyingglass",
                        tint: AppTheme.wechatGreen,
                        title: "Duo 搜索样式",
                        subtitle: "独立的搜索页样式选项",
                        isOn: Binding(
                            get: { duoOn },
                            set: { newValue in
                                duoOn = newValue
                                Task {
                                    let r = await model.setState(for: .duoSearch, on: newValue)
                                    duoOn = r.on
                                    duoStatus = r.status
                                }
                            }
                        ),
                        disabled: model.busy || model.selectedDirectory == nil
                    )
                    Text("此项受微信的设备适配限制，直板机可能没有变化；无需开启它来配合液态玻璃。")
                        .font(.caption2)
                        .foregroundStyle(AppTheme.subInk)
                }

                // 重新打开生效说明
                SoftCard {
                    Label("重新打开微信即可生效", systemImage: "arrow.triangle.2.circlepath")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(AppTheme.ink)
                    Text("开启前先从后台完全退出微信。关闭开关时，会优先恢复修改前的状态；若没有原始记录，则写入关闭值。切换微信账号后，请为对应缓存单独设置。")
                        .font(.caption)
                        .foregroundStyle(AppTheme.subInk)
                }

                // 日志与工具入口
                HStack(spacing: 12) {
                    Button {
                        showLog = true
                    } label: {
                        Label("操作日志", systemImage: "doc.text")
                            .font(.footnote)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)

                    Button {
                        Task { await model.probeSandbox() }
                    } label: {
                        Label("检测沙盒", systemImage: "bolt.horizontal.circle")
                            .font(.footnote)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .disabled(model.busy)
                }

                if model.busy {
                    HStack(spacing: 8) {
                        ProgressView()
                        Text("处理中…").font(.caption).foregroundStyle(AppTheme.subInk)
                    }
                }

                // 页脚
                VStack(spacing: 2) {
                    Text("缓存与签名设置")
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
        .navigationTitle("WeChat")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            if model.exptDirectories.isEmpty { await model.locateDirectories() }
            refreshStates()
        }
        .sheet(isPresented: $showLog) {
            NavigationStack {
                ScrollView {
                    Text(model.log.isEmpty ? "还没有操作日志" : model.log)
                        .font(.system(.footnote, design: .monospaced))
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                }
                .navigationTitle("WeChat 日志")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("完成") { showLog = false }
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        if !model.log.isEmpty {
                            ShareLink(item: model.log) {
                                Image(systemName: "square.and.arrow.up")
                            }
                        }
                    }
                }
            }
        }
    }

    /// 读取两个开关的当前状态（选中缓存变化 / 页面出现时）。
    private func refreshStates() {
        guard model.selectedDirectory != nil else { return }
        Task {
            let liquid = await model.readState(for: .liquidGlass)
            liquidOn = liquid.on
            liquidStatus = liquid.status
            let duo = await model.readState(for: .duoSearch)
            duoOn = duo.on
            duoStatus = duo.status
        }
    }

    /// 用缓存路径最后两段拼出短标识，避免暴露完整路径。
    private func shortID(for dir: String) -> String {
        let parts = dir.split(separator: "/").suffix(2).map(String.init)
        return parts.joined(separator: "/")
    }

    private func displayName(for dir: String) -> String {
        guard let idx = model.exptDirectories.firstIndex(of: dir) else { return "账号缓存" }
        return "账号缓存 \(idx + 1)"
    }
}
