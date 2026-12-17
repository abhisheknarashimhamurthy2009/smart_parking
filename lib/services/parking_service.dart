import 'dart:async';
import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../models/parking_area.dart';

/// Service managing parking area data, theme mode, live auto-refresh, and spot alerts.
///
/// Implemented as a [ChangeNotifier] backed by an in-memory list for easy Firebase migration.
class ParkingService extends ChangeNotifier {
  final Random _random;

  ParkingService({Random? random}) : _random = random ?? Random();

  static const List<int> _possibleDeltas = [-5, -2, -1, 1, 2, 5];

  bool _isDarkMode = false;
  DateTime _lastUpdated = DateTime.now();
  bool _isAutoRefreshEnabled = false;
  Timer? _autoRefreshTimer;

  final Set<String> _watchedAreaIds = {};
  final List<String> _spotOpenedAlerts = [];

  // In-memory list of parking areas:
  // - M V Block (total 50: 35 2W + 15 4W, 4 EV bays)
  // - Admin Block (total 30: 18 2W + 12 4W, 4 EV bays)
  // - College Field 1 (total 80: 55 2W + 25 4W, 6 EV bays)
  // - Main Ground (total 120: 80 2W + 40 4W, 8 EV bays)
  final List<ParkingArea> _areas = [
    const ParkingArea(
      id: 'mv_block',
      name: 'M V Block',
      twoWheelerTotal: 35,
      twoWheelerOccupied: 14, // 21 free
      fourWheelerTotal: 15,
      fourWheelerOccupied: 8, // 7 free -> total 28 free (56%) Green
      evTotal: 4,
      evOccupied: 1, // 3 EV free
      evChargerSpec: 'Type 2 AC • 7.4 kW',
      evLocationNote: 'Bays E1–E4 near M V Block Porch',
      facultyReserved: 6,
      accessibleSlots: 2,
    ),
    const ParkingArea(
      id: 'admin_block',
      name: 'Admin Block',
      twoWheelerTotal: 18,
      twoWheelerOccupied: 14, // 4 free
      fourWheelerTotal: 12,
      fourWheelerOccupied: 10, // 2 free -> total 6 free (20%) Orange
      evTotal: 4,
      evOccupied: 2, // 2 EV free
      evChargerSpec: 'DC Fast • 30 kW',
      evLocationNote: 'VIP & Staff EV Bays E1–E4',
      facultyReserved: 10,
      accessibleSlots: 2,
    ),
    const ParkingArea(
      id: 'college_field_1',
      name: 'College Field 1',
      twoWheelerTotal: 55,
      twoWheelerOccupied: 51, // 4 free
      fourWheelerTotal: 25,
      fourWheelerOccupied: 24, // 1 free -> total 5 free (6.25%) Red
      evTotal: 6,
      evOccupied: 5, // 1 EV free
      evChargerSpec: 'AC Standard • 3.3 kW',
      evLocationNote: 'North Gate Shed E1–E6',
      facultyReserved: 4,
      accessibleSlots: 2,
    ),
    const ParkingArea(
      id: 'main_ground',
      name: 'Main Ground',
      twoWheelerTotal: 80,
      twoWheelerOccupied: 80, // 0 free
      fourWheelerTotal: 40,
      fourWheelerOccupied: 40, // 0 free -> total 0 free (0%) Full
      evTotal: 8,
      evOccupied: 8, // 0 EV free
      evChargerSpec: 'Type 2 AC • 11 kW',
      evLocationNote: 'Solar Canopy Bays E1–E8',
      facultyReserved: 8,
      accessibleSlots: 4,
    ),
  ];

  // --- Theme Management ---
  bool get isDarkMode => _isDarkMode;
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  // --- Live Timestamp & Auto-Refresh ---
  DateTime get lastUpdated => _lastUpdated;
  bool get isAutoRefreshEnabled => _isAutoRefreshEnabled;

  void toggleAutoRefresh() {
    _isAutoRefreshEnabled = !_isAutoRefreshEnabled;
    _autoRefreshTimer?.cancel();
    _autoRefreshTimer = null;

    if (_isAutoRefreshEnabled) {
      _autoRefreshTimer = Timer.periodic(
        const Duration(seconds: 5),
        (_) => simulateRandomRefresh(),
      );
    }
    notifyListeners();
  }

