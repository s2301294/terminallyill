# TerminallyIll — Mobile SSH Client

**Module:** Mobile Applications (UFCF7H-15-3)
**Student Name:** Ahmed Fauzan Fawwaz
**Student ID:** S2301294

## 1. Overview
TerminallyIll is a full-featured SSH (Secure Shell) client built with Flutter. It allows system administrators and developers to manage remote servers directly from their mobile devices. Unlike standard terminal emulators, TerminallyIll focuses on mobile usability by introducing a custom virtual key bar for modifier keys (Ctrl, Alt, Esc) which are usually missing from mobile keyboards.

## 2. Features
*   **Connection Management:** Create, Edit, and Delete saved server connections (Host, Port, Username, Password/Key).
*   **Persistence:** All connection details, font sizes, and themes are saved locally using an SQLite database (`sqflite`).
*   **Multi-Session Support:** Run multiple active SSH sessions simultaneously in background tabs.
*   **Session Renaming:** Organize cluttered workflows by renaming active sessions on the fly (Long-press on an active session to assign a custom alias).
*   **Virtual Command Bar:** A custom toolbar above the keyboard providing access to sticky `CTRL`, `ALT`, `ESC`, `TAB`, and Arrow keys.
*   **Customization:** Per-host configuration for Font Size (1pt–40pt) and Color Schemes (Dracula, Monokai, Peach Fresh, and 60+ others).
*   **Visual Feedback:** Live session indicators, haptic feedback on key presses, and distinct UI for active vs. inactive connections.

## 3. Technologies Used
*   **Framework:** Flutter (Dart)
*   **State Management:** `provider` (for managing global connection lists and active session states).
*   **Local Storage:** `sqflite` (SQL database for structured data persistence).
*   **SSH Protocol:** `dartssh2` (Native Dart implementation of SSH).
*   **Terminal Rendering:** `xterm` (Terminal emulation widget).
*   **Icons/Fonts:** JetBrainsMono Nerd Font (for glyph support).

## 4. Installation & Setup

### 🚀 Quick Install (Android)
**Don't want to build from source?**
You can download the latest pre-compiled **Android APK** directly from the **[GitHub Releases Page](https://github.com/s2301294/terminallyill/releases)**. Simply download the `.apk` file to your phone and install it.

### Building from Source

**IMPORTANT:** TerminallyIll is a mobile-first application designed for **Android and iOS**. It utilizes mobile-specific libraries (like `sqflite` and touch gestures). It **will not run** properly as a native Desktop application (Windows/Linux/macOS target). You must use an Emulator or a Physical Device.

### A. Dependencies
Before building, ensure your environment meets these requirements.

#### System Dependencies
*   **Flutter SDK:** Version 3.22.0 or higher.
*   **Dart SDK:** Version 3.4.0 or higher.
*   **Java (JDK):** Version 11 or 17 (Required for Android builds).
*   **Android SDK & Command Line Tools:** Required for compiling APKs.
*   **Xcode:** (macOS only) Required for compiling iOS apps.

#### App Dependencies (Dart Packages)
This project relies on the following key libraries defined in `pubspec.yaml`:
*   `provider`: State management.
*   `sqflite`: Local SQLite database storage.
*   `dartssh2`: SSH protocol implementation.
*   `xterm`: Terminal rendering engine.
*   `uuid`: Unique ID generation for sessions.
*   `shared_preferences`: Simple key-value storage.


### B. Method 1: The Nix Shell (Recommended for Linux/NixOS)
If you are using Nix, this is the cleanest way to build the app without polluting your global system.

1.  **Enter the Shell:**
    Open your terminal in the project directory. Assuming you have a standard `shell.nix` or `flake.nix` configured with Flutter and Android tools:
    ```bash
    nix-shell
    ```

2.  **Verify Environment:**
    Inside the shell, verify Flutter can see your connected devices:
    ```bash
    flutter doctor
    ```

3.  **Get Packages:**
    Download the Dart dependencies:
    ```bash
    flutter-android-install
    ```

    **4.  Build & Run:**
    To run on an Android emulator or connected device:
    ```bash
    flutter 
    ```

---

### C. Method 2: Standard Setup (Windows & macOS)

#### For Windows Users
1.  **Install Flutter:** Download the Flutter SDK zip from the [official website](https://docs.flutter.dev/get-started). Extract it (e.g., to `C:\src\flutter`) and add the `bin` folder to your System PATH variables.
2.  **Install Android Studio:** Download and install Android Studio.
    *   During setup, ensure **"Android SDK Command-line Tools"** is selected.
    *   Open Android Studio -> SDK Manager -> SDK Tools -> Check "Android SDK Command-line Tools (latest)".
3.  **Accept Licenses:** Open PowerShell/CMD and run:
    ```powershell
    flutter doctor --android-licenses
    ```
4.  **Check Status:** Run `flutter doctor`. Ensure there are no X marks next to Flutter or Android toolchain.

#### For macOS Users
1.  **Install Flutter:** Download the SDK or install via Homebrew:
    ```bash
    brew install --cask flutter
    ```
2.  **Setup Xcode (for iOS):** Install Xcode from the App Store.
    *   Run `sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer`
    *   Run `sudo xcodebuild -runFirstLaunch`
3.  **Setup Android:** Install Android Studio similar to the Windows instructions if you want to build for Android.


## 5. Screen Navigation & Flow

### Home Screen (Connections List)
Displays saved hosts. The bottom navigation bar allows switching between "All Connections" and currently "Active Sessions."

![alt text](image.png)

### Terminal Interface
The core interface showing the connected shell and the custom virtual keyboard bar.

![alt text](image-1.png)

### Active Sessions & Renaming
The Active Sessions tab displays a list of all currently running shells. 
*   **Rename Session:** Users can **Long Press** any active session tile to open a dialog and rename the session (e.g., "Production Logs", "Update Worker") for easier identification.

![alt text](image-3.png)
![alt text](image-4.png)

### Customization
Users can change themes and font sizes on the fly without disconnecting.

![alt text](image-2.png)

## 6. Known Issues / Future Improvements
*   **Sixel Graphics:** Currently, image rendering via Sixel is not supported by the rendering engine; `chafa` is recommended as a workaround.
*   **iOS Keyboards:** Some third-party iOS keyboards may not work well with the custom key bar.
*   **Enter Key Bug:** There is a known issue where pressing the Enter key sends two newline characters instead of one. This is due to a conflict between the virtual key bar and certain mobile keyboards. A fix is planned for future releases.
*   **Keyboard Focus:** On some devices, closing the keyboard via the system back button may require pressing the "Keyboard" icon in the app bar to bring it back up.
