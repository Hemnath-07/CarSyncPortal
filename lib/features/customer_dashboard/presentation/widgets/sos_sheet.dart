import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/domain/user_role.dart';
import '../../../notifications/domain/portal_alert.dart';
import '../../../notifications/presentation/notification_providers.dart';
import '../../../vehicles/domain/vehicle.dart';

Future<void> showSosSheet(
  BuildContext context, {
  required Vehicle vehicle,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    builder: (context) => _SosSheet(vehicle: vehicle),
  );
}

class _SosSheet extends ConsumerStatefulWidget {
  const _SosSheet({required this.vehicle});

  final Vehicle vehicle;

  @override
  ConsumerState<_SosSheet> createState() => _SosSheetState();
}

class _SosSheetState extends ConsumerState<_SosSheet> {
  String _selectedType = 'Flat Tire / Blowout';
  bool _dispatched = false;

  static const _sosOptions = [
    'Flat Tire / Blowout',
    'Battery Depleted / Won\'t Start',
    'Engine Overheating',
    'Collision / Tow Required',
  ];

  void _dispatchSos() {
    final now = DateTime.now();
    ref.read(alertsProvider.notifier).pushAlert(
          PortalAlert(
            id: 'sos-${now.millisecondsSinceEpoch}',
            title: 'SOS Roadside Request — $_selectedType',
            message:
                'Customer requested immediate roadside assistance for ${widget.vehicle.model} (${widget.vehicle.vin}).',
            level: AlertLevel.critical,
            createdAt: now,
            targetRoles: const [UserRole.dealer, UserRole.owner],
            dealerId: widget.vehicle.dealerId,
            vin: widget.vehicle.vin,
          ),
        );
    setState(() => _dispatched = true);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: _dispatched
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.successColor.withAlpha(32),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.support_agent_rounded,
                      color: AppTheme.successColor,
                      size: 36,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Roadside Assistance Alert Sent',
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Dispatch notified for $_selectedType on ${widget.vehicle.model}. Your dealer and the operations team received a priority alert. Estimated ETA: 18–25 min.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Done'),
                  ),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.criticalColor.withAlpha(32),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.sos_rounded,
                          color: AppTheme.criticalColor,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Quick SOS / Roadside Assistance',
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              '${widget.vehicle.model} • ${widget.vehicle.vin}',
                              style: textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _sosOptions.map((option) {
                      return ChoiceChip(
                        label: Text(option),
                        selected: _selectedType == option,
                        onSelected: (_) =>
                            setState(() => _selectedType = option),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: _dispatchSos,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.criticalColor,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    icon: const Icon(Icons.phone_in_talk_rounded),
                    label: const Text('Dispatch Roadside Assistance Now'),
                  ),
                ],
              ),
      ),
    );
  }
}
