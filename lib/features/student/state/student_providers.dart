import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../data/student_api.dart';
import '../data/student_ticket.dart';

final latestTicketProvider = FutureProvider<StudentTicket?>((ref) => ref.read(studentApiProvider).latestTicket());

final popularAnswersProvider = FutureProvider<List<PopularAnswer>>(
  (ref) => ref.read(studentApiProvider).popularAnswers(),
);

final quickLinksProvider = Provider<List<QuickLink>>(
  (ref) => QuickLink.fromSetting(ref.watch(appConfigProvider).value?.setting('studenthub_mobile_quick_links')),
);

class MyTickets {
  const MyTickets({required this.tickets, required this.page, required this.more, this.loadingMore = false});

  final List<StudentTicket> tickets;
  final int page;
  final bool more;
  final bool loadingMore;

  MyTickets copyWith({List<StudentTicket>? tickets, int? page, bool? more, bool? loadingMore}) => MyTickets(
    tickets: tickets ?? this.tickets,
    page: page ?? this.page,
    more: more ?? this.more,
    loadingMore: loadingMore ?? this.loadingMore,
  );
}

/// The Tickets tab's list, a page at a time.
class MyTicketsController extends AsyncNotifier<MyTickets> {
  @override
  Future<MyTickets> build() async {
    final first = await ref.read(studentApiProvider).tickets(page: 1);
    return MyTickets(tickets: first.tickets, page: 1, more: first.more);
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.more || current.loadingMore) return;

    state = AsyncData(current.copyWith(loadingMore: true));
    try {
      final next = await ref.read(studentApiProvider).tickets(page: current.page + 1);
      // A ticket changed meanwhile moves up and may come again on the next page.
      final known = current.tickets.map((ticket) => ticket.id).toSet();
      state = AsyncData(
        MyTickets(
          tickets: [...current.tickets, ...next.tickets.where((ticket) => !known.contains(ticket.id))],
          page: current.page + 1,
          more: next.more,
        ),
      );
    } catch (_) {
      state = AsyncData(current);
    }
  }
}

final myTicketsProvider = AsyncNotifierProvider<MyTicketsController, MyTickets>(MyTicketsController.new);
