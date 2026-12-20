import SwiftUI
import UIKit

// MARK: - FirmyVPN Obsidian / Liquid Glass (single theme)

enum Theme {
    // Base
    static let bg      = Color(red: 0.020, green: 0.020, blue: 0.027)   // #050507
    static let bg2     = Color(red: 0.051, green: 0.051, blue: 0.067)   // #0d0d11
    static let surface = Color(red: 0.071, green: 0.071, blue: 0.086)   // #121216

    // Accent = monochrome white/silver (no color themes)
    static let accent  = Color.white
    static let accent2 = Color(red: 0.83, green: 0.84, blue: 0.87)     // #d3d6dc
    static let accent3 = Color(red: 0.56, green: 0.58, blue: 0.62)     // #8f949d

    // Semantic (muted, to keep meaning without breaking monochrome feel)
    static let ok      = Color(red: 0.56, green: 0.90, blue: 0.72)
    static let warn    = Color(red: 0.95, green: 0.80, blue: 0.52)
    static let err     = Color(red: 0.96, green: 0.46, blue: 0.50)

    // Text
    static let text1 = Color(red: 0.957, green: 0.961, blue: 0.969)    // #f4f5f7
    static let text2 = Color.white.opacity(0.72)
    static let text3 = Color.white.opacity(0.42)

    // Lines / glass
    static let line   = Color.white.opacity(0.10)
    static let line2  = Color.white.opacity(0.20)
    static let glass  = Color.white.opacity(0.055)
    static let glass2 = Color.white.opacity(0.085)

    static var neon: LinearGradient {
        LinearGradient(colors: [Color.white, Color(red: 0.78, green: 0.80, blue: 0.84)],
                       startPoint: .topLeading, endPoint: .bottomTrailing)
    }
    static var steel: LinearGradient {
        LinearGradient(colors: [Color.white.opacity(0.18), Color.white.opacity(0.05)],
                       startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

// MARK: - Haptics

enum Haptic {
    static func light()  { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    static func medium() { UIImpactFeedbackGenerator(style: .medium).impactOccurred() }
    static func soft()   { UIImpactFeedbackGenerator(style: .soft).impactOccurred() }
    static func success(){ UINotificationFeedbackGenerator().notificationOccurred(.success) }
    static func warn()   { UINotificationFeedbackGenerator().notificationOccurred(.warning) }
    static func error()  { UINotificationFeedbackGenerator().notificationOccurred(.error) }
}

// MARK: - Background (obsidian aurora, monochrome)

struct AuroraBackground: View {
    @State private var drift = false
    @State private var breathe = false

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.012, green: 0.012, blue: 0.018),
                                    Color(red: 0.035, green: 0.035, blue: 0.045)],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            // soft white/gray aurora blobs
            blob(Color.white.opacity(0.13), size: 520, x: -170, y: -340, blur: 120, dur: 18)
            blob(Color(red: 0.75, green: 0.77, blue: 0.82).opacity(0.10), size: 460, x: 190, y: -80, blur: 120, dur: 22)
            blob(Color.white.opacity(0.08), size: 520, x: -40, y: 360, blur: 130, dur: 26)
            blob(Color(red: 0.60, green: 0.63, blue: 0.70).opacity(0.08), size: 260, x: 160, y: 180, blur: 90, dur: 16)

            // top sheen
            RadialGradient(colors: [Color.white.opacity(0.07), .clear],
                           center: .top, startRadius: 0, endRadius: 520)
                .ignoresSafeArea()

            // bottom glow (breathing)
            VStack {
                Spacer()
                Ellipse()
                    .fill(RadialGradient(colors: [Color.white.opacity(breathe ? 0.10 : 0.05), .clear],
                                         center: .center, startRadius: 0, endRadius: 260))
                    .frame(width: 520, height: 260)
                    .offset(y: 120)
                    .blur(radius: 10)
            }
            .ignoresSafeArea()

            // subtle vignette
            RadialGradient(colors: [.clear, Color.black.opacity(0.55)],
                           center: .center, startRadius: 120, endRadius: 700)
                .ignoresSafeArea()
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 8).repeatForever(autoreverses: true)) { breathe = true }
        }
    }

    private func blob(_ color: Color, size: CGFloat, x: CGFloat, y: CGFloat, blur: CGFloat, dur: Double) -> some View {
        Circle()
            .fill(color)
            .frame(width: size, height: size)
            .blur(radius: blur)
            .offset(x: drift ? x + 50 : x - 40, y: drift ? y - 35 : y + 40)
            .onAppear {
                withAnimation(.easeInOut(duration: dur).repeatForever(autoreverses: true)) { drift = true }
            }
    }
}

// MARK: - Glass card modifier

