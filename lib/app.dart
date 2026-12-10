import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/auth/auth_controller.dart';
import 'core/auth/current_user.dart';
import 'core/config/app_config.dart';
import 'core/config/server_config.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/ui/login_screen.dart';
import 'features/auth/ui/splash_screen.dart';
import 'features/shell/role_shell.dart';
import 'l10n/app_localizations.dart';

class StudentHubApp extends ConsumerWidget {
  const StudentHubApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Students see the app in their college's colour once signed in; sign-in and staff keep the
    // application colour.
    final user = ref.watch(authControllerProvider).value;
    final student = user != null && user.role == Role.student ? user : null;

    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).productName,
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(collegeAppColor(student?.college, ref.watch(appColorProvider))),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      // Screens are light, so the status bar's icons are dark; the splash and login screens,
      // on the application colour, switch them to white.
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent),
        child: child!,
      ),
      home: const _Gate(),
    );
  }
}

/// Picks the screen from the session: loading, signed out, or the role's shell.
/// A cross-fade between them keeps the hand-over from the loading screen smooth.
class _Gate extends ConsumerWidget {
  const _Gate();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ServerConfig.isSet) return const _Message();

    final config = ref.watch(appConfigProvider);
    final auth = ref.watch(authControllerProvider);

    final Widget screen;
    if (config.hasError || auth.hasError) {
      screen = _Message(
        onRetry: () {
          ref.invalidate(appConfigProvider);
          ref.invalidate(authControllerProvider);
        },
      );
    } else if (config.isLoading || auth.isLoading) {
      screen = const SplashScreen();
    } else if (auth.value == null) {
      screen = const LoginScreen();
    } else {
      screen = RoleShell(key: ValueKey(auth.value!.id), user: auth.value!);
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      switchInCurve: Curves.easeOutCubic,
      child: KeyedSubtree(key: ValueKey(screen.runtimeType), child: screen),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({this.onRetry});

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset('assets/branding/student_hub_logo.png', width: 72),
              const SizedBox(height: 20),
              Text(onRetry == null ? l10n.serverNotSet : l10n.signInNetworkError, textAlign: TextAlign.center),
              if (onRetry != null) ...[
                const SizedBox(height: 20),
                FilledButton(onPressed: onRetry, child: Text(l10n.retry)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
