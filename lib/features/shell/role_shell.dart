import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/auth/current_user.dart';
import '../../core/theme/brand_colors.dart';
import '../../l10n/app_localizations.dart';
import '../student/state/student_providers.dart';
import '../student/ui/student_home_screen.dart';
import '../student/ui/student_tickets_screen.dart';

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
      0 => StudentHomeScreen(user: widget.user, onNewRequest: () => _openTab(1)),
      _studentTicketsTab => const StudentTicketsScreen(),
      _ => _PlaceholderPage(tab: tab),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tabs = tabsFor(widget.user.role, l10n);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.productName),
        actions: [
          IconButton(
            tooltip: l10n.signOut,
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
          ),
        ],
      ),
      body: IndexedStack(
        index: _tab,
        children: [
          for (final (index, tab) in tabs.indexed) _page(index, tab),
        ],
      ),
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
