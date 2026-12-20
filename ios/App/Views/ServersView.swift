import SwiftUI
import UIKit

struct ServersView: View {
    @EnvironmentObject var state: AppState
    @State private var pinging = false
    @State private var query = ""
    @State private var sortByPing = false

    private var filtered: [(offset: Int, element: Server)] {
        let base = Array(state.servers.enumerated())
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let f = q.isEmpty ? base : base.filter {
            $0.element.title.lowercased().contains(q)
            || $0.element.host.lowercased().contains(q)
            || $0.element.protocolName.lowercased().contains(q)
        }
        if sortByPing {
            return f.sorted { a, b in
                let pa = a.element.ping < 0 ? Int.max : a.element.ping
                let pb = b.element.ping < 0 ? Int.max : b.element.ping
                return pa < pb
            }
        }
        return f
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {
                    controls.reveal(0.02)

                    if state.servers.isEmpty {
                        emptyState.reveal(0.08)
                    } else if filtered.isEmpty {
                        noResults.reveal(0.08)
                    } else {
                        LazyVStack(spacing: 10) {
                            ForEach(Array(filtered.enumerated()), id: \.element.element.id) { i, pair in
                                row(pair.element, index: pair.offset)
                                    .reveal(Double(i) * 0.03)
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 48)
            }
            .background(Color.clear)
            .navigationTitle("Серверы")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        guard !pinging else { return }
                        Haptic.light()
                        pinging = true
                        Task { await state.pingAll(); pinging = false; Haptic.success() }
                    } label: {
                        HStack(spacing: 6) {
                            if pinging {
                                ProgressView().tint(.white).scaleEffect(0.75)
                            } else {
                                Image(systemName: "bolt.fill")
                            }
                            Text("Пинг")
                                .font(.system(size: 12, weight: .semibold, design: .rounded))
                        }
                        .foregroundStyle(Theme.text1)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Color.white.opacity(0.08), in: Capsule())
                        .overlay(Capsule().stroke(Theme.line, lineWidth: 1))
                    }
                    .disabled(pinging || state.servers.isEmpty)
                }
            }
        }
    }

    private var controls: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(Theme.text3)
                TextField("Поиск по имени, хосту, протоколу", text: $query)
                    .font(.system(size: 14, design: .rounded))
                    .foregroundStyle(Theme.text1)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                if !query.isEmpty {
                    Button { query = "" } label: {
                        Image(systemName: "xmark.circle.fill").foregroundStyle(Theme.text3)
                    }
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Theme.line, lineWidth: 1))

            HStack(spacing: 10) {
                chip("По порядку", active: !sortByPing) { withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { sortByPing = false } }
                chip("По пингу", active: sortByPing) { withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { sortByPing = true } }
                Spacer()
                Text("\(state.servers.count) шт.")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(Theme.text3)
            }
        }
    }

    private func chip(_ title: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button { Haptic.light(); action() } label: {
            Text(title)
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundStyle(active ? .black : Theme.text2)
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .background(active ? Color.white : Color.white.opacity(0.06), in: Capsule())
                .overlay(Capsule().stroke(active ? Color.clear : Theme.line, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private var emptyState: some View {
        GlassCard(radius: 28, padding: 28) {
            VStack(spacing: 14) {
                ZStack {
                    Circle().fill(Color.white.opacity(0.07)).frame(width: 74, height: 74)
                    Image(systemName: "server.rack")
                        .font(.system(size: 30, weight: .light))
                        .foregroundStyle(Theme.text2)
                }
                Text("Пока нет серверов")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.text1)
                Text("Добавьте подписку или ключ во вкладке «Импорт» — серверы появятся здесь.")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(Theme.text3)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
        }
    }

    private var noResults: some View {
        VStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 28))
                .foregroundStyle(Theme.text3)
            Text("Ничего не найдено")
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundStyle(Theme.text2)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 50)
    }

    private func row(_ s: Server, index: Int) -> some View {
        let selected = s.id == state.selectedServer?.id
        return Button {
            Haptic.medium()
            state.switchTo(s)
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(selected ? Color.white : Color.white.opacity(0.08))
                        .frame(width: 46, height: 46)
                    Text(glyph(s.protocolName))
                        .font(.system(size: 13, weight: .heavy, design: .rounded))
                        .foregroundStyle(selected ? .black : Theme.text1)
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text(s.title)
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundStyle(Theme.text1)
                            .lineLimit(1)
                        if selected {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 13))
                                .foregroundStyle(Theme.ok)
                        }
                    }
                    HStack(spacing: 8) {
                        Text(s.protocolShort)
                            .font(.system(size: 9, weight: .heavy, design: .rounded))
                            .foregroundStyle(Theme.text2)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(Color.white.opacity(0.08), in: Capsule())
                        Text("\(s.host):\(s.port)")
                            .font(.system(size: 11, weight: .medium, design: .rounded))
                            .foregroundStyle(Theme.text3)
                            .lineLimit(1)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                pingBadge(s.ping)
            }
            .padding(14)
            .background {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(LinearGradient(colors: [Color.white.opacity(selected ? 0.14 : 0.07), Color.white.opacity(0.02)],
                                             startPoint: .topLeading, endPoint: .bottomTrailing)))
            }
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(selected ? Color.white.opacity(0.45) : Theme.line, lineWidth: selected ? 1.2 : 1)
            )
            .shadow(color: selected ? Color.white.opacity(0.08) : .clear, radius: 18, y: 8)
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button { state.switchTo(s) } label: { Label("Подключить", systemImage: "power") }
            Button { state.ping(index) } label: { Label("Проверить пинг", systemImage: "timer") }
            Divider()
            Button(role: .destructive) {
                delete(s)
            } label: { Label("Удалить", systemImage: "trash") }
        }
    }

    private func pingBadge(_ p: Int) -> some View {
        let color: Color = p < 0 ? Theme.text3 : (p < 120 ? Theme.ok : (p < 300 ? Theme.warn : Theme.err))
        return Text(p < 0 ? "—" : "\(p) мс")
            .font(.system(size: 11, weight: .bold, design: .rounded))
            .foregroundStyle(color)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .frame(minWidth: 64)
            .background(color.opacity(0.10), in: Capsule())
            .overlay(Capsule().stroke(color.opacity(0.28), lineWidth: 1))
    }

    private func delete(_ s: Server) {
        Haptic.warn()
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            state.servers.removeAll { $0.id == s.id }
            if state.settings.selectedServer == s.id {
                state.settings.selectedServer = state.servers.first?.id ?? ""
            }
        }
        state.save()
    }

    private func glyph(_ p: String) -> String {
        switch p.lowercased() {
        case "vless": return "VL"
        case "vmess": return "VM"
        case "trojan": return "TR"
        case "shadowsocks", "ss": return "SS"
        case "hysteria2", "hy2": return "H2"
        case "tuic": return "TU"
        case "anytls": return "AT"
        default: return String(p.prefix(2)).uppercased()
        }
    }
}