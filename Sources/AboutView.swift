import SwiftUI

// MARK: - 关于 / 版权页
//
// 包含两部分版权信息：
//   - 上游原仓库版权（PIE-xu/WCDuoGlass，GPL-3.0）+ 可点击跳转仓库链接
//   - 本地定制版权：作者 QQ、交流群，以及点击跳转的加群链接
//
// 关于页 / 版权页的仓库跳转链接统一指向本项目开源仓库。
// 加群链接使用 mqqapi:// scheme，需在 Info.plist 的 LSApplicationQueriesSchemes
// 里声明 mqqapi（见 project.yml），否则 canOpenURL 会返回 false。

struct AboutView: View {
    // 上游原仓库（版权署名用）
    private let upstreamName = "WCDuoGlass"
    private let upstreamAuthor = "PIE-xu"
    // 本项目开源仓库（关于页/版权页跳转链接统一指向这里）
    private let repoURL = "https://github.com/Jsign-js/WCDuoGlass-Custom"

    // 本地定制版权
    private let authorQQ = "35671081"
    private let groupNumber = "692397089"
    private let groupJoinURL = "mqqapi://card/show_pslcard?src_type=internal&version=1&uin=692397089&card_type=group"

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // App 标识
                    VStack(spacing: 8) {
                        Image(systemName: "sparkles.rectangle.stack.fill")
                            .font(.system(size: 52))
                            .foregroundStyle(.tint)
                        Text("微信玻璃开关 · 定制版")
                            .font(.title3)
                            .fontWeight(.semibold)
                        Text("基于 WCDuoGlass 修改 · 新增 QQ 灰度说明与交流信息")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)

                    // 上游版权
                    AboutCard(title: "开源仓库", systemImage: "link") {
                        Text("本项目基于 \(upstreamAuthor) 的 \(upstreamName) 修改而来，遵循 GPL-3.0 开源协议，源码已公开。")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                        Link(destination: URL(string: repoURL)!) {
                            HStack {
                                Image(systemName: "arrow.up.right.square")
                                Text("查看开源仓库 github.com/Jsign-js/WCDuoGlass-Custom")
                                    .font(.footnote)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                            }
                            .padding(10)
                            .background(Color(.tertiarySystemBackground), in: RoundedRectangle(cornerRadius: 8))
                        }
                        Text("worse_query 沙盒扩展来自 forcequitOS/worse_query（GPL-3.0），版权归原作者所有。")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    // 本地定制版权
                    AboutCard(title: "定制与交流", systemImage: "person.2") {
                        AboutKVRow(k: "作者 QQ", v: authorQQ)
                        AboutKVRow(k: "交流群", v: groupNumber)

                        Link(destination: URL(string: groupJoinURL)!) {
                            HStack {
                                Image(systemName: "bubble.left.and.bubble.right.fill")
                                Text("点击加入交流群")
                                    .fontWeight(.semibold)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                            }
                            .foregroundStyle(.white)
                            .padding(12)
                            .background(Color.accentColor, in: RoundedRectangle(cornerRadius: 10))
                        }
                        .accessibilityLabel("点击加入交流群 \(groupNumber)")

                        Text("若点击无反应，请确认已安装 QQ，或长按复制群号 \(groupNumber) 在 QQ 内搜索加入。")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    // 免责声明
                    AboutCard(title: "免责声明", systemImage: "hand.raised") {
                        Text("本工具仅用于技术研究与学习，改写第三方 App 私有数据可能违反其用户协议。请勿用于非法用途、批量操作或规避风控，因此产生的账号或设备风险由使用者自行承担。")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(16)
            }
            .navigationTitle("关于")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

// MARK: - 局部组件

private struct AboutCard<Content: View>: View {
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

private struct AboutKVRow: View {
    let k: String
    let v: String
    var body: some View {
        HStack {
            Text(k).font(.footnote).foregroundStyle(.secondary)
            Spacer()
            Text(v).font(.system(.footnote, design: .monospaced)).textSelection(.enabled)
        }
    }
}
