import 'package:cash_client/auth/auth_api.dart';
import 'package:cash_client/auth/login_screen.dart';
import 'package:cash_client/common/brand_header.dart';
import 'package:cash_client/auth/session_manager.dart';
import 'package:cash_client/common/primary_button.dart';
import 'package:cash_client/settings/app_info.dart';
import 'package:cash_client/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../support/fakes.dart';

void main() {
  late MemorySessionStore store;
  late SessionManager sessions;

  Future<void> pumpLogin(
    WidgetTester tester,
    AuthApi api, {
    AppInfo appInfo = testAppInfo,
    Future<bool> Function(Uri link)? openLink,
  }) async {
    store = MemorySessionStore();
    sessions = SessionManager(
      deviceIds: const FakeDeviceId(),
      api: api, store: store);
    await sessions.restore();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: LoginScreen(
          sessions: sessions,
          appInfo: appInfo,
          openLink: openLink ?? (_) async => true,
        ),
      ),
    );
  }

  group('Forgot password? (design A)', () {
    const withResetSite = AppInfo(
      version: '1.0.0',
      buildNumber: '1',
      apiBaseUrl: testBaseUrl,
      creditUnionName: 'Tarkwa Credit Union',
      passwordResetUrl: 'https://reset.tarkwacu.com/password-reset',
    );

    Future<void> tapForgot(WidgetTester tester) async {
      final link = find.byKey(const Key('login.forgotPassword'));
      await tester.ensureVisible(link);
      await tester.tap(link);
      await tester.pumpAndSettle();
    }

    testWidgets('opens the reset website with the typed staff ID',
        (tester) async {
      final opened = <Uri>[];
      await pumpLogin(
        tester,
        fakeAuthApi(200, loginBody()),
        appInfo: withResetSite,
        openLink: (link) async {
          opened.add(link);
          return true;
        },
      );

      await tester.enterText(find.byKey(const Key('login.staffId')), '900102 ');
      await tapForgot(tester);

      expect(opened.single.toString(),
          'https://reset.tarkwacu.com/password-reset?staffId=900102');
      expect(find.byKey(const Key('login.resetNote')), findsNothing);
    });

    testWidgets('without a reset website, says to ask the office',
        (tester) async {
      final opened = <Uri>[];
      await pumpLogin(
        tester,
        fakeAuthApi(200, loginBody()),
        openLink: (link) async {
          opened.add(link);
          return true;
        },
      );

      await tapForgot(tester);

      expect(opened, isEmpty);
      expect(find.textContaining("hasn't set up password reset yet"),
          findsOneWidget);
    });

    testWidgets('says so when no browser opens it', (tester) async {
      await pumpLogin(
        tester,
        fakeAuthApi(200, loginBody()),
        appInfo: withResetSite,
        openLink: (_) async => false,
      );

      await tapForgot(tester);

      expect(find.textContaining("Couldn't open the password reset website"),
          findsOneWidget);
    });
  });

  // The test surface is short, so scroll the button into view first.
  Future<void> tapSubmit(WidgetTester tester) async {
    final submit = find.byKey(const Key('login.submit'));
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
  }

  Future<void> enterAndSubmit(
    WidgetTester tester, {
    String staffId = 'STF001',
    String password = 'secret',
  }) async {
    await tester.enterText(find.byKey(const Key('login.staffId')), staffId);
    await tester.enterText(find.byKey(const Key('login.password')), password);
    await tapSubmit(tester);
  }

  testWidgets('empty fields are flagged and nothing is sent', (tester) async {
    final requests = <http.Request>[];
    await pumpLogin(tester, fakeAuthApi(200, loginBody(), requests: requests));

    await tapSubmit(tester);

    expect(find.text('Enter your staff ID'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);
    expect(requests, isEmpty);
    expect(sessions.session, isNull);
  });

  testWidgets('a collector is signed in', (tester) async {
    await pumpLogin(tester, fakeAuthApi(200, loginBody()));

    await enterAndSubmit(tester);

    expect(sessions.session?.staffName, 'KOFI MENSAH');
    expect(store.session, isNotNull);
  });

  testWidgets('wrong credentials show a message and clear the password',
      (tester) async {
    await pumpLogin(
      tester,
      fakeAuthApi(401, errorBody(401, 'Invalid ID or password')),
    );

    await enterAndSubmit(tester, password: 'wrong');

    expect(find.text('Wrong staff ID or password.'), findsOneWidget);
    final password = tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(const Key('login.password')),
        matching: find.byType(EditableText),
      ),
    );
    expect(password.controller.text, isEmpty);
    expect(sessions.session, isNull);
  });

  testWidgets('an account with no mobile role is turned away',
      (tester) async {
    await pumpLogin(
      tester,
      fakeAuthApi(200, loginBody(roles: ['ADMINISTRATOR'])),
    );

    await enterAndSubmit(tester);

    expect(find.byKey(const Key('login.error')), findsOneWidget);
    expect(find.textContaining("can't use the mobile app"), findsOneWidget);
    expect(store.session, isNull);
    expect(sessions.session, isNull);
  });

  testWidgets('an account the backend refuses as not a collector is turned '
      'away', (tester) async {
    await pumpLogin(
      tester,
      fakeAuthApi(403, errorBody(403, 'Only collector accounts can sign in here')),
    );

    await enterAndSubmit(tester);

    // A 403 shows the backend's own message: the same answer also says a
    // collector's day was approved, or the account is on another phone.
    expect(find.text('Only collector accounts can sign in here'), findsOneWidget);
    expect(store.session, isNull);
  });

  group('messages in the header (Ben, 29 Dec 2026)', () {
    Future<void> refused(WidgetTester tester) async {
      await pumpLogin(
        tester,
        fakeAuthApi(403, errorBody(403, 'Only collector accounts can sign in here')),
      );
    }

    testWidgets("slide into the header; the form and button don't move",
        (tester) async {
      await refused(tester);
      // The header's height decides where the form starts.
      final headerBefore = tester.getSize(find.byType(BrandHeader));

      await enterAndSubmit(tester);

      expect(find.byKey(const Key('login.error')), findsOneWidget);
      expect(tester.getSize(find.byType(BrandHeader)), headerBefore);
    });

    testWidgets('a normal message goes after a few seconds', (tester) async {
      await refused(tester);
      await enterAndSubmit(tester);

      await tester.pump(const Duration(seconds: 5));
      expect(find.byKey(const Key('login.error')), findsOneWidget);

      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('login.error')), findsNothing);
    });

    testWidgets('tapping the message closes it', (tester) async {
      await refused(tester);
      await enterAndSubmit(tester);

      await tester.tap(find.byKey(const Key('login.error')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('login.error')), findsNothing);
    });

    testWidgets('a new attempt replaces the message', (tester) async {
      await refused(tester);
      await enterAndSubmit(tester);
      await tester.pump(const Duration(seconds: 4));

      await enterAndSubmit(tester);
      await tester.pump(const Duration(seconds: 4));

      expect(find.byKey(const Key('login.error')), findsOneWidget,
          reason: 'the second message has its own few seconds');
    });
  });

  testWidgets('the staff ID is trimmed before it is sent', (tester) async {
    await pumpLogin(tester, fakeAuthApi(200, loginBody()));

    await enterAndSubmit(tester, staffId: '  STF001 ');

    expect(sessions.session?.staffId, 'STF001');
  });

  testWidgets('no session-ended notice on a normal start', (tester) async {
    await pumpLogin(tester, fakeAuthApi(200, loginBody()));

    expect(find.byKey(const Key('login.notice')), findsNothing);
  });

  testWidgets('nothing under the Sign in button', (tester) async {
    await pumpLogin(tester, fakeAuthApi(200, loginBody()));

    // Removed 30 Dec 2026 (Ben): "Collectors only · Protected", since
    // managers and agents sign in too, and the version line, which
    // Settings already shows.
    expect(find.text('Collectors only'), findsNothing);
    expect(find.text('Protected'), findsNothing);
    expect(find.byKey(const Key('login.version')), findsNothing);
    expect(find.textContaining('Powered by Bynex Labs'), findsNothing);
  });

  testWidgets('the sign-in button is the primary button',
      (tester) async {
    await pumpLogin(tester, fakeAuthApi(200, loginBody()));

    expect(
      find.descendant(
        of: find.byKey(const Key('login.submit')),
        matching: find.byType(FilledButton),
      ),
      findsOneWidget,
    );
    expect(tester.widget(find.byKey(const Key('login.submit'))),
        isA<PrimaryButton>());
  });

  testWidgets('fits a 360dp phone without overflow, in both themes',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    for (final theme in [AppTheme.light, AppTheme.dark]) {
      store = MemorySessionStore();
      sessions = SessionManager(
      deviceIds: const FakeDeviceId(),
      api: fakeAuthApi(200, loginBody()), store: store);
      await sessions.restore();
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: LoginScreen(sessions: sessions, appInfo: testAppInfo),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets("shows the credit union's name from its config",
      (tester) async {
    final sessions = SessionManager(
      deviceIds: const FakeDeviceId(),
      api: fakeAuthApi(200, loginBody()),
      store: MemorySessionStore(),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: LoginScreen(
          sessions: sessions,
          appInfo: testAppInfo.forCreditUnion(
            name: 'Tarkwa Credit Union',
            backendBaseUrl: testBaseUrl,
          ),
        ),
      ),
    );

    expect(find.text('Tarkwa Credit Union'), findsOneWidget);
    // The tagline stays under the app name; the credit union is under
    // "Sign in".
    expect(find.text('Daily collections'), findsOneWidget);
  });
}
