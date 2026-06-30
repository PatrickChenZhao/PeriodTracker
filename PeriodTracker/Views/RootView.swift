import SwiftUI

struct RootView: View {
    var body: some View {
        TabView {
            DashboardView()
                .tabItem {
                    Label("首页", systemImage: "heart.text.square")
                }

            AnalysisView()
                .tabItem {
                    Label("统计", systemImage: "chart.bar.xaxis")
                }

            KnowledgeView()
                .tabItem {
                    Label("科普", systemImage: "book.closed")
                }
        }
        .tint(.pink)
    }
}

#Preview {
    RootView()
        .modelContainer(PreviewData.container)
}
