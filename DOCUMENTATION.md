# Campus Navigator — Technical Documentation & User Manual
**COMSATS University Islamabad · Wah Campus (VisioSpark 2026)**

---

## 📋 Table of Contents
1. [Executive Summary & Project Overview](#1-executive-summary--project-overview)
2. [System Architecture & Tech Stack](#2-system-architecture--tech-stack)
3. [Design Tokens & Theme Guidelines](#3-design-tokens--theme-guidelines)
4. [Data Models & Schema Specifications](#4-data-models--schema-specifications)
5. [Installation & Setup Guide](#5-installation--setup-guide)
6. [User Manual](#6-user-manual)
   - [6.1 Administrator Manual & Workflows](#61-administrator-manual--workflows)
   - [6.2 Visitor & Student Manual & Workflows](#62-visitor--student-manual--workflows)
7. [Authentication, Security & Session Persistence](#7-authentication-security--session-persistence)
8. [Mapbox Vector Tiles & AR Camera Guidance](#8-mapbox-vector-tiles--ar-camera-guidance)
9. [Seed Data Specification](#9-seed-data-specification)
10. [Verification & Testing Suite](#10-verification--testing-suite)

---

## 1. Executive Summary & Project Overview

**Campus Navigator** is an intuitive, real-time cross-platform mobile and web application engineered specifically for **COMSATS University Islamabad — Wah Campus**. Built for the **VisioSpark 2026** competition, the solution addresses campus navigation challenges for new students, faculty members, and guests by providing interactive 2D map views, turn-by-turn route step guidance, augmented reality (AR) camera overlays, real-time search across lecture halls, labs, and faculty offices, and live Cloud Firestore database synchronization.

### Key Highlights
* **Material 3 UI Theme**: Branded with CUI Wah colors (Navy `#12344A`, Deep Navy `#0B2A40`, Emerald `#08744F`).
* **Role-Based Access**: Distinct Administrator and Visitor/Student user flows.
* **Biometric Authentication**: Fingerprint / Face ID / Touch ID / Device Passcode login for administrators.
* **Mapbox HD Vector Tiles & Directions**: Retinal 512px map tiles with Mapbox Walking Directions API integration.
* **Live AR Camera Guidance**: Real-time camera overlay with rotating 3D compass directional arrows.
* **Cloud Firestore & Fail-Safe Offline Mode**: Live sync across Firebase Firestore with zero-latency local fallback.
* **Session Persistence**: Auto-login retention across app restarts using `shared_preferences`.

---

## 2. System Architecture & Tech Stack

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

* **UI Framework**: Flutter 3.x (Android, iOS, Web, macOS)
* **State Management & Routing**: GetX (`GetxController`, `Obx`, `Get.to`, `Get.offAllNamed`, `Bindings`)
* **Backend & Cloud Database**: Google Firebase (Firebase Auth, Cloud Firestore)
* **Local Persistence**: `shared_preferences`
* **Maps & Geo Services**: `flutter_map`, `latlong2`, `geolocator`, Mapbox Vector Tiles API, Mapbox Directions API
* **Camera & AR**: `camera`, `flutter_animate`
* **Device Security**: `local_auth` (Biometric Fingerprint / Face ID)

---

## 3. Design Tokens & Theme Guidelines

| Token Name | Hex Code | Purpose |
| :--- | :--- | :--- |
| `primary` | `#12344A` | Primary Navy background and headers |
| `headerDeepNavy` | `#0B2A40` | Deep Navy for Welcome & Splash screens |
| `secondary` | `#08744F` | Emerald Green primary action buttons |
| `background` | `#F3F6FA` | App surface canvas color |
| `surface` | `#FFFFFF` | Card & Sheet backgrounds |
| `route` | `#1677D2` | Map navigation polyline and waypoints |
| `softGreen` | `#E7F4ED` | Badge & highlight background |
| `danger` | `#D32F2F` | Destination markers & delete actions |

* **Typography**: Roboto with minimum 13sp body and 22sp titles.
* **Touch Targets**: Minimum 48dp height for all buttons and interactive elements.
* **Corner Radius**: 10dp for buttons, 12dp for inputs/cards, 16-20dp for dialogs and bottom sheets.

---

## 4. Data Models & Schema Specifications

### `CampusSection`
```dart
class CampusSection {
  final String id;
  final String name;
}
```

### `CampusLocation`
```dart
class CampusLocation {
  final String id;
  final String sectionId;
  final String name;
  final String roomCode;
  final String buildingFloor;
  final String description;
  final double latitude;
  final double longitude;
}
```

### `RouteWaypoint`
```dart
class RouteWaypoint {
  final String id;
  final String destinationLocationId;
  final int sequenceIndex;
  final double latitude;
  final double longitude;
  final String instruction;
}
```

---

## 5. Installation & Setup Guide

### Prerequisites
* Flutter SDK (3.16.0 or higher)
* Android Studio or VS Code with Flutter extensions
* Android Device / Emulator (API 21+) or iOS Device / Simulator (iOS 13+)

### Step-by-Step Installation
1. **Clone the Repository**:
   ```bash
   git clone https://github.com/your-org/campus_navigator.git
   cd campus_navigator
   ```

2. **Install Dependencies**:
   ```bash
   flutter pub get
   ```

3. **Firebase Setup**:
   Ensure `android/app/google-services.json` and `lib/firebase_options.dart` are present.
   In Firebase Console:
   - Enable **Authentication** -> **Email/Password**.
   - Enable **Firestore Database** -> Set Rules to:
     ```javascript
     rules_version = '2';
     service cloud.firestore {
       match /databases/{database}/documents {
         match /{document=**} {
           allow read, write: if true;
         }
       }
     }
     ```

4. **Run the Application**:
   ```bash
   flutter run -d chrome       # Web
   flutter run -d emulator-5554 # Android Emulator
   ```

---

## 6. User Manual

### 6.1 Administrator Manual & Workflows

#### 1. Administrator Sign In & Sign Up
* On the Welcome Screen, tap **Continue as Admin**.
* **Password Sign In**: Enter your registered admin email and password and tap **Login**.
* **Biometric Sign In**: Tap **Sign in with Fingerprint / Face ID** to authenticate using your device's native fingerprint sensor, Touch ID, Face ID, or Passcode.
* **Account Registration**: Click **Don't have an account? Sign Up**, select **Admin**, fill in details, and tap **Sign Up**.

#### 2. Section Management (`A01 AdminSectionsScreen`)
* **Create Section**: Tap the floating `+` button, enter the section name (e.g. `Research Centers`), and tap **Create**.
* **Rename Section**: Tap the Edit icon on a section card, enter the new name, and tap **Save**.
* **Delete Section**: Tap the Delete icon on a section card and confirm deletion.

#### 3. Location Management (`A02 AdminLocationsScreen` & `A03 LocationFormScreen`)
* Tap any section card to open its location list.
* **Add Location**: Tap `+ Add Location`.
* **Map Location Picker (`D04`)**: Tap **Pick on Map**, tap anywhere on the Mapbox map or tap the **My Location (GPS)** button to center on your current GPS coordinates, then tap **Use Location**.
* Tap **Save Location**.

#### 4. Interactive Route Editor (`A04 RouteEditorScreen`)
* On any location entry, tap **Manage Route**.
* **Add Waypoints**: Tap sequential points along the walkway/corridor on the Mapbox map to add ordered waypoints (`1`, `2`, `3`...).
* **Save Route**: Tap **Save Route** to persist the route sequence to Cloud Firestore.

---

### 6.2 Visitor & Student Manual & Workflows

#### 1. Home & Search (`V01 VisitorHomeScreen` & `V03 SearchScreen`)
* **Browse Categories**: Tap any pastel category card (`Lecture Rooms`, `Examination Halls`, `Teachers' Offices`, `Labs`, `Facilities`).
* **Real-time Search**: Tap the search bar to search across room codes (`A101`), faculty names (`Dr. Khalil`), facilities (`Central Library`), or building floors.

#### 2. Location Details (`V04 LocationDetailsScreen`)
* Select a location to view structured details (Building, Floor, Room Code, GPS Coordinates, Description).
* View saved waypoint count.

#### 3. Turn-by-Turn Map Navigation (`V05 NavigationScreen`)
* Tap **Start Navigation** or **View Route on Map**.
* **Live GPS Tracking**: The map displays a pulsing blue location dot representing your live physical position. Tap the **My Location** floating button to re-center the map.
* **Step Progression**: View walking distance in meters and estimated minutes. Tap **Start Point** to choose between GPS Location, Saved Route Start, or Main Gate.

#### 4. AR Camera Guidance (`ArCameraGuidanceScreen`)
* On `LocationDetailsScreen` or `NavigationScreen`, tap **Camera-Based Guidance (AR)** or **AR View**.
* Point your camera forward: A 3D rotating AR arrow floats in front of you, pointing towards the current waypoint.
* Step through instructions using **Next Step** / **Prev Step**.

---

## 7. Authentication, Security & Session Persistence

* **Firebase Authentication**: User accounts and credentials stored securely in Firebase Auth.
* **Role Verification**: User roles (`admin` vs `visitor`) checked against Firestore `users` documents upon sign-in.
* **Biometric Auth (`local_auth`)**: Fingerprint, Touch ID, Face ID, and Device Passcode integration.
* **Session Persistence**: Stored via `SharedPreferences`. Closing and re-opening the app retains the user's active session without requesting credentials again.

---

## 8. Mapbox Vector Tiles & AR Camera Guidance

* **Mapbox HD Vector Tiles**: Configured with Mapbox Access Token in `lib/config/mapbox_config.dart`.
* **Mapbox Directions API**: Queries `api.mapbox.com/directions/v5/mapbox/walking/` to generate live road-snapped walking routes.
* **AR Camera Overlay**:
  * Utilizes `camera` package for real-time video feed.
  * Displays rotating compass directional arrow overlay (`0°`, `70°`, `-70°`, `180°`).
  * Features spatial radar compass badge (`NW 32°`) and step progress bar.

---

## 9. Seed Data Specification

The repository comes pre-seeded with official COMSATS University Islamabad — Wah Campus computer science faculty and facilities:

* **Official Sections**: `Lecture Rooms`, `Examination Halls`, `Teachers' Offices`, `Labs`, `Facilities`.
* **Computer Science Faculty**:
  * Dr. Muhammad Khalil Afzal (CS HoD & Tenured Associate Professor)
  * Prof. Dr. Ehsan Ullah Munir (Professor)
  * Prof. Dr. Muhammad Wasif Nisar (Professor)
  * Dr. Sheraz Anjum (Professor)
  * Prof. Dr. Muhammad Sharif (Professor)
  * Dr. Mussarat Yasmin (Professor)
  * Prof. Dr. Nadir Shah (Tenured Professor)
  * Dr. Tassawar Iqbal (Tenured Professor)
  * Dr. Khalid Iqbal (Tenured Professor)
  * Dr. Jamal Hussain Shah (Tenured Associate Professor)
* **Official Route**: Pedestrian Main Gate ➔ Central Library (`w_lib_1`, `w_lib_2`, `w_lib_3`).

---

## 10. Verification & Testing Suite

### Automated Unit Tests
Run the test suite via terminal:
```bash
flutter test
```
* **Results**: `10/10 Passed` (`test/controllers/auth_controller_test.dart`, `admin_controller_test.dart`).

### Static Code Analysis
Run static linter analysis:
```bash
flutter analyze
```
* **Results**: `0 Code Errors`.
