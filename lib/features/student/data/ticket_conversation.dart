/// The student's view of one ticket: where it stands and what they can do
/// (GET /api/v1/studenthub/customer_tickets/:id, Service::StudenthubCustomerTicket::Overview),
/// and its messages (Zammad's GraphQL `ticketArticles`, which hides internal notes from students).
library;

/// The server's stages for a student's request (studenthubCustomerTicket.ts).
enum RequestStage {
  received,
  withTeam,
  inProgress,
  waitingForYou,
  onHold,
  review,
  resolved,
  closed;

  static RequestStage parse(String? value) => switch (value) {
    'with_team' => withTeam,
    'in_progress' => inProgress,
    'waiting_for_you' => waitingForYou,
    'on_hold' => onHold,
    'review' => review,
    'resolved' => resolved,
    'closed' => closed,
    _ => received,
  };

  bool get isDone => this == resolved || this == closed;
}

class TicketField {
  const TicketField({required this.label, required this.value});

  final String label;
  final String value;
}

class TicketFile {
  const TicketFile({
    required this.id,
    required this.articleId,
    required this.filename,
    required this.size,
    required this.contentType,
    required this.fromTeam,
    required this.url,
  });

  factory TicketFile.fromJson(Map<String, dynamic> json) => TicketFile(
    id: json['id'] as int,
    articleId: json['article_id'] as int,
    filename: json['filename'] as String? ?? '',
    size: (json['size'] as num?)?.toInt() ?? 0,
    contentType: json['content_type'] as String?,
    fromTeam: json['from_team'] == true,
    url: json['url'] as String? ?? '',
  );

  final int id;
  final int articleId;
  final String filename;
  final int size;
  final String? contentType;
  final bool fromTeam;
  final String url;
}

/// The student's rating of the support: still awaited, or given.
class TicketFeedback {
  const TicketFeedback({required this.submitted, this.rating});

  static TicketFeedback? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final submitted = json['state'] == 'submitted';
    return TicketFeedback(submitted: submitted, rating: submitted ? (json['rating'] as num?)?.toInt() : null);
  }

  final bool submitted;
  final int? rating;

  bool get awaiting => !submitted;
}

class TicketOverview {
  const TicketOverview({
    required this.id,
    required this.number,
    required this.title,
    required this.stage,
    required this.fields,
    required this.files,
    required this.canClose,
    required this.canReopen,
    required this.mustRaiseNew,
    required this.feedback,
  });

  factory TicketOverview.fromJson(Map<String, dynamic> json) {
    final actions = json['actions'] as Map<String, dynamic>? ?? const {};
    final progress = json['progress'] as Map<String, dynamic>? ?? const {};

    return TicketOverview(
      id: json['id'] as int,
      number: '${json['number']}',
      title: json['title'] as String? ?? '',
      stage: RequestStage.parse(progress['stage'] as String?),
      fields: [
        for (final field in (json['fields'] as List<dynamic>? ?? const []).cast<Map<String, dynamic>>())
          if ('${field['value'] ?? ''}'.trim().isNotEmpty)
            TicketField(label: '${field['label'] ?? ''}', value: '${field['value']}'),
      ],
      files: (json['files'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>()
          .map(TicketFile.fromJson)
          .toList(),
      canClose: actions['can_close'] == true,
      canReopen: actions['can_reopen'] == true,
      mustRaiseNew: actions['new_ticket'] == true,
      feedback: TicketFeedback.fromJson(json['feedback']),
    );
  }

  final int id;
  final String number;
  final String title;
  final RequestStage stage;
  final List<TicketField> fields;
  final List<TicketFile> files;
  final bool canClose;
  final bool canReopen;

  /// Closed for good: a message can't reopen it, so the student raises a new ticket.
  final bool mustRaiseNew;
  final TicketFeedback? feedback;
}

class ArticleAttachment {
  const ArticleAttachment({required this.id, required this.name, required this.size, this.type});

  final int id;
  final String name;
  final int size;
  final String? type;

  bool get isImage => type?.startsWith('image/') ?? false;
}

enum ArticleSide { student, team, system }

/// A message in the conversation.
class Article {
  const Article({
    required this.id,
    required this.body,
    required this.isHtml,
    required this.side,
    required this.authorName,
    required this.authorId,
    required this.createdAt,
    required this.attachments,
  });

  factory Article.fromGraphql(Map<String, dynamic> node) {
    final author = node['author'] as Map<String, dynamic>?;
    final sender = (node['sender'] as Map<String, dynamic>?)?['name'] as String?;

    return Article(
      id: node['internalId'] as int,
      body: node['bodyWithUrls'] as String? ?? '',
      isHtml: node['contentType'] == 'text/html',
      side: switch (sender) {
        'Customer' => ArticleSide.student,
        'System' => ArticleSide.system,
        _ => ArticleSide.team,
      },
      authorName: (author?['fullname'] as String?)?.trim() ?? '',
      authorId: author?['id'] as String?,
      createdAt: DateTime.parse(node['createdAt'] as String).toLocal(),
      attachments: [
        for (final file
            in (node['attachmentsWithoutInline'] as List<dynamic>? ?? const []).cast<Map<String, dynamic>>())
          ArticleAttachment(
            id: file['internalId'] as int,
            name: file['name'] as String? ?? '',
            size: int.tryParse('${file['size'] ?? 0}') ?? 0,
            type: file['type'] as String?,
          ),
      ],
    );
  }

  final int id;
  final String body;
  final bool isHtml;
  final ArticleSide side;
  final String authorName;
  final String? authorId;
  final DateTime createdAt;
  final List<ArticleAttachment> attachments;
}

/// "2.4 MB", "830 KB".
String fileSize(int bytes) {
  if (bytes >= 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  if (bytes >= 1024) return '${(bytes / 1024).round()} KB';
  return '$bytes B';
}
