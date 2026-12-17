# Smart Parking – SSIT

A modern, responsive campus parking management Flutter application designed for Sri Siddhartha Institute of Technology (SSIT) using Material 3.

## 🚀 How to Run for Your Demo

To run the application on your Android emulator or any connected device:

```bash
flutter run
```

To run on a specific device:
```bash
flutter devices
flutter run -d <device-id>
```

To run automated tests and static analysis:
```bash
flutter analyze
flutter test
```

---

## 📱 Features Implemented

- **Material 3 Light & Dark Theme**: Switch between Light and Dark mode anytime from the AppBar.
- **Student Home Screen**:
  - **Campus Overview Banner**: Total free slots and total free EV charging bays across all campus blocks.
  - **Live Timestamp & Auto-Refresh (`Live 5s`)**: Shows `"Updated Xs ago"` and lets you toggle automatic 5-second simulated updates, alongside pull-to-refresh and a manual refresh button.
  - **Randomized Realistic Refresh**: Each refresh updates random lots by `±1`, `±2`, or `±5` slots across 2-wheelers, 4-wheelers, and EV bays (while occasionally keeping some or all lots unchanged).
  - **"Best Lot Now" Recommendation Banner**: Automatically highlights the parking block with the highest availability.
  - **Search, Filter & Sort**: Search by block name, filter by `All`, `>30% Free`, `EV Spots`, `2-Wheeler`, `4-Wheeler`, and sort by `Default`, `Most Free`, or `Highest %`.
  - **Per-Area Cards**:
    - Area Name, Icon, and `"X free of Y"` status.
    - Color Status Badges: 🟢 **> 30% Free**, 🟠 **10–30% Free**, 🔴 **< 10% Free / Full**.
    - **2-Wheeler vs. 4-Wheeler Split** availability pills.
    - **EV Charging & Reserved Indicators**: Live EV bay count (`EV X/Y free`), Faculty/Staff reserved count, and Accessible spot count.
    - **Detailed EV & Capacity Sheet**: Tap any card to view EV charger specs (e.g., `Type 2 AC • 7.4 kW`, `DC Fast • 30 kW`), bay locations, EV progress bar, and full slot breakdowns.
  - **"Notify Me" Spot Alerts**: Tap **Notify Me** on any Full or low-capacity (`<10%`) lot to receive an instant in-app alert banner as soon as a slot opens up.
- **Admin Management Screen** (PIN: **`1234`**):
  - Accessed from the Admin icon in the AppBar.
  - Overall `+` / `−` occupied slot steppers plus granular **2-Wheeler**, **4-Wheeler**, and **EV Bays** steppers.
  - Strict bounds (`0` to `totalSlots`), instant student screen sync, and automatic triggering of active **Notify Me** alerts.

---

## 🏛️ Campus Parking Zones

| Parking Area | Total (2W + 4W) | Initial Free | EV Bays | EV Charger Spec |
| :--- | :---: | :---: | :---: | :--- |
| **M V Block** | 50 (35 + 15) | 28 (🟢 >30%) | 4 (3 free) | Type 2 AC • 7.4 kW |
| **Admin Block** | 30 (18 + 12) | 6 (🟠 10–30%) | 4 (2 free) | DC Fast • 30 kW |
| **College Field 1** | 80 (55 + 25) | 5 (🔴 <10%) | 6 (1 free) | AC Standard • 3.3 kW |
| **Main Ground** | 120 (80 + 40) | 0 (🔴 Full) | 8 (0 free) | Type 2 AC • 11 kW |

---

## 📂 Project Structure

```
lib/
├── models/
│   └── parking_area.dart         # ParkingArea model, 2W/4W/EV/reserved fields, Firestore serialization
├── services/
│   └── parking_service.dart      # ChangeNotifier state, random refresh, live timer, alerts & theme
├── widgets/
│   └── parking_card.dart         # Material 3 card with 2W/4W split, EV badge, Notify Me & details sheet
├── screens/
│   ├── student_home_screen.dart  # Student view: search/filter/sort, best lot banner, live toggle & PIN dialog
│   └── admin_screen.dart         # Admin view: total, 2W, 4W & EV occupancy steppers
└── main.dart                     # Material 3 Light & Dark theme setup
```

---

## 🔥 Future Firebase Firestore Integration

The state architecture uses standard Flutter `ChangeNotifier` and `InheritedNotifier` without external dependencies.
To connect Cloud Firestore later, add `firebase_core` and `cloud_firestore` to `pubspec.yaml` and stream the `parking_areas` collection using `ParkingArea.toMap()` and `ParkingArea.fromMap()`.
