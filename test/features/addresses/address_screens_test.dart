import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food/app/routes.dart';
import 'package:food/core/core.dart';
import 'package:food/features/addresses/presentation/address_form_screen.dart';
import 'package:food/features/addresses/presentation/address_list_screen.dart';
import 'package:food/features/addresses/presentation/widgets/address_card.dart';
import 'package:food/features/auth/application/auth_controller.dart';
import 'package:food/features/auth/presentation/login_screen.dart';
import 'package:food/features/profile/presentation/profile_screen.dart';
import 'package:food/shared/shared.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/fake_server.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/pump_app.dart';

void main() {
  late FakeServer server;

  /// What Django has saved. The tests change it themselves.
  late List<Json> saved;

  /// The answers. By default everything works.
  late FutureOr<ResponseBody> Function() onList;
  late FutureOr<ResponseBody> Function(RequestOptions request) onChange;

  final home = addressJson();
  final work = addressJson(
    id: 2,
    label: 'work',
    house: 'Office 3',
    landmark: '',
    isDefault: false,
  );

  setUp(() {
    saved = [home, work];
    onList = () => FakeServer.json(saved);
    onChange = (_) => FakeServer.json(home);
    server = FakeServer((request) {
      if (request.path.startsWith(ApiEndpoints.addresses)) {
        return request.method == 'GET' ? onList() : onChange(request);
      }
      return switch (request.path) {
        ApiEndpoints.home => FakeServer.json(homeJson()),
        ApiEndpoints.userMe => FakeServer.json(userJson),
        ApiEndpoints.logout => FakeServer.json(null, status: 204),
        ApiEndpoints.sendOtp => FakeServer.json({
            'resend_after': 30,
            'dev_otp': '123456', // the app fills it in by itself
          }),
        ApiEndpoints.verifyOtp => FakeServer.json({
            'access': 'access',
            'refresh': 'refresh',
            'is_new_user': false,
            'user': userJson,
          }),
        _ => FakeServer.json({'detail': 'Not found.'}, status: 404),
      };
    });
  });

  ResponseBody offline() => throw const SocketTimeout();

  /// The requests that change something, e.g. "PATCH /addresses/2/".
  List<RequestOptions> changes() => [
        for (final request in server.requests)
          if (request.path.startsWith(ApiEndpoints.addresses) &&
              request.method != 'GET')
            request,
      ];

  GoRouter router(WidgetTester tester) =>
      GoRouter.of(tester.element(find.byType(Scaffold).first));

  Future<void> openList(
    WidgetTester tester, {
    ThemeMode? brightness,
    Size phoneSize = const Size(412, 915),
  }) async {
    await tester.pumpApp(
      server,
      loggedIn: true,
      brightness: brightness,
      phoneSize: phoneSize,
    );
    router(tester).go(AppRoutes.profile);
    await tester.runFrames();
    // On a small phone, the profile has to be scrolled.
    await tester.scrollUntilVisible(
      find.text(AppStrings.savedAddresses),
      100,
      scrollable: find.descendant(
        of: find.byType(ProfileScreen),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.scrollAndTap(find.text(AppStrings.savedAddresses));
  }

  Finder cardOf(String house) => find.ancestor(
        of: find.text(house),
        matching: find.byType(AddressCard),
      );

  /// A button on the card of one address.
  Finder button(String house, String text) =>
      find.descendant(of: cardOf(house), matching: find.text(text));

  bool isOn(WidgetTester tester, Finder button) =>
      tester
          .widget<TextButton>(
            find.ancestor(
              of: button,
              matching: find.byWidgetPredicate((w) => w is TextButton),
            ),
          )
          .onPressed !=
      null;

  Finder field(String label) => find.descendant(
        of: find.ancestor(
          of: find.text(label),
          matching: find.byType(AppTextField),
        ),
        matching: find.byType(EditableText),
      );

  String textIn(WidgetTester tester, String label) =>
      tester.widget<EditableText>(field(label)).controller.text;

  Future<void> fillIn(WidgetTester tester, Map<String, String> texts) async {
    for (final MapEntry(key: label, value: text) in texts.entries) {
      await tester.ensureVisible(field(label));
      await tester.enterText(field(label), text);
    }
    await tester.runFrames();
  }

  const newAddress = {
    AppStrings.houseLabel: ' House 7 ',
    AppStrings.areaLabel: 'Station Road',
    AppStrings.cityLabel: 'Obra',
    AppStrings.pincodeLabel: '231219',
  };

  Future<void> save(WidgetTester tester) =>
      tester.scrollAndTap(find.text(AppStrings.saveAddress));

  Future<void> openNewForm(WidgetTester tester) =>
      tester.scrollAndTap(find.text(AppStrings.addAddress));

  group('the list', () {
    testWidgets('opens from the profile, and back returns', (tester) async {
      await openList(tester);
      expect(find.text('Flat 12, Shanti Niwas'), findsOneWidget);
      expect(find.text('Main Market Road, Near SBI Bank'), findsOneWidget);
      expect(find.text('Robertsganj 231216'), findsNWidgets(2));
      expect(find.text('Asha Verma • +91 98765 43210'), findsNWidgets(2));
      // The office has no landmark, so no comma at the end.
      expect(
        find.descendant(
          of: cardOf('Office 3'),
          matching: find.text('Main Market Road'),
        ),
        findsOneWidget,
      );

      await tester.pressBack();
      expect(find.byType(AddressListScreen), findsNothing);
      expect(find.byType(ProfileScreen), findsOneWidget);
    });

    testWidgets('only the default one is marked', (tester) async {
      await openList(tester);
      const house = 'Flat 12, Shanti Niwas';
      expect(button(house, AppStrings.defaultAddress), findsOneWidget);
      expect(button(house, AppStrings.makeDefault), findsNothing);
      expect(button('Office 3', AppStrings.defaultAddress), findsNothing);
      expect(button('Office 3', AppStrings.makeDefault), findsOneWidget);
    });

    testWidgets('shows a skeleton while loading', (tester) async {
      final answer = Completer<ResponseBody>();
      onList = () => answer.future;
      await openList(tester);
      expect(find.byType(ShimmerBox), findsWidgets);
      expect(find.text(AppStrings.addAddress), findsNothing);

      answer.complete(FakeServer.json(saved));
      await tester.runFrames();
      expect(find.byType(ShimmerBox), findsNothing);
      expect(find.byType(AddressCard), findsNWidgets(2));
    });

    testWidgets('without addresses', (tester) async {
      saved = [];
      await openList(tester);
      expect(find.text(AppStrings.noAddresses), findsOneWidget);
      expect(find.text(AppStrings.addAddress), findsOneWidget);
    });

    testWidgets('an error can be tried again', (tester) async {
      onList = offline;
      await openList(tester);
      expect(find.byType(ErrorState), findsOneWidget);
      expect(find.textContaining('Could not reach'), findsOneWidget);

      onList = () => FakeServer.json(saved);
      await tester.tap(find.text(AppStrings.retry));
      await tester.runFrames();
      expect(find.byType(AddressCard), findsNWidgets(2));
    });

    testWidgets('pulling down loads it again', (tester) async {
      await openList(tester);
      saved = [work];
      await tester.fling(
        find.byType(AddressCard).first,
        const Offset(0, 400),
        1000,
      );
      await tester.runFrames();
      expect(find.byType(AddressCard), findsOneWidget);
    });
  });

  group('make default', () {
    testWidgets('tells Django and loads the list again', (tester) async {
      onChange = (_) {
        saved = [
          {...work, 'is_default': true},
          {...home, 'is_default': false},
        ];
        return FakeServer.json(saved.first);
      };
      await openList(tester);
      await tester.tap(button('Office 3', AppStrings.makeDefault));
      await tester.runFrames();

      expect(changes().single.method, 'PATCH');
      expect(changes().single.path, '/addresses/2/');
      expect(changes().single.data, {'is_default': true});
      expect(button('Office 3', AppStrings.defaultAddress), findsOneWidget);
      expect(find.text(AppStrings.defaultAddress), findsOneWidget);
      expect(find.text(AppStrings.defaultChanged), findsOneWidget);
    });

    testWidgets('the buttons are off while it runs', (tester) async {
      final answer = Completer<ResponseBody>();
      onChange = (_) => answer.future;
      await openList(tester);
      final delete = button('Office 3', AppStrings.delete);
      expect(isOn(tester, delete), isTrue);

      await tester.tap(button('Office 3', AppStrings.makeDefault));
      await tester.runFrames();
      expect(isOn(tester, delete), isFalse);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);

      answer.complete(FakeServer.json(work));
      await tester.runFrames();
      expect(isOn(tester, delete), isTrue);
      expect(find.byType(LinearProgressIndicator), findsNothing);
    });

    testWidgets('when it fails, the list stays', (tester) async {
      onChange = (_) => offline();
      await openList(tester);
      await tester.tap(button('Office 3', AppStrings.makeDefault));
      await tester.runFrames();
      expect(find.textContaining('Could not reach'), findsOneWidget);
      expect(find.byType(AddressCard), findsNWidgets(2));
      expect(isOn(tester, button('Office 3', AppStrings.edit)), isTrue);
    });
  });

  group('delete', () {
    testWidgets('asks first', (tester) async {
      onChange = (_) {
        saved = [home];
        return FakeServer.json(null, status: 204);
      };
      await openList(tester);
      await tester.tap(button('Office 3', AppStrings.delete));
      await tester.runFrames();
      expect(find.text(AppStrings.deleteAddressTitle), findsOneWidget);
      expect(find.text('Office 3, Main Market Road'), findsOneWidget);
      await tester.tap(find.text(AppStrings.cancel));
      await tester.runFrames();
      expect(changes(), isEmpty);

      await tester.tap(button('Office 3', AppStrings.delete));
      await tester.runFrames();
      await tester.tap(find.text(AppStrings.delete).last); // in the dialog
      await tester.runFrames();
      expect(changes().single.method, 'DELETE');
      expect(changes().single.path, '/addresses/2/');
      expect(find.byType(AddressCard), findsOneWidget);
      expect(find.text(AppStrings.addressDeleted), findsOneWidget);
    });

    testWidgets('already deleted on another phone', (tester) async {
      onChange = (_) {
        saved = [home];
        return FakeServer.json(
          {'detail': 'No Address matches the given query.'},
          status: 404,
        );
      };
      await openList(tester);
      await tester.tap(button('Office 3', AppStrings.delete));
      await tester.runFrames();
      await tester.tap(find.text(AppStrings.delete).last);
      await tester.runFrames();
      expect(find.text(AppStrings.addressGone), findsOneWidget);
      expect(find.byType(AddressCard), findsOneWidget);
    });
  });

  group('a new address', () {
    testWidgets('is saved and shown in the list', (tester) async {
      saved = [];
      onChange = (request) {
        saved = [addressJson(id: 5, house: 'House 7')];
        return FakeServer.json(saved.first, status: 201);
      };
      await openList(tester);
      await openNewForm(tester);
      // Already filled in from the profile.
      expect(textIn(tester, AppStrings.contactNameLabel), 'Asha Verma');
      expect(textIn(tester, AppStrings.contactPhoneLabel), '9876543210');
      // The first address becomes the default by itself.
      expect(find.text(AppStrings.useAsDefault), findsNothing);

      await tester.tap(find.text(AppStrings.addressWork));
      await fillIn(tester, newAddress);
      await save(tester);

      expect(changes().single.method, 'POST');
      expect(changes().single.path, ApiEndpoints.addresses);
      expect(changes().single.data, {
        'label': 'work',
        'house': 'House 7', // without the spaces
        'area': 'Station Road',
        'landmark': '',
        'city': 'Obra',
        'pincode': '231219',
        'contact_name': 'Asha Verma',
        'contact_phone': '9876543210',
        'is_default': false,
      });
      expect(find.byType(AddressFormScreen), findsNothing);
      expect(find.text('House 7'), findsOneWidget);
      expect(find.text(AppStrings.addressSaved), findsOneWidget);
    });

    testWidgets('can become the default', (tester) async {
      await openList(tester);
      await openNewForm(tester);
      await fillIn(tester, newAddress);
      await tester.scrollAndTap(find.text(AppStrings.useAsDefault));
      await save(tester);
      expect(
        changes().single.data,
        containsPair('is_default', true),
      );
    });

    testWidgets('mistakes are explained, and nothing is sent', (tester) async {
      // Small enough to not see the first field and the button together.
      await openList(tester, phoneSize: const Size(412, 640));
      await openNewForm(tester);
      await fillIn(tester, {
        AppStrings.houseLabel: '   ',
        AppStrings.pincodeLabel: '123',
        AppStrings.contactNameLabel: '',
        AppStrings.contactPhoneLabel: '12345',
      });
      await save(tester);

      const messages = [
        AppStrings.houseRequired,
        AppStrings.areaRequired,
        AppStrings.cityRequired,
        AppStrings.invalidPincode,
        AppStrings.contactNameRequired,
        AppStrings.invalidPhone,
      ];
      for (final message in messages) {
        expect(find.text(message), findsOneWidget, reason: message);
      }
      expect(changes(), isEmpty);
      // The first mistake scrolls into view.
      expect(find.text(AppStrings.houseRequired).hitTestable(), findsOneWidget);

      // A message disappears as soon as the field is right.
      await fillIn(tester, {AppStrings.pincodeLabel: '231219'});
      expect(find.text(AppStrings.invalidPincode), findsNothing);
      expect(find.text(AppStrings.areaRequired), findsOneWidget);
    });

    testWidgets("shows Django's message and keeps the text", (tester) async {
      onChange = (_) => FakeServer.json(
            {'detail': 'You can save up to 20 addresses. Delete one first.'},
            status: 400,
          );
      await openList(tester);
      await openNewForm(tester);
      await fillIn(tester, newAddress);
      await save(tester);
      expect(find.textContaining('up to 20 addresses'), findsOneWidget);
      expect(find.byType(AddressFormScreen), findsOneWidget);
      expect(textIn(tester, AppStrings.areaLabel), 'Station Road');
    });

    testWidgets('a double tap on Save sends it once', (tester) async {
      final answer = Completer<ResponseBody>();
      onChange = (_) => answer.future;
      await openList(tester);
      await openNewForm(tester);
      await fillIn(tester, newAddress);
      await save(tester);
      expect(find.text(AppStrings.saveAddress), findsNothing); // a spinner
      await tester.tap(find.byType(PrimaryButton));
      await tester.runFrames();
      expect(changes(), hasLength(1));

      answer.complete(FakeServer.json(home, status: 201));
      await tester.runFrames();
      expect(find.byType(AddressListScreen), findsOneWidget);
    });

    testWidgets('going back while it is being saved', (tester) async {
      final answer = Completer<ResponseBody>();
      onChange = (_) => answer.future;
      await openList(tester);
      await openNewForm(tester);
      await fillIn(tester, newAddress);
      await save(tester);

      // The answer comes while the form is still sliding away.
      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(milliseconds: 50));
      saved = [home, work, addressJson(id: 5, isDefault: false)];
      answer.complete(FakeServer.json(home, status: 201));
      await tester.runFrames();

      // Only the form closed, and the new address is there.
      expect(find.byType(AddressListScreen), findsOneWidget);
      expect(find.byType(AddressCard), findsNWidgets(3));
    });

    testWidgets("saved, but the new list doesn't load", (tester) async {
      onChange = (_) {
        onList = offline;
        return FakeServer.json(home, status: 201);
      };
      await openList(tester);
      await openNewForm(tester);
      await fillIn(tester, newAddress);
      await save(tester);
      // No old list in which the new address is missing.
      expect(find.byType(AddressCard), findsNothing);
      expect(find.text(AppStrings.retry), findsOneWidget);
    });
  });

  group('changing an address', () {
    testWidgets('starts with what was saved', (tester) async {
      await openList(tester);
      await tester.tap(button('Office 3', AppStrings.edit));
      await tester.runFrames();
      expect(find.text(AppStrings.editAddress), findsOneWidget);
      expect(textIn(tester, AppStrings.houseLabel), 'Office 3');
      expect(textIn(tester, AppStrings.contactPhoneLabel), '9876543210');

      await fillIn(tester, {AppStrings.houseLabel: 'Office 4'});
      await save(tester);
      expect(changes().single.method, 'PATCH');
      expect(changes().single.path, '/addresses/2/');
      expect(changes().single.data, {
        'label': 'work',
        'house': 'Office 4',
        'area': 'Main Market Road',
        'landmark': '',
        'city': 'Robertsganj',
        'pincode': '231216',
        'contact_name': 'Asha Verma',
        'contact_phone': '9876543210',
        'is_default': false,
      });
      expect(find.byType(AddressListScreen), findsOneWidget);
    });

    testWidgets('the default one stays the default', (tester) async {
      await openList(tester);
      await tester.tap(button('Flat 12, Shanti Niwas', AppStrings.edit));
      await tester.runFrames();
      expect(find.text(AppStrings.useAsDefault), findsNothing);
      await save(tester);
      expect(changes().single.data, containsPair('is_default', true));
    });

    testWidgets('already deleted on another phone', (tester) async {
      onChange = (_) => FakeServer.json({'detail': 'No.'}, status: 404);
      await openList(tester);
      await tester.tap(button('Office 3', AppStrings.edit));
      await tester.runFrames();
      await save(tester);
      expect(find.byType(AddressFormScreen), findsNothing);
      expect(find.byType(AddressListScreen), findsOneWidget);
      expect(find.text(AppStrings.addressGone), findsOneWidget);
    });

    testWidgets('never turns into a new address', (tester) async {
      await openList(tester);
      await tester.tap(button('Office 3', AppStrings.edit));
      await tester.runFrames();
      // The router builds the screens again when the login state changes.
      final app = ProviderScope.containerOf(
        tester.element(find.byType(AddressFormScreen)),
      );
      unawaited(app.read(authControllerProvider.notifier).refreshUser());
      await tester.runFrames();
      await save(tester);
      expect(changes().single.path, '/addresses/2/');
    });

    testWidgets('an unknown address', (tester) async {
      await openList(tester);
      unawaited(router(tester).push(AppRoutes.editAddress(99)));
      await tester.runFrames();
      expect(find.text(AppStrings.addressGone), findsOneWidget);
      expect(find.text(AppStrings.saveAddress), findsNothing);
    });
  });

  group('login', () {
    testWidgets('guests log in first', (tester) async {
      for (final screen in [AppRoutes.addresses, AppRoutes.addressForm]) {
        await tester.pumpApp(server);
        router(tester).go(screen);
        await tester.runFrames();
        expect(find.byType(LoginScreen), findsOneWidget);
        // After that the profile, so that there is a way back.
        expect(
          tester.widget<LoginScreen>(find.byType(LoginScreen)).from,
          AppRoutes.profile,
        );
        expect(server.requests.map((r) => r.path), isNot(contains(screen)));
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('the next user never sees the old addresses', (tester) async {
      await openList(tester);
      expect(find.byType(AddressCard), findsNWidgets(2));
      await tester.pressBack();
      await tester.scrollAndTap(find.text(AppStrings.logout));
      await tester.tap(find.text(AppStrings.logout).last); // "Are you sure?"
      await tester.runFrames();

      // The addresses of the next user take a while.
      final answer = Completer<ResponseBody>();
      onList = () => answer.future;
      await tester.enterText(find.byType(TextFormField), '9876500000');
      await tester.tap(find.text(AppStrings.sendOtp));
      await tester.runFrames();
      await tester.tap(find.text(AppStrings.verifyOtp));
      await tester.runFrames();

      router(tester).go(AppRoutes.profile);
      await tester.runFrames();
      await tester.scrollAndTap(find.text(AppStrings.savedAddresses));
      expect(find.byType(AddressListScreen), findsOneWidget);
      expect(find.byType(AddressCard), findsNothing);
      expect(find.byType(ShimmerBox), findsWidgets);

      answer.complete(FakeServer.json(<Json>[]));
      await tester.runFrames();
      expect(find.text(AppStrings.noAddresses), findsOneWidget);
    });
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('fits a small phone with large letters (${mode.name})',
        (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await openList(
        tester,
        brightness: mode,
        phoneSize: const Size(320, 568),
      );
      expect(find.byType(AddressCard), findsWidgets);
      await openNewForm(tester);
      await save(tester); // with all the messages
      expect(find.text(AppStrings.areaRequired), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

/// What Dio gets when there is no connection.
class SocketTimeout implements Exception {
  const SocketTimeout();
}
