import 'package:material_ui/material_ui.dart';
import '../models/parking_area.dart';

/// Service managing parking area data and state.
///
/// Implemented as a [ChangeNotifier] backed by an in-memory list.
///
/// MIGRATION TO FIREBASE FIRESTORE:
/// To switch to Firebase later:
/// 1. Add `firebase_core` and `cloud_firestore` to pubspec.yaml.
/// 2. In `initFirebase()`, listen to the Firestore collection:
///    ```dart
///    FirebaseFirestore.instance
///        .collection('parking_areas')
///        .snapshots()
///        .listen((snapshot) {
///      _areas.clear();
///      _areas.addAll(snapshot.docs
///          .map((doc) => ParkingArea.fromMap(doc.data(), doc.id)));
///      notifyListeners();
///    });
///    ```
/// 3. In `incrementOccupied()` / `decrementOccupied()`:
///    ```dart
///    FirebaseFirestore.instance
///        .collection('parking_areas')
///        .doc(id)
///        .update({'occupiedSlots': FieldValue.increment(1)});
///    ```
class ParkingService extends ChangeNotifier {
  // In-memory list of parking areas as requested:
  // - M V Block (total 50)
  // - Admin Block (total 30)
  // - College Field 1 (total 80)
  // - Main Ground (total 120)
  final List<ParkingArea> _areas = [
    const ParkingArea(
      id: 'mv_block',
      name: 'M V Block',
      totalSlots: 50,
      occupiedSlots: 22, // 28 free (56%) -> Green (>30%)
    ),
    const ParkingArea(
      id: 'admin_block',
      name: 'Admin Block',
      totalSlots: 30,
      occupiedSlots: 24, // 6 free (20%) -> Orange (10-30%)
    ),
    const ParkingArea(
      id: 'college_field_1',
      name: 'College Field 1',
      totalSlots: 80,
      occupiedSlots: 75, // 5 free (6.25%) -> Red (<10%)
    ),
    const ParkingArea(
      id: 'main_ground',
      name: 'Main Ground',
      totalSlots: 120,
      occupiedSlots: 120, // 0 free (0%) -> Red ("Full")
    ),
  ];

  /// Get the list of all parking areas.
  List<ParkingArea> get areas => List.unmodifiable(_areas);

  /// Find a specific area by ID.
  ParkingArea? findById(String id) {
    try {
      return _areas.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Increment occupied slots by 1 (never above totalSlots).
  void incrementOccupied(String id) {
    final index = _areas.indexWhere((a) => a.id == id);
    if (index == -1) return;

    final current = _areas[index];
    if (current.occupiedSlots < current.totalSlots) {
      final updated = current.copyWith(
        occupiedSlots: current.occupiedSlots + 1,
      );
      _areas[index] = updated;
      notifyListeners();
    }
  }

  /// Decrement occupied slots by 1 (never below 0).
  void decrementOccupied(String id) {
    final index = _areas.indexWhere((a) => a.id == id);
    if (index == -1) return;

    final current = _areas[index];
    if (current.occupiedSlots > 0) {
      final updated = current.copyWith(
        occupiedSlots: current.occupiedSlots - 1,
      );
      _areas[index] = updated;
      notifyListeners();
    }
  }

  /// Explicitly set the occupied slots count (clamped between 0 and totalSlots).
  void setOccupiedSlots(String id, int count) {
    final index = _areas.indexWhere((a) => a.id == id);
    if (index == -1) return;

    final current = _areas[index];
    final clamped = count.clamp(0, current.totalSlots);
    if (clamped != current.occupiedSlots) {
      _areas[index] = current.copyWith(occupiedSlots: clamped);
      notifyListeners();
    }
  }
}

/// InheritedNotifier providing [ParkingService] to the widget tree without external packages.
class ParkingProvider extends InheritedNotifier<ParkingService> {
  const ParkingProvider({
    super.key,
    required ParkingService service,
    required super.child,
  }) : super(notifier: service);

  /// Access the nearest [ParkingService] in the widget tree and register for rebuilds.
  static ParkingService of(BuildContext context) {
    final provider =
        context.dependOnInheritedWidgetOfExactType<ParkingProvider>();
    assert(provider != null, 'No ParkingProvider found in context');
    return provider!.notifier!;
  }
}
