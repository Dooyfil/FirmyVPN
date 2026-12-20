import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var state: AppState
    @State private var showReset = false

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    settingsCard("Подключение") {
                        toggle("Автоподключение", "power", \.autoConnect)
                        divider
                        toggle("Kill switch (нет сети без VPN)", "lock.shield", \.killSwitch)
                        divider
                        toggle("Блокировать локальную сеть (LAN)", "wifi.slash", \.blockLan)
                        divider
                        toggle("Блокировать UDP", "network.slash", \.udpBlock)
                    }.reveal(0.02)

                    settingsCard("Фильтрация") {
                        toggle("Блокировать рекламу и трекеры", "hand.raised.slash", \.blockAds)
                        divider
                        VStack(alignment: .leading, spacing: 8) {
                            Label("Обход VPN (домены)", systemImage: "arrow.triangle.branch")
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .foregroundStyle(Theme.text2)
                            TextEditor(text: Binding(get: { state.settings.bypassDomains }, set: { state.settings.bypassDomains = $0; state.save() }))
                                .font(.system(size: 13, design: .rounded))
                                .foregroundStyle(Theme.text1)
                                .scrollContentBackground(.hidden)
                                .frame(height: 88)
                                .padding(10)
                                .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Theme.line, lineWidth: 1))
                            Text("По одному домену в строке.")
                                .font(.system(size: 10, weight: .medium, design: .rounded))
                                .foregroundStyle(Theme.text3)
                        }
                    }.reveal(0.08)

                    settingsCard("DNS") {
                        HStack(spacing: 12) {
                            Image(systemName: "network").foregroundStyle(Theme.text2).frame(width: 24)
                            Text("Резолвер")
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundStyle(Theme.text2)
                            Spacer()
                            Picker("", selection: Binding(get: { state.settings.dns }, set: { state.settings.dns = $0; state.save() })) {
                                Text("Авто").tag("auto")
                                Text("Cloudflare").tag("cloudflare")
                                Text("Quad9").tag("quad9")
                                Text("AdGuard").tag("adguard")
                                Text("Прямой").tag("direct")
                            }
                            .tint(Theme.text1)
                        }
                        divider
                        VStack(alignment: .leading, spacing: 8) {
                            Label("Свой DNS (необязательно)", systemImage: "sparkle.magnifyingglass")
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .foregroundStyle(Theme.text2)
                            TextField("1.1.1.1 или https://...", text: Binding(get: { state.settings.customDNS }, set: { state.settings.customDNS = $0; state.save() }))
                                .font(.system(size: 14, design: .rounded))
                                .foregroundStyle(Theme.text1)
                                .autocorrectionDisabled()
                                .textInputAutocapitalization(.never)
                                .padding(12)
                                .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Theme.line, lineWidth: 1))
                        }
                    }.reveal(0.12)

                    settingsCard("Интерфейс") {
                        scaleRow(title: "Масштаб по ширине", value: state.settings.uiScaleX) { v in state.settings.uiScaleX = v; state.save() }
                        divider
                        scaleRow(title: "Масштаб по высоте", value: state.settings.uiScaleY) { v in state.settings.uiScaleY = v; state.save() }
                        divider
                        scaleRow(title: "Длина / отступы", value: state.settings.uiScaleZ) { v in state.settings.uiScaleZ = v; state.save() }
                        Text("Если кнопки не влезают — уменьшите ширину/высоту. Настройка применяется сразу.")
                            .font(.system(size: 11, weight: .medium, design: .rounded))
                            .foregroundStyle(Theme.text3)
                            .fixedSize(horizontal: false, vertical: true)
                    }.reveal(0.16)

                    settingsCard("Система") {
                        HStack(spacing: 12) {
                            Image(systemName: "text.alignleft").foregroundStyle(Theme.text2).frame(width: 24)
                            Text("Уровень лога")
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundStyle(Theme.text2)
                            Spacer()
                            Picker("", selection: Binding(get: { state.settings.logLevel }, set: { state.settings.logLevel = $0; state.save() })) {
                                Text("info").tag("info")
                                Text("warn").tag("warn")
                                Text("debug").tag("debug")
                                Text("trace").tag("trace")
                            }
                            .tint(Theme.text1)
                        }
                        divider
                        HStack(spacing: 12) {
                            Image(systemName: "number").foregroundStyle(Theme.text2).frame(width: 24)
                            Text("MTU туннеля")
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundStyle(Theme.text2)
                            Spacer()
                            Stepper(value: Binding(get: { state.settings.mtu }, set: { state.settings.mtu = $0; state.save() }), in: 1280...9000, step: 100) {
                                Text("\(state.settings.mtu)")
                                    .font(.system(size: 13, weight: .bold, design: .rounded).monospacedDigit())
                                    .foregroundStyle(Theme.text1)
                                    .frame(width: 54, alignment: .trailing)
                            }
                            .fixedSize()
                        }
                    }.reveal(0.20)

                    settingsCard("О приложении") {
                        infoRow(icon: "app.badge.checkmark", title: "Версия", value: Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0")
                        divider
                        infoRow(icon: "shippingbox", title: "Сборка", value: Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1")
                        divider
                        infoRow(icon: "folder.circle", title: "Хранилище", value: AppGroup.isShared ? "App Group" : "Локально")
                        divider
                        Button { Haptic.warn(); state.clearLogs() } label: {
                            rowButton(icon: "trash", title: "Очистить логи", color: Theme.err)
                        }
                        .buttonStyle(.plain)
                        divider
                        Button { showReset = true } label: {
                            rowButton(icon: "arrow.counterclockwise", title: "Сбросить настройки", color: Theme.warn)
                        }
                        .buttonStyle(.plain)
                    }.reveal(0.24)
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 48)
            }
            .background(Color.clear)
            .navigationTitle("Настройки")
            .navigationBarTitleDisplayMode(.large)
            .alert("Сбросить настройки?", isPresented: $showReset) {
                Button("Сбросить", role: .destructive) {
                    state.settings = AppSettings()
                    if let first = state.servers.first { state.settings.selectedServer = first.id }
                    state.save()
                    Haptic.warn()
                }
                Button("Отмена", role: .cancel) {}
            } message: {
                Text("Настройки вернутся к значениям по умолчанию. Серверы не удаляются.")
            }
        }
    }

    private var divider: some View { Divider().overlay(Color.white.opacity(0.08)) }

    private func settingsCard<C: View>(_ title: String, @ViewBuilder content: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(text: title)
            GlassCard(radius: 24, padding: 16) { VStack(alignment: .leading, spacing: 12) { content() } }
        }
    }

    private func toggle(_ title: String, _ icon: String, _ key: WritableKeyPath<AppSettings, Bool>) -> some View {
        Toggle(isOn: Binding(get: { state.settings[keyPath: key] }, set: { state.settings[keyPath: key] = $0; state.save() })) {
            HStack(spacing: 12) {
                Image(systemName: icon).foregroundStyle(Theme.text2).frame(width: 24)
                Text(title)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundStyle(Theme.text1)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .toggleStyle(NeonToggleStyle())
    }

    private func scaleRow(title: String, value: Double, setter: @escaping (Double) -> Void) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title).font(.system(size: 13, weight: .medium, design: .rounded)).foregroundStyle(Theme.text2)
                Spacer()
                Text(String(format: "%.2f", value))
                    .font(.system(size: 12, weight: .bold, design: .rounded).monospacedDigit())
                    .foregroundStyle(Theme.text1)
                    .padding(.horizontal, 10).padding(.vertical, 5)
                    .background(Color.white.opacity(0.08), in: Capsule())
            }
            HStack(spacing: 10) {
                Button { Haptic.light(); setter(max(0.6, (value - 0.05).rounded2())) } label: {
                    Image(systemName: "minus").frame(width: 44, height: 38)
                        .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }.buttonStyle(.plain)

                Slider(value: Binding(get: { value }, set: { setter(($0 * 100).rounded() / 100) }), in: 0.6...1.4, step: 0.01)
                    .tint(.white)

                Button { Haptic.light(); setter(min(1.4, (value + 0.05).rounded2())) } label: {
                    Image(systemName: "plus").frame(width: 44, height: 38)
                        .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }.buttonStyle(.plain)
            }
            .foregroundStyle(Theme.text1)
        }
    }

    private func infoRow(icon: String, title: String, value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon).foregroundStyle(Theme.text2).frame(width: 24)
            Text(title).font(.system(size: 14, weight: .medium, design: .rounded)).foregroundStyle(Theme.text2)
            Spacer()
            Text(value).font(.system(size: 13, weight: .semibold, design: .rounded)).foregroundStyle(Theme.text3)
        }
        .padding(.vertical, 2)
    }

    private func rowButton(icon: String, title: String, color: Color) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon).foregroundStyle(color).frame(width: 24)
            Text(title).font(.system(size: 14, weight: .medium, design: .rounded)).foregroundStyle(color)
            Spacer()
            Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(color.opacity(0.6))
        }
        .padding(.vertical, 2)
    }
}

private extension Double {
    func rounded2() -> Double { (self * 100).rounded() / 100 }
}