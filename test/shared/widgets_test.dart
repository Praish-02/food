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

  group('PrimaryButton', () {
    var taps = 0;
    setUp(() => taps = 0);

    Widget button({bool isEnabled = true, bool isLoading = false}) =>
        PrimaryButton(
          text: 'Go',
          isEnabled: isEnabled,
          isLoading: isLoading,
          onPressed: () => taps++,
        );

    Color background(WidgetTester tester) {
      final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
      return button.style!.backgroundColor!.resolve(
        {if (button.onPressed == null) WidgetState.disabled},
      )!;
    }

    List<BoxShadow>? shadow(WidgetTester tester) {
      final frame = tester.widget<Container>(
        find
            .ancestor(
              of: find.byType(ElevatedButton),
              matching: find.byType(Container),
            )
            .first,
      );
      return (frame.decoration! as BoxDecoration).boxShadow;
    }

    double scale(WidgetTester tester) =>
        tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale;

    testWidgets('rose, with a soft shadow, and shrinks while pressed',
        (tester) async {
      await pump(tester, button());
      expect(background(tester), AppColors.accentLight);
      expect(shadow(tester), isNotEmpty);

      final finger = await tester.startGesture(
        tester.getCenter(find.text('Go')),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(scale(tester), lessThan(1));
      await finger.up();
      await tester.pumpAndSettle();
      expect(scale(tester), 1);
      expect(taps, 1);
    });

    testWidgets('disabled: grey, flat, and a tap does nothing',
        (tester) async {
      await pump(tester, button(isEnabled: false));
      expect(background(tester), AppColors.disabledLight);
      expect(shadow(tester), isNull);

      await tester.tap(find.text('Go'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(scale(tester), 1);
      expect(taps, 0);
    });

    testWidgets('loading: keeps its colour and shows a spinner',
        (tester) async {
      await pump(tester, button(isLoading: true));
      expect(background(tester), AppColors.accentLight);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Go'), findsNothing);

      await tester.tap(find.byType(ElevatedButton));
      await tester.pump(const Duration(milliseconds: 200));
      expect(taps, 0);
    });
  });

  testWidgets('SecondaryButton: a tap works, and not when disabled',
      (tester) async {
    var taps = 0;
    await pump(
      tester,
      SecondaryButton(text: 'Back', onPressed: () => taps++),
    );
    await tester.tap(find.text('Back'));
    expect(taps, 1);

    await pump(
      tester,
      SecondaryButton(text: 'Back', isEnabled: false, onPressed: () => taps++),
    );
    await tester.tap(find.text('Back'));
    expect(taps, 1);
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
