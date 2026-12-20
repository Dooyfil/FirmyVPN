import SwiftUI

struct LogsView: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) private var dismiss
    @State private var timer: Timer?
    @State private var autoScroll = true

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 8) {
                        if state.logs.isEmpty {
                            VStack(spacing: 12) {
                                Image(systemName: "doc.text.magnifyingglass")
                                    .font(.system(size: 34, weight: .light))
                                    .foregroundStyle(Theme.text3)
                                Text("Логов пока нет")
                                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                                    .foregroundStyle(Theme.text1)
                                Text("Подключите VPN или выполните действие — события появятся здесь.")
                                    .font(.system(size: 13, weight: .medium, design: .rounded))
                                    .foregroundStyle(Theme.text3)
                                    .multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 70)
                        } else {
                            ForEach(Array(state.logs.enumerated()), id: \.offset) { idx, line in
                                logRow(line).id(idx)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                }
                .background(Color.clear)
                .onChange(of: state.logs.count) { _ in
                    guard autoScroll, let last = state.logs.indices.last else { return }
                    withAnimation(.easeOut(duration: 0.2)) { proxy.scrollTo(last, anchor: .bottom) }
                }
            }
            .navigationTitle("Логи")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Закрыть") { dismiss() }
                        .foregroundStyle(Theme.text1)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 12) {
                        Button { Haptic.light(); state.refreshLogs() } label: {
                            Image(systemName: "arrow.clockwise")
                        }
                        Button { Haptic.warn(); state.clearLogs() } label: {
                            Image(systemName: "trash")
                        }
                    }
                    .foregroundStyle(Theme.text1)
                }
            }
        }
        .onAppear {
            state.refreshLogs()
            timer = Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { _ in
                Task { @MainActor in state.refreshLogs() }
            }
        }
        .onDisappear { timer?.invalidate() }
    }

    private func logRow(_ line: (time: String, source: String, text: String)) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Text(line.time.replacingOccurrences(of: "T", with: " ").prefix(19))
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .foregroundStyle(Theme.text3)
                Text(line.source.uppercased())
                    .font(.system(size: 9, weight: .heavy, design: .rounded))
                    .foregroundStyle(color(line.source))
                    .padding(.horizontal, 7).padding(.vertical, 3)
                    .background(color(line.source).opacity(0.12), in: Capsule())
                Spacer()
            }
            Text(line.text)
                .font(.system(size: 12, weight: .regular, design: .monospaced))
                .foregroundStyle(Theme.text2)
                .textSelection(.enabled)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Theme.line, lineWidth: 1))
    }

    private func color(_ source: String) -> Color {
        switch source.lowercased() {
        case "error", "crash": return Theme.err
        case "warn": return Theme.warn
        case "app", "import": return Theme.text1
        default: return Theme.accent2
        }
    }
}