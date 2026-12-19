import SwiftUI

struct HeaderView: View {
    let currentSession: TimerViewModel.SessionType
    var canCollapseToPill: Bool = false
    var onCollapseToPill: (() -> Void)? = nil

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
                    Button(action: onCollapseToPill) {
                        Image(systemName: "arrow.down.right.and.arrow.up.left")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(PomoTheme.textPrimary.opacity(0.85))
                            .frame(width: 30, height: 30)
                            .background(
                                Circle()
                                    .fill(PomoTheme.surface)
                            )
                            .overlay(
                                Circle()
                                    .stroke(PomoTheme.border, lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                    .focusable(false)
                    .focusEffectDisabled()
                    .help("Minimize to floating pill")
                }

                HStack(spacing: 6) {
                    Circle()
                        .fill(indicatorColor)
                        .frame(width: 6, height: 6)

                    Text(currentSession.label)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(PomoTheme.textPrimary)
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
            }
        }
    }
}
