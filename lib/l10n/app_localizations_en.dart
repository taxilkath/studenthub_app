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
  String get signInNetworkError => 'Couldn\'t reach Student Hub. Check your connection and try again.';

  @override
  String get microsoftSignInFailed =>
      'Microsoft sign-in didn\'t finish. Please try again, or ask Student Support if your account isn\'t set up yet.';

  @override
  String get serverNotSet => 'This build has no server address. Run it with --dart-define=SERVER_URL=https://…';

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
  String get stageMessageReceived => 'We\'ve received your request. Someone from the team will pick it up soon.';

  @override
  String get stageMessageInProgress => 'Our team is working on this. We\'ll update you here.';

  @override
  String get stageMessageWaitingForYou => 'We\'ve replied and need something from you. Open the ticket to answer.';

  @override
  String get stageMessageResolved => 'We think this is sorted. If it isn\'t, open the ticket and let us know.';

  @override
  String get stageMessageClosed => 'This ticket is closed. Open it if you still need help.';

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
  String get noTicketsYetHint => 'When you raise a request, you can follow it here.';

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
  String get justNow => 'just now';

  @override
  String minutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count minutes ago', one: '1 minute ago');
    return '$_temp0';
  }

  @override
  String hoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count hours ago', one: '1 hour ago');
    return '$_temp0';
  }

  @override
  String get yesterday => 'yesterday';

  @override
  String daysAgo(int count) {
    return '$count days ago';
  }

  @override
  String get requestReceived => 'Received';

  @override
  String get requestWithTeam => 'With the team';

  @override
  String get requestInProgress => 'Being worked on';

  @override
  String get requestWaitingForYou => 'Waiting for you';

  @override
  String get requestOnHold => 'On hold';

  @override
  String get requestReview => 'Being reviewed';

  @override
  String get requestResolved => 'Resolved';

  @override
  String get requestClosed => 'Closed';

  @override
  String get requestNoteReceived => 'We have your request and will pass it to the right team.';

  @override
  String get requestNoteWithTeam => 'The team has your request and will start on it soon.';

  @override
  String get requestNoteInProgress => 'Someone is working on your request.';

  @override
  String get requestNoteWaitingForYou => 'We have asked you something. Reply below to continue.';

  @override
  String get requestNoteOnHold => 'Your request is on hold for now. We will pick it up again.';

  @override
  String get requestNoteReview => 'Your request is being reviewed before we continue.';

  @override
  String get requestNoteResolved => 'We think this is fixed. If it is not, you can reopen it.';

  @override
  String get requestNoteClosed => 'This request is closed.';

  @override
  String get ticketLoadError => 'Couldn\'t load this ticket. Check your connection and try again.';

  @override
  String get noMessagesYet => 'No messages yet. Write below to contact the team.';

  @override
  String get you => 'You';

  @override
  String get studentSupport => 'Student Support';

  @override
  String get today => 'Today';

  @override
  String get yesterdayTitle => 'Yesterday';

  @override
  String get writeMessage => 'Write a message…';

  @override
  String get tellUsWhatIsWrong => 'Tell us what is still not working…';

  @override
  String get message => 'Message';

  @override
  String get send => 'Send';

  @override
  String get sendingReopens => 'Sending a message opens this request again.';

  @override
  String get cannotReopen =>
      'This request is closed and cannot be reopened. Raise a new ticket if you still need help.';

  @override
  String get newTicket => 'New ticket';

  @override
  String get didThisSolve => 'Did this solve your problem?';

  @override
  String get yesThanks => 'Yes, thanks';

  @override
  String get noStillNotFixed => 'No, still not fixed';

  @override
  String get greatHowDidWeDo => 'Great! How did we do?';

  @override
  String get gladItIsSorted => 'Glad it is sorted. Thank you!';

  @override
  String get youRatedOurSupport => 'You rated our support';

  @override
  String starsOfFive(int count) {
    return '$count of 5 stars';
  }

  @override
  String get thanksForFeedback => 'Thank you for your feedback.';

  @override
  String get requestClosedNotice => 'Your request is closed.';

  @override
  String get somethingWentWrong => 'Something went wrong. Please try again.';

  @override
  String get ticketDetails => 'Ticket details';

  @override
  String get details => 'Details';

  @override
  String get files => 'Files';

  @override
  String get fromTeam => 'From the team';

  @override
  String get openFileFailed => 'Couldn\'t open this file.';

  @override
  String get yourAgentIsOnline => 'Your agent is online';

  @override
  String get agentsOnline => 'Agents online';

  @override
  String get showLess => 'Show less';

  @override
  String askCategoryNamed(String name) {
    return 'Hi $name. What do you need help with? Type a few words or pick a category.';
  }

  @override
  String get askCategory => 'What do you need help with? Type a few words or pick a category.';

  @override
  String get askSubCategory => 'Which of these is it?';

  @override
  String get askSite => 'Which site are you at?';

  @override
  String get askDescription => 'Tell us what happened. A sentence or two is enough, and you can add photos.';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get skipped => 'Skipped';

  @override
  String get skip => 'Skip';

  @override
  String get done => 'Done';

  @override
  String get change => 'Change';

  @override
  String changeAnswer(String answer) {
    return 'Change: $answer';
  }

  @override
  String showAllCount(int count) {
    return 'Show all $count';
  }

  @override
  String get searchRequestHint => 'Type a few words, e.g. ID card';

  @override
  String get descriptionHint => 'What happened? At least 10 characters';

  @override
  String get answerHint => 'Your answer';

  @override
  String get nothingMatches => 'Nothing matches. Pick a category, then choose Others.';

  @override
  String get descriptionTooShort => 'Please write at least 10 characters.';

  @override
  String get wholeNumber => 'Please enter a whole number.';

  @override
  String get pleaseAnswer => 'Please answer to go on.';

  @override
  String get chooseDate => 'Choose a date';

  @override
  String get chooseDateTime => 'Choose a date and time';

  @override
  String get hereIsYourRequest => 'Here is your request. Send it?';

  @override
  String get subject => 'Subject';

  @override
  String get addPhotoOrFile => 'Add a photo or file';

  @override
  String get adding => 'Adding…';

  @override
  String get sendRequest => 'Send request';

  @override
  String get sending => 'Sending…';

  @override
  String get requestNotSent => 'Your request could not be sent. Please try again.';

  @override
  String sentAsTicket(String number) {
    return 'Sent as ticket #$number';
  }

  @override
  String get sentNote => 'We will reply in Student Hub and by email. You can add to it from the ticket at any time.';

  @override
  String get startAnother => 'Start another request';

  @override
  String get creatingOff => 'Raising requests is switched off. Please contact Student Support.';

  @override
  String get newRequestUnavailable => 'New request is not available right now. Please try again in a moment.';

  @override
  String uploadFailed(String name) {
    return 'Couldn\'t add $name. Please try again.';
  }

  @override
  String removeFile(String name) {
    return 'Remove $name';
  }

  @override
  String get studentHubTyping => 'Student Hub is typing';

  @override
  String get searchHelpArticles => 'Search help articles…';

  @override
  String resultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count results', one: '1 result');
    return '$_temp0';
  }

  @override
  String answerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count answers', one: '1 answer');
    return '$_temp0';
  }

  @override
  String get noArticlesMatch => 'No help articles match your search.';

  @override
  String get articlesUnavailable => 'These help articles are not available.';

  @override
  String get noArticlesYet => 'There are no help articles yet.';

  @override
  String get topics => 'Topics';

  @override
  String get answers => 'Answers';

  @override
  String get articleUnavailable => 'This help article is not available.';

  @override
  String get attachments => 'Attachments';

  @override
  String get wasThisHelpful => 'Was this helpful?';

  @override
  String get feedbackFailed => 'Your answer could not be saved. Please try again.';

  @override
  String get thanksForTelling => 'Thank you for telling us.';

  @override
  String get stillNeedHelp => 'Still need help?';

  @override
  String get raiseARequest => 'Raise a request';

  @override
  String get watchVideo => 'Watch the video';

  @override
  String get contactItSupport => 'Contact IT Support';

  @override
  String contactItSupportHint(String college) {
    return 'For technical help, email the $college IT team.';
  }
}
