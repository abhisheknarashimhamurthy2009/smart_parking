import 'package:material_ui/material_ui.dart';

enum ParkingBadgeCategory {
  green,
  orange,
  red,
}

class ParkingArea {
  final String id;
  final String name;

  // Two-wheeler & Four-wheeler split capacities
  final int twoWheelerTotal;
  final int twoWheelerOccupied;
  final int fourWheelerTotal;
  final int fourWheelerOccupied;

  // EV Charging bays & detailed specs
  final int evTotal;
  final int evOccupied;
  final String evChargerSpec;
  final String evLocationNote;

  // Reserved slot indicators
  final int facultyReserved;
  final int accessibleSlots;

  const ParkingArea({
    required this.id,
    required this.name,
    required this.twoWheelerTotal,
    required this.twoWheelerOccupied,
    required this.fourWheelerTotal,
    required this.fourWheelerOccupied,
    required this.evTotal,
    required this.evOccupied,
    required this.evChargerSpec,
    required this.evLocationNote,
    required this.facultyReserved,
    required this.accessibleSlots,
  });

  /// Total capacity across two-wheelers and four-wheelers.
  int get totalSlots => twoWheelerTotal + fourWheelerTotal;

  /// Total occupied slots across two-wheelers and four-wheelers.
  int get occupiedSlots => twoWheelerOccupied + fourWheelerOccupied;

  /// Number of free parking slots (cannot be negative or exceed totalSlots).
  int get freeSlots => (totalSlots - occupiedSlots).clamp(0, totalSlots);

  /// Free two-wheeler slots.
  int get twoWheelerFree =>
      (twoWheelerTotal - twoWheelerOccupied).clamp(0, twoWheelerTotal);

  /// Free four-wheeler slots.
  int get fourWheelerFree =>
      (fourWheelerTotal - fourWheelerOccupied).clamp(0, fourWheelerTotal);

  /// Free EV charging spots.
  int get evFree => (evTotal - evOccupied).clamp(0, evTotal);

  /// Whether at least one EV spot is available.
  bool get hasEvAvailable => evFree > 0;

  /// EV charging bay availability fraction (0.0 to 1.0).
  double get evFreeFraction =>
      evTotal > 0 ? (evFree / evTotal).clamp(0.0, 1.0) : 0.0;

  /// Free slots ratio between 0.0 and 1.0.
  double get freeFraction =>
      totalSlots > 0 ? (freeSlots / totalSlots).clamp(0.0, 1.0) : 0.0;

  /// Free slots percentage (0.0 to 100.0).
  double get freePercentage => freeFraction * 100.0;

  /// Occupied slots ratio between 0.0 and 1.0.
  double get occupancyFraction =>
      totalSlots > 0 ? (occupiedSlots / totalSlots).clamp(0.0, 1.0) : 0.0;

  /// Whether all parking slots are occupied.
  bool get isFull => freeSlots <= 0;

  /// Color badge category according to requirements:
  /// - Green if more than 30% free (> 30%)
  /// - Orange if 10–30% free (>= 10% and <= 30%)
  /// - Red if under 10% (< 10%) or "Full" (0 free)
  ParkingBadgeCategory get badgeCategory {
    if (isFull || freePercentage < 10.0) {
      return ParkingBadgeCategory.red;
    } else if (freePercentage <= 30.0) {
      return ParkingBadgeCategory.orange;
    } else {
      return ParkingBadgeCategory.green;
    }
  }

  /// Badge label text
  String get badgeLabel {
    if (isFull) {
      return 'Full';
    } else if (freePercentage < 10.0) {
      return '< 10% Free';
    } else if (freePercentage <= 30.0) {
      return '10–30% Free';
    } else {
      return '> 30% Free';
    }
  }

  /// Badge background and accent color
  Color get badgeColor {
    switch (badgeCategory) {
      case ParkingBadgeCategory.green:
        return const Color(0xFF2E7D32); // Material Green 800
      case ParkingBadgeCategory.orange:
        return const Color(0xFFEF6C00); // Material Orange 800
      case ParkingBadgeCategory.red:
        return const Color(0xFFC62828); // Material Red 800
    }
  }

  ParkingArea copyWith({
    String? id,
    String? name,
    int? twoWheelerTotal,
    int? twoWheelerOccupied,
    int? fourWheelerTotal,
    int? fourWheelerOccupied,
    int? evTotal,
    int? evOccupied,
    String? evChargerSpec,
    String? evLocationNote,
    int? facultyReserved,
    int? accessibleSlots,
  }) {
    return ParkingArea(
      id: id ?? this.id,
      name: name ?? this.name,
      twoWheelerTotal: twoWheelerTotal ?? this.twoWheelerTotal,
      twoWheelerOccupied: twoWheelerOccupied ?? this.twoWheelerOccupied,
      fourWheelerTotal: fourWheelerTotal ?? this.fourWheelerTotal,
      fourWheelerOccupied: fourWheelerOccupied ?? this.fourWheelerOccupied,
      evTotal: evTotal ?? this.evTotal,
      evOccupied: evOccupied ?? this.evOccupied,
      evChargerSpec: evChargerSpec ?? this.evChargerSpec,
      evLocationNote: evLocationNote ?? this.evLocationNote,
      facultyReserved: facultyReserved ?? this.facultyReserved,
      accessibleSlots: accessibleSlots ?? this.accessibleSlots,
    );
  }

  /// Map representation to allow seamless migration to Cloud Firestore.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'twoWheelerTotal': twoWheelerTotal,
      'twoWheelerOccupied': twoWheelerOccupied,
      'fourWheelerTotal': fourWheelerTotal,
      'fourWheelerOccupied': fourWheelerOccupied,
      'evTotal': evTotal,
      'evOccupied': evOccupied,
      'evChargerSpec': evChargerSpec,
      'evLocationNote': evLocationNote,
      'facultyReserved': facultyReserved,
      'accessibleSlots': accessibleSlots,
      'totalSlots': totalSlots,
      'occupiedSlots': occupiedSlots,
    };
  }

  /// Construct ParkingArea from Map (for Firestore doc snapshots).
  factory ParkingArea.fromMap(Map<String, dynamic> map, [String? docId]) {
    return ParkingArea(
      id: docId ?? (map['id'] as String? ?? ''),
      name: map['name'] as String? ?? '',
      twoWheelerTotal: (map['twoWheelerTotal'] as num?)?.toInt() ?? 0,
      twoWheelerOccupied: (map['twoWheelerOccupied'] as num?)?.toInt() ?? 0,
      fourWheelerTotal: (map['fourWheelerTotal'] as num?)?.toInt() ?? 0,
      fourWheelerOccupied: (map['fourWheelerOccupied'] as num?)?.toInt() ?? 0,
      evTotal: (map['evTotal'] as num?)?.toInt() ?? 0,
      evOccupied: (map['evOccupied'] as num?)?.toInt() ?? 0,
      evChargerSpec: map['evChargerSpec'] as String? ?? 'Standard AC',
      evLocationNote: map['evLocationNote'] as String? ?? 'Near Block Entrance',
      facultyReserved: (map['facultyReserved'] as num?)?.toInt() ?? 0,
      accessibleSlots: (map['accessibleSlots'] as num?)?.toInt() ?? 0,
    );
  }
}
