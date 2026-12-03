# My Smart Home

Cross-platform mobile app, built with **Flutter**, to monitor and manage a smart home: control connected devices, check security events, track energy consumption, create automations and receive real-time push notifications.

Developed as a team project for the *Mobile Programming* course (BSc in Computer Engineering, University of Salerno, 2024).

---

## Features

- **Devices** – add smart devices, organize them by category and switch them on or off.
- **Security** – browse security events with camera snapshots and recorded video clips.
- **Energy report** – consumption per device and category with interactive charts (`fl_chart`).
- **Automations** – create rules for your devices, shown together with the local weather (OpenWeatherMap + device geolocation) and animated weather icons (Lottie).
- **Notifications** – push notifications via Firebase Cloud Messaging, with notification categories the user can enable or disable.
- **Offline storage** – devices, automations, events and notifications are stored locally in SQLite (`sqflite`).

## Tech stack

Flutter · Dart · Provider (state management) · SQLite (`sqflite`) · Firebase Core & Cloud Messaging · OpenWeatherMap API · `geolocator` / `geocoding` · `fl_chart` · `lottie` · `video_player` · `image_picker`

## Project structure

```text
lib/
├── main.dart              # App entry point and navigation
├── Pages/                 # Home, devices, security, energy, automations, search
├── Tools/                 # Reusable widgets, dialogs, dashboard, providers
├── dataModel/             # Device, automation, security event, notification, weather models
├── database/              # SQLite helper
├── services/              # Weather service (OpenWeatherMap + geolocation)
└── api/                   # Firebase Cloud Messaging setup
assets/                    # Images, demo security videos, Lottie animations, fonts
```

## Getting started

1. Install the [Flutter SDK](https://docs.flutter.dev/get-started/install) and run `flutter pub get`.
2. **Firebase** – the original project keys are not included. Create your own Firebase project and run `flutterfire configure` to regenerate `lib/firebase_options.dart` and `android/app/google-services.json`.
3. **Weather** – get a free API key from [OpenWeatherMap](https://openweathermap.org/api) and replace `YOUR_OPENWEATHERMAP_API_KEY` in `lib/Pages/automation_page.dart`.
4. Run the app:
   ```bash
   flutter run
   ```

> Some UI strings and code comments are in Italian.

## Team

- Maurizio Iandolo
- Christian Rosa
- Salvatore Francesco Tartaglione
- Raffaele Calabrese

Original repository: [ChristianRosa02/Mobile_project](https://github.com/ChristianRosa02/Mobile_project) (private).
