import 'package:fayouma/features/bottom_nav_bar/cubit/navigation_cubit.dart';
import 'package:fayouma/features/bottom_nav_bar/widgets/bottom_nav_bars.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final language in ['en', 'ar']) {
    for (final ios in [false, true]) {
      testWidgets('Five destinations ($language, iOS: $ios)', (tester) async {
        final size = ios ? const Size(393, 852) : const Size(320, 640);
        final inset = ios ? 34.0 : 0.0;
        tester.view.physicalSize = size;
        tester.view.viewPadding = FakeViewPadding(
          top: ios ? 59 : 0,
          bottom: inset,
        );
        addTearDown(tester.view.resetViewPadding);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final nav = NavigationCubit();
        addTearDown(nav.close);
        await tester.pumpWidget(
          BlocProvider.value(
            value: nav,
            child: MaterialApp(
              theme: ThemeData(
                platform: ios ? TargetPlatform.iOS : TargetPlatform.android,
              ),
              locale: Locale(language),
              supportedLocales: const [Locale('en'), Locale('ar')],
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              home: Scaffold(
                body: const Center(child: Text('Content')),
                extendBody: true,
                bottomNavigationBar: BlocBuilder<NavigationCubit, int>(
                  builder: (_, index) => FayoumaBottomBar(currentIndex: index),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final bar = find.byType(FayoumaBottomBar);
        expect(tester.getSize(bar).height, lessThan(100 + inset));
        expect(tester.getBottomLeft(bar).dy, size.height);
        final labels = language == 'ar'
            ? ['الرئيسية', 'استكشف', 'المخطط', 'المفضلة', 'حجوزاتي']
            : ['Home', 'Explore', 'Planner', 'Favorites', 'Bookings'];
        for (final index in [1, 2, 3, 4, 0]) {
          expect(
            tester.getBottomLeft(find.text(labels[index])).dy,
            lessThan(size.height - inset),
          );
          await tester.tap(find.text(labels[index]));
          await tester.pumpAndSettle();
          expect(nav.state, index);
          expect(tester.takeException(), isNull);
        }
      });
    }
  }
}
