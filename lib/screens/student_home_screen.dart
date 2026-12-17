import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../models/parking_area.dart';
import '../services/parking_service.dart';
import '../widgets/parking_card.dart';
import 'admin_screen.dart';

enum ParkingFilter {
  all('All'),
  plenty('>30% Free'),
  evAvailable('EV Spots'),
  twoWheeler('2-Wheeler'),
  fourWheeler('4-Wheeler');

  final String label;
  const ParkingFilter(this.label);
}

enum ParkingSort {
  defaultOrder('Default'),
  mostFree('Most Free'),
  highestPercent('Highest %');

  final String label;
  const ParkingSort(this.label);
}

/// Student Home Screen displaying live campus parking availability,
/// vehicle splits, EV charging spots, search/filter/sort, and spot alerts.
class StudentHomeScreen extends StatefulWidget {
  const StudentHomeScreen({super.key});

  @override
  State<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  ParkingFilter _selectedFilter = ParkingFilter.all;
  ParkingSort _selectedSort = ParkingSort.defaultOrder;
  Timer? _clockTimer;

  @override
  void initState() {
    super.initState();
    // Refresh relative "Updated Xs ago" text every second
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _openAdminPinDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return const _AdminPinDialog();
      },
    );
  }

  Future<void> _handleRefresh(ParkingService service) async {
    await Future.delayed(const Duration(milliseconds: 350));
    service.simulateRandomRefresh();
  }

  String _formatLastUpdated(DateTime lastUpdated) {
    final seconds = DateTime.now().difference(lastUpdated).inSeconds;
    if (seconds < 2) return 'Updated just now';
    if (seconds < 60) return 'Updated ${seconds}s ago';
    final minutes = seconds ~/ 60;
    return 'Updated ${minutes}m ago';
  }

  List<ParkingArea> _applyFiltersAndSort(List<ParkingArea> areas) {
    final query = _searchQuery.trim().toLowerCase();

    var filtered = areas.where((area) {
      if (query.isNotEmpty && !area.name.toLowerCase().contains(query)) {
        return false;
      }
      switch (_selectedFilter) {
        case ParkingFilter.all:
          return true;
        case ParkingFilter.plenty:
          return area.badgeCategory == ParkingBadgeCategory.green;
        case ParkingFilter.evAvailable:
          return area.hasEvAvailable;
        case ParkingFilter.twoWheeler:
          return area.twoWheelerFree > 0;
        case ParkingFilter.fourWheeler:
          return area.fourWheelerFree > 0;
      }
    }).toList();

    switch (_selectedSort) {
      case ParkingSort.defaultOrder:
        break;
      case ParkingSort.mostFree:
        filtered.sort((a, b) => b.freeSlots.compareTo(a.freeSlots));
        break;
      case ParkingSort.highestPercent:
        filtered.sort((a, b) => b.freePercentage.compareTo(a.freePercentage));
        break;
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final service = ParkingProvider.of(context);
    final allAreas = service.areas;
    final displayedAreas = _applyFiltersAndSort(allAreas);
    final bestArea = service.bestAvailableArea;

    // Trigger in-app notification if any watched lot opened up
    if (service.spotOpenedAlerts.isNotEmpty) {
      final alerts = List<String>.from(service.spotOpenedAlerts);
      service.clearSpotOpenedAlerts();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        for (final msg in alerts) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                behavior: SnackBarBehavior.floating,
                backgroundColor: const Color(0xFF2E7D32),
                duration: const Duration(seconds: 4),
                content: Row(
                  children: [
                    const Icon(Icons.notifications_active_rounded,
                        color: Colors.white),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        msg,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
        }
      });
    }

    final totalSlots =
        allAreas.fold<int>(0, (sum, area) => sum + area.totalSlots);
    final totalFree =
        allAreas.fold<int>(0, (sum, area) => sum + area.freeSlots);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Smart Parking – SSIT',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: Icon(
              service.isDarkMode
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
            tooltip:
                service.isDarkMode ? 'Switch to Light Mode' : 'Switch to Dark Mode',
            onPressed: () => service.toggleTheme(),
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh Parking Status',
            onPressed: () => service.simulateRandomRefresh(),
          ),
          IconButton(
            icon: const Icon(Icons.admin_panel_settings_rounded),
            tooltip: 'Admin Settings',
            onPressed: () => _openAdminPinDialog(context),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => _handleRefresh(service),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.only(top: 8, bottom: 80),
            children: [
              // Campus Overview Header Banner + EV summary
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      theme.colorScheme.primaryContainer,
                      theme.colorScheme.surfaceContainerHighest,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.directions_car_rounded,
                            color: theme.colorScheme.onPrimary,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'SSIT Campus Parking',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '$totalFree free slots across all $totalSlots spots • ${service.totalEvFree}/${service.totalEvSlots} EV free',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // 3. Last Updated Timestamp + Live Auto-Refresh Toggle
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              service.isAutoRefreshEnabled
                                  ? Icons.sensors_rounded
                                  : Icons.schedule_rounded,
                              size: 15,
                              color: service.isAutoRefreshEnabled
                                  ? const Color(0xFF2E7D32)
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _formatLastUpdated(service.lastUpdated),
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Live (5s)',
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: service.isAutoRefreshEnabled
                                    ? const Color(0xFF2E7D32)
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(width: 6),
                            SizedBox(
                              height: 28,
                              child: Switch.adaptive(
                                value: service.isAutoRefreshEnabled,
                                onChanged: (_) => service.toggleAutoRefresh(),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // 2. "Best Lot Right Now" Smart Recommendation Banner
              if (bestArea != null)
                Container(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2E7D32).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFF2E7D32).withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.auto_awesome_rounded,
                        color: Color(0xFF2E7D32),
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Best Lot Now: ${bestArea.name} (${bestArea.freeSlots} spots free • ${bestArea.evFree} EV)',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: theme.brightness == Brightness.dark
                                ? const Color(0xFF81C784)
                                : const Color(0xFF1B5E20),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // 4. Search Bar
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _searchQuery = value),
                  decoration: InputDecoration(
                    hintText: 'Search parking block (e.g. M V Block)...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    isDense: true,
                    filled: true,
                    fillColor: theme.colorScheme.surfaceContainerHighest
                        .withValues(alpha: 0.45),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),

              // 4. Filter Chips + Sort Selector
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(
                  children: [
                    ...ParkingFilter.values.map((filter) {
                      final isSelected = _selectedFilter == filter;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(filter.label),
                          selected: isSelected,
                          onSelected: (_) {
                            setState(() => _selectedFilter = filter);
                          },
                        ),
                      );
                    }),
                    PopupMenuButton<ParkingSort>(
                      initialValue: _selectedSort,
                      onSelected: (sort) =>
                          setState(() => _selectedSort = sort),
                      itemBuilder: (context) => ParkingSort.values
                          .map(
                            (sort) => PopupMenuItem(
                              value: sort,
                              child: Text('Sort: ${sort.label}'),
                            ),
                          )
                          .toList(),
                      child: Chip(
                        avatar: const Icon(Icons.sort_rounded, size: 16),
                        label: Text('Sort: ${_selectedSort.label}'),
                      ),
                    ),
                  ],
                ),
              ),

              // Legend for color badges
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: const [
                    _LegendItem(color: Color(0xFF2E7D32), label: '> 30% Free'),
                    _LegendItem(color: Color(0xFFEF6C00), label: '10–30% Free'),
                    _LegendItem(color: Color(0xFFC62828), label: '< 10% / Full'),
                  ],
                ),
              ),
              const SizedBox(height: 4),

              // Parking Area Cards (or empty state if search/filter has no matches)
              if (displayedAreas.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(32),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.search_off_rounded,
                          size: 48,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'No matching parking lots found',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _searchQuery = '';
                              _selectedFilter = ParkingFilter.all;
                            });
                          },
                          child: const Text('Reset Filters'),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...displayedAreas.map(
                  (area) => ParkingCard(
                    area: area,
                    isBestPick: bestArea != null && bestArea.id == area.id,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small legend indicator
class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}

/// Dialog requesting 4-digit PIN (1234) before entering AdminScreen.
class _AdminPinDialog extends StatefulWidget {
  const _AdminPinDialog();

  @override
  State<_AdminPinDialog> createState() => _AdminPinDialogState();
}

class _AdminPinDialogState extends State<_AdminPinDialog> {
  final TextEditingController _pinController = TextEditingController();
  String? _errorMessage;

  void _verifyPin() {
    final enteredPin = _pinController.text.trim();
    if (enteredPin == '1234') {
      Navigator.pop(context); // Close dialog
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const AdminScreen(),
        ),
      );
    } else {
      setState(() {
        _errorMessage = 'Incorrect PIN. Please enter 1234.';
      });
    }
  }

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          Icon(Icons.lock_rounded, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          const Text('Admin Access'),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Enter the 4-digit administrator PIN to manage parking capacity.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _pinController,
            autofocus: true,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: 4,
            decoration: InputDecoration(
              labelText: '4-Digit PIN',
              hintText: '1234',
              errorText: _errorMessage,
              border: const OutlineInputBorder(),
              prefixIcon: const Icon(Icons.password_rounded),
            ),
            onSubmitted: (_) => _verifyPin(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _verifyPin,
          child: const Text('Unlock'),
        ),
      ],
    );
  }
}
