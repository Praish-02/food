import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food/core/core.dart';
import 'package:food/shared/shared.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    bool disableAnimations = false,
  }) =>
      tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: disableAnimations),
            child: Scaffold(body: Center(child: child)),
          ),
        ),
      );

  group('PressableCard', () {
    double scale(WidgetTester tester) =>
        tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale;

    testWidgets('shrinks while a finger is on it', (tester) async {
      await pump(tester, PressableCard(onTap: () {}, child: const Text('Card')));
      expect(scale(tester), 1);

      final finger = await tester.startGesture(
        tester.getCenter(find.text('Card')),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(scale(tester), lessThan(1));

      await finger.up();
      await tester.pumpAndSettle();
      expect(scale(tester), 1);
    });

    testWidgets("doesn't move when animations are off", (tester) async {
      await pump(
        tester,
        PressableCard(onTap: () {}, child: const Text('Card')),
        disableAnimations: true,
      );
      await tester.startGesture(tester.getCenter(find.text('Card')));
      await tester.pump(const Duration(milliseconds: 200));
      expect(scale(tester), 1);
    });
  });

  group('AppIconButton', () {
    Widget button({int? badgeCount}) => AppIconButton(
          icon: Icons.shopping_cart_outlined,
          badgeCount: badgeCount,
          onPressed: () {},
        );

    testWidgets('shows the count, but not 0', (tester) async {
      await pump(tester, button(badgeCount: 3));
      expect(find.text('3'), findsOneWidget);
      await pump(tester, button(badgeCount: 12));
      expect(find.text('9+'), findsOneWidget);
      await pump(tester, button(badgeCount: 0));
      expect(find.text('0'), findsNothing);
    });
  });

  testWidgets('RatingLabel shows the count only when there is one',
      (tester) async {
    await pump(tester, const RatingLabel(rating: 4.5, count: 120));
    expect(find.text('4.5'), findsOneWidget);
    expect(find.text('(120)'), findsOneWidget);

    await pump(tester, const RatingLabel(rating: 0, count: 0));
    expect(find.text(AppStrings.newRestaurant), findsOneWidget);
    expect(find.text('(0)'), findsNothing);
  });
}
