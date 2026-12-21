import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/demo_mode_provider.dart';
import '../../features/auth/domain/user_role.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/faults/presentation/simulate_fault_panel.dart';
import '../../features/notifications/domain/portal_alert.dart';
import '../../features/notifications/presentation/notification_providers.dart';
import '../constants/app_constants.dart';
import 'alert_banner.dart';
import 'theme_settings_button.dart';

class ShellNavDestination {
  const ShellNavDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

class AppShell extends ConsumerWidget {
  const AppShell({
    required this.title,
    required this.subtitle,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.body,
    this.onAlertAction,
    this.floatingActionButton,
    super.key,
  });

  final String title;
  final String subtitle;
  final List<ShellNavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final Widget body;
  final ValueChanged<PortalAlert>? onAlertAction;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final isDemoMode = ref.watch(demoModeProvider);
    final alerts = ref.watch(visibleAlertsForCurrentUserProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= AppConstants.desktopBreakpoint;
        final isTablet = constraints.maxWidth >= AppConstants.tabletBreakpoint &&
            !isDesktop;
        final showRail = isDesktop || isTablet;

        final topBar = AppBar(
          toolbarHeight: 68,
          titleSpacing: showRail ? 20 : 12,
          title: Row(
            children: [
              if (!showRail) ...[
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withAlpha(30),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.directions_car_filled_rounded,
                    color: colorScheme.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (isDemoMode) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.primary.withAlpha(28),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: colorScheme.primary.withAlpha(90),
                              ),
                            ),
                            child: Text(
                              'DEMO',
                              style: textTheme.labelSmall?.copyWith(
                                color: colorScheme.primary,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            if (showRail)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: FilledButton.tonalIcon(
                  onPressed: () => showSimulateFaultPanel(context),
                  icon: const Icon(Icons.bolt_rounded, size: 18),
                  label: const Text('Simulate Fault'),
                ),
              )
            else
              IconButton(
                tooltip: 'Simulate Fault',
                onPressed: () => showSimulateFaultPanel(context),
                icon: const Icon(Icons.bolt_rounded),
              ),
            if (isDemoMode && showRail && user != null)
              _DemoRoleQuickSwitcher(currentRole: user.role),
            const ThemeSettingsButton(),
            if (user != null)
              Padding(
                padding: const EdgeInsets.only(right: 12, left: 4),
                child: PopupMenuButton<String>(
                  tooltip: 'Account (${user.displayName})',
                  offset: const Offset(0, 44),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  onSelected: (value) {
                    if (value == 'logout') {
                      ref.read(authControllerProvider.notifier).signOut();
                    } else if (value == 'simulate') {
                      showSimulateFaultPanel(context);
                    } else if (value.startsWith('role:')) {
                      final role = UserRole.fromValue(value.substring(5));
                      ref
                          .read(authControllerProvider.notifier)
                          .signInAsDemoRole(role);
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem<String>(
                      enabled: false,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.displayName,
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colorScheme.onSurface,
                            ),
                          ),
                          Text(
                            '${user.role.label} • ${user.email}',
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const PopupMenuDivider(),
                    if (isDemoMode) ...[
                      for (final role in UserRole.values)
                        PopupMenuItem<String>(
                          value: 'role:${role.value}',
                          child: Row(
                            children: [
                              Icon(
                                role == user.role
                                    ? Icons.radio_button_checked
                                    : Icons.radio_button_off,
                                size: 18,
                                color: role == user.role
                                    ? colorScheme.primary
                                    : colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 8),
                              Text('Switch to ${role.label}'),
                            ],
                          ),
                        ),
                      const PopupMenuDivider(),
                    ],
                    const PopupMenuItem<String>(
                      value: 'logout',
                      child: Row(
                        children: [
                          Icon(Icons.logout_rounded, size: 18),
                          SizedBox(width: 8),
                          Text('Sign Out'),
                        ],
                      ),
                    ),
                  ],
                  child: CircleAvatar(
                    radius: 17,
                    backgroundColor: colorScheme.primary,
                    foregroundColor: colorScheme.onPrimary,
                    child: Text(
                      user.initials,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );

        final content = Column(
          children: [
            if (alerts.isNotEmpty)
              Padding(
                padding: EdgeInsets.fromLTRB(
                  isDesktop ? 24 : 16,
                  14,
                  isDesktop ? 24 : 16,
                  0,
                ),
                child: AlertBannerList(
                  alerts: alerts,
                  onDismiss: (id) =>
                      ref.read(alertsProvider.notifier).dismissAlert(id),
                  onAction: onAlertAction,
                ),
              ),
            Expanded(child: body),
          ],
        );

        return Scaffold(
          appBar: topBar,
          floatingActionButton: floatingActionButton,
          bottomNavigationBar: showRail
              ? null
              : NavigationBar(
                  selectedIndex: selectedIndex,
                  onDestinationSelected: onDestinationSelected,
                  destinations: destinations
                      .map(
                        (d) => NavigationDestination(
                          icon: Icon(d.icon),
                          selectedIcon: Icon(d.selectedIcon),
                          label: d.label,
                        ),
                      )
                      .toList(),
                ),
          body: showRail
              ? Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerLow,
                        border: Border(
                          right: BorderSide(
                            color: colorScheme.outlineVariant.withAlpha(180),
                          ),
                        ),
                      ),
                      child: NavigationRail(
                        backgroundColor: Colors.transparent,
                        extended: isDesktop,
                        minExtendedWidth: 224,
                        selectedIndex: selectedIndex,
                        onDestinationSelected: onDestinationSelected,
                        leading: Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: 16,
                            horizontal: isDesktop ? 16 : 8,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: colorScheme.primary,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.directions_car_filled_rounded,
                                  color: colorScheme.onPrimary,
                                  size: 20,
                                ),
                              ),
                              if (isDesktop) ...[
                                const SizedBox(width: 10),
                                Text(
                                  AppConstants.appName,
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.4,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        destinations: destinations
                            .map(
                              (d) => NavigationRailDestination(
                                icon: Icon(d.icon),
                                selectedIcon: Icon(d.selectedIcon),
                                label: Text(d.label),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                    Expanded(child: content),
                  ],
                )
              : content,
        );
      },
    );
  }
}

class _DemoRoleQuickSwitcher extends ConsumerWidget {
  const _DemoRoleQuickSwitcher({required this.currentRole});

  final UserRole currentRole;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: PopupMenuButton<UserRole>(
        tooltip: 'Quick switch demo role',
        offset: const Offset(0, 44),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        onSelected: (role) {
          if (role != currentRole) {
            ref.read(authControllerProvider.notifier).signInAsDemoRole(role);
          }
        },
        itemBuilder: (context) => UserRole.values
            .map(
              (role) => PopupMenuItem<UserRole>(
                value: role,
                child: Row(
                  children: [
                    Icon(
                      role == currentRole
                          ? Icons.check_circle
                          : Icons.switch_account_outlined,
                      size: 18,
                      color: role == currentRole
                          ? colorScheme.primary
                          : colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 10),
                    Text(role.label),
                  ],
                ),
              ),
            )
            .toList(),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainer,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: colorScheme.outlineVariant),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.swap_horiz_rounded,
                size: 16,
                color: colorScheme.primary,
              ),
              const SizedBox(width: 6),
              Text(
                currentRole.label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
