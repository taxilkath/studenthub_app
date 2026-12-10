import 'package:flutter_test/flutter_test.dart';
import 'package:studenthub_app/core/ui/file_chip.dart';
import 'package:studenthub_app/features/student/data/ticket_conversation.dart';

Map<String, dynamic> overviewJson({
  String stage = 'resolved',
  Map<String, dynamic> actions = const {'can_close': true, 'can_reopen': true, 'new_ticket': false},
  Object? feedback,
}) => {
  'id': 42,
  'number': 887282,
  'title': 'Password Reset',
  'created_at': '2026-12-01T10:00:00Z',
  'last_team_reply_at': null,
  'fields': [
    {'name': 'category', 'label': 'Category', 'value': 'IT'},
    {'name': 'campus', 'label': 'Campus', 'value': ''},
  ],
  'progress': {'stage': stage, 'step': 3},
  'files': [
    {
      'id': 7,
      'article_id': 3,
      'filename': 'screenshot.png',
      'size': 2048,
      'content_type': 'image/png',
      'from_team': false,
      'created_at': '2026-12-01T10:00:00Z',
      'url': '/api/v1/ticket_attachment/42/3/7',
    },
  ],
  'actions': actions,
  'feedback': feedback,
};

void main() {
  group('RequestStage', () {
    test('reads every stage the server sends, and treats unknown ones as received', () {
      expect(RequestStage.parse('with_team'), RequestStage.withTeam);
      expect(RequestStage.parse('waiting_for_you'), RequestStage.waitingForYou);
      expect(RequestStage.parse('on_hold'), RequestStage.onHold);
      expect(RequestStage.parse('closed'), RequestStage.closed);
      expect(RequestStage.parse('something_new'), RequestStage.received);
    });

    test('only resolved and closed are done', () {
      expect(RequestStage.values.where((stage) => stage.isDone), [RequestStage.resolved, RequestStage.closed]);
    });
  });

  group('TicketOverview', () {
    test('reads the overview and leaves out empty fields', () {
      final overview = TicketOverview.fromJson(overviewJson());

      expect(overview.number, '887282');
      expect(overview.stage, RequestStage.resolved);
      expect(overview.fields.map((field) => field.label), ['Category']);
      expect(overview.files.single.filename, 'screenshot.png');
      expect(overview.canClose, isTrue);
      expect(overview.mustRaiseNew, isFalse);
      expect(overview.feedback, isNull);
    });

    test('reads awaited and submitted feedback', () {
      final awaiting = TicketOverview.fromJson(overviewJson(feedback: {'state': 'awaiting'}));
      final submitted = TicketOverview.fromJson(
        overviewJson(feedback: {'state': 'submitted', 'rating': 4, 'comments': null, 'rated_at': '2026-12-02'}),
      );

      expect(awaiting.feedback!.awaiting, isTrue);
      expect(submitted.feedback!.submitted, isTrue);
      expect(submitted.feedback!.rating, 4);
    });
  });

  group('Article', () {
    Map<String, dynamic> node({String sender = 'Agent', String contentType = 'text/html'}) => {
      'internalId': 3,
      'bodyWithUrls': '<p>Hello</p>',
      'contentType': contentType,
      'internal': false,
      'createdAt': '2026-12-01T10:00:00Z',
      'author': {'id': 'gid://zammad/User/5', 'fullname': ' Sam Agent '},
      'sender': {'name': sender},
      'attachmentsWithoutInline': [
        {'internalId': 9, 'name': 'form.pdf', 'size': '1536', 'type': 'application/pdf'},
      ],
    };

    test('puts the student on their side, the team and the system on theirs', () {
      expect(Article.fromGraphql(node(sender: 'Customer')).side, ArticleSide.student);
      expect(Article.fromGraphql(node()).side, ArticleSide.team);
      expect(Article.fromGraphql(node(sender: 'System')).side, ArticleSide.system);
    });

    test('reads the body, author and attachments', () {
      final article = Article.fromGraphql(node());

      expect(article.isHtml, isTrue);
      expect(article.authorName, 'Sam Agent');
      expect(article.attachments.single.size, 1536);
      expect(article.attachments.single.isImage, isFalse);
      expect(Article.fromGraphql(node(contentType: 'text/plain')).isHtml, isFalse);
    });
  });

  test('fileSize reads like people write it', () {
    expect(fileSize(512), '512 B');
    expect(fileSize(2048), '2 KB');
    expect(fileSize(2516582), '2.4 MB');
  });
}
