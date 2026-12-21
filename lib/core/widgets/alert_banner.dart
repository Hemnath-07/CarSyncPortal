import 'package:flutter/material.dart';

import '../../features/notifications/domain/portal_alert.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatters.dart';

class AlertBannerList extends StatelessWidget {
  const AlertBannerList({
    required this.alerts,
    required this.onDismiss,
    this.onAction,
    super.key,
  });

  final List<PortalAlert> alerts;
  final ValueChanged<String> onDismiss;
  final ValueChanged<PortalAlert>? onAction;

  @override
  Widget build(BuildContext context) {
    if (alerts.isEmpty) return const SizedBox.shrink();

    final visible = alerts.take(2).toList();
    return Column(
      children: [
        for (final alert in visible) ...[
          _SingleAlertBanner(
            alert: alert,
            onDismiss: () => onDismiss(alert.id),
            onAction: onAction != null ? () => onAction!(alert) : null,
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _SingleAlertBanner extends StatelessWidget {
  const _SingleAlertBanner({
    required this.alert,
    required this.onDismiss,
    this.onAction,
  });

  final PortalAlert alert;
  final VoidCallback onDismiss;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final color = switch (alert.level) {
      AlertLevel.critical => AppTheme.criticalColor,
      AlertLevel.warning => AppTheme.warningColor,
      AlertLevel.info => AppTheme.infoColor,
    };
    final icon = switch (alert.level) {
      AlertLevel.critical => Icons.crisis_alert_rounded,
      AlertLevel.warning => Icons.warning_amber_rounded,
      AlertLevel.info => Icons.notifications_active_outlined,
    };

    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: color.withAlpha(28),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withAlpha(120)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      alert.title,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: color,
                      ),
                    ),
                    Text(
                      DateFormatters.relativeAgo(alert.createdAt),
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  alert.message,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
                if (onAction != null && alert.ticketId != null) ...[
                  const SizedBox(height: 8),
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: color,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: onAction,
                    icon: const Icon(Icons.open_in_new, size: 14),
                    label: Text('Inspect ${alert.ticketId}'),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            tooltip: 'Dismiss alert',
            visualDensity: VisualDensity.compact,
            onPressed: onDismiss,
            icon: Icon(
              Icons.close,
              size: 18,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
