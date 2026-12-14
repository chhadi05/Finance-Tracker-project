import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/statistics_controller.dart';
import '../controllers/transaction_controller.dart';
import '../models/category.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/common.dart';

/// Charts: expenses by category (donut), income vs expense per month (bars)
/// and daily spending over the last 30 days (line).
class StatisticsView extends GetView<StatisticsController> {
  const StatisticsView({super.key});

  @override
  Widget build(BuildContext context) {
    final tx = Get.find<TransactionController>();
    return Scaffold(
      appBar: flatAppBar(context, 'Statistics'),
      body: Obx(() {
        if (tx.transactions.isEmpty) {
          return const Center(
            child: EmptyState(
              icon: Icons.insights_rounded,
              title: 'No data to chart',
              message: 'Add some transactions to see your spending patterns.',
            ),
          );
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
          children: [
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<StatsRange>(
                segments: [
                  for (final r in StatsRange.values) ButtonSegment(value: r, label: Text(r.label)),
                ],
                selected: {controller.range.value},
                showSelectedIcon: false,
                onSelectionChanged: (s) => controller.setRange(s.first),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    label: 'Income',
                    value: Fmt.money(controller.income),
                    color: AppColors.income,
                    icon: Icons.south_west_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatCard(
                    label: 'Expenses',
                    value: Fmt.money(controller.expense),
                    color: AppColors.expense,
                    icon: Icons.north_east_rounded,
                  ),
                ),
              ],
            ),
            const SectionHeader('Expenses by category'),
            _CategoryPie(
              data: controller.expenseByCategory,
              touchedIndex: controller.touchedIndex.value,
              onTouch: (i) => controller.touchedIndex.value = i,
            ),
            const SectionHeader('Income vs expenses (6 months)'),
            _MonthlyBars(data: controller.monthly),
            const SectionHeader('Daily spending (last 30 days)'),
            _DailyLine(values: controller.daily),
          ],
        );
      }),
    );
  }
}

// ------------------------------------------------------------------ Donut

class _CategoryPie extends StatelessWidget {
  const _CategoryPie({required this.data, required this.touchedIndex, required this.onTouch});

