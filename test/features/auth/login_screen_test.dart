import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studenthub_app/core/auth/auth_controller.dart';
import 'package:studenthub_app/core/auth/current_user.dart';
import 'package:studenthub_app/core/config/app_config.dart';
import 'package:studenthub_app/features/auth/ui/login_screen.dart';
import 'package:studenthub_app/l10n/app_localizations.dart';

class FakeAuth extends AuthController {
  final attempts = <(String, String)>[];

  @override
  Future<CurrentUser?> build() async => null;

  @override
  Future<void> signIn({required String login, required String password}) async {
    attempts.add((login, password));
    throw const LoginFailure('The username or password is incorrect.');
  }
}

Future<FakeAuth> pumpLogin(WidgetTester tester, {required bool microsoft}) async {
  final auth = FakeAuth();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(() => auth),
        appConfigProvider.overrideWith(
          (ref) async => AppConfig({'auth_microsoft_office365': microsoft, 'studenthub_app_color': '#14234b'}),
        ),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: LoginScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return auth;
}

void main() {
  testWidgets('Microsoft comes first and the password form opens on request', (tester) async {
    await pumpLogin(tester, microsoft: true);

    expect(find.text('Sign in with Microsoft'), findsOneWidget);
    expect(find.text('Password'), findsNothing);

    await tester.tap(find.text('Admin / local login'));
    await tester.pumpAndSettle();

    expect(find.text('Password'), findsOneWidget);
  });

  testWidgets('without Microsoft the password form is open from the start', (tester) async {
    await pumpLogin(tester, microsoft: false);

    expect(find.text('Sign in with Microsoft'), findsNothing);
    expect(find.text('Password'), findsOneWidget);
  });

  testWidgets('shows the server\'s reason when sign-in fails', (tester) async {
    final auth = await pumpLogin(tester, microsoft: false);

    await tester.enterText(find.byType(TextFormField).first, ' sam ');
    await tester.enterText(find.byType(TextFormField).last, 'wrong');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(auth.attempts.single, ('sam', 'wrong'));
    expect(find.text('The username or password is incorrect.'), findsOneWidget);
  });

  testWidgets('empty fields are not sent', (tester) async {
    final auth = await pumpLogin(tester, microsoft: false);

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(auth.attempts, isEmpty);
    expect(find.text('This field is required.'), findsNWidgets(2));
  });
}
