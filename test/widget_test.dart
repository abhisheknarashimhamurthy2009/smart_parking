import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_parking/main.dart';
import 'package:smart_parking/services/parking_service.dart';

void main() {
  testWidgets('Smart Parking – SSIT initial screen loads all features',
      (WidgetTester tester) async {
    // Set a tall viewport size so all list cards are built and visible
    tester.view.physicalSize = const Size(1080, 3600);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SmartParkingApp());
    await tester.pumpAndSettle();

    // Verify app bar title and best-lot recommendation
    expect(find.text('Smart Parking – SSIT'), findsOneWidget);
    expect(find.textContaining('Best Lot Now: M V Block'), findsOneWidget);

    // Verify all four parking areas are displayed
    expect(find.text('M V Block'), findsOneWidget);
    expect(find.text('Admin Block'), findsOneWidget);
    expect(find.text('College Field 1'), findsOneWidget);
    expect(find.text('Main Ground'), findsOneWidget);

    // Verify "X free of Y" format appears
    expect(find.textContaining('free of 50'), findsOneWidget);
    expect(find.textContaining('free of 30'), findsOneWidget);
    expect(find.textContaining('free of 80'), findsOneWidget);
    expect(find.textContaining('free of 120'), findsOneWidget);

    // Verify EV & Full indicators
    expect(find.text('EV 3/4 free'), findsOneWidget);
    expect(find.text('Full'), findsOneWidget);
  });

  testWidgets('Admin PIN verification, slot change, and Notify Me alert',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 3600);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SmartParkingApp());
    await tester.pumpAndSettle();

    // Set Notify Me alert on Full lot (Main Ground)
    final notifyChips = find.text('Notify Me');
    expect(notifyChips, findsWidgets);
    await tester.tap(notifyChips.last);
    await tester.pumpAndSettle();
    expect(find.text('Alert Set'), findsOneWidget);

    // Tap Admin settings icon
    final adminButton = find.byIcon(Icons.admin_panel_settings_rounded);
    expect(adminButton, findsOneWidget);
    await tester.tap(adminButton);
    await tester.pumpAndSettle();

    // Verify PIN dialog is shown
    expect(find.text('Admin Access'), findsOneWidget);

    // Enter incorrect PIN
    await tester.enterText(find.byType(TextField).last, '0000');
    await tester.tap(find.text('Unlock'));
    await tester.pumpAndSettle();
    expect(find.text('Incorrect PIN. Please enter 1234.'), findsOneWidget);

    // Enter correct PIN (1234)
    await tester.enterText(find.byType(TextField).last, '1234');
    await tester.tap(find.text('Unlock'));
    await tester.pumpAndSettle();

    // Verify navigated to Admin Screen
    expect(find.text('Admin – Manage Parking'), findsOneWidget);

    // M V Block has 50 slots, initially 22 occupied -> 28 free
    expect(find.text('22 / 50'), findsOneWidget);

    // Tap '+' on the first area (M V Block)
    final plusButtons = find.byIcon(Icons.add_rounded);
    await tester.tap(plusButtons.first);
    await tester.pumpAndSettle();
    expect(find.text('23 / 50'), findsOneWidget);

    // Tap '−' on the last area (Main Ground, which is watched) to free 1 spot
    final minusButtons = find.byIcon(Icons.remove_rounded);
    await tester.tap(minusButtons.last);
    await tester.pumpAndSettle();

    // Navigate back to Student Screen
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    // Student screen updates instantly & triggers Spot Opened notification
    expect(find.text('27 free of 50'), findsOneWidget);
    expect(find.text('1 free of 120'), findsOneWidget);
    expect(
      find.text('Spot opened in Main Ground! 1 free slot(s) now available.'),
      findsOneWidget,
    );
  });

  testWidgets('Theme toggle, search, and EV details sheet work properly',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 3600);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SmartParkingApp());
    await tester.pumpAndSettle();

    // Toggle Dark Mode
    await tester.tap(find.byIcon(Icons.dark_mode_rounded));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.light_mode_rounded), findsOneWidget);

    // Tap M V Block card to open EV & Capacity Details bottom sheet
    await tester.tap(find.text('M V Block'));
    await tester.pumpAndSettle();
    expect(find.text('EV Charging Stations'), findsOneWidget);
    expect(find.textContaining('Type 2 AC • 7.4 kW'), findsOneWidget);

    // Close bottom sheet
    Navigator.of(tester.element(find.text('EV Charging Stations'))).pop();
    await tester.pumpAndSettle();

    // Search for Admin Block
    await tester.enterText(find.byType(TextField), 'Admin');
    await tester.pumpAndSettle();
    expect(find.text('Admin Block'), findsOneWidget);
    expect(find.text('M V Block'), findsNothing);
  });

  test('Random refresh modifies random areas by ±1, ±2, ±5 within bounds',
      () {
    final service = ParkingService(random: Random(42));
    final initialOccupied = service.areas.map((a) => a.occupiedSlots).toList();

    var observedChange = false;
    var observedUnchangedRefresh = false;

    for (var step = 0; step < 30; step++) {
      final before = service.areas.map((a) => a.occupiedSlots).toList();
      service.simulateRandomRefresh();
      final after = service.areas.map((a) => a.occupiedSlots).toList();

      var stepChanged = false;
      for (var i = 0; i < service.areas.length; i++) {
        final area = service.areas[i];
        expect(area.occupiedSlots, inInclusiveRange(0, area.totalSlots));
        expect(area.twoWheelerOccupied,
            inInclusiveRange(0, area.twoWheelerTotal));
        expect(area.fourWheelerOccupied,
            inInclusiveRange(0, area.fourWheelerTotal));
        expect(area.evOccupied, inInclusiveRange(0, area.evTotal));

        final diff = (after[i] - before[i]).abs();
        expect(
          [0, 1, 2, 5].contains(diff) ||
              after[i] == 0 ||
              after[i] == area.totalSlots,
          isTrue,
        );
        if (diff > 0) stepChanged = true;
      }

      if (stepChanged) {
        observedChange = true;
      } else {
        observedUnchangedRefresh = true;
      }
    }

    expect(observedChange, isTrue);
    expect(observedUnchangedRefresh, isTrue);
    expect(
      service.areas.map((a) => a.occupiedSlots).toList(),
      isNot(equals(initialOccupied)),
    );
  });
}
