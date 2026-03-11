import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/streak_service.dart';
import '../../provider/analytics_provider.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analytics = ref.watch(analyticsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // App Bar
          SliverToBoxAdapter(
            child: Container(
              padding: EdgeInsets.fromLTRB(
                20,
                MediaQuery.of(context).padding.top + 20,
                20,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Analytics',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Your progress at a glance',
                    style: TextStyle(color: AppColors.textHint, fontSize: 13),
                  ),
                  const SizedBox(height: 24),

                  // Streak cards
                  _StreakRow(
                    current: analytics.currentStreak,
                    longest: analytics.longestStreak,
                  ),
                  const SizedBox(height: 24),

                  // Weekly bar chart
                  _SectionHeader(title: '7-Day Completions'),
                  const SizedBox(height: 12),
                  _WeeklyBarChart(completions: analytics.weeklyCompletions),
                  const SizedBox(height: 24),

                  // Heatmap
                  _SectionHeader(title: 'Activity Heatmap (13 weeks)'),
                  const SizedBox(height: 12),
                  _HeatmapWidget(data: analytics.heatmapData),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Streak Row ────────────────────────────────────────────────────────────────

class _StreakRow extends StatelessWidget {
  final int current;
  final int longest;

  const _StreakRow({required this.current, required this.longest});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StreakCard(
            value: current,
            label: 'Current Streak',
            emoji: '🔥',
            color: AppColors.warning,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StreakCard(
            value: longest,
            label: 'Longest Streak',
            emoji: '🏆',
            color: AppColors.primaryLight,
          ),
        ),
      ],
    );
  }
}

class _StreakCard extends StatelessWidget {
  final int value;
  final String label;
  final String emoji;
  final Color color;

  const _StreakCard({
    required this.value,
    required this.label,
    required this.emoji,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.25), width: 0.5),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(height: 8),
          Text(
            '$value day${value == 1 ? '' : 's'}',
            style: TextStyle(
              color: color,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(color: AppColors.textHint, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

// ─── Section Header ────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

// ─── Weekly Bar Chart ──────────────────────────────────────────────────────────

class _WeeklyBarChart extends StatelessWidget {
  final List<DailyCompletion> completions;

  const _WeeklyBarChart({required this.completions});

  @override
  Widget build(BuildContext context) {
    if (completions.isEmpty) {
      return const _EmptyChart();
    }

    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final maxY =
        (completions.map((c) => c.count).reduce((a, b) => a > b ? a : b) + 2)
            .toDouble();

    return Container(
      height: 180,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder, width: 0.5),
      ),
      child: BarChart(
        BarChartData(
          maxY: maxY < 2 ? 5 : maxY,
          minY: 0,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (v) =>
                FlLine(color: AppColors.cardBorder, strokeWidth: 0.5),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                getTitlesWidget: (v, meta) => Text(
                  '${v.toInt()}',
                  style: const TextStyle(
                    color: AppColors.textHint,
                    fontSize: 10,
                  ),
                ),
              ),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (v, meta) {
                  final i = v.toInt();
                  if (i < 0 || i >= completions.length) {
                    return const SizedBox.shrink();
                  }
                  final weekday = completions[i].date.weekday - 1;
                  return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      days[weekday % 7],
                      style: const TextStyle(
                        color: AppColors.textHint,
                        fontSize: 10,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: List.generate(completions.length, (i) {
            final c = completions[i];
            final isToday = _dateKey(c.date) == _dateKey(DateTime.now());
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: c.count.toDouble(),
                  color: isToday
                      ? AppColors.primary
                      : AppColors.primaryLight.withOpacity(0.5),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(6),
                  ),
                  width: 18,
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  String _dateKey(DateTime d) => '${d.year}-${d.month}-${d.day}';
}

// ─── Heatmap ───────────────────────────────────────────────────────────────────

class _HeatmapWidget extends StatelessWidget {
  final Map<DateTime, int> data;

  const _HeatmapWidget({required this.data});

  @override
  Widget build(BuildContext context) {
    // Build 13 weeks × 7 days grid starting from 91 days ago
    final now = DateTime.now();
    final startDate = now.subtract(const Duration(days: 90));

    // Align to Monday
    final alignedStart = startDate.subtract(
      Duration(days: startDate.weekday - 1),
    );

    // Count max for color scaling
    final maxCount = data.values.isEmpty
        ? 1
        : data.values.reduce((a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Month labels
          Row(children: _buildMonthLabels(alignedStart)),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(13, (week) {
              return Expanded(
                child: Column(
                  children: List.generate(7, (day) {
                    final date = alignedStart.add(
                      Duration(days: week * 7 + day),
                    );
                    final key = DateTime(date.year, date.month, date.day);
                    final count = data[key] ?? 0;
                    final isFuture = date.isAfter(now);

                    return Padding(
                      padding: const EdgeInsets.all(1.5),
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: Container(
                          decoration: BoxDecoration(
                            color: isFuture
                                ? Colors.transparent
                                : count == 0
                                ? AppColors.surfaceLight
                                : AppColors.primary.withOpacity(
                                    0.2 +
                                        0.8 *
                                            (count / maxCount).clamp(0.0, 1.0),
                                  ),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              );
            }),
          ),
          // Legend
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              const Text(
                'Less',
                style: TextStyle(color: AppColors.textHint, fontSize: 10),
              ),
              const SizedBox(width: 4),
              ...[0.1, 0.3, 0.5, 0.7, 1.0].map(
                (opacity) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1.5),
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(opacity),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              const Text(
                'More',
                style: TextStyle(color: AppColors.textHint, fontSize: 10),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _buildMonthLabels(DateTime start) {
    final labels = <Widget>[];
    String? lastMonth;

    for (int w = 0; w < 13; w++) {
      final date = start.add(Duration(days: w * 7));
      final monthAbbr = _monthAbbr(date.month);
      if (monthAbbr != lastMonth) {
        labels.add(
          Expanded(
            child: Text(
              monthAbbr,
              style: const TextStyle(color: AppColors.textHint, fontSize: 9),
            ),
          ),
        );
        lastMonth = monthAbbr;
      } else {
        labels.add(const Expanded(child: SizedBox.shrink()));
      }
    }

    return labels;
  }

  String _monthAbbr(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }
}

class _EmptyChart extends StatelessWidget {
  const _EmptyChart();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 140,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder, width: 0.5),
      ),
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bar_chart_rounded, color: AppColors.textHint, size: 36),
            SizedBox(height: 8),
            Text(
              'Complete tasks to see your stats',
              style: TextStyle(color: AppColors.textHint, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
