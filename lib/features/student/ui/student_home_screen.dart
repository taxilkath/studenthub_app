import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/auth/college.dart';
import '../../../core/auth/current_user.dart';
import '../../../core/config/app_config.dart';
import '../../../core/theme/brand_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../data/student_ticket.dart';
import '../state/student_providers.dart';
import 'help_articles_screen.dart';
import 'latest_ticket_card.dart';
import 'student_ticket_screen.dart';

/// Home for students: a greeting, then their latest ticket, the admins' popular answers, the quick links
/// for their college, their college's IT support, and help articles.
class StudentHomeScreen extends ConsumerWidget {
  const StudentHomeScreen({required this.user, required this.onNewRequest, super.key});

  final CurrentUser user;
  final VoidCallback onNewRequest;

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(latestTicketProvider);
    ref.invalidate(popularAnswersProvider);
    await ref.read(latestTicketProvider.future);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final latest = ref.watch(latestTicketProvider);
    final answers = ref.watch(popularAnswersProvider).value ?? const <PopularAnswer>[];
    final college = user.college;
    final links = ref.watch(quickLinksProvider).where((link) => link.isFor(college)).toList();
    final knowledgeBase = ref.watch(appConfigProvider).value?.setting('kb_active') == true;

    final sections = <Widget>[
      switch (latest) {
        AsyncData(value: final ticket?) => LatestTicketCard(
          ticket: ticket,
          onTap: () => openStudentTicket(context, ticket),
        ),
        AsyncData() => _NoTicketsCard(onNewRequest: onNewRequest),
        AsyncError() => const SizedBox.shrink(),
        _ => const _LatestTicketPlaceholder(),
      },
      if (answers.isNotEmpty) _PopularAnswers(answers: answers),
      if (links.isNotEmpty) _QuickLinks(links: links),
      if (college != null) _ItSupport(college: college),
      if (knowledgeBase)
        _RowCard(icon: Icons.menu_book_outlined, label: l10n.helpArticles, onTap: () => openHelpTopic(context)),
    ];

    return RefreshIndicator(
      onRefresh: () => _refresh(ref),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        slivers: [
          SliverToBoxAdapter(child: _Greeting(name: user.firstname)),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            sliver: SliverList.separated(
              itemCount: sections.length,
              separatorBuilder: (_, _) => const SizedBox(height: 20),
              itemBuilder: (_, index) => sections[index]
                  .animate()
                  .fadeIn(delay: (70 * index).ms, duration: 300.ms)
                  .slideY(begin: 0.06, delay: (70 * index).ms, duration: 300.ms, curve: Curves.easeOutCubic),
            ),
          ),
        ],
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name.isEmpty ? l10n.greetingNoName : l10n.greeting(name),
            style: const TextStyle(color: BrandColors.textDim, fontSize: 15, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 2),
          Text(
            l10n.howCanWeHelp,
            style: const TextStyle(
              color: BrandColors.ink,
              fontSize: 24,
              fontWeight: FontWeight.w700,
              height: 1.25,
              letterSpacing: -0.3,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1, duration: 300.ms, curve: Curves.easeOutCubic);
  }
}

class _NoTicketsCard extends StatelessWidget {
  const _NoTicketsCard({required this.onNewRequest});

  final VoidCallback onNewRequest;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.noTicketsYet, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(l10n.noTicketsYetHint, style: const TextStyle(color: BrandColors.textDim)),
            const SizedBox(height: 16),
            FilledButton.icon(onPressed: onNewRequest, icon: const Icon(Icons.add), label: Text(l10n.newRequest)),
          ],
        ),
      ),
    );
  }
}

class _LatestTicketPlaceholder extends StatelessWidget {
  const _LatestTicketPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 190,
      decoration: BoxDecoration(color: BrandColors.raised, borderRadius: BorderRadius.circular(20)),
    ).animate(onPlay: (controller) => controller.repeat()).shimmer(duration: 1200.ms);
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      text,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: BrandColors.ink),
    ),
  );
}

class _PopularAnswers extends StatelessWidget {
  const _PopularAnswers({required this.answers});

  final List<PopularAnswer> answers;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(AppLocalizations.of(context).popularAnswers),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final (index, answer) in answers.indexed) ...[
                if (index > 0) const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.menu_book_outlined, color: primary),
                  title: Text(answer.title, style: const TextStyle(fontWeight: FontWeight.w500)),
                  onTap: () => openHelpAnswer(context, answer.id, title: answer.title),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _QuickLinks extends StatelessWidget {
  const _QuickLinks({required this.links});

  final List<QuickLink> links;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(AppLocalizations.of(context).quickLinks),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.7,
          children: [
            for (final link in links)
              Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => launchUrl(link.url, mode: LaunchMode.externalApplication),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          link.label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                        ),
                        Row(
                          children: [
                            const Icon(Icons.open_in_new, size: 14, color: BrandColors.textDim),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                link.site,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12, color: BrandColors.textDim),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _RowCard extends StatelessWidget {
  const _RowCard({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        trailing: const Icon(Icons.chevron_right, color: BrandColors.textDim),
        onTap: onTap,
      ),
    );
  }
}

/// Their college's IT support emails (the help article "Emailing IT Support."), each opening the
/// phone's email app.
class _ItSupport extends StatelessWidget {
  const _ItSupport({required this.college});

  final College college;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final primary = Theme.of(context).colorScheme.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(l10n.contactItSupport),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                child: Text(
                  l10n.contactItSupportHint(college.name),
                  style: const TextStyle(color: BrandColors.textDim, fontSize: 14),
                ),
              ),
              for (final email in college.itSupportEmails)
                ListTile(
                  leading: Icon(Icons.mail_outline, color: primary),
                  title: Text(email, style: const TextStyle(fontWeight: FontWeight.w600)),
                  trailing: const Icon(Icons.open_in_new, size: 18, color: BrandColors.textDim),
                  onTap: () => launchUrl(Uri(scheme: 'mailto', path: email)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
