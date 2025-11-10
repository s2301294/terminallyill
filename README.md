# Termius Clone - Flutter SSH Client

A cross-platform SSH client built with Flutter, designed to run on Linux, Windows, Steam Deck, and optionally mobile. The app allows saving connections, managing keys, and running interactive terminal sessions.

---

## Project Overview

This project replicates the core functionality of Termius:

- Save multiple SSH connections (hostname, port, username, password/key)
- Support private key authentication
- Interactive terminal sessions
- Connection history
- Cross-platform desktop UI (Flutter Linux & Windows)
- Optional mobile UI (Flutter iOS & Android)
- Optional QR code sharing for connection info

---

## Project Structure

```
lib/
├─ main.dart
├─ models/
│ └─ connection.dart # Connection data structure
├─ providers/
│ └─ connections_provider.dart # Manage connection list and state
├─ screens/
│ ├─ home_screen.dart # List of saved connections
│ ├─ connection_screen.dart # Terminal + live SSH session
│ ├── home_screen.dart
│ └── ssh_terminal_screen.dart
├─ services/
│ └─ ssh_service.dart
└─ widgets/
  └─ connection_tile.dart # UI component for each connection
```


---

## Roadmap

### 1. Setup Flutter Environment [Abandoned. We're only going for Android for now.]
- [x] Setup Nix shell for Flutter (already done)
- [x] Verify Flutter runs on Linux/Windows
- [x] Ensure Flutter Web works for UI-only mock

### 2. Core SSH Functionality
- [x] Install `dartssh2` package for SSH connections
- [x] Implement basic SSH connection with username/password
- [ ] Implement private key authentication
- [x] Test executing commands and receiving output

### 3. Terminal Emulator
- [x] Install `xterm` package
- [x] Connect SSH output to `Terminal` widget
- [x] Forward input from terminal widget to SSH session
- [x] Test interactive commands (e.g., `ls`, `top`)

### 4. Connection Management
- [ ] Define `Connection` model (`alias`, `host`, `port`, `username`, `password/key path`)
- [ ] Implement provider/state management with `riverpod` or `provider`
- [ ] Implement CRUD for connections (add/edit/delete)
- [ ] Save connections to local storage (`JSON` file via `path_provider`)

### 5. UI Components
- [ ] Home Screen
  - List all saved connections
  - Add / edit / delete buttons
- [ ] Connection Tile
  - Show alias, host, status (connected/disconnected)
- [ ] Connection Screen
  - Full terminal view
  - Command execution output
  - Disconnect button

### 6. Advanced Features
- [ ] Connection history
- [ ] Optional QR code sharing for connection info (`qr_flutter`)
- [ ] Theming / Dark mode
- [ ] Multi-tab support for simultaneous connections

### 7. Cross-Platform Builds [Not within scope for now.]
- [ ] Linux: Test full SSH + terminal
- [ ] Windows: Test full SSH + terminal
- [ ] Steam Deck: Test Linux build on handheld
- [ ] Optional: Android/iOS UI mock

### 8. Documentation & Deployment
- [ ] Update README with usage instructions
- [ ] Package for Linux / Windows / Steam Deck
- [ ] Version control with GitHub

---

## Flutter Packages Required

| Package       | Purpose |
|---------------|---------|
| `dartssh2`    | SSH client library (TCP + auth) |
| `xterm`       | Terminal emulator widget |
| `provider`/`riverpod` | State management for connections |
| `file_picker` | Pick private key files |
| `path_provider` | Save/load connection JSON locally |
| `qr_flutter`  | Optional QR code for connection info |

---

## Notes

- Web builds cannot run real SSH due to browser TCP restrictions. Use Web for UI mock only.
- Nix shell ensures reproducible builds on Linux/Steam Deck.
- Windows builds require standard Flutter setup on Windows.
- QR code sharing allows LAN installations or connection info transfer.

---