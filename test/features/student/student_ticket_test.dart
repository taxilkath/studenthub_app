import 'package:flutter_test/flutter_test.dart';
import 'package:studenthub_app/features/student/data/student_ticket.dart';
import 'package:studenthub_app/features/student/ui/student_tickets_screen.dart';

StudentTicket ticket(
  int id,
  TicketStage stage,
  DateTime updatedAt, {
  String title = 'Ticket',
  String number = '1000',
}) => StudentTicket(id: id, number: number, title: title, updatedAt: updatedAt, stage: stage);

void main() {
  group('ticketStage, as the web app decides it', () {
    test('Student Hub\'s state names', () {
      expect(ticketStage(state: '1. New', stateType: 'new'), TicketStage.received);
      expect(ticketStage(state: '2. Assigned', stateType: 'open'), TicketStage.inProgress);
      expect(ticketStage(state: '4. Awaiting user Response', stateType: 'open'), TicketStage.waitingForYou);
      expect(ticketStage(state: '5. Resolved', stateType: 'open'), TicketStage.resolved);
      expect(ticketStage(state: 'closed', stateType: 'closed'), TicketStage.closed);
      expect(ticketStage(state: 'merged', stateType: 'merged'), TicketStage.closed);
    });

    test('a closed type wins over the name', () {
      expect(ticketStage(state: '5. Resolved', stateType: 'closed'), TicketStage.closed);
    });
  });

  test('reads a ticket from the list endpoint', () {
    final parsed = StudentTicket.fromJson({
      'id': 7,
      'number': 31007,
      'title': 'New ID card',
      'updated_at': '2026-12-10T10:00:00Z',
      'state': '4. Awaiting user Response',
      'state_type': 'open',
    });

    expect(parsed.number, '31007');
    expect(parsed.stage, TicketStage.waitingForYou);
    expect(parsed.updatedAt.isUtc, isFalse);
  });

  test('search finds by title or number, with or without #', () {
    final card = ticket(1, TicketStage.received, DateTime(2026), title: 'New ID Card', number: '31007');

    expect(card.matches('id card'), isTrue);
    expect(card.matches('#3100'), isTrue);
    expect(card.matches('library'), isFalse);
    expect(card.matches('  '), isTrue);
  });

  test('sort by state keeps the latest change first within each stage', () {
    final older = ticket(1, TicketStage.inProgress, DateTime(2026, 1, 1));
    final newer = ticket(2, TicketStage.inProgress, DateTime(2026, 1, 3));
    final closed = ticket(3, TicketStage.closed, DateTime(2026, 1, 5));
    final fresh = ticket(4, TicketStage.received, DateTime(2026, 1, 2));
    final tickets = [older, closed, newer, fresh];

    expect(sortTickets(tickets, TicketSort.latestChange).map((t) => t.id), [3, 2, 4, 1]);
    expect(sortTickets(tickets, TicketSort.state).map((t) => t.id), [4, 2, 1, 3]);
  });

  test('quick links keep only web links with a label', () {
    final links = QuickLink.fromSetting([
      {'label': 'Moodle', 'url': 'https://www.moodle.lsst.ac/login'},
      {'label': ' ', 'url': 'https://lsst.ac'},
      {'label': 'Mail', 'url': 'mailto:help@lsst.ac'},
      {'label': 'Broken', 'url': 'not a link'},
      'not a link at all',
    ]);

    expect(links.map((link) => link.label), ['Moodle']);
    expect(links.single.site, 'moodle.lsst.ac');
    expect(QuickLink.fromSetting(null), isEmpty);
  });
}
