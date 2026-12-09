import SwiftUI

// MARK: - 根视图
//
// 采用二开版式的单页应用列表（AppHubView）作为入口，
// 各应用详情页通过 NavigationLink 进入。微信数据层功能保留在 WeChatModuleView 内。

struct ContentView: View {
    @ObservedObject var model: AppModel

    var body: some View {
        AppHubView(model: model)
    }
}
