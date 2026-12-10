import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studenthub_app/core/ui/session_html.dart';
import 'package:studenthub_app/features/student/data/knowledge_base.dart';
import 'package:studenthub_app/features/student/ui/help_articles_screen.dart';
import 'package:studenthub_app/l10n/app_localizations.dart';

class MockKnowledgeBaseApi extends Mock implements KnowledgeBaseApi {}

final answerJson = {
  'id': 12,
  'title': 'How to Connect to the wifi',
  'body': '<p>Pick <strong>LSST-Students</strong>.</p>',
  'updated_at': '2026-11-03T09:00:00Z',
  'path': [
    {'id': 1, 'title': 'IT'},
    {'id': 4, 'title': 'Wi-Fi'},
  ],
  'attachments': [
    {'id': 77, 'filename': 'wifi-guide.pdf', 'size': 52000},
  ],
  'helpful': null,
};

void main() {
  test('reads a topic with its path, sub-topics and answers', () {
    final topic = KbTopic.fromJson({
      'topic': {
        'id': 4,
        'title': 'Wi-Fi',
        'path': [
          {'id': 1, 'title': 'IT'},
        ],
      },
      'topics': [
        {'id': 9, 'title': 'Eduroam', 'icon': 'f1eb', 'answer_count': 3},
      ],
      'answers': [
        {'id': 12, 'title': 'How to Connect to the wifi'},
      ],
    });

    expect(topic.title, 'Wi-Fi');
    expect(topic.path.single.title, 'IT');
    expect(topic.topics.single.answerCount, 3);
    expect(kbTopicIcon(topic.topics.single.icon), Icons.wifi);
    expect(topic.answers.single.id, 12);
  });

  test('the top level has no topic of its own', () {
    final top = KbTopic.fromJson({'topic': null, 'topics': [], 'answers': []});

    expect(top.id, isNull);
    expect(top.path, isEmpty);
  });

  test('reads an answer', () {
    final answer = KbAnswer.fromJson(answerJson);

    expect(answer.path.map((crumb) => crumb.title), ['IT', 'Wi-Fi']);
    expect(answer.attachments.single.filename, 'wifi-guide.pdf');
    expect(answer.helpful, isNull);
    expect(answer.updatedAt, isNotNull);
  });

  test("a picture's size comes from its attribute, else its style", () {
    expect(htmlLength('24', null, 'width'), 24);
    expect(htmlLength('24px', null, 'width'), 24);
    expect(htmlLength(null, 'height: 10px; width: 32.5px', 'width'), 32.5);
    expect(htmlLength(null, 'max-width: 100px', 'width'), isNull);
    expect(htmlLength(null, null, 'width'), isNull);
  });

  test('links between answers open them in the app', () {
    expect(linkedAnswerId('/mobile/knowledge-base/answers/42'), 42);
    expect(linkedAnswerId('https://example.com/answers/42'), isNull);
    expect(linkedAnswerId('#'), isNull);
  });

  testWidgets('an answer shows its text and files, and saves "Was this helpful?"', (tester) async {
    final api = MockKnowledgeBaseApi();
    when(() => api.answer(12)).thenAnswer((_) async => KbAnswer.fromJson(answerJson));
    when(() => api.feedback(12, helpful: true)).thenAnswer((_) async => true);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [knowledgeBaseApiProvider.overrideWithValue(api)],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: HelpAnswerScreen(answerId: 12),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('How to Connect to the wifi'), findsWidgets);
    expect(find.text('wifi-guide.pdf'), findsOneWidget);
    expect(find.text('Was this helpful?'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Yes'), 200);
    await tester.tap(find.text('Yes'));
    await tester.pumpAndSettle();

    verify(() => api.feedback(12, helpful: true)).called(1);
    expect(find.text('Thank you for telling us.'), findsOneWidget);
  });
}
