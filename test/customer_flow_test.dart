import 'package:fayouma/l10n/app_localizations.dart';
import 'package:fayouma/core/caching/caching.dart';
import 'package:fayouma/features/customer.dart';
import 'package:fayouma/features/home/views/directory_map.dart';
import 'package:fayouma/features/welcome.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Caching.init();
  });
  testWidgets('A saved place survives navigation and can be removed', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: favoriteAction({
            'name': 'Tunis Village',
            'id': 7,
            'area': 'Tunis',
          }),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.favorite_border));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite), findsOneWidget);
    await tester.pumpWidget(
      const MaterialApp(home: SavedListings(planner: false)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Tunis Village'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.text('Tunis Village'), findsNothing);
  });
  testWidgets('Settings persist the preferred Explore layout', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: TravelSettings()));
    await tester.tap(find.text('Large'));
    await tester.pumpAndSettle();
    expect(cache.preferences.getDouble('readingSize'), 1.1);
    await tester.tap(find.text('Reduce motion'));
    await tester.pumpAndSettle();
    expect(cache.readBoolean('reduceMotion'), isTrue);
    await tester.ensureVisible(find.byType(Switch));
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(cache.readBoolean('startList'), isTrue);
  });
  testWidgets('Drawer offers language and settings without tab duplicates', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: TravelDrawer())),
    );
    await tester.pumpAndSettle();
    for (final name in ['English', 'العربية', 'Settings']) {
      expect(find.text(name), findsOneWidget);
    }
    for (final name in [
      'Home',
      'Explore',
      'Planner',
      'Favorites',
      'Bookings',
    ]) {
      expect(find.text(name), findsNothing);
    }
  });
  testWidgets(
    'Arabic registration uses the original art and a visible calling code',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const MaterialApp(
          locale: Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Access(register: true),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byWidgetPredicate((widget) =>
          widget is DecoratedBox && widget.decoration is BoxDecoration &&
          (widget.decoration as BoxDecoration).image?.image ==
              const AssetImage('assets/png/home_bg.png')),
        findsOneWidget,
      );
      expect(find.text('أنشئ حسابك'), findsOneWidget);
      expect(find.text('+20'), findsOneWidget);
      await tester.tap(find.text('🇪🇬'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('+966'));
      await tester.pumpAndSettle();
      expect(find.text('+966'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('Booking and service controls follow the listing mode', (
    tester,
  ) async {
    for (final mode in ['none', 'booking', 'service', 'both']) {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(body: OrderActions({'order_mode': mode})),
        ),
      );
      expect(
        find.text('Book now'),
        ['booking', 'both'].contains(mode) ? findsOneWidget : findsNothing,
      );
      expect(
        find.text('Request service'),
        ['service', 'both'].contains(mode) ? findsOneWidget : findsNothing,
      );
    }
    await tester.tap(find.text('Book now'));
    await tester.pumpAndSettle();
    expect(find.text('Phone Number'), findsOneWidget);
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();
    expect(find.text('Confirm Password'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(3), 'test-password');
    await tester.enterText(find.byType(TextFormField).last, 'different');
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -330),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Create Account'));
    await tester.pump();
    expect(find.text('Passwords do not match'), findsOneWidget);
  });
  testWidgets('Welcome tour advances on a narrow phone', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: Welcome(replay: true)));
    for (final title in ['Hidden Wonders', 'Awaits', 'History & Culture']) {
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
      expect(
        find.image(const AssetImage('assets/png/route_glow.png')),
        findsOneWidget,
      );
      if (title != 'History & Culture')
        await tester.tap(find.byType(FilledButton));
    }
    expect(find.text('Start Exploring Fayoum'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
