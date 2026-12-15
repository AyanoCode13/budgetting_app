import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../domain/chart_data.dart';
import '../../../domain/models/budget_summary.dart';
import '../../../l10n/app_localizations.dart';
import '../../settings/view_model/settings_view_model.dart';

const _chartPalette = <Color>[
  Color(0xFF1F6F5F),
  Color(0xFF3D8B7A),
  Color(0xFF5BA392),
  Color(0xFFC47B3A),
  Color(0xFF8B5E3C),
  Color(0xFF4A6FA5),
  Color(0xFF6B8F71),
  Color(0xFFB85C38),
];

class SpendTrendChart extends ConsumerWidget {
  const SpendTrendChart({super.key, required this.points});

  final List<MonthTrendPoint> points;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(settingsViewModelProvider).localeName;
    final money = ref.watch(settingsViewModelProvider).money;

    if (points.isEmpty) {
      return Text(
        l10n.noChartData,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
    }

    final maxY = points
        .map(
          (p) => [p.income, p.expenses, p.actualExpenses]
              .reduce((a, b) => a > b ? a : b),
        )
        .fold<double>(0, (m, v) => v > m ? v : m);
    final chartMax = maxY <= 0 ? 1.0 : maxY * 1.15;
    final showActual =
        points.any((p) => p.actualExpenses > 0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.spendTrend,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.spendTrendSubtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 200,
          child: LineChart(
            LineChartData(
              minX: 0,
              maxX: (points.length - 1).toDouble(),
              minY: 0,
              maxY: chartMax,
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (value) => FlLine(
                  color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
                  strokeWidth: 1,
                ),
              ),
              borderData: FlBorderData(show: false),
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
                    reservedSize: 44,
                    getTitlesWidget: (value, meta) {
                      if (value == 0 || value == meta.max) {
                        return const SizedBox.shrink();
                      }
                      return Text(
                        money(value),
                        style: theme.textTheme.labelSmall,
                      );
                    },
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: 1,
                    getTitlesWidget: (value, meta) {
                      final i = value.round();
                      if (i < 0 || i >= points.length) {
                        return const SizedBox.shrink();
                      }
                      final label = DateFormat.MMM(locale).format(points[i].month);
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(label, style: theme.textTheme.labelSmall),
                      );
                    },
                  ),
                ),
              ),
              lineTouchData: LineTouchData(
                touchTooltipData: LineTouchTooltipData(
                  getTooltipItems: (spots) => spots.map((s) {
                    final point = points[s.x.round()];
                    final (label, amount) = switch (s.barIndex) {
                      0 => (l10n.income, point.income),
                      1 => (l10n.plannedExpenses, point.expenses),
                      _ => (l10n.actualSpend, point.actualExpenses),
                    };
                    return LineTooltipItem(
                      '$label\n${money(amount)}',
                      TextStyle(
                        color: theme.colorScheme.onInverseSurface,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    );
                  }).toList(),
                ),
              ),
              lineBarsData: [
                LineChartBarData(
                  spots: [
                    for (var i = 0; i < points.length; i++)
                      FlSpot(i.toDouble(), points[i].income),
                  ],
                  isCurved: true,
                  color: theme.colorScheme.primary,
                  barWidth: 3,
                  dotData: const FlDotData(show: true),
                  belowBarData: BarAreaData(
                    show: true,
                    color: theme.colorScheme.primary.withValues(alpha: 0.08),
                  ),
                ),
                LineChartBarData(
                  spots: [
                    for (var i = 0; i < points.length; i++)
                      FlSpot(i.toDouble(), points[i].expenses),
                  ],
                  isCurved: true,
                  color: theme.colorScheme.tertiary,
                  barWidth: 3,
                  dotData: const FlDotData(show: true),
                ),
                if (showActual)
                  LineChartBarData(
                    spots: [
                      for (var i = 0; i < points.length; i++)
                        FlSpot(i.toDouble(), points[i].actualExpenses),
                    ],
                    isCurved: true,
                    color: theme.colorScheme.error,
                    barWidth: 2,
                    dashArray: const [6, 4],
                    dotData: const FlDotData(show: true),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: [
            _LegendDot(color: theme.colorScheme.primary, label: l10n.income),
            _LegendDot(
              color: theme.colorScheme.tertiary,
              label: l10n.plannedExpenses,
            ),
            if (showActual)
              _LegendDot(
                color: theme.colorScheme.error,
                label: l10n.actualSpend,
              ),
          ],
        ),
      ],
    );
  }
}

