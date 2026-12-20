import SwiftUI

@main
struct FirmyVPNApp: App {
    @StateObject private var state = AppState()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(state)
                .environmentObject(state.vpn)
                .preferredColorScheme(.dark)
                .tint(.white)
                .onOpenURL { url in
                    switch url.scheme?.lowercased() {
                    case "firmyvpn":
                        if url.host == "toggle" { state.toggle() }
                    default:
                        _ = state.importText(url.absoluteString, source: "manual")
                    }
                }
        }
    }
}

struct RootView: View {
    @EnvironmentObject var state: AppState
    @Environment(\.scenePhase) private var scenePhase
    @State private var tab = 0

    init() {
        let appearance = UITabBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backgroundEffect = UIBlurEffect(style: .systemUltraThinMaterialDark)
        appearance.backgroundColor = UIColor(white: 0.05, alpha: 0.55)
        appearance.shadowColor = UIColor.white.withAlphaComponent(0.08)

        let normal = appearance.stackedLayoutAppearance.normal
        normal.iconColor = UIColor.white.withAlphaComponent(0.42)
        normal.titleTextAttributes = [.foregroundColor: UIColor.white.withAlphaComponent(0.42), .font: UIFont.systemFont(ofSize: 10, weight: .semibold)]

        let selected = appearance.stackedLayoutAppearance.selected
        selected.iconColor = UIColor.white
        selected.titleTextAttributes = [.foregroundColor: UIColor.white, .font: UIFont.systemFont(ofSize: 10, weight: .bold)]

        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }

    var body: some View {
        ZStack {
            AuroraBackground()
            TabView(selection: $tab) {
                HomeView(onOpenServers: { withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) { tab = 1 } },
                         onOpenSpeed: { withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) { tab = 3 } })
                    .tabItem { Label("Главная", systemImage: "shield.lefthalf.filled") }
                    .tag(0)
                ServersView()
                    .tabItem { Label("Серверы", systemImage: "server.rack") }
                    .tag(1)
                ImportView()
                    .tabItem { Label("Импорт", systemImage: "square.and.arrow.down") }
                    .tag(2)
                SpeedTestView()
                    .tabItem { Label("Скорость", systemImage: "gauge.with.dots.needle.67percent") }
                    .tag(3)
                SettingsView()
                    .tabItem { Label("Настройки", systemImage: "slider.horizontal.3") }
                    .tag(4)
            }
            .tint(.white)
            .scaleEffect(x: CGFloat(state.settings.uiScaleX),
                         y: CGFloat(state.settings.uiScaleY),
                         anchor: .top)
            .padding(.vertical, max(0, (state.settings.uiScaleZ - 1) * 28))
            .animation(.spring(response: 0.35, dampingFraction: 0.85), value: state.settings.uiScaleX)
            .animation(.spring(response: 0.35, dampingFraction: 0.85), value: state.settings.uiScaleY)
            .animation(.spring(response: 0.35, dampingFraction: 0.85), value: state.settings.uiScaleZ)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        }
        .onChange(of: scenePhase) { p in
            guard p == .active else { return }
            Task {
                await state.vpn.prepare()
                if state.settings.autoConnect,
                   state.vpn.status == .invalid || state.vpn.status == .disconnected,
                   state.selectedServer != nil {
                    await state.connect()
                }
            }
        }
    }
}