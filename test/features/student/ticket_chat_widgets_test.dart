import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studenthub_app/features/student/data/ticket_conversation.dart';
import 'package:studenthub_app/features/student/ui/ticket_chat_widgets.dart';
import 'package:studenthub_app/l10n/app_localizations.dart';

import 'ticket_conversation_test.dart' show overviewJson;

Future<void> pump(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('ChatComposer', () {
    testWidgets('sends the message and clears the box', (tester) async {
      final sent = <String>[];
      await pump(
        tester,
        ChatComposer(
          overview: TicketOverview.fromJson(overviewJson(stage: 'in_progress')),
          busy: false,
          notSolved: false,
          onSend: (message) async {
            sent.add(message);
            return true;
          },
          onNewTicket: () {},
        ),
      );

      await tester.enterText(find.byType(TextField), 'It still fails');
      await tester.pump();
      await tester.tap(find.byTooltip('Send'));
      await tester.pumpAndSettle();

      expect(sent, ['It still fails']);
      expect(find.text('It still fails'), findsNothing);
      expect(find.text('Sending a message opens this request again.'), findsNothing);
    });

    testWidgets('warns that a message reopens a resolved request', (tester) async {
      await pump(
        tester,
        ChatComposer(
          overview: TicketOverview.fromJson(overviewJson()),
          busy: false,
          notSolved: true,
          onSend: (_) async => true,
          onNewTicket: () {},
        ),
      );

      expect(find.text('Sending a message opens this request again.'), findsOneWidget);
      expect(find.text('Tell us what is still not working…'), findsOneWidget);
    });

    testWidgets('points to a new ticket when the request cannot be reopened', (tester) async {
      var newTicket = 0;
      await pump(
        tester,
        ChatComposer(
          overview: TicketOverview.fromJson(
            overviewJson(stage: 'closed', actions: {'can_close': false, 'can_reopen': false, 'new_ticket': true}),
          ),
          busy: false,
          notSolved: false,
          onSend: (_) async => true,
          onNewTicket: () => newTicket++,
        ),
      );

      expect(find.byType(TextField), findsNothing);
      await tester.tap(find.text('New ticket'));
      expect(newTicket, 1);
    });
  });

  group('SolvedCard', () {
    Widget card({required bool answeredYes, Object? feedback, void Function(int)? onRate}) => SolvedCard(
      overview: TicketOverview.fromJson(overviewJson(feedback: feedback)),
      answeredYes: answeredYes,
      busy: false,
      onYes: () {},
      onNo: () {},
      onRate: onRate ?? (_) {},
    );

    testWidgets('asks whether the problem is solved', (tester) async {
      await pump(tester, card(answeredYes: false));

      expect(find.text('Did this solve your problem?'), findsOneWidget);
      expect(find.text('Yes, thanks'), findsOneWidget);
      expect(find.text('No, still not fixed'), findsOneWidget);
    });

    testWidgets('after yes, asks for the rating the server waits for', (tester) async {
      final ratings = <int>[];
      await pump(tester, card(answeredYes: true, feedback: {'state': 'awaiting'}, onRate: ratings.add));

      expect(find.text('Great! How did we do?'), findsOneWidget);
      await tester.tap(find.byTooltip('4 of 5 stars'));
      expect(ratings, [4]);
    });

    testWidgets('after yes without a rating to give, says thanks', (tester) async {
      await pump(tester, card(answeredYes: true));

      expect(find.text('Glad it is sorted. Thank you!'), findsOneWidget);
    });

    testWidgets('shows the rating already given', (tester) async {
      await pump(
        tester,
        card(answeredYes: false, feedback: {'state': 'submitted', 'rating': 5, 'comments': null, 'rated_at': 'x'}),
      );

      expect(find.text('You rated our support'), findsOneWidget);
      expect(find.bySemanticsLabel('5 of 5 stars'), findsOneWidget);
    });
  });
}
