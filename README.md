# Campus Navigator 🗺️
**COMSATS University Islamabad · Wah Campus**
*Developed for VisioSpark 2026*

Campus Navigator is a modern, real-time cross-platform mobile and web application built with **Flutter**, **GetX**, **Google Cloud Firestore**, **Mapbox**, and **Augmented Reality (AR) Camera Guidance** to help students, faculty, and visitors seamlessly navigate COMSATS University Islamabad — Wah Campus.

---

## 🌟 Key Features

* 🏛️ **Categorized Campus Browsing**: Browse locations across 5 official sections (`Lecture Rooms`, `Examination Halls`, `Teachers' Offices`, `Labs`, `Facilities`).
* 🔍 **Real-Time Global Search**: Instantly find rooms (e.g. `A101`), faculty offices (`Dr. Khalil`), and facilities (`Central Library`).
* 🗺️ **HD Mapbox Vector Tiles & Directions**: Retinal 512px vector map rendering with Mapbox walking directions API integration.
* 📍 **Live GPS Device Location**: Displays a pulsing blue dot for real-time user GPS position tracking with a floating re-center button.
* 📷 **Camera-Based AR Guidance**: Augmented reality camera overlay featuring rotating 3D compass directional arrows and step-by-step navigation HUD.
* 🔑 **Native Biometric Login**: Admin authentication supporting Fingerprint, Touch ID, Face ID, or Device Passcode (`local_auth`).
* ☁️ **Cloud Firestore Data Sync**: Real-time cloud database synchronization with automatic zero-latency local fallback.
* 🔄 **Persistent Sessions**: Auto-login retention across app restarts using `shared_preferences`.

---

## 📚 Technical Documentation & User Manual

For a complete technical breakdown, database schema, installation guide, and administrator/visitor manual, please see the full documentation file:

👉 **[Read the Full DOCUMENTATION.md](DOCUMENTATION.md)**

---

## 🛠️ Tech Stack & Architecture

```
                               ┌────────────────────────────────┐
                               │     Campus Navigator App       │
                               │  (Flutter 3.x / Dart 3.x)      │
                               └───────────────┬────────────────┘
                                               │
               ┌───────────────────────────────┼───────────────────────────────┐
               ▼                               ▼                               ▼
   ┌───────────────────────┐       ┌───────────────────────┐       ┌───────────────────────┐
   │    GetX State & DI    │       │   Mapbox & Flutter    │       │  Firebase & Storage   │
   │  - AuthController     │       │  - flutter_map (v8.3) │       │  - Firebase Auth      │
   │  - AdminController    │       │  - Mapbox HD Tiles    │       │  - Cloud Firestore    │
   │  - NavigationController│       │  - Mapbox Directions  │       │  - SharedPreferences  │
   └───────────────────────┘       └───────────────────────┘       └───────────────────────┘
```

* **Framework**: Flutter 3.x (Android, iOS, Web, macOS)
* **State Management**: GetX (`GetxController`, `Obx`, `Bindings`)
* **Database & Auth**: Firebase Auth & Cloud Firestore
* **Maps & Geo Services**: `flutter_map`, `latlong2`, `geolocator`, Mapbox Vector Tiles API, Mapbox Directions API
* **Camera & AR**: `camera`, `flutter_animate`
* **Biometric Auth**: `local_auth`

---

## 🚀 Quick Start Guide

### Prerequisites
* Flutter SDK (`^3.16.0`)
* Android Device / Emulator (API 21+) or iOS Device / Simulator

### Installation
```bash
# 1. Clone the repository
git clone https://github.com/khanMahmood2k2/campus-navigator.git
cd campus-navigator

# 2. Get dependencies
flutter pub get

# 3. Run the application
flutter run -d chrome       # Web
flutter run -d emulator-5554 # Android Emulator
```

---

## 🧪 Testing Suite
Run automated unit tests:
```bash
flutter test
```
* **Status**: 10/10 Passed (`test/controllers/auth_controller_test.dart`, `admin_controller_test.dart`).

---

## 📄 License
Developed for **VisioSpark 2026** at COMSATS University Islamabad — Wah Campus. All rights reserved.
