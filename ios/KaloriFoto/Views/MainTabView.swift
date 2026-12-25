import SwiftUI
import SwiftData

enum AppTab: Hashable {
    case today
    case scan
    case history
    case settings
}

struct MainTabView: View {
    @State private var selectedTab: AppTab = .today

    var body: some View {
        TabView(selection: $selectedTab) {
            TodayView(onTapScan: { selectedTab = .scan })
                .tabItem {
                    Label("Hari Ini", systemImage: "house.fill")
                }
                .tag(AppTab.today)

            ScanView(onSaved: { selectedTab = .today })
                .tabItem {
                    Label("Scan Foto", systemImage: "camera.viewfinder")
                }
                .tag(AppTab.scan)

            HistoryView()
                .tabItem {
                    Label("Riwayat", systemImage: "chart.bar.fill")
                }
                .tag(AppTab.history)

            SettingsView()
                .tabItem {
                    Label("Pengaturan", systemImage: "slider.horizontal.3")
                }
                .tag(AppTab.settings)
        }
    }
}
