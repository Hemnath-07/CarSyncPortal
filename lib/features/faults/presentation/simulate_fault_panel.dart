import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../vehicles/domain/vehicle.dart';
import '../../vehicles/presentation/vehicle_providers.dart';
import '../domain/dtc_catalog.dart';
import '../domain/fault_event.dart';
import 'fault_providers.dart';

Future<void> showSimulateFaultPanel(
  BuildContext context, {
  Vehicle? initialVehicle,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => SimulateFaultPanel(initialVehicle: initialVehicle),
  );
}

class SimulateFaultPanel extends ConsumerStatefulWidget {
  const SimulateFaultPanel({this.initialVehicle, super.key});

  final Vehicle? initialVehicle;

  @override
  ConsumerState<SimulateFaultPanel> createState() => _SimulateFaultPanelState();
}

class _SimulateFaultPanelState extends ConsumerState<SimulateFaultPanel> {
  String? _selectedVin;
  DtcTemplate _selectedPreset = DtcCatalog.presets.first;
  FaultSeverity _severity = FaultSeverity.critical;
  FaultSource _source = FaultSource.obd;
  final _notesController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _selectedVin = widget.initialVehicle?.vin;
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _trigger(List<Vehicle> vehicles) async {
    if (vehicles.isEmpty) return;
    final vehicle = vehicles.firstWhere(
      (v) => v.vin == _selectedVin,
      orElse: () => vehicles.first,
    );

    setState(() => _isSubmitting = true);
    try {
      final result = await ref.read(faultWorkflowServiceProvider).triggerFault(
            vehicle: vehicle,
            dtcCode: _selectedPreset.code,
            severity: _severity,
            source: _source,
            system: _selectedPreset.system,
            customDescription: _notesController.text,
          );

      if (!mounted) return;
      Navigator.of(context).pop();
      final ticketMsg = result.ticket != null
          ? ' • Ticket ${result.ticket!.ticketId} created & escalated'
          : '';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: _severity == FaultSeverity.critical
              ? AppTheme.criticalColor
              : null,
          content: Text(
            'Simulated ${_selectedPreset.code} (${_severity.label}) on ${vehicle.model}$ticketMsg',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final vehiclesAsync = ref.watch(allVehiclesStreamProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 4,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: SingleChildScrollView(
          child: vehiclesAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (err, _) => Padding(
              padding: const EdgeInsets.all(20),
              child: Text('Unable to load vehicles: $err'),
            ),
            data: (vehicles) {
              if (vehicles.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('No vehicles available to simulate faults on.'),
                );
              }

              final effectiveVin =
                  vehicles.any((v) => v.vin == _selectedVin)
                      ? _selectedVin!
                      : vehicles.first.vin;

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.criticalColor.withAlpha(30),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.bolt_rounded,
                          color: AppTheme.criticalColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Simulate Fault (Debug Panel)',
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              'Trigger OBD-II DTC events for live demos without physical hardware.',
                              style: textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  DropdownButtonFormField<String>(
                    key: ValueKey(effectiveVin),
                    initialValue: effectiveVin,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Target Vehicle (VIN)',
                      prefixIcon: Icon(Icons.directions_car_outlined),
                    ),
                    items: vehicles
                        .map(
                          (v) => DropdownMenuItem<String>(
                            value: v.vin,
                            child: Text(
                              '${v.model} • ${v.vin}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) => setState(() => _selectedVin = value),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Sample DTC Codes',
                    style: textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: DtcCatalog.presets.map((preset) {
                      final isSelected = preset.code == _selectedPreset.code;
                      return ChoiceChip(
                        label: Text(preset.code),
                        selected: isSelected,
                        onSelected: (_) {
                          setState(() {
                            _selectedPreset = preset;
                            _severity = preset.defaultSeverity;
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_selectedPreset.code} — ${_selectedPreset.title}',
                          style: textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _selectedPreset.description,
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 16,
                    runSpacing: 12,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Severity',
                            style: textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 6),
                          SegmentedButton<FaultSeverity>(
                            segments: const [
                              ButtonSegment(
                                value: FaultSeverity.info,
                                label: Text('Info'),
                              ),
                              ButtonSegment(
                                value: FaultSeverity.warning,
                                label: Text('Warning'),
                              ),
                              ButtonSegment(
                                value: FaultSeverity.critical,
                                label: Text('Critical'),
                              ),
                            ],
                            selected: {_severity},
                            onSelectionChanged: (sel) =>
                                setState(() => _severity = sel.first),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Source',
                            style: textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 6),
                          SegmentedButton<FaultSource>(
                            segments: const [
                              ButtonSegment(
                                value: FaultSource.obd,
                                label: Text('OBD-II'),
                              ),
                              ButtonSegment(
                                value: FaultSource.manual,
                                label: Text('Manual'),
                              ),
                            ],
                            selected: {_source},
                            onSelectionChanged: (sel) =>
                                setState(() => _source = sel.first),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _notesController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Optional Telemetry Notes',
                      hintText: 'Override default DTC description...',
                    ),
                  ),
                  if (_severity == FaultSeverity.critical) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.criticalColor.withAlpha(24),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppTheme.criticalColor.withAlpha(110),
                        ),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.crisis_alert_rounded,
                            color: AppTheme.criticalColor,
                            size: 18,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Critical fault will auto-create a linked support ticket, start a 30-min SLA timer, and alert both Dealer & Company Owner.',
                              style: TextStyle(
                                color: AppTheme.criticalColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: _isSubmitting ? null : () => _trigger(vehicles),
                    style: FilledButton.styleFrom(
                      backgroundColor: _severity == FaultSeverity.critical
                          ? AppTheme.criticalColor
                          : colorScheme.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    icon: _isSubmitting
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.bolt_rounded),
                    label: Text(
                      _isSubmitting
                          ? 'Injecting Fault Event...'
                          : 'Trigger ${_selectedPreset.code} (${_severity.label})',
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
