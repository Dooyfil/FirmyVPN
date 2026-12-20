import SwiftUI
import UniformTypeIdentifiers

struct ImportView: View {
    @EnvironmentObject var state: AppState

    @State private var tab = 0
    @State private var subURL = ""
    @State private var subName = ""
    @State private var manualText = ""
    @State private var busy = false
    @State private var banner: String?
    @State private var showFile = false

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    headerCard.reveal(0.02)

                    modePicker.reveal(0.06)

                    if tab == 0 { subscriptionCard.reveal(0.10) }
                    else if tab == 1 { manualCard.reveal(0.10) }
                    else { fileCard.reveal(0.10) }

                    if let b = banner ?? state.importBanner {
                        bannerView(b)
                            .transition(.move(edge: .top).combined(with: .opacity))
                    }

                    formatsCard.reveal(0.16)
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 48)
            }
            .background(Color.clear)
            .navigationTitle("Импорт")
            .navigationBarTitleDisplayMode(.large)
            .fileImporter(isPresented: $showFile,
                          allowedContentTypes: [.plainText, .json, .text, .data]
                            + [UTType(filenameExtension: "yaml"), UTType(filenameExtension: "yml")].compactMap { $0 },
                          allowsMultipleSelection: false) { result in
                guard case .success(let urls) = result, let url = urls.first else { return }
                Task {
                    do {
                        let access = url.startAccessingSecurityScopedResource()
                        let text = try String(contentsOf: url, encoding: .utf8)
                        if access { url.stopAccessingSecurityScopedResource() }
                        _ = state.importText(text, source: "file", subURL: "", subName: url.lastPathComponent)
                        banner = state.importBanner
                        Haptic.success()
                    } catch {
                        banner = "Не удалось прочитать файл: \(error.localizedDescription)"
                        Haptic.error()
                    }
                }
            }
        }
    }

    private var headerCard: some View {
        GlassCard(radius: 24, padding: 18) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color.white.opacity(0.10))
                        .frame(width: 48, height: 48)
                    Image(systemName: "square.and.arrow.down")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(Theme.text1)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text("Добавьте серверы")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundStyle(Theme.text1)
                    Text("Подписка, ключ или файл — всё в одном месте.")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(Theme.text3)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private var modePicker: some View {
        HStack(spacing: 8) {
            modeChip("Подписка", icon: "link", index: 0)
            modeChip("Ключ", icon: "key.fill", index: 1)
            modeChip("Файл", icon: "doc.fill", index: 2)
        }
        .padding(6)
        .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Theme.line, lineWidth: 1))
    }

    private func modeChip(_ title: String, icon: String, index: Int) -> some View {
        let active = tab == index
        return Button {
            Haptic.light()
            withAnimation(.spring(response: 0.32, dampingFraction: 0.8)) { tab = index }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: icon).font(.system(size: 11, weight: .semibold))
                Text(title).font(.system(size: 13, weight: .semibold, design: .rounded))
                    .lineLimit(1).minimumScaleFactor(0.8)
            }
            .foregroundStyle(active ? .black : Theme.text2)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(active ? Color.white : Color.clear, in: RoundedRectangle(cornerRadius: 13, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var subscriptionCard: some View {
        GlassCard(radius: 24, padding: 18) {
            VStack(alignment: .leading, spacing: 14) {
                SectionTitle(text: "Подписка по ссылке")
                field(icon: "link", placeholder: "https://... или base64", text: $subURL)
                field(icon: "tag", placeholder: "Название (необязательно)", text: $subName)

                NeonButton(title: busy ? "Загрузка..." : "Добавить подписку",
                           icon: busy ? nil : "plus.circle.fill",
                           height: 52) {
                    Task { await importSubscription() }
                }
                .disabled(busy || subURL.trimmingCharacters(in: .whitespaces).isEmpty)
                .opacity(subURL.trimmingCharacters(in: .whitespaces).isEmpty ? 0.55 : 1)

                Text("Ссылка хранится локально. При ошибке старые серверы не удаляются.")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(Theme.text3)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var manualCard: some View {
        GlassCard(radius: 24, padding: 18) {
            VStack(alignment: .leading, spacing: 14) {
                SectionTitle(text: "Ключ / ссылка")
                ZStack(alignment: .topLeading) {
                    if manualText.isEmpty {
                        Text("vless://...  vmess://...  trojan://...  ss://...\nМожно вставить несколько строк.")
                            .font(.system(size: 13, design: .rounded))
                            .foregroundStyle(Theme.text3)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 14)
                    }
                    TextEditor(text: $manualText)
                        .font(.system(size: 13, design: .monospaced))
                        .foregroundStyle(Theme.text1)
                        .scrollContentBackground(.hidden)
                        .frame(minHeight: 140)
                        .padding(8)
                }
                .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Theme.line, lineWidth: 1))

                HStack(spacing: 10) {
                    NeonButton(title: "Вставить", icon: "doc.on.clipboard", filled: false, height: 48) {
                        if let s = UIPasteboard.general.string, !s.isEmpty {
                            manualText = s
                            Haptic.light()
                        }
                    }
                    NeonButton(title: "Импортировать", icon: "checkmark.circle.fill", height: 48) {
                        let t = manualText.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !t.isEmpty else { return }
                        _ = state.importText(t, source: "manual")
                        banner = state.importBanner
                        if (state.importBanner ?? "").contains("Добавлено") { manualText = ""; Haptic.success() } else { Haptic.warn() }
                    }
                    .disabled(manualText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .opacity(manualText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.55 : 1)
                }
            }
        }
    }

    private var fileCard: some View {
        GlassCard(radius: 24, padding: 18) {
            VStack(alignment: .leading, spacing: 14) {
                SectionTitle(text: "Файл конфигурации")
                VStack(spacing: 10) {
                    Image(systemName: "doc.badge.plus")
                        .font(.system(size: 34, weight: .light))
                        .foregroundStyle(Theme.text2)
                    Text("TXT, JSON, YAML (Clash)")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundStyle(Theme.text1)
                    Text("Выберите файл из Telegram, Файлов или другого приложения.")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(Theme.text3)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)

                NeonButton(title: "Выбрать файл", icon: "folder.fill", height: 52) {
                    showFile = true
                }
            }
        }
    }

    private func field(icon: String, placeholder: String, text: Binding<String>) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundStyle(Theme.text3)
                .frame(width: 18)
            TextField(placeholder, text: text)
                .font(.system(size: 14, design: .rounded))
                .foregroundStyle(Theme.text1)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .lineLimit(1)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 14)
        .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Theme.line, lineWidth: 1))
    }

    private func bannerView(_ text: String) -> some View {
        let isBad = text.lowercased().contains("ошиб") || text.lowercased().contains("не ") || text.lowercased().contains("нет ")
        return HStack(alignment: .top, spacing: 10) {
            Image(systemName: isBad ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
                .foregroundStyle(isBad ? Theme.warn : Theme.ok)
            Text(text)
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(Theme.text2)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(14)
        .background((isBad ? Theme.warn : Theme.ok).opacity(0.10), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke((isBad ? Theme.warn : Theme.ok).opacity(0.25), lineWidth: 1))
    }

    private var formatsCard: some View {
        GlassCard(radius: 22, padding: 16) {
            VStack(alignment: .leading, spacing: 10) {
                SectionTitle(text: "Поддерживаемые форматы")
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 86), spacing: 8)], alignment: .leading, spacing: 8) {
                    ForEach(["vless://", "vmess://", "trojan://", "ss://", "hy2://", "tuic://", "anytls://", "base64"], id: \.self) { t in
                        Text(t)
                            .font(.system(size: 11, weight: .semibold, design: .monospaced))
                            .foregroundStyle(Theme.text2)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 7)
                            .frame(maxWidth: .infinity)
                            .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Theme.line, lineWidth: 1))
                    }
                }
            }
        }
    }

    private func importSubscription() async {
        busy = true
        banner = nil
        let err = await state.fetchSubscription(subURL, name: subName.isEmpty ? "Подписка" : subName)
        busy = false
        banner = err ?? state.importBanner
        if err == nil { subURL = ""; subName = ""; Haptic.success() } else { Haptic.warn() }
    }
}