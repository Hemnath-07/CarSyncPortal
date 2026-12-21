import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../tickets/domain/support_ticket.dart';
import '../../../vehicles/domain/dealer.dart';

class DealerTicketsBarChart extends StatelessWidget {
  const DealerTicketsBarChart({
    required this.dealers,
    required this.tickets,
    super.key,
  });

  final List<Dealer> dealers;
  final List<SupportTicket> tickets;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    if (dealers.isEmpty) {
      return const Card(
        child: SizedBox(
          height: 260,
          child: Center(child: Text('No dealers available.')),
        ),
      );
    }

    final activeCounts = <int>[];
    final resolvedCounts = <int>[];
    var maxCount = 3;

    for (final dealer in dealers) {
      final dealerTickets =
          tickets.where((t) => t.dealerId == dealer.dealerId).toList();
      final active =
          dealerTickets.where((t) => t.status != TicketStatus.resolved).length;
      final resolved =
          dealerTickets.where((t) => t.status == TicketStatus.resolved).length;
      activeCounts.add(active);
      resolvedCounts.add(resolved);
      maxCount = math.max(maxCount, math.max(active, resolved));
    }

    final maxY = (maxCount + 1).toDouble();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 6,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Dealer-Wise Ticket Volume',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _LegendDot(color: colorScheme.primary, label: 'Open'),
                    const SizedBox(width: 12),
                    const _LegendDot(
                      color: AppTheme.successColor,
                      label: 'Resolved',
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Active vs resolved tickets by dealership service center',
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 220,
              child: BarChart(
                BarChartData(
                  maxY: maxY,
                  alignment: BarChartAlignment.spaceAround,
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 1,
                    getDrawingHorizontalLine: (_) => FlLine(
                      color: colorScheme.outlineVariant.withAlpha(110),
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (_) => colorScheme.surfaceContainerHigh,
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final dealerName = dealers[group.x.toInt()].name;
                        final label = rodIndex == 0 ? 'Open' : 'Resolved';
                        return BarTooltipItem(
                          '$dealerName\n$label: ${rod.toY.toInt()}',
                          TextStyle(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                          return SideTitleWidget(
                            axisSide: meta.axisSide,
                            child: Text(
                              value.toInt().toString(),
                              style: textTheme.labelSmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 34,
                        getTitlesWidget: (value, meta) {
                          final idx = value.toInt();
                          if (idx < 0 || idx >= dealers.length) {
                            return const SizedBox.shrink();
                          }
                          final shortName =
                              dealers[idx].name.split(' ').first;
                          return SideTitleWidget(
                            axisSide: meta.axisSide,
                            space: 8,
                            child: Text(
                              shortName,
                              style: textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: [
                    for (var i = 0; i < dealers.length; i++)
                      BarChartGroupData(
                        x: i,
                        barsSpace: 5,
                        barRods: [
                          BarChartRodData(
                            toY: activeCounts[i].toDouble(),
                            color: colorScheme.primary,
                            width: 16,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(6),
                            ),
                          ),
                          BarChartRodData(
                            toY: resolvedCounts[i].toDouble(),
                            color: AppTheme.successColor,
                            width: 16,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(6),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
      ],
    );
  }
}
