import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../faults/domain/fault_event.dart';

class FaultDistributionPieChart extends StatefulWidget {
  const FaultDistributionPieChart({required this.faults, super.key});

  final List<FaultEvent> faults;

  @override
  State<FaultDistributionPieChart> createState() =>
      _FaultDistributionPieChartState();
}

class _FaultDistributionPieChartState extends State<FaultDistributionPieChart> {
  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    final criticalCount =
        widget.faults.where((f) => f.severity == FaultSeverity.critical).length;
    final warningCount =
        widget.faults.where((f) => f.severity == FaultSeverity.warning).length;
    final infoCount =
        widget.faults.where((f) => f.severity == FaultSeverity.info).length;
    final total = criticalCount + warningCount + infoCount;

    final entries = [
      (label: 'Critical', count: criticalCount, color: AppTheme.criticalColor),
      (label: 'Warning', count: warningCount, color: AppTheme.warningColor),
      (label: 'Info', count: infoCount, color: AppTheme.infoColor),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Fault Severity Distribution',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Interactive breakdown across $total logged OBD & manual events',
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            if (total == 0)
              const SizedBox(
                height: 210,
                child: Center(child: Text('No fault events yet.')),
              )
            else
              SizedBox(
                height: 220,
                child: Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: PieChart(
                        PieChartData(
                          sectionsSpace: 3,
                          centerSpaceRadius: 46,
                          pieTouchData: PieTouchData(
                            touchCallback: (event, response) {
                              setState(() {
                                if (!event.isInterestedForInteractions ||
                                    response == null ||
                                    response.touchedSection == null) {
                                  _touchedIndex = -1;
                                  return;
                                }
                                _touchedIndex = response
                                    .touchedSection!.touchedSectionIndex;
                              });
                            },
                          ),
                          sections: [
                            for (var i = 0; i < entries.length; i++)
                              PieChartSectionData(
                                color: entries[i].color,
                                value: entries[i].count == 0
                                    ? 0.001
                                    : entries[i].count.toDouble(),
                                title: entries[i].count == 0
                                    ? ''
                                    : '${((entries[i].count / total) * 100).round()}%',
                                radius: _touchedIndex == i ? 60 : 50,
                                titleStyle: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      flex: 4,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (var i = 0; i < entries.length; i++) ...[
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Row(
                                children: [
                                  Container(
                                    width: 12,
                                    height: 12,
                                    decoration: BoxDecoration(
                                      color: entries[i].color,
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      entries[i].label,
                                      style: textTheme.bodySmall?.copyWith(
                                        fontWeight: _touchedIndex == i
                                            ? FontWeight.w800
                                            : FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '${entries[i].count}',
                                    style: textTheme.labelLarge?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
