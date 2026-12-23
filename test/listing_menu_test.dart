import 'package:fayouma/features/customer.dart';
import 'package:fayouma/core/caching/caching.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fayouma/features/home/views/directory_map.dart';
import 'package:fayouma/core/widgets/travel_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

Widget menu(String language) => MaterialApp(
  locale: Locale(language),
  supportedLocales: const [Locale('ar'), Locale('en')],
  localizationsDelegates: GlobalMaterialLocalizations.delegates,
  home: const ListingMenu(
    name: 'Fayouma',
    sections: [
      {
        'name': 'Drinks',
        'items': [
          <String, dynamic>{
            'name': 'Coffee',
            'price': '25.50',
            'available': true,
            'allergens': 'Milk',
            'variants': [
              <String, dynamic>{'en': 'Large', 'ar': 'كبير', 'price': '40.50'},
            ],
            'extras': [
              <String, dynamic>{'en': 'Honey', 'ar': 'عسل', 'price': 5},
            ],
          },
        ],
      },
      {
        'name': 'Dessert',
        'items': [
          <String, dynamic>{'name': 'Cake', 'price': 50, 'available': false},
        ],
      },
    ],
  ),
);

void main() {
  test('pins prefer logos and cards prefer covers with gallery fallback', () {
    final row = {'logo':'/logo.jpg','cover':'/cover.jpg','photos':['/photo.jpg','/cover.jpg','']};
    final urls = listingImages(row);
    expect(urls.map((s)=>Uri.parse(s).path), ['/cover.jpg','/photo.jpg','/logo.jpg']);
    expect(listingImages(row,pin:true).first,urls.last);
    expect(urls.first,startsWith('https://'));
  });
  test('stay fields follow the server flag or legacy category', () {
    expect(isStay({'category':'فنادق'}),isTrue);
    expect(isStay({'category':'Hotels','stay_booking':false}),isFalse);
    expect(isStay({'category':'مطاعم'}),isFalse);
  });
  testWidgets(
    'A failed listing can retry with minimal data on a narrow screen',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({});
      await Caching.init();
      int attempts = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: ListingDetailsPage(
            8,
            'en',
            loader: () async {
              if (++attempts == 1) throw Exception('offline');
              return <String, dynamic>{
                'name': 'New place',
                'id': 8,
                'menu': [
                  <String, dynamic>{'name': 'Empty', 'items': []},
                ],
              };
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Could not load. Retry'));
      await tester.pumpAndSettle();
      expect(find.text('New place'), findsOneWidget);
      expect(find.text('No ratings'), findsOneWidget);
      expect(find.text('View menu'), findsNothing);
      expect(find.text('Location and contact'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('Listing shows provider, features and reviews without a menu', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await Caching.init();
    await tester.pumpWidget(
      MaterialApp(
        home: ListingDetailsPage(
          7,
          'en',
          loader: () async => <String, dynamic>{
            'id': 7,
            'name': 'Lake house',
            'category': 'Villa',
            'area': 'Tunis',
            'city': 'Fayoum',
            'features': [
              <String, dynamic>{
                'name': 'Pool',
                'kind': 'boolean',
                'value': true,
              },
            ],
            'provider': <String, dynamic>{
              'name': 'Guide',
              'about': 'Local expert',
              'privacy': 'Terms',
            },
            'rating': 4,
            'count': 1,
            'reviews': [
              <String, dynamic>{'rating': 4, 'comment': 'Good view'},
            ],
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Lake house'), findsOneWidget);
    expect(find.text('View menu'), findsNothing);
    expect(find.text('Pool'), findsOneWidget);
    expect(find.text('Yes'), findsOneWidget);
    await tester.ensureVisible(find.text('Guide'));
    await tester.tap(find.text('Guide'));
    await tester.pumpAndSettle();
    expect(find.text('Privacy'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -700));
    await tester.pumpAndSettle();
    expect(find.text('Good view'), findsOneWidget);
  });
  for (final language in ['ar', 'en']) {
    testWidgets('Menu, details and calculated prices in $language', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final ar = language == 'ar';
      await tester.pumpWidget(menu(language));
      await tester.pumpAndSettle();
      expect(find.byType(TravelBackdrop), findsOneWidget);
      await tester.tap(find.text('Coffee'));
      await tester.pumpAndSettle();
      expect(find.text('Milk'), findsOneWidget);
      await tester.tap(find.text(ar ? 'كبير' : 'Large'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(ar ? 'عسل' : 'Honey'));
      await tester.pumpAndSettle();
      expect(find.text(ar ? '45.50 ج.م' : '45.50 EGP'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dessert'));
      await tester.pumpAndSettle();
      expect(find.text('Coffee'), findsNothing);
      await tester.tap(find.text('Cake'));
      await tester.pumpAndSettle();
      expect(
        find.text(ar ? 'غير متاح حاليًا' : 'Currently unavailable'),
        findsOneWidget,
      );
    });
  }
}
