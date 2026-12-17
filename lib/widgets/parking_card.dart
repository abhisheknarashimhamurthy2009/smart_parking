import 'package:material_ui/material_ui.dart';
import '../models/parking_area.dart';
import '../services/parking_service.dart';

/// Card widget displayed on the Student Home Screen for each parking area.
/// Includes 2W/4W split, EV charging spots, reserved indicators, Notify Me alert,
/// and a detailed EV & capacity bottom sheet on tap.
class ParkingCard extends StatelessWidget {
  final ParkingArea area;
  final bool isBestPick;

  const ParkingCard({
    super.key,
    required this.area,
    this.isBestPick = false,
  });

  void _showDetailsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => _ParkingDetailsSheet(areaId: area.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final service = ParkingProvider.of(context);
    final badgeColor = area.badgeColor;
    final isWatching = service.isWatchingArea(area.id);
    final showNotifyOption =
        area.isFull || area.freePercentage < 10.0 || isWatching;

    final evColor = area.hasEvAvailable
        ? const Color(0xFF00796B)
        : const Color(0xFFC62828);

    return Card(
      elevation: isBestPick ? 2 : 1,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isBestPick
              ? theme.colorScheme.primary.withValues(alpha: 0.7)
              : theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
          width: isBestPick ? 1.6 : 1.0,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _showDetailsSheet(context),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Row: Area Name + Best Pick + Color Badge
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.local_parking_rounded,
                            color: theme.colorScheme.onPrimaryContainer,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                area.name,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (isBestPick)
                                Text(
                                  'Best Available Now',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildBadge(context, badgeColor),
                ],
              ),
              const SizedBox(height: 14),

              // "X free of Y" text display
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: Text(
                      '${area.freeSlots} free of ${area.totalSlots}',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: area.isFull
                            ? badgeColor
                            : theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${area.occupiedSlots} occupied',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Overall Progress bar
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: area.freeFraction,
                  minHeight: 10,
                  backgroundColor: badgeColor.withValues(alpha: 0.15),
                  valueColor: AlwaysStoppedAnimation<Color>(badgeColor),
                ),
              ),
              const SizedBox(height: 6),

              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '${area.freePercentage.toStringAsFixed(0)}% available',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: badgeColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // 1. Two-Wheeler vs Four-Wheeler Split Row
              Row(
                children: [
                  Expanded(
                    child: _VehicleSplitPill(
                      icon: Icons.two_wheeler_rounded,
                      label: '2-Wheeler',
                      value:
                          '${area.twoWheelerFree}/${area.twoWheelerTotal} free',
                      isZero: area.twoWheelerFree == 0,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _VehicleSplitPill(
                      icon: Icons.directions_car_rounded,
                      label: '4-Wheeler',
                      value:
                          '${area.fourWheelerFree}/${area.fourWheelerTotal} free',
                      isZero: area.fourWheelerFree == 0,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // 10. EV Spots & Reserved Indicators + 9. Notify Me button
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  // EV Charging indicator
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: evColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: evColor.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.ev_station_rounded,
                          size: 15,
                          color: evColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          area.hasEvAvailable
                              ? 'EV ${area.evFree}/${area.evTotal} free'
                              : 'EV Full (0/${area.evTotal})',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: evColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Faculty Reserved indicator
                  _MiniInfoChip(
                    icon: Icons.school_rounded,
                    label: '${area.facultyReserved} Staff',
                  ),

                  // Accessible slots indicator
                  _MiniInfoChip(
                    icon: Icons.accessible_rounded,
                    label: '${area.accessibleSlots}',
                  ),

                  // Notify Me button when Full / Critical (<10%) or already watching
                  if (showNotifyOption)
                    ActionChip(
                      avatar: Icon(
                        isWatching
                            ? Icons.notifications_active_rounded
                            : Icons.notifications_none_rounded,
                        size: 16,
                        color: isWatching
                            ? theme.colorScheme.onPrimary
                            : theme.colorScheme.primary,
                      ),
                      label: Text(
                        isWatching ? 'Alert Set' : 'Notify Me',
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: isWatching
                              ? theme.colorScheme.onPrimary
                              : theme.colorScheme.primary,
                        ),
                      ),
                      backgroundColor: isWatching
                          ? theme.colorScheme.primary
                          : theme.colorScheme.primaryContainer
                              .withValues(alpha: 0.45),
                      side: BorderSide(
                        color: theme.colorScheme.primary.withValues(alpha: 0.4),
                      ),
                      onPressed: () {
                        service.toggleWatchArea(area.id);
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              duration: const Duration(seconds: 2),
                              content: Text(
                                isWatching
                                    ? 'Removed alert for ${area.name}'
                                    : 'You will be alerted when a spot opens in ${area.name}!',
                              ),
                            ),
                          );
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds the required color status badge:
  /// - Green (> 30% free)
  /// - Orange (10–30% free)
  /// - Red (under 10% free or "Full")
  Widget _buildBadge(BuildContext context, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withValues(alpha: 0.5),
          width: 1.2,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            area.badgeLabel,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _VehicleSplitPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isZero;

  const _VehicleSplitPill({
    required this.icon,
    required this.label,
    required this.value,
    required this.isZero,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accentColor = isZero
        ? const Color(0xFFC62828)
        : theme.colorScheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontSize: 10,
                  ),
                ),
                Text(
                  value,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: accentColor,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniInfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MiniInfoChip({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Detailed bottom sheet showing EV charging bay specs, vehicle breakdown, and reserved info.
class _ParkingDetailsSheet extends StatelessWidget {
  final String areaId;

  const _ParkingDetailsSheet({required this.areaId});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final service = ParkingProvider.of(context);
    final area = service.findById(areaId);

    if (area == null) return const SizedBox.shrink();

    final evColor = area.hasEvAvailable
        ? const Color(0xFF00796B)
        : const Color(0xFFC62828);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.local_parking_rounded,
                    color: theme.colorScheme.primary, size: 28),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    area.name,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Chip(
                  label: Text(
                    area.badgeLabel,
                    style: TextStyle(
                      color: area.badgeColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  backgroundColor: area.badgeColor.withValues(alpha: 0.12),
                  side: BorderSide.none,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Detailed EV Charging Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: evColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: evColor.withValues(alpha: 0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.ev_station_rounded, color: evColor, size: 22),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'EV Charging Stations',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: evColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${area.evFree} of ${area.evTotal} Free',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: evColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: area.evFreeFraction,
                      minHeight: 8,
                      backgroundColor: evColor.withValues(alpha: 0.15),
                      valueColor: AlwaysStoppedAnimation<Color>(evColor),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(Icons.bolt_rounded,
                          size: 16, color: theme.colorScheme.onSurfaceVariant),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Charger: ${area.evChargerSpec}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined,
                          size: 16, color: theme.colorScheme.onSurfaceVariant),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Location: ${area.evLocationNote}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Vehicle Type Breakdown
            Text(
              'Capacity Breakdown',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            _DetailRow(
              icon: Icons.two_wheeler_rounded,
              title: 'Two-Wheeler Slots',
              trailing:
                  '${area.twoWheelerFree} free / ${area.twoWheelerTotal} total',
            ),
            _DetailRow(
              icon: Icons.directions_car_rounded,
              title: 'Four-Wheeler Slots',
              trailing:
                  '${area.fourWheelerFree} free / ${area.fourWheelerTotal} total',
            ),
            _DetailRow(
              icon: Icons.school_rounded,
              title: 'Faculty / Staff Reserved',
              trailing: '${area.facultyReserved} spots',
            ),
            _DetailRow(
              icon: Icons.accessible_rounded,
              title: 'Accessible / Priority Spots',
              trailing: '${area.accessibleSlots} spots',
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String trailing;

  const _DetailRow({
    required this.icon,
    required this.title,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(title, style: theme.textTheme.bodyMedium),
          ),
          Text(
            trailing,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
