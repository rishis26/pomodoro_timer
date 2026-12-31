import SwiftUI

struct HeaderView: View {
    let currentSession: TimerViewModel.SessionType
    var canCollapseToPill: Bool = false
    var onCollapseToPill: (() -> Void)? = nil

    @State private var indicatorScale: CGFloat = 1.0

    private var indicatorColor: Color {
        currentSession == .focus ? PomoTheme.primary : PomoTheme.success
    }

    var body: some View {
        HStack {
            HStack(spacing: 10) {
                Image("Logo")
                    .resizable()
                    .interpolation(.high)
                    .aspectRatio(contentMode: .fit)
                    .padding(4)
                    .frame(width: 36, height: 36)
                    .background(
                        RoundedRectangle(cornerRadius: 9, style: .continuous)
                            .fill(PomoTheme.iconTileBackground)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 9, style: .continuous)
                            .stroke(PomoTheme.border, lineWidth: 1)
                    )
                    .shadow(color: PomoTheme.controlShadowColor, radius: 2, x: 0, y: 1)

                Text("Pomo")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(PomoTheme.textPrimary)
            }

            Spacer()

            HStack(spacing: 8) {
                if canCollapseToPill, let onCollapseToPill {
                    CollapseButton(action: onCollapseToPill)
                        .transition(.scale(scale: 0.85).combined(with: .opacity))
                }

                HStack(spacing: 6) {
                    Circle()
                        .fill(indicatorColor)
                        .frame(width: 6, height: 6)
                        .scaleEffect(indicatorScale)
                        .shadow(color: indicatorColor.opacity(0.55), radius: 4, x: 0, y: 0)

                    Text(currentSession.label)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(PomoTheme.textPrimary)
                        .contentTransition(.opacity)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(
                    Capsule()
                        .fill(PomoTheme.surface)
                )
                .overlay(
                    Capsule()
                        .stroke(PomoTheme.border, lineWidth: 1)
                )
                .shadow(color: PomoTheme.controlShadowColor, radius: 2, x: 0, y: 1)
                .animation(.easeInOut(duration: 0.25), value: currentSession)
            }
            .animation(.spring(response: 0.3, dampingFraction: 0.82), value: canCollapseToPill)
        }
        .onChange(of: currentSession) { _, _ in
            withAnimation(.spring(response: 0.25, dampingFraction: 0.55)) {
                indicatorScale = 1.35
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                    indicatorScale = 1.0
                }
            }
        }
    }
}

private struct CollapseButton: View {
    let action: () -> Void
    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            Image(systemName: "arrow.down.right.and.arrow.up.left")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(isHovering ? PomoTheme.textPrimary : PomoTheme.textPrimary.opacity(0.85))
                .frame(width: 30, height: 30)
                .background(
                    Circle()
                        .fill(isHovering ? PomoTheme.surfaceElevated : PomoTheme.surface)
                )
                .overlay(
                    Circle()
                        .stroke(isHovering ? Color.white.opacity(0.18) : PomoTheme.border, lineWidth: 1)
                )
        }
        .buttonStyle(TactileHeaderButtonStyle())
        .focusable(false)
        .focusEffectDisabled()
        .help("Minimize to floating pill")
        .onHover { hovering in
            withAnimation(.easeOut(duration: 0.15)) {
                isHovering = hovering
            }
        }
    }
}

private struct TactileHeaderButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.92 : 1.0)
            .animation(.spring(response: 0.2, dampingFraction: 0.7), value: configuration.isPressed)
    }
}
