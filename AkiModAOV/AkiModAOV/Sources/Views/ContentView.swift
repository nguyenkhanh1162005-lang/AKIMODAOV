import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        TabView(selection: $appState.selectedTab) {
            MergeView()
                .tabItem {
                    Label("Gộp File", systemImage: "arrow.triangle.merge")
                }
                .tag(0)

            ModStoreView()
                .tabItem {
                    Label("Kho Mod", systemImage: "square.grid.2x2")
                }
                .tag(1)

            OverwriteView()
                .tabItem {
                    Label("Đè File", systemImage: "arrow.down.to.line.compact")
                }
                .tag(2)

            PatchView()
                .tabItem {
                    Label("Patch", systemImage: "arrow.left.arrow.right")
                }
                .tag(3)

            FolderView()
                .tabItem {
                    Label("Thư Mục", systemImage: "folder")
                }
                .tag(4)

            SettingsView()
                .tabItem {
                    Label("Cài Đặt", systemImage: "gearshape")
                }
                .tag(5)
        }
        .accentColor(AkiTheme.accent)
        .onAppear {
            setupTabBarAppearance()
        }
    }

    private func setupTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(AkiTheme.tabBar)
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
}
