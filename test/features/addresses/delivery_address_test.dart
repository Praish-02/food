import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food/app/routes.dart';
import 'package:food/core/core.dart';
import 'package:food/features/addresses/presentation/address_form_screen.dart';
import 'package:food/features/addresses/presentation/widgets/address_card.dart';
import 'package:food/features/auth/presentation/login_screen.dart';
import 'package:food/features/auth/presentation/profile_setup_screen.dart';
import 'package:food/features/cart/data/cart.dart';
import 'package:food/features/cart/presentation/cart_screen.dart';
import 'package:food/features/cart/presentation/widgets/cart_address.dart';
import 'package:food/features/cart/presentation/widgets/cart_item_tile.dart';
import 'package:food/features/catalog/data/menu_item.dart';
import 'package:food/features/home/presentation/home_screen.dart';
import 'package:food/features/home/presentation/widgets/home_banner.dart';
import 'package:food/features/home/presentation/widgets/home_header.dart';
import 'package:food/features/orders/presentation/checkout_screen.dart';
import 'package:food/shared/shared.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/fake_server.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/pump_app.dart';

void main() {
  late FakeServer server;

  /// What Django has saved.
  late List<Json> saved;
  late FutureOr<ResponseBody> Function() onList;

  /// The user who logs in with a code.
  late Json user;

  final home = addressJson(house: 'Flat 12');
  final work =
      addressJson(id: 2, label: 'work', house: 'Office 3', isDefault: false);

  /// Does what Django does with the default address.
  ResponseBody onChange(RequestOptions request) {
    final id = int.tryParse(request.path.split('/')[2]);
    if (request.method == 'DELETE') {
      saved = saved.where((address) => address['id'] != id).toList();
      return FakeServer.json(null, status: 204);
    }
    final old = saved.where((address) => address['id'] == id).firstOrNull;
    final changed = {
      'id': 5,
      ...?old,
      ...request.data as Json,
      if (saved.isEmpty) 'is_default': true,
    };
    saved = [
      changed,
      for (final address in saved)
        if (address['id'] != id)
          changed['is_default'] == true
              ? {...address, 'is_default': false}
              : address,
    ]..sort((a, b) => a['is_default'] == true ? -1 : 1);
    return FakeServer.json(changed);
  }

  setUp(() {
    saved = [home, work];
    user = userJson;
    onList = () => FakeServer.json(saved);
    server = FakeServer((request) {
      if (request.path.startsWith(ApiEndpoints.addresses)) {
        return request.method == 'GET' ? onList() : onChange(request);
      }
      return switch (request.path) {
        ApiEndpoints.home => FakeServer.json(homeJson()),
        '/restaurants/3/' => FakeServer.json(restaurantDetailJson()),
        ApiEndpoints.userMe => FakeServer.json(
            request.method == 'PATCH' ? userJson : user,
          ),
        ApiEndpoints.sendOtp => FakeServer.json({
            'resend_after': 30,
            'dev_otp': '123456', // the app fills it in by itself
          }),
        ApiEndpoints.verifyOtp => FakeServer.json({
            'access': 'access',
            'refresh': 'refresh',
            'is_new_user': false,
            'user': user,
          }),
        _ => FakeServer.json({'detail': 'Not found.'}, status: 404),
      };
    });
  });

  ResponseBody serverProblem() =>
      FakeServer.json({'detail': 'Server problem'}, status: 500);

  List<RequestOptions> requests(String method) => [
        for (final request in server.requests)
          if (request.path.startsWith(ApiEndpoints.addresses) &&
              request.method == method)
            request,
      ];

  GoRouter router(WidgetTester tester) =>
      GoRouter.of(tester.element(find.byType(Scaffold).first));

  Finder inHeader(String text) =>
      find.descendant(of: find.byType(HomeHeader), matching: find.text(text));
  Finder inCart(Finder finder) =>
      find.descendant(of: find.byType(CartAddress), matching: finder);

  Future<void> openPicker(WidgetTester tester) async {
    await tester.tap(inHeader(AppStrings.deliverTo));
    await tester.runFrames();
  }

  /// One address in the sheet.
  Finder option(String house) => find.ancestor(
        of: find.textContaining(house),
        matching: find.byType(ListTile),
      );

  Finder field(String label) => find.descendant(
        of: find.ancestor(
          of: find.text(label),
          matching: find.byType(AppTextField),
        ),
        matching: find.byType(EditableText),
      );

  Future<void> fillInAndSave(
    WidgetTester tester, {
    bool asDefault = false,
  }) async {
    const texts = {
      AppStrings.houseLabel: 'House 7',
      AppStrings.areaLabel: 'Station Road',
      AppStrings.cityLabel: 'Obra',
      AppStrings.pincodeLabel: '231219',
    };
    for (final MapEntry(key: label, value: text) in texts.entries) {
      await tester.ensureVisible(field(label));
      await tester.enterText(field(label), text);
    }
    if (asDefault) {
      await tester.scrollAndTap(find.text(AppStrings.useAsDefault));
    }
    await tester.scrollAndTap(find.text(AppStrings.saveAddress));
  }

  /// Phone storage with two bowls in the cart.
  FakePrefs withCart() => FakePrefs(
        cartJson: jsonEncode(
          const Cart(restaurantId: 3, restaurantName: 'Wok Express')
              .withQuantity(MenuItem.fromJson(menuItemJson()), 2)
              .toJson(),
        ),
      );

  Future<void> openCart(WidgetTester tester, {bool loggedIn = true}) async {
    await tester.pumpApp(server, prefs: withCart(), loggedIn: loggedIn);
    router(tester).go(AppRoutes.cart);
    await tester.runFrames();
  }

  bool canCheckOut(WidgetTester tester) =>
      tester
          .widget<PrimaryButton>(
            find.widgetWithText(PrimaryButton, AppStrings.checkout),
          )
          .isEnabled;

  Future<void> checkOut(WidgetTester tester) async {
    await tester.tap(find.text(AppStrings.checkout));
    await tester.runFrames();
  }

  Future<void> logIn(WidgetTester tester) async {
    await tester.enterText(find.byType(TextFormField), '9876543210');
    await tester.tap(find.text(AppStrings.sendOtp));
    await tester.runFrames();
    await tester.tap(find.text(AppStrings.verifyOtp));
    await tester.runFrames();
  }

  group('on Home', () {
    testWidgets('guests are greeted, and no addresses are asked for',
        (tester) async {
      await tester.pumpApp(server);
      expect(inHeader('Hello, Guest'), findsOneWidget);
      expect(inHeader(AppStrings.deliverTo), findsNothing);
      expect(requests('GET'), isEmpty);
    });

    testWidgets('starts with the default address', (tester) async {
      await tester.pumpApp(server, loggedIn: true);
      expect(inHeader(AppStrings.deliverTo), findsOneWidget);
      expect(inHeader('Home • Flat 12'), findsOneWidget);
    });

    testWidgets('another address can be picked', (tester) async {
      await tester.pumpApp(server, loggedIn: true);
      await openPicker(tester);
      expect(tester.widget<ListTile>(option('Flat 12')).selected, isTrue);
      expect(tester.widget<ListTile>(option('Office 3')).selected, isFalse);
      expect(
        find.text('Office 3, Main Market Road, Near SBI Bank, '
            'Robertsganj 231216'),
        findsOneWidget,
      );

      await tester.tap(option('Office 3'));
      await tester.runFrames();
      expect(find.byType(ListTile), findsNothing); // the sheet is closed
      expect(inHeader('Work • Office 3'), findsOneWidget);
      // The default address in Django stays the same.
      expect(requests('PATCH'), isEmpty);

      // The cart uses it too.
      await tester.scrollAndTap(find.text(AppStrings.addToCart));
      router(tester).go(AppRoutes.cart);
      await tester.runFrames();
      expect(inCart(find.textContaining('Office 3')), findsOneWidget);
    });

    testWidgets('closing the sheet changes nothing', (tester) async {
      await tester.pumpApp(server, loggedIn: true);
      await openPicker(tester);
      await tester.pressBack();
      expect(inHeader('Home • Flat 12'), findsOneWidget);
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('without addresses the form opens right away', (tester) async {
      saved = [];
      await tester.pumpApp(server, loggedIn: true);
      await tester.tap(inHeader(AppStrings.addAddress));
      await tester.runFrames();
      expect(find.byType(AddressFormScreen), findsOneWidget);

      await fillInAndSave(tester);
      expect(find.byType(AddressFormScreen), findsNothing);
      expect(inHeader('Home • House 7'), findsOneWidget);
    });

    testWidgets('a new address is used, also when it is not the default',
        (tester) async {
      await tester.pumpApp(server, loggedIn: true);
      await openPicker(tester);
      await tester.tap(find.text(AppStrings.addAddress));
      await tester.runFrames();

      // The new list comes a bit later.
      final answer = Completer<ResponseBody>();
      onList = () => answer.future;
      await fillInAndSave(tester);
      expect(inHeader(AppStrings.loading), findsOneWidget); // not "Flat 12"

      answer.complete(FakeServer.json(saved));
      await tester.runFrames();
      expect(inHeader('Home • House 7'), findsOneWidget);
      expect(saved.first['house'], 'Flat 12'); // still the default
    });

    testWidgets('an error can be tried again', (tester) async {
      onList = serverProblem;
      await tester.pumpApp(server, loggedIn: true);
      await tester.tap(inHeader(AppStrings.chooseAddress));
      await tester.runFrames();
      expect(find.text('Server problem'), findsOneWidget);

      onList = () => FakeServer.json(saved);
      await tester.tap(find.text(AppStrings.retry));
      await tester.runFrames();
      expect(option('Office 3'), findsOneWidget);
      expect(inHeader('Home • Flat 12'), findsOneWidget);
    });

    testWidgets('pulling down only loads a missing address', (tester) async {
      Future<void> pullDown() async {
        await tester.fling(
          find.byType(HomeBanner),
          const Offset(0, 400),
          1000,
        );
        await tester.runFrames();
      }

      onList = serverProblem;
      await tester.pumpApp(server, loggedIn: true);
      onList = () => FakeServer.json(saved);
      await pullDown();
      expect(inHeader('Home • Flat 12'), findsOneWidget);
      expect(requests('GET'), hasLength(2));
      await pullDown();
      expect(requests('GET'), hasLength(2));
    });

    testWidgets("doesn't say there are no addresses right after a login",
        (tester) async {
      // The cart of a guest already knows: guests have no addresses.
      await openCart(tester, loggedIn: false);
      final answer = Completer<ResponseBody>();
      onList = () => answer.future;
      await tester.scrollAndTap(find.text(AppStrings.logIn));
      await logIn(tester);
      router(tester).go(AppRoutes.home);
      await tester.runFrames();
      expect(inHeader(AppStrings.loading), findsOneWidget);
      await openPicker(tester);
      expect(find.byType(AddressFormScreen), findsNothing);

      answer.complete(FakeServer.json(saved));
      await tester.runFrames();
      expect(option('Office 3'), findsOneWidget);
    });
  });

  group('changes in Saved Addresses', () {
    /// Picks the office on Home and then opens Saved Addresses.
    Future<void> pickOfficeAndOpenList(WidgetTester tester) async {
      await tester.pumpApp(server, loggedIn: true);
      await openPicker(tester);
      await tester.tap(option('Office 3'));
      await tester.runFrames();
      unawaited(router(tester).push(AppRoutes.addresses));
      await tester.runFrames();
    }

    Finder button(String house, String text) => find.descendant(
          of: find.ancestor(
            of: find.text(house),
            matching: find.byType(AddressCard),
          ),
          matching: find.text(text),
        );

    testWidgets('deleting the picked address: back to the default',
        (tester) async {
      await pickOfficeAndOpenList(tester);
      await tester.tap(button('Office 3', AppStrings.delete));
      await tester.runFrames();
      await tester.tap(find.text(AppStrings.delete).last);
      await tester.runFrames();
      await tester.pressBack();
      expect(inHeader('Home • Flat 12'), findsOneWidget);
    });

    testWidgets('a new default is used from then on', (tester) async {
      saved.add(addressJson(id: 3, label: 'other', house: 'Shop 9')
        ..['is_default'] = false);
      await pickOfficeAndOpenList(tester);
      await tester.scrollAndTap(button('Shop 9', AppStrings.makeDefault));
      await tester.pressBack();
      expect(inHeader('Other • Shop 9'), findsOneWidget);
    });

    testWidgets('also when it is made the default in the form',
        (tester) async {
      await pickOfficeAndOpenList(tester);
      await tester.tap(find.text(AppStrings.addAddress));
      await tester.runFrames();
      await fillInAndSave(tester, asDefault: true);
      await tester.pressBack();
      expect(inHeader('Home • House 7'), findsOneWidget);
    });

    testWidgets('correcting the default one keeps the picked one',
        (tester) async {
      await pickOfficeAndOpenList(tester);
      await tester.tap(button('Flat 12', AppStrings.edit));
      await tester.runFrames();
      await fillInAndSave(tester);
      await tester.pressBack();
      expect(inHeader('Work • Office 3'), findsOneWidget);
    });
  });

  group('in the cart', () {
    testWidgets('shows the address, and "Change" picks another one',
        (tester) async {
      await openCart(tester);
      expect(
        inCart(
          find.text('Flat 12, Main Market Road, Near SBI Bank, '
              'Robertsganj 231216'),
        ),
        findsOneWidget,
      );
      expect(
        inCart(find.text('Asha Verma • +91 98765 43210')),
        findsOneWidget,
      );

      await tester.scrollAndTap(find.text(AppStrings.changeAddress));
      await tester.tap(option('Office 3').last);
      await tester.runFrames();
      expect(inCart(find.textContaining('Office 3')), findsOneWidget);
      expect(inCart(find.textContaining('Flat 12')), findsNothing);

      await checkOut(tester);
      expect(find.byType(CheckoutScreen), findsOneWidget);
      expect(inCart(find.textContaining('Office 3')), findsOneWidget);
    });

    testWidgets('Checkout without an address opens the form', (tester) async {
      saved = [];
      await openCart(tester);
      expect(inCart(find.text(AppStrings.noAddressesSubtitle)), findsOneWidget);
      await checkOut(tester);
      expect(find.byType(AddressFormScreen), findsOneWidget);

      await fillInAndSave(tester);
      expect(find.byType(CartScreen), findsOneWidget);
      expect(inCart(find.textContaining('House 7')), findsOneWidget);
    });

    testWidgets('guests log in, and come back to the same cart',
        (tester) async {
      await openCart(tester, loggedIn: false);
      expect(inCart(find.text(AppStrings.loginForAddress)), findsOneWidget);
      expect(requests('GET'), isEmpty);
      await checkOut(tester);
      expect(find.byType(LoginScreen), findsOneWidget);

      // Changed their mind.
      await tester.pressBack();
      expect(find.byType(CartScreen), findsOneWidget);

      await tester.scrollAndTap(find.text(AppStrings.logIn));
      await logIn(tester);
      expect(find.byType(CartItemTile), findsOneWidget);
      expect(find.text('2'), findsWidgets); // two bowls
      expect(inCart(find.textContaining('Flat 12')), findsOneWidget);
    });

    testWidgets('a new user fills in a name first, and then sees the cart',
        (tester) async {
      user = {...userJson, 'name': '', 'profile_completed': false};
      await openCart(tester, loggedIn: false);
      await checkOut(tester);
      await logIn(tester);
      expect(find.byType(ProfileSetupScreen), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).first, 'Asha Verma');
      await tester.scrollAndTap(find.text(AppStrings.saveProfile));
      expect(find.byType(CartItemTile), findsOneWidget);
    });

    testWidgets('pulling down loads a missing address', (tester) async {
      onList = serverProblem;
      await openCart(tester);
      onList = () => FakeServer.json(saved);
      await tester.fling(
        find.text(AppStrings.deliveryAddress),
        const Offset(0, 400),
        1000,
      );
      await tester.runFrames();
      expect(inCart(find.textContaining('Flat 12')), findsOneWidget);
    });

    testWidgets('no checkout until the address is known', (tester) async {
      onList = serverProblem;
      await openCart(tester);
      expect(inCart(find.text('Server problem')), findsOneWidget);
      expect(canCheckOut(tester), isFalse);

      final answer = Completer<ResponseBody>();
      onList = () => answer.future;
      await tester.scrollAndTap(find.text(AppStrings.retry));
      expect(inCart(find.byType(ShimmerBox)), findsOneWidget);
      expect(canCheckOut(tester), isFalse);

      answer.complete(FakeServer.json(saved));
      await tester.runFrames();
      expect(inCart(find.textContaining('Flat 12')), findsOneWidget);
      expect(canCheckOut(tester), isTrue);
    });
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('fits a small phone with large letters (${mode.name})',
        (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      saved = [
        addressJson(house: 'Flat number 12, Shanti Niwas, building B'),
        work,
      ];
      await tester.pumpApp(
        server,
        prefs: withCart(),
        loggedIn: true,
        brightness: mode,
        phoneSize: const Size(320, 568),
      );
      await openPicker(tester);
      await tester.pressBack();
      router(tester).go(AppRoutes.cart);
      await tester.runFrames();
      await tester.scrollUntilVisible(
        find.text(AppStrings.changeAddress),
        100,
        scrollable: find.descendant(
          of: find.byType(CartScreen),
          matching: find.byType(Scrollable),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  }
}