struct GlassCard<Content: View>: View {
    var glow: Color = .clear
    var radius: CGFloat = 26
    var padding: CGFloat = 16
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: radius, style: .continuous)
                            .fill(LinearGradient(colors: [Color.white.opacity(0.10), Color.white.opacity(0.03)],
                                                 startPoint: .topLeading, endPoint: .bottomTrailing))
                    )
            }
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .stroke(LinearGradient(colors: [Color.white.opacity(0.28), Color.white.opacity(0.07)],
                                           startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1)
            )
            .overlay(alignment: .top) {
                // top hairline shine
                Capsule()
                    .fill(LinearGradient(colors: [.clear, Color.white.opacity(0.55), .clear],
                                         startPoint: .leading, endPoint: .trailing))
                    .frame(width: 120, height: 1)
                    .padding(.top, 1)
                    .opacity(0.7)
            }
            .shadow(color: glow == .clear ? .clear : glow.opacity(0.18), radius: 28, y: 10)
            .shadow(color: .black.opacity(0.45), radius: 20, y: 14)
    }
}

struct SectionTitle: View {
    let text: String
    var body: some View {
        HStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(Theme.neon)
                .frame(width: 3, height: 12)
            Text(text.uppercased())
                .font(.system(size: 11, weight: .heavy, design: .rounded))
                .tracking(1.6)
                .foregroundStyle(Theme.text3)
                .lineLimit(1)
        }
        .padding(.leading, 2)
    }
}

// MARK: - Power button (monochrome liquid glass)

struct PowerButton: View {
    let isOn: Bool
    let busy: Bool
    let action: () -> Void

    @State private var pulse = false
    @State private var press = false
    @State private var spin = false
    @State private var breathe = false

    var body: some View {
        Button {
            Haptic.medium()
            action()
        } label: {
            ZStack {
                // outer pulse rings when on
                if isOn {
                    ForEach(0..<2, id: \.self) { i in
                        Circle()
                            .stroke(Color.white.opacity(0.22), lineWidth: 1.5)
                            .frame(width: 170, height: 170)
                            .scaleEffect(pulse ? 1.55 + CGFloat(i) * 0.18 : 1.0)
                            .opacity(pulse ? 0 : 0.55)
                            .animation(.easeOut(duration: 2.4).repeatForever(autoreverses: false).delay(Double(i) * 0.7), value: pulse)
                    }
                }

                // ambient glow
                Circle()
                    .fill(RadialGradient(colors: [Color.white.opacity(isOn ? 0.22 : 0.07), .clear],
                                         center: .center, startRadius: 10, endRadius: 120))
                    .frame(width: 240, height: 240)
                    .scaleEffect(breathe ? 1.06 : 0.96)
                    .animation(.easeInOut(duration: 2.8).repeatForever(autoreverses: true), value: breathe)

                // main body
                Circle()
                    .fill(
                        LinearGradient(
                            colors: isOn
                                ? [Color.white.opacity(0.28), Color.white.opacity(0.10)]
                                : [Color.white.opacity(0.10), Color.white.opacity(0.04)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 170, height: 170)
                    .overlay(
                        Circle()
                            .stroke(LinearGradient(colors: [Color.white.opacity(isOn ? 0.75 : 0.28), Color.white.opacity(0.08)],
                                                   startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1.5)
                    )
                    .overlay(
                        Circle()
                            .fill(RadialGradient(colors: [Color.white.opacity(isOn ? 0.20 : 0.06), .clear],
                                                 center: .topLeading, startRadius: 0, endRadius: 120))
                    )
                    .shadow(color: isOn ? Color.white.opacity(0.25) : .black.opacity(0.2), radius: isOn ? 28 : 10, y: 10)
                    .shadow(color: .black.opacity(0.45), radius: 18, y: 14)

                // inner ring
                Circle()
                    .stroke(Color.white.opacity(isOn ? 0.18 : 0.08), lineWidth: 1)
                    .frame(width: 138, height: 138)

                if busy {
                    Circle()
                        .trim(from: 0, to: 0.28)
                        .stroke(Color.white.opacity(0.9), style: StrokeStyle(lineWidth: 3.5, lineCap: .round))
                        .frame(width: 170, height: 170)
                        .rotationEffect(.degrees(spin ? 360 : 0))
                        .onAppear { withAnimation(.linear(duration: 0.9).repeatForever(autoreverses: false)) { spin = true } }
                }

                VStack(spacing: 6) {
                    Image(systemName: "power")
                        .font(.system(size: 52, weight: .semibold))
                        .foregroundStyle(isOn ? Color.white : Theme.text2)
                    Text(isOn ? "ON" : "OFF")
                        .font(.system(size: 11, weight: .heavy, design: .rounded))
                        .tracking(2)
                        .foregroundStyle(isOn ? Color.white.opacity(0.85) : Theme.text3)
                }
            }
            .scaleEffect(press ? 0.94 : 1.0)
        }
        .buttonStyle(.plain)
        .simultaneousGesture(DragGesture(minimumDistance: 0).onChanged { _ in
            if !press { withAnimation(.spring(response: 0.2, dampingFraction: 0.7)) { press = true } }
        }.onEnded { _ in
            withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) { press = false }
        })
        .accessibilityLabel(isOn ? "Отключить VPN" : "Подключить VPN")
        .onAppear { pulse = true; breathe = true }
        .onChange(of: isOn) { _ in pulse = false; DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { pulse = true } }
    }
}

// MARK: - Status pill

struct StatusPill: View {
    let text: String
    let color: Color
    @State private var glow = false

    var body: some View {
        HStack(spacing: 7) {
            Circle()
                .fill(color)
                .frame(width: 7, height: 7)
                .shadow(color: color.opacity(0.9), radius: glow ? 7 : 3)
                .scaleEffect(glow ? 1.0 : 0.85)
            Text(text)
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundStyle(color)
                .lineLimit(1)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(color.opacity(0.12), in: Capsule())
        .overlay(Capsule().stroke(color.opacity(0.35), lineWidth: 1))
        .onAppear { withAnimation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true)) { glow = true } }
    }
}

// MARK: - Toggle style

struct NeonToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 12) {
            configuration.label
            Spacer(minLength: 8)
            ZStack(alignment: configuration.isOn ? .trailing : .leading) {
                Capsule()
                    .fill(configuration.isOn ? Color.white.opacity(0.22) : Color.white.opacity(0.10))
                    .frame(width: 54, height: 32)
                    .overlay(Capsule().stroke(configuration.isOn ? Color.white.opacity(0.65) : Color.white.opacity(0.14), lineWidth: 1))
                Circle()
                    .fill(configuration.isOn ? Color.white : Color.white.opacity(0.55))
                    .frame(width: 24, height: 24)
                    .shadow(color: configuration.isOn ? Color.white.opacity(0.55) : .clear, radius: 8)
                    .padding(4)
            }
            .contentShape(Capsule())
            .onTapGesture {
                Haptic.light()
                withAnimation(.spring(response: 0.28, dampingFraction: 0.72)) { configuration.isOn.toggle() }
            }
        }
    }
}

