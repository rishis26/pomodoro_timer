# Pomodoro Timer

A simple and functional Pomodoro timer for focused study sessions, built natively for macOS using SwiftUI and Swift 6.

![Pomodoro Timer Icon](logo.png)

## Features
- **Focus Sessions**: 25-minute study intervals.
- **Break Sessions**: 5-minute rest intervals.
- **Accurate Countdown**: Date-based deadline calculations for precision.
- **Session Controls**: Start, Pause, Reset, and Skip sessions.
- **Cycle Tracking**: Displays the current Pomodoro cycle number.
- **Notifications**: Alerts when sessions end.
- **Keyboard Shortcuts**: Spacebar to toggle, R to reset, S to skip.

## Requirements
- macOS 14.0 or later
- Xcode 15 or later
- Swift 6

## Installation
1. Clone the repository:
   ```bash
   git clone https://github.com/rishis26/pomodoro_timer.git
   cd pomodoro_timer
   ```
2. Open `pomodoro_timer.xcodeproj` in Xcode.
3. Build and run the app on a macOS device or simulator.

## Usage
1. Launch the app.
2. Use the controls to manage your Pomodoro sessions:
   - **Start/Pause**: Toggle the timer (Spacebar).
   - **Reset**: Restore the current session duration (R).
   - **Skip**: Move to the next session (S).
3. Follow the notifications to switch between focus and break sessions.

## Project Structure
```
pomodoro_timer/
├── logo.png          # App logo
├── PomoApp.swift     # App entry point
├── ContentView.swift # Main UI view
├── TimerViewModel.swift # Timer logic and state management
├── NotificationManager.swift # Handles session notifications
└── pomodoro_timer.xcodeproj # Xcode project file
```

## Technical Details
- **Framework**: SwiftUI
- **Architecture**: MVVM
- **State Management**: ObservableObject
- **Timer**: Foundation framework
- **Notifications**: UserNotifications framework
- **Compatibility**: Apple Silicon Macs

## Testing
- Temporarily adjust session durations in `TimerViewModel.swift` for faster testing.
- Verify focus-to-break and break-to-focus transitions.
- Test pause, resume, reset, and skip functionality.
- Ensure countdown accuracy after app inactivity.

## Contributing
1. Fork the repository.
2. Create a new branch (`git checkout -b feature/your-feature`).
3. Commit your changes (`git commit -m 'Add your feature'`).
4. Push to the branch (`git push origin feature/your-feature`).
5. Open a pull request.

## License
This project is licensed under the MIT License. See the [LICENSE](LICENSE) file for details.

## Acknowledgments
- Inspired by the Pomodoro Technique® by Francesco Cirillo.
- Built with ❤️ using SwiftUI and Xcode.

---
**Note**: This app is a minimal viable product (MVP) focused on the core functionality. Additional features (e.g., statistics, customization) are not included.