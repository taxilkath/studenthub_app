import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/brand_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../data/student_ticket.dart';
import 'ticket_widgets.dart';

void openStudentTicket(BuildContext context, StudentTicket ticket) {
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => StudentTicketScreen(ticket: ticket)));
}

/// A student's ticket. The conversation (design 1 "Chat") is the next step; for now it shows
/// what the list knows about the ticket.
class StudentTicketScreen extends ConsumerWidget {
  const StudentTicketScreen({required this.ticket, super.key});

  final StudentTicket ticket;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text('#${ticket.number}')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            ticket.title,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: BrandColors.ink),
          ),
          const SizedBox(height: 12),
          Align(alignment: Alignment.centerLeft, child: StageChip(ticket.stage)),
          const SizedBox(height: 24),
          Card(
            child: ListTile(
              leading: Icon(Icons.forum_outlined, color: Theme.of(context).colorScheme.primary),
              title: Text(l10n.conversation, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(l10n.comingNext, style: const TextStyle(color: BrandColors.textDim)),
            ),
          ),
        ],
      ),
    );
  }
}
