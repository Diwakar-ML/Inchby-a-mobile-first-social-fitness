import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inchby/main.dart';
import 'package:inchby/screens/crew_screen.dart';
import 'package:inchby/screens/fuel_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('zero-login launch -> Today -> Move -> Crew -> Fuel with zero overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: InchbyApp()));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    // QuickStartOverlay opens directly with zero login wall
    expect(find.text('Skip to Demo'), findsOneWidget);
    expect(find.text('Build My 10-Min Plan'), findsOneWidget);

    // Advance straight into TodayScreen
    await tester.tap(find.text('Skip to Demo'));
    await tester.pumpAndSettle();

    expect(find.text('One small step today'), findsOneWidget);
    expect(find.text('Friends'), findsOneWidget);
    expect(find.text('Start'), findsOneWidget);
    expect(find.text('Not today'), findsOneWidget);

    // Navigate to MoveScreen & tap +1 Rep
    await tester.tap(find.text('Move'));
    await tester.pumpAndSettle();
    expect(find.text('Finish Session'), findsOneWidget);
    expect(find.text('TAP +1 REP'), findsOneWidget);
    await tester.tap(find.text('TAP +1 REP'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('+4 m'), findsWidgets);

    // Navigate to CrewScreen
    await tester.tap(find.text('Crew'));
    await tester.pumpAndSettle();
    expect(find.text('Sunrise Ridge'), findsOneWidget);
    expect(find.text('CAP'), findsOneWidget);
    final crewScrollable = find.descendant(
      of: find.byType(CrewScreen),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Pass Baton'),
      300,
      scrollable: crewScrollable.first,
    );
    expect(find.text('Pass Baton'), findsOneWidget);

    // Navigate to FuelScreen & scroll chip above the floating glass bar
    await tester.tap(find.text('Fuel'));
    await tester.pumpAndSettle();
    expect(find.text('Fuel your next step'), findsOneWidget);
    final fuelScrollable = find.descendant(
      of: find.byType(FuelScreen),
      matching: find.byType(Scrollable),
    );
    await tester.drag(fuelScrollable.first, const Offset(0, -280));
    await tester.pumpAndSettle();
    await tester.tap(find.text('🫓 Dal + Roti'));
    await tester.pumpAndSettle();
    await tester.drag(fuelScrollable.first, const Offset(0, 280));
    await tester.pumpAndSettle();
    expect(find.text('2/4'), findsOneWidget);
    await tester.drag(fuelScrollable.first, const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.textContaining('General wellness guidance'), findsOneWidget);
  });

  testWidgets('full-bleed phone viewport renders cleanly at 390x844',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: InchbyApp()));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Build My 10-Min Plan'));
    await tester.pumpAndSettle();
    expect(find.text('One small step today'), findsOneWidget);
  });
}
