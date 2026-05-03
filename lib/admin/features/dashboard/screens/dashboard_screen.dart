import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/data/admin_mock_data.dart';
import '../../../shared/widgets/admin_widgets.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = AdminMockData.dashboardStats;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Dashboard',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 20),

          // ── Stat tiles ────────────────────────────────────────────────
          LayoutBuilder(builder: (context, constraints) {
            final cols = constraints.maxWidth > 900 ? 4 : 2;
            return GridView.count(
              crossAxisCount: cols,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 2.2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                StatTile(
                  label: 'Total Users',
                  value: _fmt(stats.totalUsers),
                  icon: Icons.people_outline,
                ),
                StatTile(
                  label: 'Premium Users',
                  value: _fmt(stats.premiumUsers),
                  icon: Icons.star_outline,
                  iconColor: Colors.amber[700],
                ),
                StatTile(
                  label: 'Total Items',
                  value: _fmt(stats.totalItems),
                  icon: Icons.checklist_outlined,
                  iconColor: Colors.green[700],
                ),
                StatTile(
                  label: 'Pending Submissions',
                  value: '${stats.pendingSubmissions}',
                  icon: Icons.inbox_outlined,
                  iconColor: Colors.orange[700],
                ),
              ],
            );
          }),

          const SizedBox(height: 24),

          // ── Charts row ────────────────────────────────────────────────
          LayoutBuilder(builder: (context, constraints) {
            final wide = constraints.maxWidth > 900;
            final charts = [
              _WeeklyLineChart(
                title: 'Weekly Active Users',
                data: AdminMockData.weeklyUsers,
                color: Theme.of(context).colorScheme.primary,
              ),
              _WeeklyLineChart(
                title: 'Weekly Completions',
                data: AdminMockData.weeklyCompletions,
                color: Colors.green[600]!,
              ),
            ];
            if (wide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: charts
                    .map((c) => Expanded(child: c))
                    .expand((w) => [w, const SizedBox(width: 12)])
                    .take(charts.length * 2 - 1)
                    .toList(),
              );
            }
            return Column(
              children: charts
                  .expand((c) => [c, const SizedBox(height: 12)])
                  .take(charts.length * 2 - 1)
                  .toList(),
            );
          }),

          const SizedBox(height: 24),

          // ── Top 10 items ──────────────────────────────────────────────
          AdminSectionCard(
            title: 'Top 10 Items by Completions (This Month)',
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _TopItemsChart(),
            ),
          ),
        ],
      ),
    );
  }

  String _fmt(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}k';
    return '$n';
  }
}

// ── Weekly line chart ─────────────────────────────────────────────────────────

class _WeeklyLineChart extends StatelessWidget {
  final String title;
  final List<dynamic> data; // _ChartPoint
  final Color color;

  const _WeeklyLineChart({
    required this.title,
    required this.data,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return AdminSectionCard(
      title: title,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 16, 16),
        child: SizedBox(
          height: 180,
          child: LineChart(
            LineChartData(
              gridData: FlGridData(
                drawVerticalLine: false,
                horizontalInterval: 300,
                getDrawingHorizontalLine: (_) => FlLine(
                  color: Theme.of(context)
                      .colorScheme
                      .outlineVariant
                      .withValues(alpha: 0.3),
                  strokeWidth: 1,
                ),
              ),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                leftTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (v, _) {
                      final idx = v.toInt();
                      if (idx < 0 || idx >= data.length) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          (data[idx] as dynamic).label as String,
                          style: TextStyle(
                            fontSize: 10,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.5),
                          ),
                        ),
                      );
                    },
                    interval: 1,
                    reservedSize: 24,
                  ),
                ),
              ),
              lineBarsData: [
                LineChartBarData(
                  spots: [
                    for (int i = 0; i < data.length; i++)
                      FlSpot(
                          i.toDouble(), (data[i] as dynamic).value as double),
                  ],
                  isCurved: true,
                  color: color,
                  barWidth: 2.5,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    color: color.withValues(alpha: 0.08),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Top items horizontal bar chart ────────────────────────────────────────────

class _TopItemsChart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final items = AdminMockData.topItems;
    final cs = Theme.of(context).colorScheme;
    final maxVal = (items.first as dynamic).completions as int;

    return Column(
      children: [
        for (int i = 0; i < items.length; i++) ...[
          Row(
            children: [
              SizedBox(
                width: 24,
                child: Text(
                  '${i + 1}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: cs.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 3,
                child: Text(
                  (items[i] as dynamic).title as String,
                  style: const TextStyle(fontSize: 12),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: ((items[i] as dynamic).completions as int) / maxVal,
                    minHeight: 8,
                    backgroundColor: cs.primary.withValues(alpha: 0.1),
                    valueColor: AlwaysStoppedAnimation<Color>(cs.primary),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 40,
                child: Text(
                  '${(items[i] as dynamic).completions}',
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
          if (i < items.length - 1) const SizedBox(height: 10),
        ]
      ],
    );
  }
}
