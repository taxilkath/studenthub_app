import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/brand_colors.dart';
import '../../../core/ui/relative_time.dart';
import '../../../l10n/app_localizations.dart';
import '../data/student_ticket.dart';
import 'ticket_widgets.dart';

/// Home's latest ticket: the newest one the student raised, its status, and in one sentence
/// what that status means for them.
class LatestTicketCard extends StatelessWidget {
  const LatestTicketCard({required this.ticket, required this.onTap, super.key});

  final StudentTicket ticket;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final primary = Theme.of(context).colorScheme.primary;
    final colour = stageColour(context, ticket.stage);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    final status = Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: colour.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(stageIcon(ticket.stage), size: 20, color: colour),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              stageMessage(l10n, ticket.stage),
              style: const TextStyle(fontSize: 14, height: 1.35, color: BrandColors.text),
            ),
          ),
        ],
      ),
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.yourLatestTicket.toUpperCase(),
                      style: const TextStyle(
                        color: BrandColors.textDim,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                  StageChip(ticket.stage),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                ticket.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: BrandColors.ink, height: 1.25),
              ),
              const SizedBox(height: 4),
              Text(
                '#${ticket.number} · ${l10n.updatedAt(relativeTime(l10n, ticket.updatedAt))}',
                style: const TextStyle(color: BrandColors.textDim, fontSize: 13),
              ),
              const SizedBox(height: 14),
              if (reduceMotion)
                status
              else
                status
                    .animate()
                    .fadeIn(delay: 150.ms, duration: 300.ms)
                    .slideX(begin: 0.03, curve: Curves.easeOutCubic),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.viewTicket,
                        style: TextStyle(color: primary, fontWeight: FontWeight.w600),
                      ),
                      Icon(Icons.chevron_right, color: primary, size: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
