import SwiftUI

enum DurationPreset: String, CaseIterable, Identifiable {
    case m30 = "30m"
    case h1 = "1h"
    case h2 = "2h"
    case forever = "∞"
    case custom = "Custom"

    var id: String { rawValue }

    var hours: Int {
        switch self {
        case .h1: return 1
        case .h2: return 2
        default: return 0
        }
    }

    var minutes: Int {
        switch self {
        case .m30: return 30
        default: return 0
        }
    }

    var isIndefinite: Bool { self == .forever }
}

struct ContentView: View {
    @EnvironmentObject var state: AppState
    @State private var preset: DurationPreset = .h1
    @State private var customHours: Int = 0
    @State private var customMinutes: Int = 30
    @State private var keepDisplay = false

    var resolvedHours: Int  { preset == .custom ? customHours : preset.hours }
    var resolvedMinutes: Int { preset == .custom ? customMinutes : preset.minutes }
    var canStart: Bool { preset.isIndefinite || resolvedHours > 0 || resolvedMinutes > 0 }

    var body: some View {
        VStack(spacing: 0) {
            headerBar
            Divider()
            statusSection
            Divider()
            durationSection
            Divider()
            optionRow
            Divider()
            actionButton
        }
        .frame(width: 300)
    }

    // MARK: - Header

    var headerBar: some View {
        HStack(spacing: 8) {
            Image(systemName: "cup.and.saucer.fill")
                .foregroundStyle(.brown)
                .font(.system(size: 15))
            Text("Caffeinate")
                .font(.headline)
            Spacer()
            Button("Quit") { state.quit() }
                .buttonStyle(.plain)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }

    // MARK: - Status

    var statusSection: some View {
        VStack(spacing: 6) {
            if state.isActive {
                PulsingDot(color: .green)
                    .padding(.top, 4)

                if state.isIndefinite {
                    Text("∞")
                        .font(.system(size: 52, weight: .ultraLight, design: .rounded))
                        .foregroundStyle(.primary)
                    Text("Staying awake indefinitely")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                } else {
                    Text(state.formattedRemaining)
                        .font(.system(size: 38, weight: .light, design: .monospaced))
                        .foregroundStyle(.primary)
                        .contentTransition(.numericText())
                        .animation(.linear(duration: 0.4), value: state.remainingSeconds)
                    Text("remaining")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
            } else {
                Image(systemName: "cup.and.saucer")
                    .font(.system(size: 36))
                    .foregroundStyle(.secondary)
                    .padding(.top, 4)
                Text("Ready")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 100)
        .animation(.spring(duration: 0.3), value: state.isActive)
    }

    // MARK: - Duration

    var durationSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("DURATION")
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 16)

            HStack(spacing: 5) {
                ForEach(DurationPreset.allCases) { p in
                    Button(p.rawValue) {
                        withAnimation(.easeOut(duration: 0.15)) { preset = p }
                    }
                    .buttonStyle(SegmentButtonStyle(isSelected: preset == p))
                }
            }
            .padding(.horizontal, 16)

            if preset == .custom {
                HStack(spacing: 20) {
                    LabeledStepper(label: "Hours", value: $customHours, range: 0...23)
                    LabeledStepper(label: "Minutes", value: $customMinutes, range: 0...59)
                    Spacer()
                }
                .padding(.horizontal, 16)
                .transition(.opacity.combined(with: .scale(scale: 0.97, anchor: .top)))
            }
        }
        .padding(.vertical, 12)
        .animation(.easeOut(duration: 0.15), value: preset)
    }

    // MARK: - Options

    var optionRow: some View {
        Toggle(isOn: $keepDisplay) {
            HStack(spacing: 6) {
                Image(systemName: "sun.max")
                    .foregroundStyle(.secondary)
                    .frame(width: 16)
                Text("Keep display awake")
                    .font(.callout)
            }
        }
        .toggleStyle(.switch)
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }

    // MARK: - Action

    var actionButton: some View {
        Group {
            if state.isActive {
                Button {
                    state.stop()
                } label: {
                    Label("Stop Caffeinating", systemImage: "stop.fill")
                        .frame(maxWidth: .infinity)
                        .font(.callout.weight(.medium))
                }
                .buttonStyle(.borderedProminent)
                .tint(.red)
                .controlSize(.large)
            } else {
                Button {
                    state.start(
                        hours: resolvedHours,
                        minutes: resolvedMinutes,
                        indefinite: preset.isIndefinite,
                        keepDisplay: keepDisplay
                    )
                } label: {
                    Label("Start Caffeinating", systemImage: "play.fill")
                        .frame(maxWidth: .infinity)
                        .font(.callout.weight(.medium))
                }
                .buttonStyle(.borderedProminent)
                .tint(.accentColor)
                .controlSize(.large)
                .disabled(!canStart)
            }
        }
        .padding(16)
        .animation(.spring(duration: 0.2), value: state.isActive)
    }
}

// MARK: - Subcomponents

struct PulsingDot: View {
    let color: Color
    @State private var scale: CGFloat = 1

    var body: some View {
        ZStack {
            Circle()
                .fill(color.opacity(0.25))
                .frame(width: 16, height: 16)
                .scaleEffect(scale)
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true)) {
                scale = 1.8
            }
        }
    }
}

struct SegmentButtonStyle: ButtonStyle {
    let isSelected: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 12, weight: isSelected ? .semibold : .regular))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 5)
            .background(isSelected ? Color.accentColor : Color.primary.opacity(0.07))
            .foregroundStyle(isSelected ? Color.white : Color.primary)
            .clipShape(RoundedRectangle(cornerRadius: 6))
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
    }
}

struct LabeledStepper: View {
    let label: String
    @Binding var value: Int
    let range: ClosedRange<Int>

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
            Stepper(value: $value, in: range) {
                Text("\(value)")
                    .font(.system(.body, design: .monospaced))
                    .frame(minWidth: 28)
            }
        }
    }
}