// MARK: - Primary button

struct NeonButton: View {
    let title: String
    var icon: String? = nil
    var filled: Bool = true
    var destructive: Bool = false
    var fontSize: CGFloat = 15
    var height: CGFloat = 50
    let action: () -> Void

    @State private var pressed = false

    var body: some View {
        Button {
            Haptic.light()
            action()
        } label: {
            HStack(spacing: 8) {
                if let icon { Image(systemName: icon).font(.system(size: fontSize, weight: .semibold)) }
                Text(title)
                    .font(.system(size: fontSize, weight: .semibold, design: .rounded))
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }
            .foregroundStyle(filled ? (destructive ? Color.white : Color.black) : (destructive ? Theme.err : Theme.text1))
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .background {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(filled
                          ? (destructive ? AnyShapeStyle(Theme.err.opacity(0.85)) : AnyShapeStyle(LinearGradient(colors: [Color.white, Color(red: 0.82, green: 0.84, blue: 0.88)], startPoint: .top, endPoint: .bottom)))
                          : AnyShapeStyle(Color.white.opacity(0.07)))
            }
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(filled ? Color.white.opacity(0.35) : Color.white.opacity(0.14), lineWidth: 1)
            )
            .shadow(color: filled && !destructive ? Color.white.opacity(0.12) : .clear, radius: 14, y: 6)
        }
        .buttonStyle(.plain)
        .scaleEffect(pressed ? 0.97 : 1)
        .simultaneousGesture(DragGesture(minimumDistance: 0).onChanged { _ in
            withAnimation(.easeOut(duration: 0.12)) { pressed = true }
        }.onEnded { _ in
            withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) { pressed = false }
        })
    }
}

// MARK: - Animated number

struct AnimatedNumber: View {
    let value: Double
    var format: String = "%.1f"
    @State private var shown: Double = 0

    var body: some View {
        Text(String(format: format, shown))
            .font(.system(size: 26, weight: .bold, design: .rounded).monospacedDigit())
            .lineLimit(1)
            .onAppear { animate(to: value) }
            .onChange(of: value) { v in animate(to: v) }
    }

    private func animate(to v: Double) {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) { shown = v }
    }
}

// MARK: - Appear animation helper

struct Reveal: ViewModifier {
    let delay: Double
    @State private var show = false
    func body(content: Content) -> some View {
        content
            .opacity(show ? 1 : 0)
            .offset(y: show ? 0 : 14)
            .scaleEffect(show ? 1 : 0.985)
            .onAppear {
                withAnimation(.spring(response: 0.55, dampingFraction: 0.82).delay(delay)) { show = true }
            }
    }
}

extension View {
    func reveal(_ delay: Double = 0) -> some View { modifier(Reveal(delay: delay)) }
}