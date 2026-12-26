import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:bookio_app/main.dart';

void main() {
  testWidgets('the app opens on the home page', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MyApp());
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(Scaffold), findsWidgets);
    expect(find.text('By Paulo Coelho'), findsOneWidget);
  });

  testWidgets('covers have finite transforms on both sides of a swipe',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    final center = tester.getCenter(find.byType(PageView));
    final gesture = await tester.startGesture(center);
    await gesture.moveBy(const Offset(-25, 0));
    await gesture.moveBy(const Offset(-130, 0));
    await tester.pump();

    Transform cover(int index) => tester.widget<Transform>(
          find.byKey(ValueKey('cover-rotation-$index')),
        );
    final outgoing = cover(0).transform;
    final incoming = cover(1).transform;
    expect(outgoing.storage.every((entry) => entry.isFinite), isTrue);
    expect(incoming.storage.every((entry) => entry.isFinite), isTrue);
    expect(outgoing.entry(0, 2) * incoming.entry(0, 2), lessThan(0));

    await gesture.moveBy(const Offset(-130, 0));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.text('Five Feet Apart'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
