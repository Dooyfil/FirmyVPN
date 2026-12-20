import SwiftUI
import UIKit

struct HomeView: View {
    @EnvironmentObject var state: AppState
    @EnvironmentObject var vpn: VPNController
    var onOpenServers: () -> Void = {}
    var onOpenSpeed: () -> Void = {}

    @State private var showLog = false
    @State private var appeared = false

    private var busy: Bool { state.phase == .connecting || state.phase == .switching }
    private var on: Bool { state.phase == .connected }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    heroCard
                        .reveal(0.02)

                    PowerButton(isOn: on, busy: busy) { state.toggle() }
                        .padding(.vertical, 6)
                        .reveal(0.08)

                    serverCard
                        .reveal(0.14)

                    trafficCard
                        .reveal(0.20)

                    quickActions
                        .reveal(0.26)
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 48)
            }
            .background(Color.clear)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("FIRMYVPN")
                        .font(.system(size: 13, weight: .heavy, design: .rounded))
                        .tracking(3)
                        .foregroundStyle(Theme.text2)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { Haptic.light(); showLog = true } label: {
                        Image(systemName: "doc.plaintext")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(Theme.text1)
                            .frame(width: 36, height: 36)
                            .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Theme.line, lineWidth: 1))
                    }
                }
            }
            .sheet(isPresented: $showLog) { LogsView() }
        }
    }

    // MARK: - Hero / status

    private var heroCard: some View {
        GlassCard(glow: on ? .white : .clear, radius: 30, padding: 20) {
            VStack(spacing: 16) {
                HStack(alignment: .top, spacing: 12) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Защита")
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                            .foregroundStyle(Theme.text3)
                            .tracking(0.5)
                        Text(state.phase.label)
                            .font(.system(size: 30, weight: .bold, design: .rounded))
                            .foregroundStyle(on ? Theme.ok : Theme.text1)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                            .contentTransition(.opacity)
                            .animation(.easeInOut(duration: 0.25), value: state.phase)
                    }
                    Spacer(minLength: 8)
                    StatusPill(text: state.phase.label, color: pillColor)
                }

                if let err = state.lastError, state.phase == .error {
                    HStack(spacing: 8) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundStyle(Theme.err)
                        Text(err)
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundStyle(Theme.err.opacity(0.95))
                            .lineLimit(3)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(12)
                    .background(Theme.err.opacity(0.10), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }

                HStack(spacing: 12) {
                    metricMini(title: "Пинг", value: pingValue, icon: "timer")
                    metricMini(title: "Сессия", value: sessionValue, icon: "clock")
                    metricMini(title: "Протокол", value: protoValue, icon: "shield.lefthalf.filled")
                }
            }
        }
    }

    private func metricMini(title: String, value: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(Theme.text3)
                Text(title)
                    .font(.system(size: 10, weight: .medium, design: .rounded))
                    .foregroundStyle(Theme.text3)
                    .lineLimit(1)
            }
            Text(value)
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.text1)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Color.white.opacity(0.07), lineWidth: 1))
    }

    private var pillColor: Color {
        switch state.phase {
        case .connected: return Theme.ok
        case .connecting, .switching: return Theme.warn
        case .error: return Theme.err
        case .disconnected: return Theme.text3
        }
    }

    private var pingValue: String {
        let p = state.selectedServer?.ping ?? -1
        return p < 0 ? "—" : "\(p) мс"
    }
    private var sessionValue: String {
        guard let since = vpn.connectedSince, on else { return "—" }
        return elapsed(since)
    }
    private var protoValue: String {
        state.selectedServer?.protocolShort ?? "—"
    }

    // MARK: - Server

    private var serverCard: some View {
        Button { Haptic.light(); onOpenServers() } label: {
            GlassCard(glow: on ? .white : .clear, radius: 24, padding: 16) {
                HStack(spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Color.white.opacity(0.10))
                            .frame(width: 48, height: 48)
                            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Theme.line2, lineWidth: 1))
                        Text(protocolGlyph(state.selectedServer?.protocolName ?? ""))
                            .font(.system(size: 14, weight: .heavy, design: .rounded))
                            .foregroundStyle(Theme.text1)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text(state.selectedServer?.title ?? "Сервер не выбран")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundStyle(Theme.text1)
                            .lineLimit(1)
                        Text(state.selectedServer.map { "\($0.host):\($0.port)" } ?? "Откройте вкладку «Серверы»")
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundStyle(Theme.text3)
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Theme.text3)
                        .frame(width: 28, height: 28)
                        .background(Color.white.opacity(0.06), in: Circle())
                }
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Traffic

    private var trafficCard: some View {
        GlassCard(radius: 26, padding: 18) {
            VStack(spacing: 14) {
                HStack {
                    SectionTitle(text: "Трафик")
                    Spacer()
                    if on {
                        Text("LIVE")
                            .font(.system(size: 9, weight: .heavy, design: .rounded))
                            .tracking(1.2)
                            .foregroundStyle(Theme.ok)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Theme.ok.opacity(0.12), in: Capsule())
                    }
                }

                HStack(spacing: 10) {
                    speedTile(icon: "arrow.down", title: "Скачивание", value: Double(state.stats.downSpeed))
                    speedTile(icon: "arrow.up", title: "Отдача", value: Double(state.stats.upSpeed))
                }

                HStack(spacing: 10) {
                    infoTile(icon: "arrow.down.circle", title: "Получено", value: byteString(state.stats.downTot))
                    infoTile(icon: "arrow.up.circle", title: "Отправлено", value: byteString(state.stats.upTot))
                }
            }
        }
    }

    private func speedTile(icon: String, title: String, value: Double) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Theme.text1)
                    .frame(width: 24, height: 24)
                    .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 7, style: .continuous))
                Text(title)
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(Theme.text3)
                    .lineLimit(1)
            }
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                AnimatedNumber(value: value / 1024, format: value >= 1024 * 1024 ? "%.0f" : "%.1f")
                    .foregroundStyle(Theme.text1)
                Text(value >= 1024 * 1024 ? "МБ/с" : "КБ/с")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(Theme.text3)
            }
            Text(byteString(Int64(value)) + "/с")
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundStyle(Theme.text3)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Color.white.opacity(0.08), lineWidth: 1))
    }

    private func infoTile(icon: String, title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Theme.text3)
                Text(title)
                    .font(.system(size: 10, weight: .medium, design: .rounded))
                    .foregroundStyle(Theme.text3)
                    .lineLimit(1)
            }
            Text(value)
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.text1)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color.white.opacity(0.04), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Color.white.opacity(0.07), lineWidth: 1))
    }

    // MARK: - Quick actions

    private var quickActions: some View {
        VStack(spacing: 12) {
            SectionTitle(text: "Быстрые действия")
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                quickAction(title: "Самый быстрый", icon: "bolt.fill", active: false) {
                    Haptic.medium()
                    pickFastest()
                }
                quickAction(title: "Пинг сервера", icon: "antenna.radiowaves.left.and.right", active: false) {
                    Haptic.light()
                    pingSelected()
                }
                quickAction(title: "Тест скорости", icon: "speedometer", active: false) {
                    Haptic.light(); onOpenSpeed()
                }
                quickToggleAction(title: "Kill switch", icon: "lock.shield",
                                  isOn: Binding(get: { state.settings.killSwitch }, set: { v in state.settings.killSwitch = v; state.save() }))
                quickToggleAction(title: "Блок. рекламы", icon: "hand.raised.slash",
                                  isOn: Binding(get: { state.settings.blockAds }, set: { v in state.settings.blockAds = v; state.save() }))
                quickToggleAction(title: "Автоподключ.", icon: "power.circle",
                                  isOn: Binding(get: { state.settings.autoConnect }, set: { v in state.settings.autoConnect = v; state.save() }))
            }
        }
    }

    private func quickAction(title: String, icon: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(active ? .black : Theme.text1)
                    .frame(width: 34, height: 34)
                    .background(active ? Color.white : Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                Text(title)
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(Theme.text1)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .padding(12)
            .frame(maxWidth: .infinity, minHeight: 62, alignment: .leading)
            .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Theme.line, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private func quickToggleAction(title: String, icon: String, isOn: Binding<Bool>) -> some View {
        Button {
            Haptic.light()
            withAnimation(.spring(response: 0.28, dampingFraction: 0.75)) { isOn.wrappedValue.toggle() }
        } label: {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(isOn.wrappedValue ? .black : Theme.text2)
                    .frame(width: 34, height: 34)
                    .background(isOn.wrappedValue ? Color.white : Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(Theme.text1)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                        .multilineTextAlignment(.leading)
                    Text(isOn.wrappedValue ? "Вкл" : "Выкл")
                        .font(.system(size: 10, weight: .medium, design: .rounded))
                        .foregroundStyle(Theme.text3)
                }
                Spacer(minLength: 0)
            }
            .padding(12)
            .frame(maxWidth: .infinity, minHeight: 62, alignment: .leading)
            .background(isOn.wrappedValue ? Color.white.opacity(0.10) : Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(isOn.wrappedValue ? Color.white.opacity(0.35) : Theme.line, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Helpers

    private func protocolGlyph(_ p: String) -> String {
        switch p.lowercased() {
        case "vless": return "VL"
        case "vmess": return "VM"
        case "trojan": return "TR"
        case "shadowsocks", "ss": return "SS"
        case "hysteria2", "hy2": return "H2"
        case "tuic": return "TU"
        case "anytls": return "AT"
        case "": return "?"
        default: return String(p.prefix(2)).uppercased()
        }
    }

    private func elapsed(_ since: Date) -> String {
        let s = max(0, Int(Date().timeIntervalSince(since)))
        let h = s / 3600, m = (s % 3600) / 60, sec = s % 60
        if h > 0 { return String(format: "%d:%02d:%02d", h, m, sec) }
        return String(format: "%d:%02d", m, sec)
    }

    private func pingSelected() {
        guard let srv = state.selectedServer, let idx = state.servers.firstIndex(where: { $0.id == srv.id }) else { return }
        state.ping(idx)
    }

    private func pickFastest() {
        guard !state.servers.isEmpty else { return }
        Task {
            await state.pingAll()
            if let best = state.servers.filter({ $0.ping >= 0 }).min(by: { $0.ping < $1.ping }) {
                state.switchTo(best)
                Haptic.success()
            }
        }
    }
}

func byteString(_ bytes: Int64) -> String {
    let b = Double(max(0, bytes))
    if b >= 1_073_741_824 { return String(format: "%.2f ГБ", b / 1_073_741_824) }
    if b >= 1_048_576 { return String(format: "%.1f МБ", b / 1_048_576) }
    if b >= 1024 { return String(format: "%.0f КБ", b / 1024) }
    return "\(Int(b)) Б"
}