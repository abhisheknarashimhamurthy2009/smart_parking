import 'package:material_ui/material_ui.dart';
import '../models/parking_area.dart';
import '../services/parking_service.dart';

/// Admin Screen to adjust total, 2-wheeler, 4-wheeler, and EV occupied slots with instant updates.
class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final service = ParkingProvider.of(context);
    final areas = service.areas;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin – Manage Parking'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: const EdgeInsets.only(top: 8, bottom: 80),
          children: [
            // Informational Banner
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color:
                    theme.colorScheme.secondaryContainer.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: theme.colorScheme.secondary.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: theme.colorScheme.onSecondaryContainer,
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Adjust total, 2-Wheeler, 4-Wheeler, or EV Charging occupancy. Changes reflect live on Student screens and trigger any active spot alerts.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSecondaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Parking Area List for Admin Controls
            ...areas.map((area) => _AdminAreaCard(area: area, service: service)),
          ],
        ),
      ),
    );
  }
}

class _AdminAreaCard extends StatelessWidget {
  final ParkingArea area;
  final ParkingService service;

  const _AdminAreaCard({
    required this.area,
    required this.service,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final badgeColor = area.badgeColor;

    final canDecrement = area.occupiedSlots > 0;
    final canIncrement = area.occupiedSlots < area.totalSlots;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Area Name and Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    area.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    area.badgeLabel,
                    style: TextStyle(
                      color: badgeColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Total: ${area.totalSlots} | Free: ${area.freeSlots} | EV Free: ${area.evFree}/${area.evTotal}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const Divider(height: 20),

            // Overall Slot Adjustment Controls
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Occupied Slots',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      '${area.occupiedSlots} / ${area.totalSlots}',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),

                // Decrement (-) and Increment (+) Buttons
                Row(
                  children: [
                    IconButton.filledTonal(
                      tooltip: 'Decrease occupied slots',
                      icon: const Icon(Icons.remove_rounded),
                      onPressed: canDecrement
                          ? () => service.decrementOccupied(area.id)
                          : null,
                    ),
                    const SizedBox(width: 10),
                    Container(
                      constraints: const BoxConstraints(minWidth: 44),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${area.occupiedSlots}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    IconButton.filled(
                      tooltip: 'Increase occupied slots',
                      icon: const Icon(Icons.add_rounded),
                      onPressed: canIncrement
                          ? () => service.incrementOccupied(area.id)
                          : null,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Granular Category Controls: 2-Wheeler, 4-Wheeler, EV Charging
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest
                    .withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  _CategoryStepperRow(
                    icon: Icons.two_wheeler_rounded,
                    label: '2-Wheeler Occupied',
                    occupied: area.twoWheelerOccupied,
                    total: area.twoWheelerTotal,
                    onDecrement: area.twoWheelerOccupied > 0
                        ? () => service.decrementTwoWheeler(area.id)
                        : null,
                    onIncrement: area.twoWheelerOccupied < area.twoWheelerTotal
                        ? () => service.incrementTwoWheeler(area.id)
                        : null,
                  ),
                  const Divider(height: 8),
                  _CategoryStepperRow(
                    icon: Icons.directions_car_rounded,
                    label: '4-Wheeler Occupied',
                    occupied: area.fourWheelerOccupied,
                    total: area.fourWheelerTotal,
                    onDecrement: area.fourWheelerOccupied > 0
                        ? () => service.decrementFourWheeler(area.id)
                        : null,
                    onIncrement:
                        area.fourWheelerOccupied < area.fourWheelerTotal
                            ? () => service.incrementFourWheeler(area.id)
                            : null,
                  ),
                  const Divider(height: 8),
                  _CategoryStepperRow(
                    icon: Icons.ev_station_rounded,
                    label: 'EV Bays Occupied',
                    occupied: area.evOccupied,
                    total: area.evTotal,
                    accentColor: const Color(0xFF00796B),
                    onDecrement: area.evOccupied > 0
                        ? () => service.decrementEv(area.id)
                        : null,
                    onIncrement: area.evOccupied < area.evTotal
                        ? () => service.incrementEv(area.id)
                        : null,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryStepperRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final int occupied;
  final int total;
  final Color? accentColor;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;

  const _CategoryStepperRow({
    required this.icon,
    required this.label,
    required this.occupied,
    required this.total,
    this.accentColor,
    required this.onDecrement,
    required this.onIncrement,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iconColor = accentColor ?? theme.colorScheme.primary;

    return Row(
      children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            '$label ($occupied/$total)',
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.remove_circle_outline_rounded, size: 22),
          onPressed: onDecrement,
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.add_circle_outline_rounded, size: 22),
          onPressed: onIncrement,
        ),
      ],
    );
  }
}
