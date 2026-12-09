import SwiftUI

// MARK: - 关于 / 版权页（仿二开版「关于玻璃助手」）
//
// 首页右上角 ⓘ 弹出。含两部分版权：
//   - 上游原仓库（PIE-xu/WCDuoGlass，GPL-3.0）+ 跳转本项目开源仓库链接
//   - 本地定制版权：作者 QQ、交流群，以及点击跳转的加群链接

struct AboutView: View {
    private let upstreamName = "WCDuoGlass"
    private let upstreamAuthor = "PIE-xu"
    private let repoURL = "https://github.com/Jsign-js/WCDuoGlass-Custom"

    private let authorQQ = "35671081"
    private let groupNumber = "692397089"
    private let groupJoinURL = "mqqapi://card/show_pslcard?src_type=internal&version=1&uin=692397089&card_type=group"

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    // App 标识
                    VStack(spacing: 8) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(LinearGradient(
                                    colors: [Color.white, Color(uiColor: UIColor(red: 0.93, green: 0.96, blue: 1, alpha: 1))],
                                    startPoint: .topLeading, endPoint: .bottomTrailing))
                            Image(systemName: "square.stack.3d.up.fill")
                                .font(.system(size: 38))
                                .foregroundStyle(AppTheme.accentBlue)
                        }
                        .frame(width: 72, height: 72)
                        .shadow(color: .black.opacity(0.08), radius: 10, x: 0, y: 5)

                        Text("关于玻璃助手")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundStyle(AppTheme.ink)
                        Text("玻璃助手 1.5.2")
                            .font(.caption)
                            .foregroundStyle(AppTheme.subInk)
                        Text("基于 WCDuoGlass")
                            .font(.caption2)
                            .foregroundStyle(AppTheme.subInk.opacity(0.8))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 4)

                    // 开源仓库
                    SoftCard {
                        Label("开源仓库", systemImage: "link")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(AppTheme.ink)
                        Text("本项目基于 \(upstreamAuthor) 的 \(upstreamName) 修改而来，遵循 GPL-3.0 开源协议，源码已公开。")
                            .font(.caption)
                            .foregroundStyle(AppTheme.subInk)
                        Link(destination: URL(string: repoURL)!) {
                            HStack {
                                Image(systemName: "arrow.up.right.square")
                                Text("查看开源仓库")
                                    .font(.footnote)
                                Spacer()
                                Image(systemName: "chevron.right").font(.caption)
                            }
                            .padding(10)
                            .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 10))
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(AppTheme.subInk.opacity(0.15), lineWidth: 1))
                        }
                        Text("worse_query 沙盒扩展来自 forcequitOS/worse_query（GPL-3.0），版权归原作者所有。")
                            .font(.caption2)
                            .foregroundStyle(AppTheme.subInk)
                    }

                    // 定制与交流
                    SoftCard {
                        Label("定制与交流", systemImage: "person.2.fill")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(AppTheme.ink)
                        AboutKVRow(k: "作者 QQ", v: authorQQ)
                        AboutKVRow(k: "交流群", v: groupNumber)

                        Link(destination: URL(string: groupJoinURL)!) {
                            HStack {
                                Image(systemName: "bubble.left.and.bubble.right.fill")
                                Text("点击加入交流群")
                                    .fontWeight(.semibold)
                                Spacer()
                                Image(systemName: "chevron.right").font(.caption)
                            }
                            .foregroundStyle(.white)
                            .padding(12)
                            .background(AppTheme.accentBlue, in: RoundedRectangle(cornerRadius: 12))
                        }
                        .accessibilityLabel("点击加入交流群 \(groupNumber)")

                        Text("若点击无反应，请确认已安装 QQ，或长按复制群号 \(groupNumber) 在 QQ 内搜索加入。")
                            .font(.caption2)
                            .foregroundStyle(AppTheme.subInk)
                    }

                    // 免责声明
                    SoftCard {
                        Label("免责声明", systemImage: "hand.raised")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(AppTheme.ink)
                        Text("本工具仅用于技术研究与学习，改写第三方 App 私有数据可能违反其用户协议。请勿用于非法用途、批量操作或规避风控，因此产生的账号或设备风险由使用者自行承担。")
                            .font(.caption2)
                            .foregroundStyle(AppTheme.subInk)
                    }

                    VStack(spacing: 2) {
                        Text("基于 WCDuoGlass · GPL-3.0-or-later")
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
            .navigationTitle("关于")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

private struct AboutKVRow: View {
    let k: String
    let v: String
    var body: some View {
        HStack {
            Text(k).font(.caption).foregroundStyle(AppTheme.subInk)
            Spacer()
            Text(v).font(.system(.caption, design: .monospaced)).textSelection(.enabled).foregroundStyle(AppTheme.ink)
        }
        .padding(.top, 2)
    }
}
