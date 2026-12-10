import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/auth/current_user.dart';
import '../../core/theme/brand_colors.dart';
import '../../l10n/app_localizations.dart';
import '../student/state/student_providers.dart';
import '../student/ui/new_request_screen.dart';
import '../student/ui/student_home_screen.dart';
import '../student/ui/student_tickets_screen.dart';
import 'shell_tab_request.dart';

class ShellTab {
  const ShellTab(this.label, this.icon, this.selectedIcon);

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

List<ShellTab> tabsFor(Role role, AppLocalizations l10n) => switch (role) {
  Role.student => [
    ShellTab(l10n.home, Icons.home_outlined, Icons.home),
    ShellTab(l10n.newRequest, Icons.add_circle_outline, Icons.add_circle),
    ShellTab(l10n.tickets, Icons.confirmation_number_outlined, Icons.confirmation_number),
  ],
  Role.agent => [
    ShellTab(l10n.overviews, Icons.view_list_outlined, Icons.view_list),
    ShellTab(l10n.search, Icons.search, Icons.search),
    ShellTab(l10n.notifications, Icons.notifications_none, Icons.notifications),
    ShellTab(l10n.account, Icons.person_outline, Icons.person),
  ],
  Role.admin => [
    ShellTab(l10n.overviews, Icons.view_list_outlined, Icons.view_list),
    ShellTab(l10n.search, Icons.search, Icons.search),
    ShellTab(l10n.admin, Icons.admin_panel_settings_outlined, Icons.admin_panel_settings),
    ShellTab(l10n.account, Icons.person_outline, Icons.person),
  ],
};

/// The signed-in app: the role's tabs, with each tab's page kept alive between switches.
class RoleShell extends ConsumerStatefulWidget {
  const RoleShell({required this.user, super.key});

  final CurrentUser user;

  @override
  ConsumerState<RoleShell> createState() => _RoleShellState();
}

class _RoleShellState extends ConsumerState<RoleShell> {
  int _tab = 0;

  void _openTab(int index) {
    // The student's lists are loaded again each time their tab opens, so they show changes made since.
    if (widget.user.role == Role.student && index == _studentTicketsTab) ref.invalidate(myTicketsProvider);
    if (widget.user.role == Role.student && index == 0) ref.invalidate(latestTicketProvider);
    setState(() => _tab = index);
  }

  Widget _page(int index, ShellTab tab) {
    if (widget.user.role != Role.student) return _PlaceholderPage(tab: tab);
    return switch (index) {
      0 => StudentHomeScreen(user: widget.user, onNewRequest: () => _openTab(studentNewRequestTab)),
      studentNewRequestTab => NewRequestScreen(user: widget.user),
      _studentTicketsTab => const StudentTicketsScreen(),
      _ => _PlaceholderPage(tab: tab),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tabs = tabsFor(widget.user.role, l10n);

    ref.listen(shellTabRequestProvider, (_, tab) {
      if (tab == null) return;
      ref.read(shellTabRequestProvider.notifier).handled();
      Navigator.of(context).popUntil((route) => route.isFirst);
      _openTab(tab);
    });

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: const _BrandTitle(),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: _ProfileButton(user: widget.user),
          ),
        ],
      ),
      body: IndexedStack(index: _tab, children: [for (final (index, tab) in tabs.indexed) _page(index, tab)]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: _openTab,
        destinations: [
          for (final tab in tabs)
            NavigationDestination(icon: Icon(tab.icon), selectedIcon: Icon(tab.selectedIcon), label: tab.label),
        ],
      ),
    );
  }
}

const _studentTicketsTab = 2;

/// The Student Hub logo with its name, in the top bar.
class _BrandTitle extends StatelessWidget {
  const _BrandTitle();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset('assets/branding/student_hub_logo.png', height: 34),
        const SizedBox(width: 10),
        Text(
          AppLocalizations.of(context).productName,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: BrandColors.ink,
            letterSpacing: -0.2,
          ),
        ),
      ],
    );
  }
}

String _initials(CurrentUser user) {
  final name = user.fullname.trim().isNotEmpty ? user.fullname.trim() : user.firstname.trim();
  if (name.isEmpty) return '?';
  final parts = name.split(RegExp(r'\s+'));
  final first = parts.first.characters.first;
  final last = parts.length > 1 ? parts.last.characters.first : '';
  return (first + last).toUpperCase();
}

/// The signed-in person's initials; opens their account sheet, which holds sign out.
class _ProfileButton extends ConsumerWidget {
  const _ProfileButton({required this.user});

  final CurrentUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final primary = Theme.of(context).colorScheme.primary;

    return Semantics(
      button: true,
      label: l10n.myAccount,
      child: InkResponse(
        radius: 24,
        onTap: () => showModalBottomSheet<void>(
          context: context,
          showDragHandle: true,
          backgroundColor: BrandColors.card,
          builder: (_) => _AccountSheet(user: user),
        ),
        child: CircleAvatar(
          radius: 18,
          backgroundColor: primary.withValues(alpha: 0.1),
          child: Text(
            _initials(user),
            style: TextStyle(color: primary, fontWeight: FontWeight.w700, fontSize: 14),
          ),
        ),
      ),
    );
  }
}

class _AccountSheet extends ConsumerWidget {
  const _AccountSheet({required this.user});

  final CurrentUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final primary = Theme.of(context).colorScheme.primary;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: primary.withValues(alpha: 0.1),
              child: Text(
                _initials(user),
                style: TextStyle(color: primary, fontWeight: FontWeight.w700, fontSize: 22),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              user.fullname.isNotEmpty ? user.fullname : user.firstname,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: BrandColors.ink),
            ),
            if (user.email.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(user.email, style: const TextStyle(color: BrandColors.textDim)),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: BrandColors.danger,
                  side: const BorderSide(color: BrandColors.line),
                ),
                icon: const Icon(Icons.logout),
                label: Text(l10n.signOut),
                onPressed: () {
                  Navigator.of(context).pop();
                  ref.read(authControllerProvider.notifier).signOut();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaceholderPage extends StatelessWidget {
  const _PlaceholderPage({required this.tab});

  final ShellTab tab;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Card(
          child: ListTile(
            leading: Icon(tab.selectedIcon, color: Theme.of(context).colorScheme.primary),
            title: Text(tab.label, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(l10n.comingNext, style: const TextStyle(color: BrandColors.textDim)),
          ),
        ),
      ].animate(interval: 60.ms).fadeIn(duration: 250.ms).slideY(begin: 0.06),
    );
  }
}
