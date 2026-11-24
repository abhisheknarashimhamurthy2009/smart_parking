import 'package:material_ui/material_ui.dart';

enum ParkingBadgeCategory {
  green,
  orange,
  red,
}

class ParkingArea {
  final String id;
  final String name;
  final int totalSlots;
  final int occupiedSlots;

  const ParkingArea({
    required this.id,
    required this.name,
    required this.totalSlots,
    required this.occupiedSlots,
  });

  /// Number of free parking slots (cannot be negative or exceed totalSlots).
  int get freeSlots => (totalSlots - occupiedSlots).clamp(0, totalSlots);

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
    int? totalSlots,
    int? occupiedSlots,
  }) {
    return ParkingArea(
      id: id ?? this.id,
      name: name ?? this.name,
      totalSlots: totalSlots ?? this.totalSlots,
      occupiedSlots: occupiedSlots ?? this.occupiedSlots,
    );
  }

  /// Map representation to allow seamless migration to Cloud Firestore.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'totalSlots': totalSlots,
      'occupiedSlots': occupiedSlots,
    };
  }

  /// Construct ParkingArea from Map (for Firestore doc snapshots).
  factory ParkingArea.fromMap(Map<String, dynamic> map, [String? docId]) {
    return ParkingArea(
      id: docId ?? (map['id'] as String? ?? ''),
      name: map['name'] as String? ?? '',
      totalSlots: (map['totalSlots'] as num?)?.toInt() ?? 0,
      occupiedSlots: (map['occupiedSlots'] as num?)?.toInt() ?? 0,
    );
  }
}
