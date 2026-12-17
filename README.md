# CollabBoard 🎨

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?style=for-the-badge&logo=dart)
![BLoC](https://img.shields.io/badge/BLoC-8.x-6366F1?style=for-the-badge)
![WebSockets](https://img.shields.io/badge/WebSockets-Real--Time-22D3EE?style=for-the-badge)

A real-time collaborative sticky-notes board built with **Flutter**, **BLoC**, and **WebSockets**, enabling multiple users in the same room to create, edit, drag-and-drop, and delete notes with instant live synchronization and presence indicators.

---

## 📱 Screenshots

| Join Room | Live Board Canvas | Sticky Note Sync | Add / Color Picker |
| :---: | :---: | :---: | :---: |
| <img src="screenshots/1.png" width="190"/> | <img src="screenshots/2.png" width="190"/> | <img src="screenshots/3.png" width="190"/> | <img src="screenshots/4.png" width="190"/> |

---

## ✨ Key Features

- ⚡ **Real-Time Bidirectional Sync** — Instant note creation, movement, editing, and deletion over WebSockets
- 🔄 **Auto-Reconnect WebSocket Client** — Automatically recovers dropped connections with live status indicator (`Live Sync` / `Reconnecting...`)
- 👥 **Live Presence & Typing Indicators** — Displays active online users in the room and real-time typing status
- 🎯 **Optimistic UI Updates** — Smooth zero-latency drag-and-drop and note editing powered by `BoardBloc`
- 🎨 **Customizable Sticky Notes** — 5 pastel note colors, author attribution, and quick edit/delete actions
- 🌙 **Dark-First UI** — Modern dark slate & indigo theme built with Material 3

---

## 🏗️ Architecture

```text
lib/
├── core/
│   ├── network/
│   │   └── websocket_service.dart      # WebSocket client + auto-reconnect
│   └── theme/
│       └── app_theme.dart              # Dark Material 3 theme
├── features/
│   └── board/
│       ├── domain/entities/
│       │   └── sticky_note.dart        # StickyNote entity + JSON serialization
│       └── presentation/
│           ├── bloc/                   # BoardBloc, BoardEvent, BoardState
│           └── screens/                # JoinRoomScreen & BoardCanvasScreen
└── main.dart
```

---

## 🚀 Getting Started

```bash
git clone https://github.com/Yousef-Hesham5839/collabboard.git
cd collabboard
flutter pub get
flutter run
```

---

## 👤 Author

**Yousef Hesham**  
GitHub: [@Yousef-Hesham5839](https://github.com/Yousef-Hesham5839)