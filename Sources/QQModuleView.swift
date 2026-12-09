import SwiftUI

// MARK: - QQ 模块（灰度提示为主）
//
// 设计说明：QQ 的液态玻璃由「服务端灰度 + 本地开关」双重控制：
//   · 开关写在 QQ 的 UnitedConfig（MMKV）：_mmkv.UnitedConfig.storage
//     key = qq_liquid_glass_enabled_key_switch
//   · 该文件带 grayEnabled / userEnabled / grayValue 三层门控。
//   · 账号不在腾讯灰度名单时，服务端下发 grayEnabled=0，本地写 1 也会被忽略。
//
// 本工具沿用「数据层改缓存」思路，不含对 QQ MMKV 的强制伪造能力（那属于 hook 路线）。
// 因此 QQ 页的核心职责是：明确告知灰度限制 + 给出正确操作与排查步骤，避免误判为"没效果=工具坏了"。
// 这与原作者对 QQ 的处理一致：「此版本暂不提供强制开启」「账号不在服务端灰度里时，本地实验不一定画出玻璃」。

struct QQModuleView: View {
    private let requiredVersion = "QQ 9.3.90.610"
    private let configKey = "qq_liquid_glass_enabled_key_switch"

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // 醒目灰度警示
                    VStack(alignment: .leading, spacing: 10) {
                        Label("灰度测试功能 · 可能不生效", systemImage: "exclamationmark.triangle.fill")
                            .font(.headline)
                            .foregroundStyle(.orange)
                        Text("QQ 的液态玻璃由腾讯服务端灰度名单控制，本工具无法强制开启。")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                        Text("只有账号已进入腾讯灰度，本地开关才会画出玻璃效果；未灰度的账号即使写入开关也不会有变化。这不是操作错误，也不是工具故障。")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .background(Color.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))

                    QQCard(title: "生效条件", systemImage: "checkmark.seal") {
                        QQKVRow(k: "适配版本", v: requiredVersion)
                        QQKVRow(k: "控制方式", v: "服务端灰度 + 本地开关")
                        QQKVRow(k: "强制开启", v: "不支持（依赖账号灰度）")
                        QQKVRow(k: "开关位置", v: "QQ 容器 / MMKV")
                    }

                    QQCard(title: "三层灰度门控", systemImage: "lock.trianglebadge.exclamationmark") {
                        Text("QQ 读取液态玻璃开关时，会依次检查：服务端灰度值（grayEnabled）、账号灰度（userEnabled）、本地开关值（grayValue）。三者需同时满足，玻璃才会渲染。")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                        Text("本工具只能触及最外层的本地开关；服务端下发的灰度值无法在本地伪造。")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }

                    QQCard(title: "开关存储位置", systemImage: "folder") {
                        Text("配置文件：_mmkv.UnitedConfig.storage（MMKV 格式）")
                            .font(.system(.footnote, design: .monospaced))
                            .textSelection(.enabled)
                        Text("开关 key：\(configKey)")
                            .font(.system(.footnote, design: .monospaced))
                            .textSelection(.enabled)
                        Text("容器路径：<QQ Data 容器>/Documents/mmkv 与 Library/Preferences/com.tencent.mqq.plist")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }

                    QQCard(title: "建议操作（提高命中率）", systemImage: "list.number") {
                        VStack(alignment: .leading, spacing: 6) {
                            QQStepRow(n: 1, text: "确认 QQ 为 \(requiredVersion)，且已登录并打开过首页一次。")
                            QQStepRow(n: 2, text: "从后台完全上滑退出 QQ（运行时会把内存配置写回，覆盖改动）。")
                            QQStepRow(n: 3, text: "若账号在灰度，重新冷启动 QQ 即可看到玻璃效果。")
                            QQStepRow(n: 4, text: "若仍无变化，基本可判定账号未进腾讯灰度名单——此时无本地解法，只能等待灰度或走 hook 伪造灰度。")
                        }
                    }

                    // 与微信的对比，解释为什么微信能成、QQ 不行
                    QQCard(title: "为什么微信能改、QQ 不行？", systemImage: "questionmark.circle") {
                        Text("微信：clicfg_ios26_redesign_enabled 是可凭空插入的实验 key，无强服务端校验，数据层写入即生效。")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                        Text("QQ：qq_liquid_glass_enabled_key_switch 依赖 UnitedConfig 服务端灰度下发，带 grayEnabled / userEnabled 三层门控，本地写入会被服务端值覆盖或忽略。")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }

                    QQCard(title: "合规提示", systemImage: "hand.raised") {
                        Text("本模块仅作技术研究与状态说明。改写第三方 App 私有数据可能违反其用户协议，请自行评估账号与设备风险，勿用于批量操作或规避风控。")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(16)
            }
            .navigationTitle("QQ · 灰度测试")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

// MARK: - 局部组件

private struct QQCard<Content: View>: View {
    let title: String
    let systemImage: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: systemImage)
                .font(.headline)
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
    }
}

private struct QQKVRow: View {
    let k: String
    let v: String
    var body: some View {
        HStack(alignment: .top) {
            Text(k).font(.footnote).foregroundStyle(.secondary)
            Spacer()
            Text(v).font(.footnote).multilineTextAlignment(.trailing)
        }
    }
}

private struct QQStepRow: View {
    let n: Int
    let text: String
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Text("\(n).").font(.footnote).fontWeight(.semibold).foregroundStyle(.tint)
            Text(text).font(.footnote).foregroundStyle(.secondary)
            Spacer(minLength: 0)
        }
    }
}
