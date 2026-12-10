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
    return 'Hello, $name';
  }

  @override
  String get comingNext => 'This screen is being built next.';

  @override
  String get greetingNoName => 'Hello';

  @override
  String get howCanWeHelp => 'How can we help today?';

  @override
  String get yourLatestTicket => 'Your latest ticket';

  @override
  String updatedAt(String time) {
    return 'Updated $time';
  }

  @override
  String get viewTicket => 'View ticket';

  @override
  String get stageMessageReceived =>
      'We\'ve received your request. Someone from the team will pick it up soon.';

  @override
  String get stageMessageInProgress =>
      'Our team is working on this. We\'ll update you here.';

  @override
  String get stageMessageWaitingForYou =>
      'We\'ve replied and need something from you. Open the ticket to answer.';

  @override
  String get stageMessageResolved =>
      'We think this is sorted. If it isn\'t, open the ticket and let us know.';

  @override
  String get stageMessageClosed =>
      'This ticket is closed. If you still need help, start a new request.';

  @override
  String get myAccount => 'My account';

  @override
  String get stageNew => 'New';

  @override
  String get stageInProgress => 'In progress';

  @override
  String get stageWaitingForYou => 'Waiting for you';

  @override
  String get stageResolved => 'Resolved';

  @override
  String get stageClosed => 'Closed';

  @override
  String get noTicketsYet => 'No tickets yet';

  @override
  String get noTicketsYetHint =>
      'When you raise a request, you can follow it here.';

  @override
  String get noTicketsMatch => 'No tickets match your search.';

  @override
  String get ticketsLoadError => 'Couldn\'t load your tickets.';

  @override
  String get popularAnswers => 'Popular answers';

  @override
  String get quickLinks => 'Quick links';

  @override
  String get helpArticles => 'Help articles';

  @override
  String get searchTickets => 'Search by title or number';

  @override
  String get sortLatestChange => 'Latest change';

  @override
  String get sortState => 'State';

  @override
  String get showMore => 'Show more';

  @override
  String get conversation => 'Conversation';

  @override
  String get justNow => 'just now';

  @override
  String minutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String hoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String get yesterday => 'yesterday';

  @override
  String daysAgo(int count) {
    return '$count days ago';
  }
}
