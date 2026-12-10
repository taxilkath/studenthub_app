import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/brand_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../shell/shell_tab_request.dart';
import '../data/student_ticket.dart';
import '../data/ticket_conversation.dart';
import '../state/ticket_chat_controller.dart';
import 'request_stage.dart';
import 'ticket_chat_widgets.dart';

void openStudentTicket(BuildContext context, StudentTicket ticket) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => StudentTicketScreen(ticketId: ticket.id, number: ticket.number, title: ticket.title),
    ),
  );
}

/// A student's request as a chat (the web app's mobile ticket screen for students): where it
/// stands, the conversation, "Did this solve your problem?" and the message box.
class StudentTicketScreen extends ConsumerStatefulWidget {
  const StudentTicketScreen({required this.ticketId, required this.number, required this.title, super.key});

  final int ticketId;

  /// Shown in the header until the ticket has loaded.
  final String number;
  final String title;

  @override
  ConsumerState<StudentTicketScreen> createState() => _StudentTicketScreenState();
}

class _StudentTicketScreenState extends ConsumerState<StudentTicketScreen> {
  final _composerFocus = FocusNode();

  /// The student's answer to "Did this solve your problem?", for this visit.
  bool _answeredYes = false;
  bool _notSolved = false;

  @override
  void dispose() {
    _composerFocus.dispose();
    super.dispose();
  }

  TicketChatController get _chat => ref.read(ticketChatProvider(widget.ticketId).notifier);

  Future<bool> _attempt(Future<void> Function() action, {String? success}) async {
    final l10n = AppLocalizations.of(context);
    try {
      await action();
      if (success != null && mounted) showChatNotice(context, success);
      return true;
    } on TicketActionFailure catch (failure) {
      if (mounted) showChatNotice(context, failure.message ?? l10n.somethingWentWrong);
      return false;
    }
  }

  Future<bool> _send(String message) async {
    final sent = await _attempt(() => _chat.reply(message));
    if (sent) setState(() => _notSolved = false);
    return sent;
  }

  Future<void> _yes(TicketOverview overview) async {
    if (overview.stage == RequestStage.resolved && overview.canClose) {
      final closed = AppLocalizations.of(context).requestClosedNotice;
      if (!await _attempt(_chat.close, success: closed)) return;
    }
    setState(() => _answeredYes = true);
  }

  void _no(TicketOverview overview) {
    if (overview.canReopen) {
      setState(() => _notSolved = true);
      _composerFocus.requestFocus();
      return;
    }
    _newTicket();
  }

  void _newTicket() => ref.read(shellTabRequestProvider.notifier).open(studentNewRequestTab);

  void _showDetails(TicketOverview overview) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: BrandColors.card,
    builder: (_) => TicketDetailsSheet(overview: overview),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final chat = ref.watch(ticketChatProvider(widget.ticketId));
    final overview = chat.value?.overview;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        toolbarHeight: 64,
        title: _Header(
          ticketId: widget.ticketId,
          title: overview?.title ?? widget.title,
          number: overview?.number ?? widget.number,
          stage: overview?.stage,
        ),
        actions: [
          if (overview != null)
            IconButton(
              tooltip: l10n.ticketDetails,
              icon: const Icon(Icons.info_outline),
              onPressed: () => _showDetails(overview),
            ),
        ],
      ),
      body: switch (chat) {
        AsyncValue(value: final value?) => Column(
          children: [
            Expanded(child: _conversation(value)),
            ChatComposer(
              overview: value.overview,
              busy: value.busy,
              notSolved: _notSolved,
              focusNode: _composerFocus,
              onSend: _send,
              onNewTicket: _newTicket,
            ),
          ],
        ),
        AsyncError() => _LoadError(onRetry: () => ref.invalidate(ticketChatProvider(widget.ticketId))),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }

  /// Newest at the bottom; the list is built from the bottom up so it opens there.
  Widget _conversation(TicketChat chat) {
    final l10n = AppLocalizations.of(context);
    final overview = chat.overview;
    final showSolved = overview.stage.isDone && !_notSolved;

    final items = <Widget>[
      RequestStageNote(stage: overview.stage),
      if (chat.articles.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 32),
          child: Text(
            l10n.noMessagesYet,
            textAlign: TextAlign.center,
            style: const TextStyle(color: BrandColors.textDim),
          ),
        ),
      for (final (index, article) in chat.articles.indexed) ...[
        if (index == 0 || !_sameDay(chat.articles[index - 1].createdAt, article.createdAt))
          DaySeparator(key: ValueKey('day-${article.id}'), day: article.createdAt),
        ArticleBubble(
          key: ValueKey('article-${article.id}'),
          article: article,
          ticketId: overview.id,
        ).animate().fadeIn(duration: 220.ms).slideY(begin: 0.08, duration: 220.ms, curve: Curves.easeOutCubic),
      ],
      if (showSolved)
        SolvedCard(
          overview: overview,
          answeredYes: _answeredYes,
          busy: chat.busy,
          onYes: () => _yes(overview),
          onNo: () => _no(overview),
          onRate: (rating) => _attempt(() => _chat.rate(rating), success: l10n.thanksForFeedback),
        ).animate().fadeIn(duration: 250.ms),
    ];

    return RefreshIndicator(
      onRefresh: _chat.refresh,
      child: ListView(
        reverse: true,
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.all(16),
        children: items.reversed.toList(),
      ),
    );
  }

  static bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
}

class _Header extends ConsumerWidget {
  const _Header({required this.ticketId, required this.title, required this.number, required this.stage});

  final int ticketId;
  final String title;
  final String number;
  final RequestStage? stage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final online = ref.watch(ticketAgentsOnlineProvider(ticketId)).value;
    final status = stage;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: BrandColors.ink),
        ),
        Text(
          status == null ? '#$number' : '#$number · ${requestStageLabel(l10n, status)}',
          style: const TextStyle(fontSize: 12, color: BrandColors.textDim, fontWeight: FontWeight.w400),
        ),
        if (online != null && online.online)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(color: BrandColors.success, shape: BoxShape.circle),
              ),
              const SizedBox(width: 5),
              Text(
                online.assigned ? l10n.yourAgentIsOnline : l10n.agentsOnline,
                style: const TextStyle(fontSize: 12, color: BrandColors.success, fontWeight: FontWeight.w600),
              ),
            ],
          ).animate().fadeIn(duration: 250.ms),
      ],
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined, size: 48, color: BrandColors.textDim),
            const SizedBox(height: 12),
            Text(
              l10n.ticketLoadError,
              textAlign: TextAlign.center,
              style: const TextStyle(color: BrandColors.textDim),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: Text(l10n.retry)),
          ],
        ),
      ),
    );
  }
}
