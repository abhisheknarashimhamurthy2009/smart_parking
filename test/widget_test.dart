import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_parking/main.dart';

void main() {
  testWidgets('Smart Parking – SSIT initial screen loads correctly',
      (WidgetTester tester) async {
    // Set a phone/tablet viewport size so all list cards are visible
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SmartParkingApp());
    await tester.pumpAndSettle();

    // Verify app bar title
    expect(find.text('Smart Parking – SSIT'), findsOneWidget);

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

    // Verify Full badge is present for full parking area
    expect(find.text('Full'), findsOneWidget);
  });

  testWidgets('Admin PIN verification and slot increment/decrement',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SmartParkingApp());
    await tester.pumpAndSettle();

    // Tap Admin settings icon
    final adminButton = find.byIcon(Icons.admin_panel_settings_rounded);
    expect(adminButton, findsOneWidget);
    await tester.tap(adminButton);
    await tester.pumpAndSettle();

    // Verify PIN dialog is shown
    expect(find.text('Admin Access'), findsOneWidget);

    // Enter incorrect PIN
    await tester.enterText(find.byType(TextField), '0000');
    await tester.tap(find.text('Unlock'));
    await tester.pumpAndSettle();
    expect(find.text('Incorrect PIN. Please enter 1234.'), findsOneWidget);

    // Enter correct PIN (1234)
    await tester.enterText(find.byType(TextField), '1234');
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

    // Now occupied should be 23 / 50
    expect(find.text('23 / 50'), findsOneWidget);

    // Navigate back to Student Screen
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    // Student screen must update instantly: 50 - 23 = 27 free of 50
    expect(find.text('27 free of 50'), findsOneWidget);
  });
}
