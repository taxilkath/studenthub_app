import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/brand_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../data/student_ticket.dart';
import '../state/student_providers.dart';
import 'student_ticket_screen.dart';
import 'ticket_widgets.dart';

enum TicketSort { latestChange, state }

/// Puts the tickets in the chosen order: latest change first, or by stage (New, In progress,
/// Waiting for you, Resolved, Closed) with the latest change first within each.
List<StudentTicket> sortTickets(List<StudentTicket> tickets, TicketSort sort) {
  final byLatest = [...tickets]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  if (sort == TicketSort.latestChange) return byLatest;
  return byLatest..sort((a, b) => a.stage.index.compareTo(b.stage.index));
}

/// The Tickets tab: every ticket the student raised, with search and sort.
class StudentTicketsScreen extends ConsumerStatefulWidget {
  const StudentTicketsScreen({super.key});

  @override
  ConsumerState<StudentTicketsScreen> createState() => _StudentTicketsScreenState();
}

class _StudentTicketsScreenState extends ConsumerState<StudentTicketsScreen> {
  final _search = TextEditingController();
  TicketSort _sort = TicketSort.latestChange;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final myTickets = ref.watch(myTicketsProvider);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: l10n.searchTickets,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _search.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
                          icon: const Icon(Icons.close),
                          onPressed: () => setState(_search.clear),
                        ),
                  filled: true,
                  fillColor: BrandColors.card,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: BrandColors.line),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: BrandColors.line),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SegmentedButton<TicketSort>(
                showSelectedIcon: false,
                style: SegmentedButton.styleFrom(
                  backgroundColor: BrandColors.card,
                  foregroundColor: BrandColors.text,
                  selectedBackgroundColor: Theme.of(context).colorScheme.primary,
                  selectedForegroundColor: Colors.white,
                  side: const BorderSide(color: BrandColors.line),
                ),
                segments: [
                  ButtonSegment(value: TicketSort.latestChange, label: Text(l10n.sortLatestChange)),
                  ButtonSegment(value: TicketSort.state, label: Text(l10n.sortState)),
                ],
                selected: {_sort},
                onSelectionChanged: (selection) => setState(() => _sort = selection.single),
              ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => ref.refresh(myTicketsProvider.future),
            // While the list reloads, the tickets already shown stay.
            child: switch (myTickets) {
              AsyncValue(value: final value?) => _list(l10n, value),
              AsyncError() => _Message(text: l10n.ticketsLoadError, onRetry: () => ref.invalidate(myTicketsProvider)),
              _ => const Center(child: CircularProgressIndicator()),
            },
          ),
        ),
      ],
    );
  }

  Widget _list(AppLocalizations l10n, MyTickets myTickets) {
    final tickets = sortTickets(myTickets.tickets.where((ticket) => ticket.matches(_search.text)).toList(), _sort);
    if (myTickets.tickets.isEmpty) return _Message(text: l10n.noTicketsYet);
    if (tickets.isEmpty) return _Message(text: l10n.noTicketsMatch);

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      itemCount: tickets.length + (myTickets.more ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        if (index == tickets.length) {
          return OutlinedButton(
            onPressed: myTickets.loadingMore ? null : () => ref.read(myTicketsProvider.notifier).loadMore(),
            child: myTickets.loadingMore
                ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : Text(l10n.showMore),
          );
        }
        final ticket = tickets[index];
        return TicketTile(
          key: ValueKey(ticket.id),
          ticket: ticket,
          onTap: () => openStudentTicket(context, ticket),
        ).animate().fadeIn(delay: (30 * index.clamp(0, 10)).ms, duration: 250.ms).slideY(begin: 0.05);
      },
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.onRetry});

  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(32),
      children: [
        const SizedBox(height: 48),
        const Icon(Icons.confirmation_number_outlined, size: 48, color: BrandColors.textDim),
        const SizedBox(height: 12),
        Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(color: BrandColors.textDim),
        ),
        if (onRetry != null) ...[
          const SizedBox(height: 16),
          Center(
            child: TextButton(onPressed: onRetry, child: Text(AppLocalizations.of(context).retry)),
          ),
        ],
      ],
    );
  }
}
