import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @productName.
  ///
  /// In en, this message translates to:
  /// **'Student Hub'**
  String get productName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Support for LSST, UKBC and FSB students and staff'**
  String get tagline;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back!'**
  String get welcomeBack;

  /// No description provided for @useWorkOrSchoolAccount.
  ///
  /// In en, this message translates to:
  /// **'Use your work or school account.'**
  String get useWorkOrSchoolAccount;

  /// No description provided for @signInWithMicrosoft.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Microsoft'**
  String get signInWithMicrosoft;

  /// No description provided for @adminLocalLogin.
  ///
  /// In en, this message translates to:
  /// **'Admin / local login'**
  String get adminLocalLogin;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get or;

  /// No description provided for @usernameOrEmail.
  ///
  /// In en, this message translates to:
  /// **'Username or email'**
  String get usernameOrEmail;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get required;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signInNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach Student Hub. Check your connection and try again.'**
  String get signInNetworkError;

  /// No description provided for @microsoftSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Microsoft sign-in didn\'t finish. Please try again, or ask Student Support if your account isn\'t set up yet.'**
  String get microsoftSignInFailed;

  /// No description provided for @serverNotSet.
  ///
  /// In en, this message translates to:
  /// **'This build has no server address. Run it with --dart-define=SERVER_URL=https://…'**
  String get serverNotSet;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @newRequest.
  ///
  /// In en, this message translates to:
  /// **'New request'**
  String get newRequest;

  /// No description provided for @tickets.
  ///
  /// In en, this message translates to:
  /// **'Tickets'**
  String get tickets;

  /// No description provided for @overviews.
  ///
  /// In en, this message translates to:
  /// **'Overviews'**
  String get overviews;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @admin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get admin;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @greeting.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String greeting(String name);

  /// No description provided for @comingNext.
  ///
  /// In en, this message translates to:
  /// **'This screen is being built next.'**
  String get comingNext;

  /// No description provided for @greetingNoName.
  ///
  /// In en, this message translates to:
  /// **'Hello'**
  String get greetingNoName;

  /// No description provided for @howCanWeHelp.
  ///
  /// In en, this message translates to:
  /// **'How can we help today?'**
  String get howCanWeHelp;

  /// No description provided for @yourLatestTicket.
  ///
  /// In en, this message translates to:
  /// **'Your latest ticket'**
  String get yourLatestTicket;

  /// No description provided for @updatedAt.
  ///
  /// In en, this message translates to:
  /// **'Updated {time}'**
  String updatedAt(String time);

  /// No description provided for @viewTicket.
  ///
  /// In en, this message translates to:
  /// **'View ticket'**
  String get viewTicket;

  /// No description provided for @stageMessageReceived.
  ///
  /// In en, this message translates to:
  /// **'We\'ve received your request. Someone from the team will pick it up soon.'**
  String get stageMessageReceived;

  /// No description provided for @stageMessageInProgress.
  ///
  /// In en, this message translates to:
  /// **'Our team is working on this. We\'ll update you here.'**
  String get stageMessageInProgress;

  /// No description provided for @stageMessageWaitingForYou.
  ///
  /// In en, this message translates to:
  /// **'We\'ve replied and need something from you. Open the ticket to answer.'**
  String get stageMessageWaitingForYou;

  /// No description provided for @stageMessageResolved.
  ///
  /// In en, this message translates to:
  /// **'We think this is sorted. If it isn\'t, open the ticket and let us know.'**
  String get stageMessageResolved;

  /// No description provided for @stageMessageClosed.
  ///
  /// In en, this message translates to:
  /// **'This ticket is closed. If you still need help, start a new request.'**
  String get stageMessageClosed;

  /// No description provided for @myAccount.
  ///
  /// In en, this message translates to:
  /// **'My account'**
  String get myAccount;

  /// No description provided for @stageNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get stageNew;

  /// No description provided for @stageInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get stageInProgress;

  /// No description provided for @stageWaitingForYou.
  ///
  /// In en, this message translates to:
  /// **'Waiting for you'**
  String get stageWaitingForYou;

  /// No description provided for @stageResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get stageResolved;

  /// No description provided for @stageClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get stageClosed;

  /// No description provided for @noTicketsYet.
  ///
  /// In en, this message translates to:
  /// **'No tickets yet'**
  String get noTicketsYet;

  /// No description provided for @noTicketsYetHint.
  ///
  /// In en, this message translates to:
  /// **'When you raise a request, you can follow it here.'**
  String get noTicketsYetHint;

  /// No description provided for @noTicketsMatch.
  ///
  /// In en, this message translates to:
  /// **'No tickets match your search.'**
  String get noTicketsMatch;

  /// No description provided for @ticketsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your tickets.'**
  String get ticketsLoadError;

  /// No description provided for @popularAnswers.
  ///
  /// In en, this message translates to:
  /// **'Popular answers'**
  String get popularAnswers;

  /// No description provided for @quickLinks.
  ///
  /// In en, this message translates to:
  /// **'Quick links'**
  String get quickLinks;

  /// No description provided for @helpArticles.
  ///
  /// In en, this message translates to:
  /// **'Help articles'**
  String get helpArticles;

  /// No description provided for @searchTickets.
  ///
  /// In en, this message translates to:
  /// **'Search by title or number'**
  String get searchTickets;

  /// No description provided for @sortLatestChange.
  ///
  /// In en, this message translates to:
  /// **'Latest change'**
  String get sortLatestChange;

  /// No description provided for @sortState.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get sortState;

  /// No description provided for @showMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get showMore;

  /// No description provided for @conversation.
  ///
  /// In en, this message translates to:
  /// **'Conversation'**
  String get conversation;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get justNow;

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute ago} other{{count} minutes ago}}'**
  String minutesAgo(int count);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour ago} other{{count} hours ago}}'**
  String hoursAgo(int count);

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'yesterday'**
  String get yesterday;

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} days ago'**
  String daysAgo(int count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
