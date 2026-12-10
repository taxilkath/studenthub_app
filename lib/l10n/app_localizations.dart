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
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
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
  /// **'This ticket is closed. Open it if you still need help.'**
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

  /// No description provided for @requestReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get requestReceived;

  /// No description provided for @requestWithTeam.
  ///
  /// In en, this message translates to:
  /// **'With the team'**
  String get requestWithTeam;

  /// No description provided for @requestInProgress.
  ///
  /// In en, this message translates to:
  /// **'Being worked on'**
  String get requestInProgress;

  /// No description provided for @requestWaitingForYou.
  ///
  /// In en, this message translates to:
  /// **'Waiting for you'**
  String get requestWaitingForYou;

  /// No description provided for @requestOnHold.
  ///
  /// In en, this message translates to:
  /// **'On hold'**
  String get requestOnHold;

  /// No description provided for @requestReview.
  ///
  /// In en, this message translates to:
  /// **'Being reviewed'**
  String get requestReview;

  /// No description provided for @requestResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get requestResolved;

  /// No description provided for @requestClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get requestClosed;

  /// No description provided for @requestNoteReceived.
  ///
  /// In en, this message translates to:
  /// **'We have your request and will pass it to the right team.'**
  String get requestNoteReceived;

  /// No description provided for @requestNoteWithTeam.
  ///
  /// In en, this message translates to:
  /// **'The team has your request and will start on it soon.'**
  String get requestNoteWithTeam;

  /// No description provided for @requestNoteInProgress.
  ///
  /// In en, this message translates to:
  /// **'Someone is working on your request.'**
  String get requestNoteInProgress;

  /// No description provided for @requestNoteWaitingForYou.
  ///
  /// In en, this message translates to:
  /// **'We have asked you something. Reply below to continue.'**
  String get requestNoteWaitingForYou;

  /// No description provided for @requestNoteOnHold.
  ///
  /// In en, this message translates to:
  /// **'Your request is on hold for now. We will pick it up again.'**
  String get requestNoteOnHold;

  /// No description provided for @requestNoteReview.
  ///
  /// In en, this message translates to:
  /// **'Your request is being reviewed before we continue.'**
  String get requestNoteReview;

  /// No description provided for @requestNoteResolved.
  ///
  /// In en, this message translates to:
  /// **'We think this is fixed. If it is not, you can reopen it.'**
  String get requestNoteResolved;

  /// No description provided for @requestNoteClosed.
  ///
  /// In en, this message translates to:
  /// **'This request is closed.'**
  String get requestNoteClosed;

  /// No description provided for @ticketLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this ticket. Check your connection and try again.'**
  String get ticketLoadError;

  /// No description provided for @noMessagesYet.
  ///
  /// In en, this message translates to:
  /// **'No messages yet. Write below to contact the team.'**
  String get noMessagesYet;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @studentSupport.
  ///
  /// In en, this message translates to:
  /// **'Student Support'**
  String get studentSupport;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterdayTitle.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterdayTitle;

  /// No description provided for @writeMessage.
  ///
  /// In en, this message translates to:
  /// **'Write a message…'**
  String get writeMessage;

  /// No description provided for @tellUsWhatIsWrong.
  ///
  /// In en, this message translates to:
  /// **'Tell us what is still not working…'**
  String get tellUsWhatIsWrong;

  /// No description provided for @message.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get message;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @sendingReopens.
  ///
  /// In en, this message translates to:
  /// **'Sending a message opens this request again.'**
  String get sendingReopens;

  /// No description provided for @cannotReopen.
  ///
  /// In en, this message translates to:
  /// **'This request is closed and cannot be reopened. Raise a new ticket if you still need help.'**
  String get cannotReopen;

  /// No description provided for @newTicket.
  ///
  /// In en, this message translates to:
  /// **'New ticket'**
  String get newTicket;

  /// No description provided for @didThisSolve.
  ///
  /// In en, this message translates to:
  /// **'Did this solve your problem?'**
  String get didThisSolve;

  /// No description provided for @yesThanks.
  ///
  /// In en, this message translates to:
  /// **'Yes, thanks'**
  String get yesThanks;

  /// No description provided for @noStillNotFixed.
  ///
  /// In en, this message translates to:
  /// **'No, still not fixed'**
  String get noStillNotFixed;

  /// No description provided for @greatHowDidWeDo.
  ///
  /// In en, this message translates to:
  /// **'Great! How did we do?'**
  String get greatHowDidWeDo;

  /// No description provided for @gladItIsSorted.
  ///
  /// In en, this message translates to:
  /// **'Glad it is sorted. Thank you!'**
  String get gladItIsSorted;

  /// No description provided for @youRatedOurSupport.
  ///
  /// In en, this message translates to:
  /// **'You rated our support'**
  String get youRatedOurSupport;

  /// No description provided for @starsOfFive.
  ///
  /// In en, this message translates to:
  /// **'{count} of 5 stars'**
  String starsOfFive(int count);

  /// No description provided for @thanksForFeedback.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your feedback.'**
  String get thanksForFeedback;

  /// No description provided for @requestClosedNotice.
  ///
  /// In en, this message translates to:
  /// **'Your request is closed.'**
  String get requestClosedNotice;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get somethingWentWrong;

  /// No description provided for @ticketDetails.
  ///
  /// In en, this message translates to:
  /// **'Ticket details'**
  String get ticketDetails;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @files.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get files;

  /// No description provided for @fromTeam.
  ///
  /// In en, this message translates to:
  /// **'From the team'**
  String get fromTeam;

  /// No description provided for @openFileFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open this file.'**
  String get openFileFailed;

  /// No description provided for @yourAgentIsOnline.
  ///
  /// In en, this message translates to:
  /// **'Your agent is online'**
  String get yourAgentIsOnline;

  /// No description provided for @agentsOnline.
  ///
  /// In en, this message translates to:
  /// **'Agents online'**
  String get agentsOnline;

  /// No description provided for @showLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get showLess;

  /// No description provided for @askCategoryNamed.
  ///
  /// In en, this message translates to:
  /// **'Hi {name}. What do you need help with? Type a few words or pick a category.'**
  String askCategoryNamed(String name);

  /// No description provided for @askCategory.
  ///
  /// In en, this message translates to:
  /// **'What do you need help with? Type a few words or pick a category.'**
  String get askCategory;

  /// No description provided for @askSubCategory.
  ///
  /// In en, this message translates to:
  /// **'Which of these is it?'**
  String get askSubCategory;

  /// No description provided for @askSite.
  ///
  /// In en, this message translates to:
  /// **'Which site are you at?'**
  String get askSite;

  /// No description provided for @askDescription.
  ///
  /// In en, this message translates to:
  /// **'Tell us what happened. A sentence or two is enough, and you can add photos.'**
  String get askDescription;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @skipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get skipped;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @changeAnswer.
  ///
  /// In en, this message translates to:
  /// **'Change: {answer}'**
  String changeAnswer(String answer);

  /// No description provided for @showAllCount.
  ///
  /// In en, this message translates to:
  /// **'Show all {count}'**
  String showAllCount(int count);

  /// No description provided for @searchRequestHint.
  ///
  /// In en, this message translates to:
  /// **'Type a few words, e.g. ID card'**
  String get searchRequestHint;

  /// No description provided for @descriptionHint.
  ///
  /// In en, this message translates to:
  /// **'What happened? At least 10 characters'**
  String get descriptionHint;

  /// No description provided for @answerHint.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get answerHint;

  /// No description provided for @nothingMatches.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches. Pick a category, then choose Others.'**
  String get nothingMatches;

  /// No description provided for @descriptionTooShort.
  ///
  /// In en, this message translates to:
  /// **'Please write at least 10 characters.'**
  String get descriptionTooShort;

  /// No description provided for @wholeNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a whole number.'**
  String get wholeNumber;

  /// No description provided for @pleaseAnswer.
  ///
  /// In en, this message translates to:
  /// **'Please answer to go on.'**
  String get pleaseAnswer;

  /// No description provided for @chooseDate.
  ///
  /// In en, this message translates to:
  /// **'Choose a date'**
  String get chooseDate;

  /// No description provided for @chooseDateTime.
  ///
  /// In en, this message translates to:
  /// **'Choose a date and time'**
  String get chooseDateTime;

  /// No description provided for @hereIsYourRequest.
  ///
  /// In en, this message translates to:
  /// **'Here is your request. Send it?'**
  String get hereIsYourRequest;

  /// No description provided for @subject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get subject;

  /// No description provided for @addPhotoOrFile.
  ///
  /// In en, this message translates to:
  /// **'Add a photo or file'**
  String get addPhotoOrFile;

  /// No description provided for @adding.
  ///
  /// In en, this message translates to:
  /// **'Adding…'**
  String get adding;

  /// No description provided for @sendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get sendRequest;

  /// No description provided for @sending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get sending;

  /// No description provided for @requestNotSent.
  ///
  /// In en, this message translates to:
  /// **'Your request could not be sent. Please try again.'**
  String get requestNotSent;

  /// No description provided for @sentAsTicket.
  ///
  /// In en, this message translates to:
  /// **'Sent as ticket #{number}'**
  String sentAsTicket(String number);

  /// No description provided for @sentNote.
  ///
  /// In en, this message translates to:
  /// **'We will reply in Student Hub and by email. You can add to it from the ticket at any time.'**
  String get sentNote;

  /// No description provided for @startAnother.
  ///
  /// In en, this message translates to:
  /// **'Start another request'**
  String get startAnother;

  /// No description provided for @creatingOff.
  ///
  /// In en, this message translates to:
  /// **'Raising requests is switched off. Please contact Student Support.'**
  String get creatingOff;

  /// No description provided for @newRequestUnavailable.
  ///
  /// In en, this message translates to:
  /// **'New request is not available right now. Please try again in a moment.'**
  String get newRequestUnavailable;

  /// No description provided for @uploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t add {name}. Please try again.'**
  String uploadFailed(String name);

  /// No description provided for @removeFile.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String removeFile(String name);

  /// No description provided for @studentHubTyping.
  ///
  /// In en, this message translates to:
  /// **'Student Hub is typing'**
  String get studentHubTyping;

  /// No description provided for @searchHelpArticles.
  ///
  /// In en, this message translates to:
  /// **'Search help articles…'**
  String get searchHelpArticles;

  /// No description provided for @resultCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 result} other{{count} results}}'**
  String resultCount(int count);

  /// No description provided for @answerCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 answer} other{{count} answers}}'**
  String answerCount(int count);

  /// No description provided for @noArticlesMatch.
  ///
  /// In en, this message translates to:
  /// **'No help articles match your search.'**
  String get noArticlesMatch;

  /// No description provided for @articlesUnavailable.
  ///
  /// In en, this message translates to:
  /// **'These help articles are not available.'**
  String get articlesUnavailable;

  /// No description provided for @noArticlesYet.
  ///
  /// In en, this message translates to:
  /// **'There are no help articles yet.'**
  String get noArticlesYet;

  /// No description provided for @topics.
  ///
  /// In en, this message translates to:
  /// **'Topics'**
  String get topics;

  /// No description provided for @answers.
  ///
  /// In en, this message translates to:
  /// **'Answers'**
  String get answers;

  /// No description provided for @articleUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This help article is not available.'**
  String get articleUnavailable;

  /// No description provided for @attachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get attachments;

  /// No description provided for @wasThisHelpful.
  ///
  /// In en, this message translates to:
  /// **'Was this helpful?'**
  String get wasThisHelpful;

  /// No description provided for @feedbackFailed.
  ///
  /// In en, this message translates to:
  /// **'Your answer could not be saved. Please try again.'**
  String get feedbackFailed;

  /// No description provided for @thanksForTelling.
  ///
  /// In en, this message translates to:
  /// **'Thank you for telling us.'**
  String get thanksForTelling;

  /// No description provided for @stillNeedHelp.
  ///
  /// In en, this message translates to:
  /// **'Still need help?'**
  String get stillNeedHelp;

  /// No description provided for @raiseARequest.
  ///
  /// In en, this message translates to:
  /// **'Raise a request'**
  String get raiseARequest;

  /// No description provided for @watchVideo.
  ///
  /// In en, this message translates to:
  /// **'Watch the video'**
  String get watchVideo;

  /// No description provided for @contactItSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact IT Support'**
  String get contactItSupport;

  /// No description provided for @contactItSupportHint.
  ///
  /// In en, this message translates to:
  /// **'For technical help, email the {college} IT team.'**
  String contactItSupportHint(String college);
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en'].contains(locale.languageCode);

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
