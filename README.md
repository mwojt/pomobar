# PomoBar

PomoBar is an early-stage macOS application for a simple Pomodoro technique workflow. The project is currently a clean starting point for a small menu-bar-oriented timer app.

## Status

This repository is pre-1.0. The app implementation is still in progress, so expect the public API, UI, and persistence model to change.

## Requirements

- macOS 26.5 or newer
- Xcode 26 or newer

## Getting Started

1. Clone the repository:

   ```sh
   git clone https://github.com/mwojt/pomobar.git
   cd pomobar
   ```

2. Open `PomoBar.xcodeproj` in Xcode.
3. Select the `PomoBar` scheme.
4. Build and run the app.

## Command-Line Build

With a full Xcode installation selected, run:

```sh
xcodebuild clean test -project PomoBar.xcodeproj -scheme PomoBar -destination 'platform=macOS'
```

If `xcodebuild` reports that the active developer directory is Command Line Tools, select Xcode first:

```sh
sudo xcode-select -s /Applications/Xcode.app/Contents/Developer
```

## Contributing

Issues and pull requests are welcome. Please read [CONTRIBUTING.md](CONTRIBUTING.md) before opening a pull request.

## License

PomoBar is released under the [MIT License](LICENSE).
