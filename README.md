# Smart Parking – SSIT

A modern, responsive campus parking management Flutter application designed for Sri Siddhartha Institute of Technology (SSIT) using Material 3.

## 🚀 How to Run Anytime

To run the application on any connected device, emulator, desktop, or web browser:

```bash
flutter run
```

To run on a specific device (e.g. Android emulator):
```bash
flutter devices
flutter run -d <device-id>
```

To run automated tests and code analysis:
```bash
flutter test
flutter analyze
```

---

## 📱 Features

- **Material 3 Design**: Clean typography, color coding, and responsive card layouts.
- **Student Home Screen**:
  - Live campus parking availability summary.
  - Per-area cards displaying:
    - Area Name & Icon.
    - Slot status formatted as `"X free of Y"`.
    - Real-time `LinearProgressIndicator` tracking availability.
    - Color Badges:
      - 🟢 **Green (> 30% Free)**: Readily available.
      - 🟠 **Orange (10–30% Free)**: Limited spots remaining.
      - 🔴 **Red (< 10% Free or Full)**: Full or critical capacity.
  - Fluid scrolling (`AlwaysScrollableScrollPhysics` with bounce and pull-to-refresh).
- **Admin Management Screen**:
  - Protected by a secure 4-digit PIN dialog (**PIN: `1234`**).
  - Increment (`+`) and Decrement (`−`) controls for occupied slots per parking zone.
  - Hard safety bounds: Occupied slots can never drop below `0` or exceed total capacity.
  - **Instant State Synchronization**: Updates in the Admin Screen reflect immediately across the student screens without requiring manual reload.

---

## 🏛️ Campus Parking Zones

| Parking Area | Total Capacity | Initial Occupied | Initial Free | Initial Status |
| :--- | :---: | :---: | :---: | :---: |
| **M V Block** | 50 | 22 | 28 | 🟢 > 30% Free |
| **Admin Block** | 30 | 24 | 6 | 🟠 10–30% Free |
| **College Field 1** | 80 | 75 | 5 | 🔴 < 10% Free |
| **Main Ground** | 120 | 120 | 0 | 🔴 Full |

---

## 📂 Project Structure

```
lib/
├── models/
│   └── parking_area.dart         # ParkingArea model, color badge categorization, Firestore serializer
├── services/
│   └── parking_service.dart      # ParkingService (ChangeNotifier) & ParkingProvider (InheritedNotifier)
├── widgets/
│   └── parking_card.dart         # Material 3 parking area card with progress bar and color badge
├── screens/
│   ├── student_home_screen.dart  # Student home view with campus stats and Admin PIN dialog
│   └── admin_screen.dart         # Admin slot management with + / − bounds control
└── main.dart                     # App entry point with Material 3 theme configuration
```

---

## 🔥 Future Firebase Firestore Integration

The state architecture uses standard Flutter `ChangeNotifier` and `InheritedNotifier` without external dependencies. 

To connect to Cloud Firestore in the future:
1. Add `firebase_core` and `cloud_firestore` to `pubspec.yaml`.
2. In `lib/services/parking_service.dart`, stream the `parking_areas` collection:
   ```dart
   FirebaseFirestore.instance
       .collection('parking_areas')
       .snapshots()
       .listen((snapshot) {
     _areas.clear();
     _areas.addAll(snapshot.docs
         .map((doc) => ParkingArea.fromMap(doc.data(), doc.id)));
     notifyListeners();
   });
   ```
3. Use `ParkingArea.toMap()` and `ParkingArea.fromMap()` directly for serialization.
