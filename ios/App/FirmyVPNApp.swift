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
            .modifier(FitToScreen(scaleX: state.settings.uiScaleX, scaleY: state.settings.uiScaleY, extra: state.settings.uiScaleZ))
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

/// Аккуратное масштабирование под экран: не даёт контенту вылезать за края.
private struct FitToScreen: ViewModifier {
    let scaleX: Double
    let scaleY: Double
    let extra: Double

    func body(content: Content) -> some View {
        GeometryReader { geo in
            let sx = CGFloat(min(max(scaleX, 0.75), 1.25))
            let sy = CGFloat(min(max(scaleY, 0.75), 1.25))
            let pad = CGFloat(max(0, (extra - 1) * 24))
            content
                .frame(width: geo.size.width / sx, height: geo.size.height / sy)
                .scaleEffect(x: sx, y: sy, anchor: .top)
                .padding(.top, pad)
                .frame(width: geo.size.width, height: geo.size.height, alignment: .top)
                .clipped()
                .animation(.spring(response: 0.35, dampingFraction: 0.85), value: scaleX)
                .animation(.spring(response: 0.35, dampingFraction: 0.85), value: scaleY)
                .animation(.spring(response: 0.35, dampingFraction: 0.85), value: extra)
        }
    }
}