import Libbox
import SwiftUI

struct SpeedTestView: View {
    @EnvironmentObject var state: AppState

    @State private var latency: LatencyResult?
    @State private var download: Double = 0
    @State private var upload: Double = 0
    @State private var progress: Double = 0
    @State private var running = false
    @State private var phaseText = ""
    @State private var errorText: String?

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    hero.reveal(0.02)
                    metrics.reveal(0.08)
                    controls.reveal(0.14)
                    if let e = errorText {
                        Text(e)
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundStyle(Theme.err)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 8)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 48)
            }
            .background(Color.clear)
            .navigationTitle("Скорость")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private var hero: some View {
        GlassCard(radius: 28, padding: 22) {
            VStack(spacing: 14) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Диагностика сети")
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                            .foregroundStyle(Theme.text3)
                        Text(phaseText.isEmpty ? (running ? "Идёт тест..." : "Готов к проверке") : phaseText)
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundStyle(Theme.text1)
                            .lineLimit(2)
                            .minimumScaleFactor(0.8)
                    }
                    Spacer()
                    ZStack {
                        Circle().stroke(Color.white.opacity(0.10), lineWidth: 4).frame(width: 52, height: 52)
                        Circle()
                            .trim(from: 0, to: max(0.02, progress))
                            .stroke(Color.white, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                            .frame(width: 52, height: 52)
                            .rotationEffect(.degrees(-90))
                            .animation(.easeInOut(duration: 0.25), value: progress)
                        Image(systemName: running ? "waveform" : "speedometer")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(Theme.text1)
                    }
                }

                HStack(spacing: 10) {
                    miniStat("Скачивание", value: download > 0 ? String(format: "%.1f", download) : "—", unit: "Мбит/с")
                    miniStat("Отдача", value: upload > 0 ? String(format: "%.1f", upload) : "—", unit: "Мбит/с")
                    miniStat("Пинг", value: latency != nil ? "\(latency!.avgMs)" : "—", unit: "мс")
                }
            }
        }
    }

    private func miniStat(_ title: String, value: String, unit: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundStyle(Theme.text3)
                .lineLimit(1)
            Text(value)
                .font(.system(size: 20, weight: .bold, design: .rounded).monospacedDigit())
                .foregroundStyle(Theme.text1)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(unit)
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundStyle(Theme.text3)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var metrics: some View {
        GlassCard(radius: 24, padding: 18) {
            VStack(spacing: 10) {
                SectionTitle(text: "Подробности")
                metricRow(icon: "arrow.down.circle", title: "Скачивание", value: download > 0 ? String(format: "%.2f Мбит/с", download) : "—")
                Divider().overlay(Color.white.opacity(0.08))
                metricRow(icon: "arrow.up.circle", title: "Отдача", value: upload > 0 ? String(format: "%.2f Мбит/с", upload) : "—")
                Divider().overlay(Color.white.opacity(0.08))
                metricRow(icon: "timer", title: "Задержка (средняя)", value: latency != nil ? "\(latency!.avgMs) мс" : "—")
                Divider().overlay(Color.white.opacity(0.08))
                metricRow(icon: "waveform.path.ecg", title: "Джиттер", value: latency != nil ? "\(latency!.jitterMs) мс" : "—")
                Divider().overlay(Color.white.opacity(0.08))
                metricRow(icon: "arrow.left.and.right", title: "Мин / Макс", value: latency != nil ? "\(latency!.minMs) / \(latency!.maxMs) мс" : "—")
            }
        }
    }

    private func metricRow(icon: String, title: String, value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Theme.text2)
                .frame(width: 22)
            Text(title)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(Theme.text2)
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .bold, design: .rounded).monospacedDigit())
                .foregroundStyle(Theme.text1)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .padding(.vertical, 4)
    }

    private var controls: some View {
        GlassCard(radius: 24, padding: 18) {
            VStack(spacing: 12) {
                SectionTitle(text: "Тест")
                NeonButton(title: running ? "Тест выполняется..." : "Полный тест",
                           icon: running ? nil : "play.fill", height: 54) { runFull() }
                    .disabled(running)
                    .opacity(running ? 0.6 : 1)

                HStack(spacing: 10) {
                    NeonButton(title: "Пинг", icon: "timer", filled: false, height: 48) { runLatencyOnly() }
                        .disabled(running)
                    NeonButton(title: "Скачивание", icon: "arrow.down", filled: false, height: 48) { runDownloadOnly() }
                        .disabled(running)
                }
                HStack(spacing: 10) {
                    NeonButton(title: "Отдача", icon: "arrow.up", filled: false, height: 48) { runUploadOnly() }
                        .disabled(running)
                    NeonButton(title: "Сброс", icon: "arrow.counterclockwise", filled: false, height: 48) { reset() }
                        .disabled(running)
                }

                Text(state.vpn.isConnected
                     ? "Тест идёт через активный VPN-туннель."
                     : "VPN выключен — тест покажет скорость прямого соединения.")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(Theme.text3)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func reset() {
        Haptic.light()
        latency = nil; download = 0; upload = 0; progress = 0; phaseText = ""; errorText = nil
    }

    private func runFull() {
        errorText = nil; running = true; progress = 0; Haptic.medium()
        Task {
            await runLatency(); progress = 0.25
            await runDownload(); progress = 0.7
            await runUpload(); progress = 1
            phaseText = "Готово"; running = false; Haptic.success()
        }
    }
    private func runLatencyOnly() { running = true; Haptic.light(); Task { await runLatency(); running = false } }
    private func runDownloadOnly() { running = true; progress = 0; Haptic.light(); Task { await runDownload(); progress = 1; running = false } }
    private func runUploadOnly() { running = true; progress = 0; Haptic.light(); Task { await runUpload(); progress = 1; running = false } }

    private func runLatency() async {
        phaseText = "Измеряем задержку"
        guard let srv = state.selectedServer else { errorText = "Нет выбранного сервера"; return }
        var samples: [Int] = []
        let host = srv.host, port = srv.port
        for _ in 0..<7 {
            let ms = FirmycorePingTCP(host, port, 2500)
            if ms >= 0 { samples.append(Int(ms)) }
            try? await Task.sleep(nanoseconds: 180_000_000)
        }
        guard !samples.isEmpty else {
            errorText = "Не удалось измерить задержку по TCP."
            latency = LatencyResult(avgMs: -1, jitterMs: 0, minMs: -1, maxMs: -1, samples: 0)
            return
        }
        let avg = samples.reduce(0, +) / samples.count
        var jitter = 0
        if samples.count > 1 {
            var sum = 0
            for i in 1..<samples.count { sum += abs(samples[i] - samples[i - 1]) }
            jitter = sum / (samples.count - 1)
        }
        latency = LatencyResult(avgMs: avg, jitterMs: jitter, minMs: samples.min() ?? avg, maxMs: samples.max() ?? avg, samples: samples.count)
    }

    private func runDownload() async {
        phaseText = "Тест скачивания"; errorText = nil
        let chunks = 5; let size = 5 * 1024 * 1024
        var totalBytes: Int64 = 0; let start = Date()
        for i in 0..<chunks {
            guard let url = URL(string: "https://speed.cloudflare.com/__down?bytes=\(size)") else { return }
            do { let (data, _) = try await URLSession.shared.data(from: url); totalBytes += Int64(data.count) }
            catch { errorText = "Скачивание не удалось: \(error.localizedDescription)"; break }
            progress = 0.25 + 0.45 * Double(i + 1) / Double(chunks)
        }
        let secs = Date().timeIntervalSince(start)
        guard secs > 0, totalBytes > 0 else { return }
        download = Double(totalBytes) * 8 / secs / 1_000_000
    }

    private func runUpload() async {
        phaseText = "Тест отдачи"; errorText = nil
        guard let url = URL(string: "https://speed.cloudflare.com/__up") else { return }
        let chunks = 4; let size = 1024 * 1024
        var totalBytes: Int64 = 0; let start = Date()
        for i in 0..<chunks {
            var req = URLRequest(url: url); req.httpMethod = "POST"; req.timeoutInterval = 30
            req.setValue("application/octet-stream", forHTTPHeaderField: "Content-Type")
            req.httpBody = Data(repeating: 0x5A, count: size)
            do { _ = try await URLSession.shared.data(for: req); totalBytes += Int64(size) }
            catch { errorText = "Отдача не удалась: \(error.localizedDescription)"; break }
            progress = 0.7 + 0.3 * Double(i + 1) / Double(chunks)
        }
        let secs = Date().timeIntervalSince(start)
        guard secs > 0, totalBytes > 0 else { return }
        upload = Double(totalBytes) * 8 / secs / 1_000_000
    }
}