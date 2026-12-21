import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatters.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../vehicles/domain/vehicle.dart';

class VehicleHealthCard extends StatelessWidget {
  const VehicleHealthCard({
    required this.vehicle,
    required this.onReportIssue,
    required this.onTriggerSos,
    super.key,
  });

  final Vehicle vehicle;
  final VoidCallback onReportIssue;
  final VoidCallback onTriggerSos;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final healthColor = switch (vehicle.lastHealthStatus) {
      VehicleHealthStatus.healthy => AppTheme.successColor,
      VehicleHealthStatus.attention => AppTheme.warningColor,
      VehicleHealthStatus.critical => AppTheme.criticalColor,
    };
    final warrantyActive = vehicle.isWarrantyActive;

    return Card(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              healthColor.withAlpha(28),
              colorScheme.surfaceContainerLow,
              colorScheme.surfaceContainerLow,
            ],
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: healthColor.withAlpha(32),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.directions_car_filled_rounded,
                        color: healthColor,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${vehicle.year} ${vehicle.model}',
                            style: textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                          ),
                          Text(
                            'VIN: ${vehicle.vin}${vehicle.plateNumber.isNotEmpty ? ' • ${vehicle.plateNumber}' : ''}',
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    StatusBadge.health(vehicle.lastHealthStatus),
                    StatusBadge(
                      label: warrantyActive
                          ? 'Warranty Active'
                          : 'Warranty Expired',
                      color: warrantyActive
                          ? AppTheme.successColor
                          : AppTheme.criticalColor,
                      icon: warrantyActive
                          ? Icons.verified_user_outlined
                          : Icons.gpp_bad_outlined,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 18),
            LayoutBuilder(
              builder: (context, constraints) {
                final itemWidth = constraints.maxWidth >= 560
                    ? (constraints.maxWidth - 24) / 3
                    : (constraints.maxWidth >= 320
                        ? (constraints.maxWidth - 12) / 2
                        : constraints.maxWidth);

                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _TelemetryTile(
                      width: itemWidth,
                      icon: Icons.memory_rounded,
                      label: 'Last DTC Code',
                      value: vehicle.lastDtcCode ?? 'None',
                      highlight: vehicle.lastDtcCode != null ? healthColor : null,
                    ),
                    _TelemetryTile(
                      width: itemWidth,
                      icon: Icons.calendar_today_outlined,
                      label: 'Warranty Expiry',
                      value: DateFormatters.shortDate(vehicle.warrantyExpiry),
                    ),
                    _TelemetryTile(
                      width: itemWidth,
                      icon: Icons.speed_rounded,
                      label: vehicle.batteryPercent != null
                          ? 'Mileage / Battery'
                          : 'Mileage',
                      value: vehicle.batteryPercent != null
                          ? '${vehicle.mileageKm} km • ${vehicle.batteryPercent}%'
                          : '${vehicle.mileageKm} km',
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton.icon(
                  onPressed: onReportIssue,
                  icon: const Icon(Icons.report_problem_outlined, size: 18),
                  label: const Text('Report an Issue'),
                ),
                FilledButton.tonalIcon(
                  onPressed: onTriggerSos,
                  style: FilledButton.styleFrom(
                    foregroundColor: AppTheme.criticalColor,
                    backgroundColor: AppTheme.criticalColor.withAlpha(28),
                  ),
                  icon: const Icon(Icons.sos_rounded, size: 18),
                  label: const Text('Quick SOS / Roadside'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TelemetryTile extends StatelessWidget {
  const _TelemetryTile({
    required this.width,
    required this.icon,
    required this.label,
    required this.value,
    this.highlight,
  });

  final double width;
  final IconData icon;
  final String label;
  final String value;
  final Color? highlight;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: width,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainer.withAlpha(200),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: highlight?.withAlpha(110) ?? colorScheme.outlineVariant,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: highlight ?? colorScheme.primary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: highlight,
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
