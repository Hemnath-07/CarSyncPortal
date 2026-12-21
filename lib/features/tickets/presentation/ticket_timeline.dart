import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/support_ticket.dart';

class TicketTimeline extends StatelessWidget {
  const TicketTimeline({
    required this.currentStatus,
    super.key,
  });

  final TicketStatus currentStatus;

  static const _steps = TicketStatus.values;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final activeIndex = currentStatus.stepIndex;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 480;

        if (isCompact) {
          return Column(
            children: [
              for (var i = 0; i < _steps.length; i++)
                _VerticalStepRow(
                  step: _steps[i],
                  isCompleted: i < activeIndex,
                  isCurrent: i == activeIndex,
                  isLast: i == _steps.length - 1,
                ),
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < _steps.length; i++) ...[
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 3,
                            color: i == 0
                                ? Colors.transparent
                                : (i <= activeIndex
                                    ? AppTheme.successColor
                                    : colorScheme.outlineVariant),
                          ),
                        ),
                        _StepCircle(
                          isCompleted: i < activeIndex,
                          isCurrent: i == activeIndex,
                          index: i,
                        ),
                        Expanded(
                          child: Container(
                            height: 3,
                            color: i == _steps.length - 1
                                ? Colors.transparent
                                : (i < activeIndex
                                    ? AppTheme.successColor
                                    : colorScheme.outlineVariant),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        _steps[i].label,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelSmall?.copyWith(
                          fontWeight: i <= activeIndex
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: i <= activeIndex
                              ? colorScheme.onSurface
                              : colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _StepCircle extends StatelessWidget {
  const _StepCircle({
    required this.isCompleted,
    required this.isCurrent,
    required this.index,
  });

  final bool isCompleted;
  final bool isCurrent;
  final int index;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bgColor = isCompleted
        ? AppTheme.successColor
        : isCurrent
            ? colorScheme.primary
            : colorScheme.surfaceContainerHigh;

    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle,
        border: Border.all(
          color: isCompleted || isCurrent
              ? Colors.transparent
              : colorScheme.outlineVariant,
        ),
      ),
      child: Center(
        child: isCompleted
            ? const Icon(Icons.check, size: 16, color: Colors.white)
            : Text(
                '${index + 1}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: isCurrent
                      ? colorScheme.onPrimary
                      : colorScheme.onSurfaceVariant,
                ),
              ),
      ),
    );
  }
}

class _VerticalStepRow extends StatelessWidget {
  const _VerticalStepRow({
    required this.step,
    required this.isCompleted,
    required this.isCurrent,
    required this.isLast,
  });

  final TicketStatus step;
  final bool isCompleted;
  final bool isCurrent;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            _StepCircle(
              isCompleted: isCompleted,
              isCurrent: isCurrent,
              index: step.stepIndex,
            ),
            if (!isLast)
              Container(
                width: 2.5,
                height: 20,
                color: isCompleted
                    ? AppTheme.successColor
                    : colorScheme.outlineVariant,
              ),
          ],
        ),
        const SizedBox(width: 12),
        Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(
            step.label,
            style: textTheme.bodySmall?.copyWith(
              fontWeight:
                  isCurrent || isCompleted ? FontWeight.w700 : FontWeight.w500,
              color: isCurrent || isCompleted
                  ? colorScheme.onSurface
                  : colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
