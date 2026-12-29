# NewTerm-Lara

An experimental NewTerm 3 fork with a small, capability-based Lara provider integration and Ubuntu ARM64 CI.

This branch is a beta development build. It is not a jailbreak, kernel read/write tool, sandbox escape, or replacement for a real jailbreak terminal. iOS still enforces the app's runtime permissions and container boundaries.

## What is included

- NewTerm 3's SwiftUI terminal interface.
- SwiftTerm-based terminal emulation and VT100 rendering.
- Local terminal sessions through the existing NewTerm process/login helper.
- iTerm2 shell-integration support, including current-directory metadata and file upload/download hooks.
- Split-pane support on iPad and the existing preferences, keyboard, display, and refresh-rate controls.
- An experimental Lara provider in `App/UI/Lara/LaraUserSpaceProvider.swift`.

### Lara integration

The provider currently exposes:

- `capabilities()`, which checks whether the app process can read `/var/mobile`.
- `listPath(_ path: String)`, which asks `FileManager` to list a caller-supplied path.

At startup, NewTerm performs the capability check and prints a bounded Lara status line. It does not automatically enumerate `/`; this avoids flooding the terminal renderer during initialization. The provider only has the access that the running app is actually granted.

## Building locally

1. Clone this repository and check out `temp/newterm-beta`.
2. Open `NewTerm.xcodeproj` in Xcode.
3. Resolve the Swift Package Manager dependencies.
4. Build the `NewTerm (iOS)` scheme for a simulator or a connected device.

The CI archive uses an iOS deployment target of 15.0. Device installation still requires signing through your normal sideloading or development workflow.

## Ubuntu ARM64 CI

Both workflows use the same runner architecture:

- `ubuntu-24.04-arm`
- `owngoal-dev/xcodebuild-linux-action-arm64@main`
- iDroid's Xcode 27.3 toolchain
- unsigned `arm64` device archive
- cached SwiftPM packages under `/work/SourcePackages`

Workflows:

- [Build NewTerm Lara](.github/workflows/ubuntu-xcode-runner.yml) — uploads `NewTerm-Lara-unsigned`.
- [CI](.github/workflows/build.yml) — uploads `NewTerm3-Ubuntu-unsigned`.

The generated IPAs are unsigned. A green workflow confirms that the project archived and packaged successfully; it does not confirm runtime behavior on every iOS version or device.

## Known limitations

- Lara is an integration layer, not proof of unrestricted filesystem access.
- The current app has no general Lara shell command or full-filesystem browser.
- The iPhone 16/iOS 27 runtime path is experimental and must be tested on-device.
- The Ubuntu archive is unsigned and is not an App Store build.

## License

Licensed under the Apache License, version 2.0. See [LICENSE.md](LICENSE.md).
