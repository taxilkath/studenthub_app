import '../../../core/auth/college.dart';

/// Where a student's ticket stands. Student Hub's states are named "4. Awaiting user Response",
/// "5. Resolved" and so on, and "5. Resolved" is an open state in Zammad, so the names decide as
/// well as the state types (as `studenthubTicketStage.ts` in the web app). Declared in the order
/// the Tickets tab sorts by state.
enum TicketStage { received, inProgress, waitingForYou, resolved, closed }

TicketStage ticketStage({required String state, required String stateType}) {
  if (stateType == 'closed' || stateType == 'merged') return TicketStage.closed;

  final name = state.toLowerCase();
  if (name.contains('resolved')) return TicketStage.resolved;
  if (name.contains('waiting')) return TicketStage.waitingForYou;
  if (stateType == 'new') return TicketStage.received;
  return TicketStage.inProgress;
}

/// A ticket the student raised, as `/api/v1/studenthub/customer_tickets` lists it.
class StudentTicket {
  const StudentTicket({
    required this.id,
    required this.number,
    required this.title,
    required this.updatedAt,
    required this.stage,
  });

  factory StudentTicket.fromJson(Map<String, dynamic> json) => StudentTicket(
    id: json['id'] as int,
    number: '${json['number']}',
    title: json['title'] as String? ?? '',
    updatedAt: DateTime.parse(json['updated_at'] as String).toLocal(),
    stage: ticketStage(state: json['state'] as String? ?? '', stateType: json['state_type'] as String? ?? ''),
  );

  final int id;
  final String number;
  final String title;
  final DateTime updatedAt;
  final TicketStage stage;

  bool get isDone => stage == TicketStage.resolved || stage == TicketStage.closed;

  bool matches(String search) {
    final words = search.trim().toLowerCase();
    if (words.isEmpty) return true;
    return title.toLowerCase().contains(words) || number.contains(words.replaceFirst('#', ''));
  }
}

class TicketPage {
  const TicketPage({required this.tickets, required this.more});

  factory TicketPage.fromJson(Map<String, dynamic> json) => TicketPage(
    tickets: (json['tickets'] as List).cast<Map<String, dynamic>>().map(StudentTicket.fromJson).toList(),
    more: json['more'] == true,
  );

  final List<StudentTicket> tickets;
  final bool more;
}

class PopularAnswer {
  const PopularAnswer({required this.id, required this.title});

  factory PopularAnswer.fromJson(Map<String, dynamic> json) =>
      PopularAnswer(id: json['id'] as int, title: json['title'] as String? ?? '');

  final int id;
  final String title;
}

class QuickLink {
  const QuickLink({required this.label, required this.url});

  final String label;
  final Uri url;

  /// The site a link leads to, shown under its label ("lsst.ac").
  String get site => url.host.replaceFirst(RegExp(r'^www\.'), '');

  /// The college the link is for, when its label or site names one ("LSST Connect").
  College? get college => College.named(label) ?? College.named(site);

  /// Whether a student of [college] sees the link: links for no college show to everyone, and
  /// everything shows while the student's college is unknown.
  bool isFor(College? college) => college == null || this.college == null || this.college == college;

  /// Admins' links under Manage → Mobile app (`studenthub_mobile_quick_links`), web links only.
  static List<QuickLink> fromSetting(Object? setting) {
    if (setting is! List) return const [];
    return setting
        .whereType<Map<String, dynamic>>()
        .map((link) => (label: '${link['label'] ?? ''}'.trim(), url: Uri.tryParse('${link['url'] ?? ''}')))
        .where(
          (link) => link.label.isNotEmpty && link.url != null && const {'http', 'https'}.contains(link.url!.scheme),
        )
        .where((link) => link.url!.host.isNotEmpty)
        .map((link) => QuickLink(label: link.label, url: link.url!))
        .toList();
  }
}
