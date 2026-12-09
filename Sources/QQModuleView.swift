import SwiftUI

// MARK: - QQ 详情页（仿二开版 QQModuleView，灰度提示为主）
//
// 设计说明：QQ 的液态玻璃由「服务端灰度 + 本地开关」双重控制：
//   · 开关写在 QQ 的 UnitedConfig（MMKV）：_mmkv.UnitedConfig.storage
//     key = qq_liquid_glass_enabled_key_switch
//   · 该文件带 grayEnabled / userEnabled / grayValue 三层门控。
//   · 账号不在腾讯灰度名单时，服务端下发 grayEnabled=0，本地写 1 也会被忽略。
//
// 本工具不含对 QQ MMKV 的强制伪造能力（那属于 hook 路线）。
// 因此 QQ 页的核心职责是：明确告知灰度限制 + 给出正确操作与排查步骤，避免误判为"没效果=工具坏了"。

struct QQModuleView: View {
    private let requiredVersion = "QQ 9.3.90.610"

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                // 头图
                VStack(spacing: 8) {
                    BrandBadge(app: .qq, size: 64)
                    Text("QQ 液态玻璃")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.ink)
                    Text("按账号开启，缺失图标自动补齐")
                        .font(.caption)
                        .foregroundStyle(AppTheme.subInk)
                    HStack(spacing: 8) {
                        PillTag(text: "适配 QQ 9.3.90", color: AppTheme.accentBlue)
                        PillTag(text: "已有资源不覆盖", color: AppTheme.accentBlue)
                    }
                }
                .frame(maxWidth: .infinity)

                // 底栏示意（消息 / 联系人 / 动态）
                HStack(spacing: 0) {
                    ForEach(["消息", "联系人", "动态"], id: \.self) { item in
                        VStack(spacing: 4) {
                            Image(systemName: item == "消息" ? "bubble.left.fill" : (item == "联系人" ? "person.fill" : "wind"))
                                .font(.system(size: 16))
                            Text(item).font(.caption2)
                        }
                        .frame(maxWidth: .infinity)
                        .foregroundStyle(item == "消息" ? AppTheme.accentBlue : AppTheme.subInk)
                    }
                }
                .padding(.vertical, 12)
                .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 16))
                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 3)

                // 醒目灰度警示
                SoftCard {
                    Label("灰度测试功能 · 可能不生效", systemImage: "exclamationmark.triangle.fill")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.orange)
                    Text("QQ 的液态玻璃由腾讯服务端灰度名单控制，本工具无法强制开启。")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(AppTheme.ink)
                    Text("只有账号已进入腾讯灰度，本地开关才会画出玻璃效果；未灰度的账号即使写入开关也不会有变化。这不是操作错误，也不是工具故障。")
                        .font(.caption)
                        .foregroundStyle(AppTheme.subInk)
                }

                // 生效条件
                SoftCard {
                    Label("生效条件", systemImage: "checkmark.seal")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(AppTheme.ink)
                    QQKVRow(k: "适配版本", v: requiredVersion)
                    QQKVRow(k: "控制方式", v: "服务端灰度 + 本地开关")
                    QQKVRow(k: "强制开启", v: "不支持（依赖账号灰度）")
                    QQKVRow(k: "开关位置", v: "QQ 容器 / MMKV")
                }

                // 三层门控
                SoftCard {
                    Label("三层灰度门控", systemImage: "lock.trianglebadge.exclamationmark")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(AppTheme.ink)
                    Text("QQ 读取液态玻璃开关时，会依次检查：服务端灰度值（grayEnabled）、账号灰度（userEnabled）、本地开关值（grayValue）。三者需同时满足，玻璃才会渲染。")
                        .font(.caption)
                        .foregroundStyle(AppTheme.subInk)
                    Text("本工具只能触及最外层的本地开关；服务端下发的灰度值无法在本地伪造。")
                        .font(.caption)
                        .foregroundStyle(AppTheme.subInk)
                }

                // 正确操作
                SoftCard {
                    Label("建议操作（提高命中率）", systemImage: "list.number")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(AppTheme.ink)
                    VStack(alignment: .leading, spacing: 6) {
                        QQStepRow(n: 1, text: "确认 QQ 为 \(requiredVersion)，且已登录并打开过首页一次。")
                        QQStepRow(n: 2, text: "从后台完全上滑退出 QQ（运行时会把内存配置写回，覆盖改动）。")
                        QQStepRow(n: 3, text: "若账号在灰度，重新冷启动 QQ 即可看到玻璃效果。")
                        QQStepRow(n: 4, text: "若仍无变化，基本可判定账号未进腾讯灰度名单——此时无本地解法，只能等待灰度或走 hook 伪造灰度。")
                    }
                }

                // 图标资源（示意）
                SoftCard {
                    Label("图标资源", systemImage: "square.stack.3d.down.right")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(AppTheme.ink)
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("资源完整").font(.system(size: 14, weight: .semibold)).foregroundStyle(AppTheme.ink)
                            Text("只补缺失项，保留已有文件 · 默认与夜间主题")
                                .font(.caption2)
                                .foregroundStyle(AppTheme.subInk)
                        }
                    }
                    Text("操作前，请从后台完全退出 QQ；完成后重新打开 QQ，使用普通模式和默认主题。")
                        .font(.caption2)
                        .foregroundStyle(AppTheme.subInk)
                }

                // 页脚
                VStack(spacing: 2) {
                    Text("当前 QQ 9.3.90.610")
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
        .navigationTitle("QQ")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - 局部组件

private struct QQKVRow: View {
    let k: String
    let v: String
    var body: some View {
        HStack(alignment: .top) {
            Text(k).font(.caption).foregroundStyle(AppTheme.subInk)
            Spacer()
            Text(v).font(.caption).multilineTextAlignment(.trailing).foregroundStyle(AppTheme.ink)
        }
        .padding(.top, 2)
    }
}

private struct QQStepRow: View {
    let n: Int
    let text: String
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Text("\(n).").font(.caption).fontWeight(.semibold).foregroundStyle(AppTheme.accentBlue)
            Text(text).font(.caption).foregroundStyle(AppTheme.subInk)
            Spacer(minLength: 0)
        }
    }
}
