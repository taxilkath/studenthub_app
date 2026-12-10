import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/student_api.dart';
import '../data/ticket_conversation.dart';
import 'student_providers.dart';

class TicketChat {
  const TicketChat({required this.overview, required this.articles, this.busy = false});

  final TicketOverview overview;
  final List<Article> articles;

  /// A reply, close or rating is on its way.
  final bool busy;

  TicketChat copyWith({TicketOverview? overview, List<Article>? articles, bool? busy}) =>
      TicketChat(overview: overview ?? this.overview, articles: articles ?? this.articles, busy: busy ?? this.busy);
}

/// Failed action, with the server's message for people when it gave one.
class TicketActionFailure implements Exception {
  const TicketActionFailure(this.message);

  final String? message;
}

/// One ticket's conversation while its screen is open. It looks for new messages every
/// [refreshEvery] (the web app gets them pushed; the app has no push yet).
class TicketChatController extends AsyncNotifier<TicketChat> {
  TicketChatController(this.ticketId);

  final int ticketId;

  static const refreshEvery = Duration(seconds: 20);

  StudentApi get _api => ref.read(studentApiProvider);

  @override
  Future<TicketChat> build() async {
    final timer = Timer.periodic(refreshEvery, (_) => refresh());
    ref.onDispose(timer.cancel);

    final (overview, articles) = await (_api.overview(ticketId), _api.articles(ticketId)).wait;
    return TicketChat(overview: overview, articles: articles);
  }

  /// Loads the ticket again, keeping what is shown if that fails.
  Future<void> refresh() async {
    final current = state.value;
    if (current == null || current.busy) return;
    try {
      final (overview, articles) = await (_api.overview(ticketId), _api.articles(ticketId)).wait;
      if (state.value?.busy ?? false) return;
      state = AsyncData(current.copyWith(overview: overview, articles: articles));
    } catch (_) {
      // Offline for a moment: the next refresh tries again.
    }
  }

  Future<void> reply(String message) => _run(TicketAction.reply, {'message': message.trim()}, reloadArticles: true);

  Future<void> close() => _run(TicketAction.close, const {});

  Future<void> rate(int rating) => _run(TicketAction.rating, {'rating': rating});

  Future<void> _run(TicketAction action, Map<String, dynamic> body, {bool reloadArticles = false}) async {
    final current = state.value;
    if (current == null || current.busy) return;

    state = AsyncData(current.copyWith(busy: true));
    try {
      final overview = await _api.act(ticketId, action, body);
      final articles = reloadArticles ? await _api.articles(ticketId) : current.articles;
      state = AsyncData(TicketChat(overview: overview, articles: articles));
      // Home and the Tickets tab show the ticket's state, which may have just changed.
      ref
        ..invalidate(latestTicketProvider)
        ..invalidate(myTicketsProvider);
    } catch (error) {
      state = AsyncData(current);
      throw TicketActionFailure(serverMessage(error));
    }
  }
}

final ticketChatProvider = AsyncNotifierProvider.autoDispose.family<TicketChatController, TicketChat, int>(
  TicketChatController.new,
);

/// Whether someone who can help with the ticket is online; nothing shown when unknown.
final ticketAgentsOnlineProvider = FutureProvider.autoDispose.family<({bool online, bool assigned})?, int>((
  ref,
  ticketId,
) async {
  try {
    return await ref.read(studentApiProvider).agentsOnline(ticketId);
  } catch (_) {
    return null;
  }
});
