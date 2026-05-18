import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/campus_ui.dart';
import '../../../../data/models/app_user.dart';

class DashboardShellDestination {
  const DashboardShellDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

class DashboardShell extends StatelessWidget {
  const DashboardShell({
    super.key,
    required this.user,
    required this.title,
    required this.subtitle,
    required this.currentIndex,
    required this.destinations,
    required this.onDestinationSelected,
    required this.child,
    this.actions = const <Widget>[],
  });

  final AppUser user;
  final String title;
  final String subtitle;
  final int currentIndex;
  final List<DashboardShellDestination> destinations;
  final ValueChanged<int> onDestinationSelected;
  final Widget child;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final isWide = constraints.maxWidth >= 960;
        return Scaffold(
          bottomNavigationBar:
              isWide
                  ? null
                  : NavigationBar(
                    selectedIndex: currentIndex,
                    onDestinationSelected: onDestinationSelected,
                    destinations:
                        destinations
                            .map(
                              (DashboardShellDestination destination) =>
                                  NavigationDestination(
                                    icon: Icon(destination.icon),
                                    selectedIcon: Icon(destination.selectedIcon),
                                    label: destination.label,
                                  ),
                            )
                            .toList(),
                  ),
          body: CampusBackdrop(
            padding: const EdgeInsets.all(18),
            child:
                isWide
                    ? Row(
                      children: <Widget>[
                        SizedBox(
                          width: 280,
                          child: _SideNavigation(
                            user: user,
                            currentIndex: currentIndex,
                            destinations: destinations,
                            onDestinationSelected: onDestinationSelected,
                          ),
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          child: _DashboardBody(
                            user: user,
                            title: title,
                            subtitle: subtitle,
                            currentIndex: currentIndex,
                            actions: actions,
                            child: child,
                          ),
                        ),
                      ],
                    )
                    : _DashboardBody(
                      user: user,
                      title: title,
                      subtitle: subtitle,
                      currentIndex: currentIndex,
                      actions: actions,
                      child: child,
                    ),
          ),
        );
      },
    );
  }
}

class _SideNavigation extends StatelessWidget {
  const _SideNavigation({
    required this.user,
    required this.currentIndex,
    required this.destinations,
    required this.onDestinationSelected,
  });

  final AppUser user;
  final int currentIndex;
  final List<DashboardShellDestination> destinations;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    return CampusSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _UserBadge(user: user),
          const SizedBox(height: 22),
          Text(
            user.institution,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            'Digitized operations for requests, approvals, and communication.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 28),
          Expanded(
            child: NavigationRail(
              backgroundColor: Colors.transparent,
              selectedIndex: currentIndex,
              useIndicator: true,
              extended: true,
              onDestinationSelected: onDestinationSelected,
              destinations:
                  destinations
                      .map(
                        (DashboardShellDestination destination) =>
                            NavigationRailDestination(
                              icon: Icon(destination.icon),
                              selectedIcon: Icon(destination.selectedIcon),
                              label: Text(destination.label),
                            ),
                      )
                      .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody({
    required this.user,
    required this.title,
    required this.subtitle,
    required this.currentIndex,
    required this.actions,
    required this.child,
  });

  final AppUser user;
  final String title;
  final String subtitle;
  final int currentIndex;
  final List<Widget> actions;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        CampusSurfaceCard(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (actions.isNotEmpty)
                Wrap(spacing: 8, runSpacing: 8, children: actions),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: KeyedSubtree(
              key: ValueKey<int>(currentIndex),
              child: child,
            ),
          ),
        ),
      ],
    );
  }
}

class _UserBadge extends StatelessWidget {
  const _UserBadge({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: <Color>[
            AppColors.secondary.withValues(alpha: 0.16),
            AppColors.primary.withValues(alpha: 0.12),
          ],
        ),
      ),
      child: Row(
        children: <Widget>[
          CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.primary,
            child: Text(
              user.name.isEmpty ? 'C' : user.name.characters.first.toUpperCase(),
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(color: Colors.white),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(user.name, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  user.role.label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
