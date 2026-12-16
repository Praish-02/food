import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food/app/routes.dart';
import 'package:food/core/core.dart';
import 'package:food/features/auth/presentation/login_screen.dart';
import 'package:food/features/feedback/presentation/feedback_screen.dart';
import 'package:food/features/notifications/push_registration.dart';
import 'package:food/features/profile/presentation/about_screen.dart';
import 'package:food/features/profile/presentation/delete_account_screen.dart';
import 'package:food/features/profile/presentation/edit_profile_screen.dart';
import 'package:food/features/profile/presentation/profile_screen.dart';
import 'package:food/features/profile/presentation/widgets/light_dark_switch.dart';
import 'package:food/shared/shared.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../helpers/fake_push.dart';
import '../../helpers/fake_server.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/pump_app.dart';

void main() {
  late FakeServer server;

  /// The user as Django has it.
  late Json user;

  /// Django's answers, when they are not the usual ones.
  ResponseBody? patchAnswer;
  ResponseBody? deleteAnswer;
  ResponseBody? feedbackAnswer;

  setUp(() {
    user = {...userJson};
    patchAnswer = null;
    deleteAnswer = null;
    feedbackAnswer = null;
    PackageInfo.setMockInitialValues(
      appName: 'FoodDash',
      packageName: 'com.example.food',
      version: '1.2.3',
      buildNumber: '4',
      buildSignature: '',
    );
    server = FakeServer((request) {
      final path = request.path;
      if (path == ApiEndpoints.userMe) {
        switch (request.method) {
          case 'PATCH':
            if (patchAnswer case final answer?) return answer;
            final changes = request.data as Map<String, dynamic>;
            user = {
              ...user,
              ...changes,
              if (changes['email'] == '') 'email': null,
            };
            return FakeServer.json(user);
          case 'DELETE':
            return deleteAnswer ?? FakeServer.json(null, status: 204);
          default:
            return FakeServer.json(user);
        }
      }
      if (path == ApiEndpoints.feedback) {
        return feedbackAnswer ?? FakeServer.json(null, status: 201);
      }
      if (path == ApiEndpoints.home) return FakeServer.json(homeJson());
      if (path == ApiEndpoints.devices || path == ApiEndpoints.removeDevice) {
        return FakeServer.json(null, status: 204);
      }
      if (path == ApiEndpoints.logout) return FakeServer.json(null);
      return FakeServer.json({'detail': 'Not found.'}, status: 404);
    });
  });

  GoRouter router(WidgetTester tester) =>
      GoRouter.of(tester.element(find.byType(Scaffold).first));

  /// What the app sent to [path] with [method].
  List<Object?> sent(String method, String path) => [
        for (final request in server.requests)
          if (request.method == method && request.path == path) request.data,
      ];

  Future<void> openProfile(
    WidgetTester tester, {
    FakePrefs? prefs,
    FakePushMessages? push,
    ThemeMode? brightness,
    Size phoneSize = const Size(412, 915),
  }) async {
    await tester.pumpApp(
      server,
      loggedIn: true,
      prefs: prefs,
      push: push,
      brightness: brightness,
      phoneSize: phoneSize,
    );
    router(tester).go(AppRoutes.profile);
    await tester.runFrames();
  }

  /// The name, phone and email fields of Edit Profile.
  Finder field(int index) => find.byType(TextField).at(index);

  PrimaryButton button(WidgetTester tester, String text) =>
      tester.widget<PrimaryButton>(find.widgetWithText(PrimaryButton, text));

  group('profile', () {
    testWidgets('shows who is logged in, and More', (tester) async {
      await openProfile(tester);

      expect(find.text('Asha Verma'), findsOneWidget);
      expect(find.text(formatPhone('+919876543210')), findsOneWidget);
      expect(find.text(AppStrings.editProfile), findsOneWidget);
      for (final row in [
        AppStrings.myOrders,
        AppStrings.savedAddresses,
        AppStrings.account,
        AppStrings.settings,
        AppStrings.sendFeedback,
        AppStrings.about,
        AppStrings.logout,
      ]) {
        await tester.scrollUntilVisible(find.text(row), 100);
        expect(find.text(row), findsOneWidget);
      }
      // Moved: email to Edit Profile, the offers to the settings.
      expect(find.text(AppStrings.offersSetting), findsNothing);
    });

    testWidgets('the switch turns dark mode on and off', (tester) async {
      final prefs = FakePrefs(themeMode: ThemeMode.light);
      await openProfile(tester, prefs: prefs);
      final toggle = find.byType(LightDarkSwitch);

      // Left: light, with a half moon.
      expect(find.byTooltip(AppStrings.useDarkMode), findsOneWidget);
      expect(
        find.descendant(of: toggle, matching: find.byIcon(Icons.dark_mode_rounded)),
        findsOneWidget,
      );

      await tester.tap(toggle);
      await tester.runFrames();
      expect(prefs.themeMode, ThemeMode.dark);
      expect(tester.element(toggle).isDark, isTrue);
      // Right: dark, with a sun.
      expect(find.byTooltip(AppStrings.useLightMode), findsOneWidget);
      expect(
        find.descendant(of: toggle, matching: find.byIcon(Icons.light_mode_rounded)),
        findsOneWidget,
      );

      await tester.tap(toggle);
      await tester.runFrames();
      expect(prefs.themeMode, ThemeMode.light);
      expect(tester.element(toggle).isDark, isFalse);
    });

    testWidgets('it can be slid too', (tester) async {
      final prefs = FakePrefs(themeMode: ThemeMode.light);
      await openProfile(tester, prefs: prefs);
      final toggle = find.byType(LightDarkSwitch);

      await tester.drag(toggle, const Offset(40, 0));
      await tester.runFrames();
      expect(prefs.themeMode, ThemeMode.dark);

      await tester.drag(toggle, const Offset(-40, 0));
      await tester.runFrames();
      expect(prefs.themeMode, ThemeMode.light);
    });

    testWidgets('at first it shows what the phone shows', (tester) async {
      final prefs = FakePrefs(); // follows the phone
      await openProfile(tester, prefs: prefs, brightness: ThemeMode.dark);
      final toggle = find.byType(LightDarkSwitch);
      expect(
        find.descendant(of: toggle, matching: find.byIcon(Icons.light_mode_rounded)),
        findsOneWidget,
      );

      await tester.tap(toggle);
      await tester.runFrames();
      expect(prefs.themeMode, ThemeMode.light);
    });

    testWidgets('screen readers hear a switch', (tester) async {
      final semantics = tester.ensureSemantics();
      await openProfile(tester, prefs: FakePrefs(themeMode: ThemeMode.light));

      expect(
        tester.getSemantics(find.byType(LightDarkSwitch)),
        isSemantics(
          label: AppStrings.darkMode,
          hasToggledState: true,
          isToggled: false,
          hasTapAction: true,
        ),
      );
      semantics.dispose();
    });
  });

  group('edit profile', () {
    Future<void> openEdit(WidgetTester tester) async {
      await openProfile(tester);
      await tester.tap(find.text(AppStrings.editProfile));
      await tester.runFrames();
      expect(find.byType(EditProfileScreen), findsOneWidget);
    }

    testWidgets('opens from the profile and from Account', (tester) async {
      await openEdit(tester);
      await tester.pressBack();
      expect(find.byType(ProfileScreen), findsOneWidget);

      await tester.scrollAndTap(find.text(AppStrings.account));
      await tester.tap(find.text(AppStrings.editProfile));
      await tester.runFrames();
      expect(find.byType(EditProfileScreen), findsOneWidget);
    });

    testWidgets('shows the details; the phone number is locked',
        (tester) async {
      await openEdit(tester);

      expect(find.widgetWithText(TextField, 'Asha Verma'), findsOneWidget);
      final phone = tester.widget<TextField>(field(1));
      expect(phone.controller!.text, formatPhone('+919876543210'));
      expect(phone.enabled, isFalse);
      expect(find.text(AppStrings.phoneLocked), findsOneWidget);
      expect(tester.widget<TextField>(field(2)).controller!.text, isEmpty);
    });

    testWidgets('Update Profile works only after a change', (tester) async {
      await openEdit(tester);
      expect(button(tester, AppStrings.updateProfile).isEnabled, isFalse);

      await tester.enterText(field(0), 'Asha Kumari');
      await tester.pump();
      expect(button(tester, AppStrings.updateProfile).isEnabled, isTrue);

      await tester.enterText(field(0), 'Asha Verma'); // as before
      await tester.pump();
      expect(button(tester, AppStrings.updateProfile).isEnabled, isFalse);
    });

    testWidgets('saving sends it, and the profile shows it', (tester) async {
      await openEdit(tester);
      await tester.enterText(field(0), '  Asha Kumari ');
      await tester.enterText(field(2), 'asha@example.com');
      await tester.pump();
      await tester.tap(find.text(AppStrings.updateProfile));
      await tester.runFrames();

      expect(sent('PATCH', ApiEndpoints.userMe), [
        {'name': 'Asha Kumari', 'email': 'asha@example.com'},
      ]);
      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(find.text('Asha Kumari'), findsOneWidget);
      expect(find.text(AppStrings.profileUpdated), findsOneWidget);
    });

    testWidgets('an empty email removes it', (tester) async {
      user = {...user, 'email': 'asha@example.com'};
      await openEdit(tester);
      await tester.enterText(field(2), '');
      await tester.pump();
      await tester.tap(find.text(AppStrings.updateProfile));
      await tester.runFrames();

      expect(sent('PATCH', ApiEndpoints.userMe), [
        {'name': 'Asha Verma', 'email': ''},
      ]);
    });

    testWidgets('the letter follows the name, and ✕ empties it',
        (tester) async {
      await openEdit(tester);
      final avatar = find.byType(UserAvatar);
      expect(
        find.descendant(of: avatar, matching: find.text('A')),
        findsOneWidget,
      );

      await tester.enterText(field(0), 'Ravi');
      await tester.pump();
      expect(
        find.descendant(of: avatar, matching: find.text('R')),
        findsOneWidget,
      );

      await tester.tap(find.byTooltip(AppStrings.clear));
      await tester.pump();
      expect(tester.widget<TextField>(field(0)).controller!.text, isEmpty);
      expect(
        find.descendant(of: avatar, matching: find.byIcon(Icons.person_rounded)),
        findsOneWidget,
      );
    });

    testWidgets('mistakes are shown, and nothing is sent', (tester) async {
      await openEdit(tester);
      await tester.enterText(field(0), 'A');
      await tester.enterText(field(2), 'asha@');
      await tester.pump();
      await tester.tap(find.text(AppStrings.updateProfile));
      await tester.runFrames();

      expect(find.text(AppStrings.nameRequired), findsOneWidget);
      expect(find.text(AppStrings.invalidEmail), findsOneWidget);
      expect(sent('PATCH', ApiEndpoints.userMe), isEmpty);

      // Typing again takes the message away.
      await tester.enterText(field(0), 'Asha');
      await tester.pump();
      expect(find.text(AppStrings.nameRequired), findsNothing);
    });

    testWidgets("Django's refusal is shown, and the changes stay",
        (tester) async {
      patchAnswer = FakeServer.json({
        'email': ['This email is already in use.'],
      }, status: 400);
      await openEdit(tester);
      await tester.enterText(field(2), 'taken@example.com');
      await tester.pump();
      await tester.tap(find.text(AppStrings.updateProfile));
      await tester.runFrames();

      expect(find.text('This email is already in use.'), findsOneWidget);
      expect(find.byType(EditProfileScreen), findsOneWidget);
      expect(
        tester.widget<TextField>(field(2)).controller!.text,
        'taken@example.com',
      );
    });

    testWidgets('leaving with changes asks first', (tester) async {
      await openEdit(tester);
      await tester.enterText(field(0), 'Asha Kumari');
      await tester.pump();

      await tester.pressBack();
      expect(find.text(AppStrings.discardTitle), findsOneWidget);
      await tester.tap(find.text(AppStrings.keepEditing));
      await tester.runFrames();
      expect(find.byType(EditProfileScreen), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Asha Kumari'), findsOneWidget);

      await tester.pressBack();
      await tester.tap(find.text(AppStrings.discard));
      await tester.runFrames();
      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(find.text('Asha Verma'), findsOneWidget);
      expect(sent('PATCH', ApiEndpoints.userMe), isEmpty);
    });

    testWidgets('leaving without changes just leaves', (tester) async {
      await openEdit(tester);
      await tester.pressBack();

      expect(find.text(AppStrings.discardTitle), findsNothing);
      expect(find.byType(ProfileScreen), findsOneWidget);
    });
  });

  group('delete account', () {
    Future<void> openDelete(WidgetTester tester, {FakePushMessages? push}) async {
      await openProfile(tester, push: push);
      await tester.scrollAndTap(find.text(AppStrings.account));
      await tester.tap(find.text(AppStrings.deleteAccount));
      await tester.runFrames();
      expect(find.byType(DeleteAccountScreen), findsOneWidget);
    }

    Future<void> deleteIt(WidgetTester tester) async {
      await tester.tap(find.text(AppStrings.deleteMyAccount));
      await tester.runFrames();
      expect(find.text(AppStrings.deleteConfirmMessage), findsOneWidget);
      await tester.tap(find.text(AppStrings.delete));
      await tester.runFrames();
    }

    testWidgets('says plainly what happens', (tester) async {
      await openDelete(tester);

      expect(find.text(AppStrings.deleteAccountIntro), findsOneWidget);
      for (final point in AppStrings.deleteAccountPoints) {
        expect(find.text(point), findsOneWidget);
      }
      expect(find.text(AppStrings.deleteAccountOpenOrder), findsOneWidget);
    });

    testWidgets('deleting logs out, and the login opens', (tester) async {
      final push = FakePushMessages();
      await openDelete(tester, push: push);
      expect(push.topics, {offersTopic});

      await deleteIt(tester);

      expect(sent('DELETE', ApiEndpoints.userMe), hasLength(1));
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.text(AppStrings.accountDeleted), findsOneWidget);
      // No more offers. Django already forgot the phone itself.
      expect(push.topics, isEmpty);
      expect(sent('POST', ApiEndpoints.removeDevice), isEmpty);
      expect(sent('POST', ApiEndpoints.logout), isEmpty);
    });

    testWidgets('Cancel deletes nothing', (tester) async {
      await openDelete(tester);
      await tester.tap(find.text(AppStrings.deleteMyAccount));
      await tester.runFrames();
      await tester.tap(find.text(AppStrings.cancel));
      await tester.runFrames();

      expect(sent('DELETE', ApiEndpoints.userMe), isEmpty);
      expect(find.byType(DeleteAccountScreen), findsOneWidget);
    });

    testWidgets('an open order stops it, with the reason', (tester) async {
      const reason = 'You have an open order. You can delete your account '
          'after it is delivered or cancelled.';
      deleteAnswer = FakeServer.json(
        {'detail': reason, 'code': 'open_order'},
        status: 409,
      );
      await openDelete(tester);

      await deleteIt(tester);

      expect(find.text(reason), findsOneWidget);
      expect(find.byType(DeleteAccountScreen), findsOneWidget);
      expect(button(tester, AppStrings.deleteMyAccount).isLoading, isFalse);
    });
  });

  group('feedback', () {
    Future<void> openFeedback(WidgetTester tester) async {
      await openProfile(tester);
      await tester.scrollAndTap(find.text(AppStrings.sendFeedback));
      expect(find.byType(FeedbackScreen), findsOneWidget);
    }

    const message = 'Please add more sweet shops near me.';

    testWidgets('sends what was chosen and written', (tester) async {
      await openFeedback(tester);
      await tester.tap(find.text(AppStrings.feedbackSuggestion));
      await tester.tap(find.byTooltip(AppStrings.starsOutOfFive(4)));
      await tester.enterText(find.byType(TextField), '  $message ');
      await tester.pump();
      await tester.tap(find.text(AppStrings.send));
      await tester.runFrames();

      expect(sent('POST', ApiEndpoints.feedback), [
        {
          'kind': 'suggestion',
          'stars': 4,
          'message': message,
          'app_version': '1.2.3',
          'platform': 'android',
        },
      ]);
      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(find.text(AppStrings.feedbackThanks), findsOneWidget);
    });

    testWidgets('stars are optional; the same star again takes them away',
        (tester) async {
      await openFeedback(tester);
      await tester.tap(find.text(AppStrings.feedbackProblem));
      await tester.tap(find.byTooltip(AppStrings.starsOutOfFive(3)));
      await tester.pump();
      expect(find.byIcon(Icons.star_rounded), findsNWidgets(3));
      await tester.tap(find.byTooltip(AppStrings.starsOutOfFive(3)));
      await tester.pump();
      expect(find.byIcon(Icons.star_rounded), findsNothing);

      await tester.enterText(find.byType(TextField), message);
      await tester.pump();
      await tester.tap(find.text(AppStrings.send));
      await tester.runFrames();

      final data = sent('POST', ApiEndpoints.feedback).single! as Map;
      expect(data['kind'], 'problem');
      expect(data.containsKey('stars'), isFalse);
    });

    testWidgets('what is missing is explained, nothing is sent',
        (tester) async {
      await openFeedback(tester);
      await tester.enterText(find.byType(TextField), 'Too short');
      await tester.pump();
      await tester.tap(find.text(AppStrings.send));
      await tester.runFrames();

      expect(find.text(AppStrings.feedbackKindRequired), findsOneWidget);
      expect(find.text(AppStrings.feedbackTooShort), findsOneWidget);
      expect(sent('POST', ApiEndpoints.feedback), isEmpty);
      expect(find.text('9/1000'), findsOneWidget);

      await tester.tap(find.text(AppStrings.feedbackOther));
      await tester.pump();
      expect(find.text(AppStrings.feedbackKindRequired), findsNothing);
    });

    testWidgets("Django's refusal is shown, and the message stays",
        (tester) async {
      const tooMany =
          'You sent a lot of feedback just now. Please try again in an hour.';
      feedbackAnswer = FakeServer.json({'detail': tooMany}, status: 429);
      await openFeedback(tester);
      await tester.tap(find.text(AppStrings.feedbackCompliment));
      await tester.enterText(find.byType(TextField), message);
      await tester.pump();
      await tester.tap(find.text(AppStrings.send));
      await tester.runFrames();

      expect(find.text(tooMany), findsOneWidget);
      expect(find.byType(FeedbackScreen), findsOneWidget);
      expect(find.widgetWithText(TextField, message), findsOneWidget);
    });

    testWidgets('leaving with a message asks first', (tester) async {
      await openFeedback(tester);
      await tester.enterText(find.byType(TextField), message);
      await tester.pump();

      await tester.pressBack();
      expect(find.text(AppStrings.discardTitle), findsOneWidget);
      await tester.tap(find.text(AppStrings.discard));
      await tester.runFrames();
      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(sent('POST', ApiEndpoints.feedback), isEmpty);
    });
  });

  group('about', () {
    testWidgets('shows the name and version, and the licences',
        (tester) async {
      await openProfile(tester);
      await tester.scrollAndTap(find.text(AppStrings.about));

      expect(find.byType(AboutScreen), findsOneWidget);
      expect(find.text(AppStrings.appName), findsOneWidget);
      expect(find.text(AppStrings.version('1.2.3')), findsOneWidget);

      await tester.tap(find.text(AppStrings.licences));
      await tester.runFrames();
      expect(find.byType(LicensePage), findsOneWidget);
    });
  });

  group('login', () {
    testWidgets('guests log in first', (tester) async {
      for (final screen in [
        AppRoutes.account,
        AppRoutes.editProfile,
        AppRoutes.deleteAccount,
        AppRoutes.settings,
        AppRoutes.notificationSettings,
        AppRoutes.feedback,
      ]) {
        await tester.pumpApp(server);
        router(tester).go(screen);
        await tester.runFrames();
        expect(find.byType(LoginScreen), findsOneWidget, reason: screen);
        // After that the profile, so that there is a way back.
        expect(
          tester.widget<LoginScreen>(find.byType(LoginScreen)).from,
          AppRoutes.profile,
        );
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('About is for everybody', (tester) async {
      await tester.pumpApp(server);
      router(tester).go(AppRoutes.about);
      await tester.runFrames();

      expect(find.byType(AboutScreen), findsOneWidget);
    });
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('fits a small phone with large letters (${mode.name})',
        (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await openProfile(
        tester,
        brightness: mode,
        phoneSize: const Size(320, 568),
      );
      expect(find.byType(LightDarkSwitch), findsOneWidget);

      for (final screen in [
        AppRoutes.account,
        AppRoutes.deleteAccount,
        AppRoutes.settings,
        AppRoutes.notificationSettings,
        AppRoutes.about,
      ]) {
        unawaited(router(tester).push(screen));
        await tester.runFrames();
        await tester.pressBack();
      }

      // With the error messages too.
      unawaited(router(tester).push(AppRoutes.editProfile));
      await tester.runFrames();
      await tester.enterText(field(0), 'A');
      await tester.pump();
      await tester.tap(find.text(AppStrings.updateProfile));
      await tester.runFrames();
      expect(find.text(AppStrings.nameRequired), findsOneWidget);
      router(tester).go(AppRoutes.profile);
      await tester.runFrames();

      unawaited(router(tester).push(AppRoutes.feedback));
      await tester.runFrames();
      await tester.scrollAndTap(find.text(AppStrings.send));
      expect(find.text(AppStrings.feedbackTooShort), findsOneWidget);
    });
  }
}
