# 🔥 FireGuard — Smart Fire Detection & Alert System

FireGuard is an IoT-based fire detection and monitoring system built with:
- **ESP32 firmware** — sensors, detection logic, and WiFi communication
- **Flutter mobile app** — real-time monitoring dashboard and alerts

## 📁 Project Structure

```
FireGuard/
├── esp32_firmware/
│   └── fireguard_esp32.ino   # Arduino/ESP32 firmware
└── fire_guard/
    ├── lib/                  # Flutter app source code
    ├── android/              # Android platform files
    ├── ios/                  # iOS platform files
    └── pubspec.yaml          # Flutter dependencies
```

## 🚀 Getting Started

### ESP32 Firmware
1. Open `esp32_firmware/fireguard_esp32.ino` in Arduino IDE
2. Install required libraries (see firmware file for details)
3. Flash to your ESP32 board

### Flutter App
```bash
cd fire_guard
flutter pub get
flutter run
```

## 🛠️ Tech Stack
- **Hardware**: ESP32, fire/smoke sensors
- **Firmware**: Arduino C++
- **Mobile App**: Flutter (Dart)
- **Communication**: WiFi / MQTT / Firebase
