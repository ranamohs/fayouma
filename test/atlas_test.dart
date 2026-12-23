import 'package:fayouma/features/home/views/directory_map.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Landscape separates two businesses at the same location', (tester) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    int? opened;
    final rows = [
      for (var i = 1; i <= 2; i++)
        <String,dynamic>{'name':'Place $i','id':i,'latitude':29.4,'longitude':30.48,
          'category':'Tourism','cover':null},
    ];
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: SizedBox(
      height:240,child:FayoumAtlas(rows,preview:true,onOpen:(row)=>opened=row['id'])))));
    await tester.pump();
    expect(find.byType(ListingPin),findsNWidgets(2));
    await tester.tap(find.byIcon(Icons.open_in_full_rounded));
    await tester.pumpAndSettle();
    final pins = find.byType(ListingPin);
    expect(tester.getSize(find.byType(FayoumAtlas)).width,720);
    expect((tester.getCenter(pins.first)-tester.getCenter(pins.last)).distance,greaterThan(45));
    await tester.tap(pins.last);
    await tester.pump();
    await tester.tap(find.text('Place 2'));
    await tester.pumpAndSettle();
    expect(opened,2);
  });
}