  final Map<String, double> data;
  final int touchedIndex;
  final ValueChanged<int> onTouch;

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const Panel(child: Text('No expenses in this period.'));
    }
    final total = data.values.fold(0.0, (a, b) => a + b);
    final entries = data.entries.toList();
    final selected = touchedIndex >= 0 && touchedIndex < entries.length ? entries[touchedIndex] : null;

    return Panel(
      child: Column(
        children: [
          SizedBox(
            height: 220,
            child: Stack(
              alignment: Alignment.center,
              children: [
                PieChart(
                  PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: 62,
                    pieTouchData: PieTouchData(
                      touchCallback: (event, response) {
                        // React to taps only, so a slice stays selected after the finger lifts.
                        if (event is! FlTapUpEvent || response?.touchedSection == null) {
                          return;
                        }
                        final i = response!.touchedSection!.touchedSectionIndex;
                        if (i >= 0) onTouch(i == touchedIndex ? -1 : i);
                      },
                    ),
                    sections: [
                      for (var i = 0; i < entries.length; i++)
                        PieChartSectionData(
                          value: entries[i].value,
                          color: Categories.find(entries[i].key).color,
                          radius: i == touchedIndex ? 40 : 32,
                          title: entries[i].value / total >= 0.08
                              ? '${(entries[i].value / total * 100).round()}%'
                              : '',
                          titleStyle: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      selected?.key ?? 'Total spent',
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      Fmt.money(selected?.value ?? total),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < entries.length; i++)
            InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => onTouch(i == touchedIndex ? -1 : i),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 6),
                decoration: BoxDecoration(
                  color: i == touchedIndex
                      ? Categories.find(entries[i].key).color.withAlpha(25)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Categories.find(entries[i].key).color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(entries[i].key)),
                    Text(
                      '${(entries[i].value / total * 100).toStringAsFixed(1)}%',
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 100,
                      child: Text(
                        Fmt.money(entries[i].value),
                        textAlign: TextAlign.right,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------- Bar chart

class _MonthlyBars extends StatelessWidget {
  const _MonthlyBars({required this.data});

  final List<MonthSummary> data;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final maxValue = data.fold(0.0, (m, s) => math.max(m, math.max(s.income, s.expense)));
    final maxY = maxValue <= 0 ? 100.0 : maxValue * 1.2;
    final labelStyle = TextStyle(fontSize: 11, color: scheme.onSurfaceVariant);

    return Panel(
      padding: const EdgeInsets.fromLTRB(8, 20, 16, 12),
      child: Column(
        children: [
          SizedBox(
            height: 220,
            child: BarChart(
              BarChartData(
                maxY: maxY,
                alignment: BarChartAlignment.spaceAround,
                borderData: FlBorderData(show: false),
                gridData: FlGridData(
                  drawVerticalLine: false,
                  horizontalInterval: maxY / 4,
                  getDrawingHorizontalLine: (_) =>
                      FlLine(color: scheme.outlineVariant.withAlpha(120), strokeWidth: 1),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      interval: maxY / 4,
                      getTitlesWidget: (v, meta) => v == meta.max
                          ? const SizedBox.shrink()
                          : Text(Fmt.compact(v), style: labelStyle),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 26,
                      getTitlesWidget: (v, meta) {
                        final i = v.toInt();
                        if (i < 0 || i >= data.length) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(Fmt.monthShort(data[i].month), style: labelStyle),
                        );
                      },
                    ),
                  ),
                ),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => scheme.inverseSurface,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) => BarTooltipItem(
                      '${rodIndex == 0 ? 'Income' : 'Expense'}\n${Fmt.money(rod.toY)}',
                      TextStyle(color: scheme.onInverseSurface, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                barGroups: [
                  for (var i = 0; i < data.length; i++)
                    BarChartGroupData(
                      x: i,
                      barsSpace: 4,
                      barRods: [
                        _rod(data[i].income, AppColors.income),
                        _rod(data[i].expense, AppColors.expense),
                      ],
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _Legend(color: AppColors.income, label: 'Income'),
              SizedBox(width: 20),
              _Legend(color: AppColors.expense, label: 'Expense'),
            ],
          ),
        ],
      ),
    );
  }

  BarChartRodData _rod(double y, Color color) => BarChartRodData(
        toY: y,
        color: color,
        width: 12,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
      );
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}

// ------------------------------------------------------------ Line chart

class _DailyLine extends StatelessWidget {
  const _DailyLine({required this.values});

  final List<double> values;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final labelStyle = TextStyle(fontSize: 11, color: scheme.onSurfaceVariant);
    final maxValue = values.fold(0.0, (m, v) => math.max(m, v));
    final maxY = maxValue <= 0 ? 100.0 : maxValue * 1.2;
    final today = DateTime.now();
    final first = DateTime(today.year, today.month, today.day)
        .subtract(Duration(days: values.length - 1));
    final total = values.fold(0.0, (a, b) => a + b);

    return Panel(
      padding: const EdgeInsets.fromLTRB(8, 16, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 8, bottom: 12),
            child: Text(
              'Average ${Fmt.money(total / values.length)} per day',
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
          ),
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: (values.length - 1).toDouble(),
                minY: 0,
                maxY: maxY,
                borderData: FlBorderData(show: false),
                gridData: FlGridData(
                  drawVerticalLine: false,
                  horizontalInterval: maxY / 4,
                  getDrawingHorizontalLine: (_) =>
                      FlLine(color: scheme.outlineVariant.withAlpha(120), strokeWidth: 1),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      interval: maxY / 4,
                      getTitlesWidget: (v, meta) => v == meta.max
                          ? const SizedBox.shrink()
                          : Text(Fmt.compact(v), style: labelStyle),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 26,
                      interval: 7,
                      getTitlesWidget: (v, meta) {
                        // fl_chart also asks for the last x value; skip it so labels don't overlap.
                        if (v.toInt() % 7 != 0) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            Fmt.dayMonth(first.add(Duration(days: v.toInt()))),
                            style: labelStyle,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (_) => scheme.inverseSurface,
                    getTooltipItems: (spots) => [
                      for (final s in spots)
                        LineTooltipItem(
                          '${Fmt.dayMonth(first.add(Duration(days: s.x.toInt())))}\n${Fmt.money(s.y)}',
                          TextStyle(color: scheme.onInverseSurface, fontWeight: FontWeight.w600),
                        ),
                    ],
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: [
                      for (var i = 0; i < values.length; i++) FlSpot(i.toDouble(), values[i]),
                    ],
                    isCurved: true,
                    preventCurveOverShooting: true,
                    color: scheme.primary,
                    barWidth: 3,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [scheme.primary.withAlpha(80), scheme.primary.withAlpha(0)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