class CategoryBreakdownChart extends ConsumerStatefulWidget {
  const CategoryBreakdownChart({super.key, required this.summary});

  final BudgetSummary summary;

  @override
  ConsumerState<CategoryBreakdownChart> createState() =>
      _CategoryBreakdownChartState();
}

class _CategoryBreakdownChartState
    extends ConsumerState<CategoryBreakdownChart> {
  var _pie = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final money = ref.watch(settingsViewModelProvider).money;
    final useActual = widget.summary.totalActualExpenses > 0;
    double sliceValue(CategoryBreakdown c) =>
        useActual ? c.actualAmount : c.amount;
    final totalForPct = useActual
        ? widget.summary.totalActualExpenses
        : widget.summary.totalExpenses;
    final slices = chartCategorySlices(widget.summary)
        .where((c) => sliceValue(c) > 0)
        .toList();

    if (slices.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.categoryChart,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(
                  value: true,
                  label: Text(l10n.chartPie),
                  icon: const Icon(Icons.pie_chart_outline, size: 18),
                ),
                ButtonSegment(
                  value: false,
                  label: Text(l10n.chartBar),
                  icon: const Icon(Icons.bar_chart, size: 18),
                ),
              ],
              selected: {_pie},
              onSelectionChanged: (s) => setState(() => _pie = s.first),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 220,
          child: _pie
              ? PieChart(
                  PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: 36,
                    sections: [
                      for (var i = 0; i < slices.length; i++)
                        PieChartSectionData(
                          value: sliceValue(slices[i]).clamp(0.0, double.infinity),
                          title: slices.length <= 5 && totalForPct > 0
                              ? '${(100 * sliceValue(slices[i]) / totalForPct).round()}%'
                              : '',
                          color: _chartPalette[i % _chartPalette.length],
                          radius: 56,
                          titleStyle: theme.textTheme.labelSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                )
              : BarChart(
                  BarChartData(
                    maxY: (sliceValue(slices.first) <= 0
                            ? 1.0
                            : sliceValue(slices.first)) *
                        1.2,
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      leftTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            final i = value.toInt();
                            if (i < 0 || i >= slices.length) {
                              return const SizedBox.shrink();
                            }
                            final name = slices[i].name;
                            final short = name.length > 8
                                ? '${name.substring(0, 7)}…'
                                : name;
                            return Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                short,
                                style: theme.textTheme.labelSmall,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    barGroups: [
                      for (var i = 0; i < slices.length; i++)
                        BarChartGroupData(
                          x: i,
                          barRods: [
                            BarChartRodData(
                              toY: sliceValue(slices[i]),
                              width: 18,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(4),
                              ),
                              color: _chartPalette[i % _chartPalette.length],
                            ),
                          ],
                        ),
                    ],
                    barTouchData: BarTouchData(
                      touchTooltipData: BarTouchTooltipData(
                        getTooltipItem: (group, groupIndex, rod, rodIndex) {
                          final slice = slices[group.x];
                          return BarTooltipItem(
                            '${slice.name}\n${money(sliceValue(slice))}',
                            TextStyle(
                              color: theme.colorScheme.onInverseSurface,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 6,
          children: [
            for (var i = 0; i < slices.length; i++)
              _LegendDot(
                color: _chartPalette[i % _chartPalette.length],
                label: '${slices[i].name} · ${money(sliceValue(slices[i]))}',
              ),
          ],
        ),
      ],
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
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.labelMedium),
      ],
    );
  }
}