  // --- Parking Areas & Smart Recommendation ---
  List<ParkingArea> get areas => List.unmodifiable(_areas);

  /// Total free EV charging slots across all campus lots.
  int get totalEvFree => _areas.fold<int>(0, (sum, a) => sum + a.evFree);

  /// Total EV charging slots across all campus lots.
  int get totalEvSlots => _areas.fold<int>(0, (sum, a) => sum + a.evTotal);

  /// Returns the parking area with the highest number of free slots right now,
  /// or null if every area on campus is completely full.
  ParkingArea? get bestAvailableArea {
    ParkingArea? best;
    for (final area in _areas) {
      if (area.freeSlots <= 0) continue;
      if (best == null ||
          area.freeSlots > best.freeSlots ||
          (area.freeSlots == best.freeSlots &&
              area.freePercentage > best.freePercentage)) {
        best = area;
      }
    }
    return best;
  }

  ParkingArea? findById(String id) {
    try {
      return _areas.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }

  // --- Spot-Opened Watch & Alerts ---
  bool isWatchingArea(String id) => _watchedAreaIds.contains(id);

  List<String> get spotOpenedAlerts => List.unmodifiable(_spotOpenedAlerts);

  void toggleWatchArea(String id) {
    if (_watchedAreaIds.contains(id)) {
      _watchedAreaIds.remove(id);
    } else {
      _watchedAreaIds.add(id);
    }
    notifyListeners();
  }

  void clearSpotOpenedAlerts() {
    if (_spotOpenedAlerts.isNotEmpty) {
      _spotOpenedAlerts.clear();
    }
  }

  void _checkWatchedAlert(ParkingArea before, ParkingArea after) {
    if (!_watchedAreaIds.contains(after.id)) return;
    // Alert when a previously full/low lot gains free slots
    if (after.freeSlots > before.freeSlots && after.freeSlots > 0) {
      _watchedAreaIds.remove(after.id);
      _spotOpenedAlerts.add(
        'Spot opened in ${after.name}! ${after.freeSlots} free slot(s) now available.',
      );
    }
  }

  // --- Random Refresh Simulation ---
  /// Simulates random live parking activity on refresh:
  /// - Sometimes no changes occur at all.
  /// - Otherwise, random parking areas change by ±1, ±2, or ±5 occupied slots
  ///   across two-wheelers, four-wheelers, and EV charging bays.
  void simulateRandomRefresh() {
    _lastUpdated = DateTime.now();

    // ~25% chance the whole campus stays unchanged on this refresh
    if (_random.nextDouble() < 0.25) {
      notifyListeners();
      return;
    }

    var hasChanges = false;

    for (var i = 0; i < _areas.length; i++) {
      // ~50% chance each individual parking lot stays the same or changes
      if (_random.nextBool()) continue;

      final current = _areas[i];
      final delta = _possibleDeltas[_random.nextInt(_possibleDeltas.length)];

      var twoW = current.twoWheelerOccupied;
      var fourW = current.fourWheelerOccupied;
      var evOcc = current.evOccupied;

      // Apply delta step-by-step across two-wheelers and four-wheelers
      final steps = delta.abs();
      final isAdding = delta > 0;
      for (var s = 0; s < steps; s++) {
        final preferTwoW = _random.nextDouble() < 0.65;
        if (isAdding) {
          if (preferTwoW && twoW < current.twoWheelerTotal) {
            twoW++;
          } else if (fourW < current.fourWheelerTotal) {
            fourW++;
          } else if (twoW < current.twoWheelerTotal) {
            twoW++;
          }
        } else {
          if (preferTwoW && twoW > 0) {
            twoW--;
          } else if (fourW > 0) {
            fourW--;
          } else if (twoW > 0) {
            twoW--;
          }
        }
      }

      // Occasionally fluctuate EV charging bay occupancy by ±1
      if (_random.nextDouble() < 0.35 && current.evTotal > 0) {
        final evDelta = _random.nextBool() ? 1 : -1;
        evOcc = (evOcc + evDelta).clamp(0, current.evTotal);
      }

      final updated = current.copyWith(
        twoWheelerOccupied: twoW,
        fourWheelerOccupied: fourW,
        evOccupied: evOcc,
      );

      if (updated.occupiedSlots != current.occupiedSlots ||
          updated.evOccupied != current.evOccupied) {
        _areas[i] = updated;
        _checkWatchedAlert(current, updated);
        hasChanges = true;
      }
    }

    if (hasChanges || _isAutoRefreshEnabled) {
      notifyListeners();
    } else {
      notifyListeners();
    }
  }

  // --- Admin Controls (General + Vehicle-Specific + EV) ---
  void incrementOccupied(String id) {
    final index = _areas.indexWhere((a) => a.id == id);
    if (index == -1) return;

    final current = _areas[index];
    if (current.occupiedSlots >= current.totalSlots) return;

    ParkingArea updated;
    if (current.fourWheelerOccupied < current.fourWheelerTotal) {
      updated = current.copyWith(
        fourWheelerOccupied: current.fourWheelerOccupied + 1,
      );
    } else {
      updated = current.copyWith(
        twoWheelerOccupied: current.twoWheelerOccupied + 1,
      );
    }

    _areas[index] = updated;
    _lastUpdated = DateTime.now();
    notifyListeners();
  }

  void decrementOccupied(String id) {
    final index = _areas.indexWhere((a) => a.id == id);
    if (index == -1) return;

    final current = _areas[index];
    if (current.occupiedSlots <= 0) return;

    ParkingArea updated;
    if (current.fourWheelerOccupied > 0) {
      updated = current.copyWith(
        fourWheelerOccupied: current.fourWheelerOccupied - 1,
      );
    } else {
      updated = current.copyWith(
        twoWheelerOccupied: current.twoWheelerOccupied - 1,
      );
    }

    _areas[index] = updated;
    _lastUpdated = DateTime.now();
    _checkWatchedAlert(current, updated);
    notifyListeners();
  }

  void incrementTwoWheeler(String id) {
    final index = _areas.indexWhere((a) => a.id == id);
    if (index == -1) return;
    final current = _areas[index];
    if (current.twoWheelerOccupied < current.twoWheelerTotal) {
      _areas[index] =
          current.copyWith(twoWheelerOccupied: current.twoWheelerOccupied + 1);
      _lastUpdated = DateTime.now();
      notifyListeners();
    }
  }

  void decrementTwoWheeler(String id) {
    final index = _areas.indexWhere((a) => a.id == id);
    if (index == -1) return;
    final current = _areas[index];
    if (current.twoWheelerOccupied > 0) {
      final updated =
          current.copyWith(twoWheelerOccupied: current.twoWheelerOccupied - 1);
      _areas[index] = updated;
      _lastUpdated = DateTime.now();
      _checkWatchedAlert(current, updated);
      notifyListeners();
    }
  }

  void incrementFourWheeler(String id) {
    final index = _areas.indexWhere((a) => a.id == id);
    if (index == -1) return;
    final current = _areas[index];
    if (current.fourWheelerOccupied < current.fourWheelerTotal) {
      _areas[index] = current.copyWith(
          fourWheelerOccupied: current.fourWheelerOccupied + 1);
      _lastUpdated = DateTime.now();
      notifyListeners();
    }
  }

  void decrementFourWheeler(String id) {
    final index = _areas.indexWhere((a) => a.id == id);
    if (index == -1) return;
    final current = _areas[index];
    if (current.fourWheelerOccupied > 0) {
      final updated = current.copyWith(
          fourWheelerOccupied: current.fourWheelerOccupied - 1);
      _areas[index] = updated;
      _lastUpdated = DateTime.now();
      _checkWatchedAlert(current, updated);
      notifyListeners();
    }
  }

  void incrementEv(String id) {
    final index = _areas.indexWhere((a) => a.id == id);
    if (index == -1) return;
    final current = _areas[index];
    if (current.evOccupied < current.evTotal) {
      _areas[index] = current.copyWith(evOccupied: current.evOccupied + 1);
      _lastUpdated = DateTime.now();
      notifyListeners();
    }
  }

  void decrementEv(String id) {
    final index = _areas.indexWhere((a) => a.id == id);
    if (index == -1) return;
    final current = _areas[index];
    if (current.evOccupied > 0) {
      _areas[index] = current.copyWith(evOccupied: current.evOccupied - 1);
      _lastUpdated = DateTime.now();
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _autoRefreshTimer?.cancel();
    super.dispose();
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
