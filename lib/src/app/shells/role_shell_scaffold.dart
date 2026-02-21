import 'package:flutter/material.dart';

import '../../data/repositories/auth_repository.dart';
import '../../domain/models/auth_user_profile.dart';

class RoleShellTab {
  const RoleShellTab({
    required this.label,
    required this.title,
    required this.icon,
    required this.selectedIcon,
    required this.child,
  });

  final String label;
  final String title;
  final IconData icon;
  final IconData selectedIcon;
  final Widget child;
}

class RoleShellScaffold extends StatefulWidget {
  const RoleShellScaffold({
    super.key,
    required this.profile,
    required this.authRepository,
    required this.tabs,
    this.actions = const [],
    this.breakpointWidth = 720,
  });

  final AuthUserProfile profile;
  final AuthRepository authRepository;
  final List<RoleShellTab> tabs;
  final List<Widget> actions;
  final double breakpointWidth;

  @override
  State<RoleShellScaffold> createState() => _RoleShellScaffoldState();
}

class _RoleShellScaffoldState extends State<RoleShellScaffold> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final tabs = widget.tabs;
    final safeIndex = (_index >= 0 && _index < tabs.length) ? _index : 0;
    final active = tabs[safeIndex];

    final width = MediaQuery.sizeOf(context).width;
    final useRail = width >= widget.breakpointWidth;

    final body = AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeOutCubic,
      child: KeyedSubtree(
        key: ValueKey(active.title),
        child: active.child,
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(active.title),
        actions: [
          ...widget.actions,
          TextButton(
            onPressed: () => widget.authRepository.signOut(),
            child: const Text('Logout'),
          ),
        ],
      ),
      body: useRail
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: safeIndex,
                  onDestinationSelected: (i) => setState(() => _index = i),
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    for (final t in tabs)
                      NavigationRailDestination(
                        icon: Icon(t.icon),
                        selectedIcon: Icon(t.selectedIcon),
                        label: Text(t.label),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: body),
              ],
            )
          : body,
      bottomNavigationBar: useRail
          ? null
          : NavigationBar(
              selectedIndex: safeIndex,
              onDestinationSelected: (i) => setState(() => _index = i),
              destinations: [
                for (final t in tabs)
                  NavigationDestination(
                    icon: Icon(t.icon),
                    selectedIcon: Icon(t.selectedIcon),
                    label: t.label,
                  ),
              ],
            ),
    );
  }
}

class ShellPlaceholderScreen extends StatelessWidget {
  const ShellPlaceholderScreen({super.key, required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

