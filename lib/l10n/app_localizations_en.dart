// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get productName => 'Student Hub';

  @override
  String get tagline => 'Support for LSST, UKBC and FSB students and staff';

  @override
  String get welcomeBack => 'Welcome back!';

  @override
  String get useWorkOrSchoolAccount => 'Use your work or school account.';

  @override
  String get signInWithMicrosoft => 'Sign in with Microsoft';

  @override
  String get adminLocalLogin => 'Admin / local login';

  @override
  String get or => 'or';

  @override
  String get usernameOrEmail => 'Username or email';

  @override
  String get password => 'Password';

  @override
  String get required => 'This field is required.';

  @override
  String get signIn => 'Sign in';

  @override
  String get signOut => 'Sign out';

  @override
  String get signInNetworkError =>
      'Couldn\'t reach Student Hub. Check your connection and try again.';

  @override
  String get microsoftSignInFailed =>
      'Microsoft sign-in didn\'t finish. Please try again, or ask Student Support if your account isn\'t set up yet.';

  @override
  String get serverNotSet =>
      'This build has no server address. Run it with --dart-define=SERVER_URL=https://…';

  @override
  String get retry => 'Try again';

  @override
  String get home => 'Home';

  @override
  String get newRequest => 'New request';

  @override
  String get tickets => 'Tickets';

  @override
  String get overviews => 'Overviews';

  @override
  String get search => 'Search';

  @override
  String get notifications => 'Notifications';

  @override
  String get admin => 'Admin';

  @override
  String get account => 'Account';

  @override
  String greeting(String name) {
    return 'How can we help, $name?';
  }

  @override
  String get comingNext => 'This screen is being built next.';
}
