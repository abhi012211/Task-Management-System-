# Task Management App (Flutter)

A premium, cross-platform task manager with a sleek dark aesthetic and real-time state management.

## ✨ Features
- **Modern UI**: Vibrant colors, dark mode, and smooth transitions.
- **Secure Auth**: JWT-based login/register with secure token storage and auto-refresh logic.
- **Task Dashboard**:
  - Full CRUD operations (Add, Edit, Delete, Toggle).
  - Advanced search and status filtering.
  - Pull-to-refresh and infinite scrolling.
- **Resilient**: Professional-grade error handling with friendly Snackbars for network and server issues.

## 🚀 Tech Stack
- **Framework**: Flutter
- **State Management**: Riverpod (Notifier/Provider)
- **Networking**: Dio (with Interceptors)
- **Storage**: Flutter Secure Storage

## 🛠️ Setup Instructions

1. **Install Dependencies**:
   ```bash
   flutter pub get
   ```

2. **Run the App**:
   ```bash
   flutter run
   ```

## 📱 Connection Note
If running on a **Physical Android Device** (e.g., your vivo 1938), ensure you have pre-configured the app to use your computer's local IP: `192.168.1.9:3000`. 

If switching back to an **Android Emulator**, update the `baseUrl` in `lib/core/api/api_client.dart` to `10.0.2.2`.
