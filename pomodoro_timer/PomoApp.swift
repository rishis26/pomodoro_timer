import SwiftUI

@main
struct PomoApp: App {
    @StateObject private var viewModel = TimerViewModel()

    var body: some Scene {
        WindowGroup("Pomo") {
            ContentView(viewModel: viewModel)
                .frame(width: 480, height: 620)
        }
        .defaultPosition(.center)
        .windowResizability(.contentSize)
        .commands {
            CommandGroup(replacing: .newItem) {}

            CommandMenu("Timer") {
                Button(viewModel.isRunning ? "Pause" : "Start") {
                    if viewModel.isRunning {
                        viewModel.pause()
                    } else {
                        viewModel.start()
                    }
                }
                .keyboardShortcut("p", modifiers: .command)

                Button("Reset") {
                    viewModel.reset()
                }
                .keyboardShortcut("r", modifiers: .command)

                Button("Skip Session") {
                    viewModel.skip()
                }
                .keyboardShortcut("s", modifiers: .command)
            }
        }
    }
}
