import SwiftUI

struct ContentView: View {
    @ObservedObject var viewModel: TimerViewModel
    @State private var isExpandedWhileRunning = false

    private var isPillMode: Bool {
        viewModel.isRunning && !isExpandedWhileRunning
    }

    var body: some View {
        ZStack {
            PomoTheme.background
                .ignoresSafeArea()

            VStack(spacing: 20) {
                HeaderView(
                    currentSession: viewModel.currentSession,
                    canCollapseToPill: viewModel.isRunning,
                    onCollapseToPill: {
                        isExpandedWhileRunning = false
                    }
                )

                Spacer(minLength: 0)

                VStack(spacing: 24) {
                    TimerRingView(
                        sessionType: viewModel.currentSession,
                        timeRemaining: viewModel.timeRemaining,
                        timeRemainingString: viewModel.timeRemainingString
                    )

                    SessionInfoView(
                        currentSession: viewModel.currentSession
                    )
                }
                .padding(.horizontal, 24)
                .padding(.top, 28)
                .padding(.bottom, 22)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: PomoTheme.cardCornerRadius, style: .continuous)
                        .fill(PomoTheme.surface)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: PomoTheme.cardCornerRadius, style: .continuous)
                        .stroke(PomoTheme.border, lineWidth: 1)
                )
                .shadow(color: PomoTheme.surfaceShadowColor, radius: 10, x: 0, y: 4)

                Spacer(minLength: 0)

                TimerControlsView(
                    isRunning: viewModel.isRunning,
                    onTogglePlayPause: {
                        if viewModel.isRunning {
                            isExpandedWhileRunning = false
                            viewModel.pause()
                        } else {
                            isExpandedWhileRunning = false
                            viewModel.start()
                        }
                    },
                    onReset: {
                        isExpandedWhileRunning = false
                        viewModel.reset()
                    },
                    onSkip: {
                        viewModel.skip()
                    }
                )

                StatusView(
                    currentSession: viewModel.currentSession,
                    isRunning: viewModel.isRunning,
                    timeRemaining: viewModel.timeRemaining
                )
            }
            .padding(.horizontal, 28)
            .padding(.vertical, 24)
            .frame(minWidth: 420, minHeight: 560)
        }
        .background(
            WindowControllerView(
                isPillMode: isPillMode,
                viewModel: viewModel,
                onExpandFromPill: {
                    isExpandedWhileRunning = true
                }
            )
        )
        .onChange(of: viewModel.isRunning) { _, running in
            if !running {
                isExpandedWhileRunning = false
            }
        }
        .onChange(of: viewModel.sessionCompletionCount) { _, _ in
            FullScreenFlashController.shared.triggerFlash(for: viewModel.currentSession)
        }
        .preferredColorScheme(.dark)
    }
}

#Preview {
    ContentView(viewModel: TimerViewModel())
        .frame(width: 480, height: 620)
}
