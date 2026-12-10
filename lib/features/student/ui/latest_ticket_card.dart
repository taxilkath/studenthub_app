import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/relative_time.dart';
import '../../../l10n/app_localizations.dart';
import '../data/student_ticket.dart';

/// Home's latest ticket (design C3): the newest one the student raised and how far it has come,
/// on the application colour, in three steps: Received, In progress (or Waiting for you),
/// Resolved (or Closed).
class LatestTicketCard extends StatelessWidget {
  const LatestTicketCard({required this.ticket, required this.onTap, super.key});

  final StudentTicket ticket;
  final VoidCallback onTap;

  int get _currentStep {
    if (ticket.isDone) return 2;
    if (ticket.stage == TicketStage.received) return 0;
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final appColor = Theme.of(context).colorScheme.primary;
    final steps = [
      l10n.stepReceived,
      ticket.stage == TicketStage.waitingForYou ? l10n.stageWaitingForYou : l10n.stageInProgress,
      ticket.stage == TicketStage.closed ? l10n.stageClosed : l10n.stageResolved,
    ];
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Material(
      color: appColor,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: DefaultTextStyle(
            style: const TextStyle(color: Colors.white, fontFamily: 'Inter'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${l10n.yourLatestTicket} · #${ticket.number}',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 13),
                      ),
                    ),
                    Text(
                      relativeTime(l10n, ticket.updatedAt),
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(ticket.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 14),
                Row(
                  children: [
                    for (final (index, step) in steps.indexed) ...[
                      if (index > 0) const SizedBox(width: 6),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _StepBar(reached: index <= _currentStep, delay: (120 * index).ms, still: reduceMotion),
                            const SizedBox(height: 6),
                            Text(
                              step,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: index == _currentStep ? FontWeight.w700 : FontWeight.w400,
                                color: index > _currentStep ? Colors.white.withValues(alpha: 0.7) : Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A step's bar fills from the left, one step after the other.
class _StepBar extends StatelessWidget {
  const _StepBar({required this.reached, required this.delay, required this.still});

  final bool reached;
  final Duration delay;
  final bool still;

  @override
  Widget build(BuildContext context) {
    final track = Container(
      height: 6,
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.25), borderRadius: BorderRadius.circular(3)),
    );
    if (!reached) return track;

    final fill = Container(
      height: 6,
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(3)),
    );
    return Stack(
      children: [
        track,
        if (still)
          fill
        else
          fill.animate().scaleX(begin: 0, alignment: Alignment.centerLeft, delay: delay, duration: 450.ms, curve: Curves.easeOutCubic),
      ],
    );
  }
}
