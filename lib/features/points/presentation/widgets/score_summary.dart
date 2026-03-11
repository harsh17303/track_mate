import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../provider/points_provider.dart';

class ScoreSummaryWidget extends ConsumerWidget {
  const ScoreSummaryWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final points = ref.watch(pointsProvider);

    return Row(
      children: [
        _ScoreCard(
          label: 'Today',
          value: points.dailyScore,
          icon: Icons.wb_sunny_rounded,
          color: AppColors.warning,
        ),
        const SizedBox(width: 12),
        _ScoreCard(
          label: 'This Week',
          value: points.weeklyScore,
          icon: Icons.bar_chart_rounded,
          color: AppColors.secondary,
        ),
        const SizedBox(width: 12),
        _ScoreCard(
          label: 'Lifetime',
          value: points.lifetimeScore,
          icon: Icons.auto_awesome_rounded,
          color: AppColors.primaryLight,
        ),
      ],
    );
  }
}

class _ScoreCard extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;
  final Color color;

  const _ScoreCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.25), width: 0.5),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(height: 8),
            Text(
              '$value',
              style: TextStyle(
                color: color,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(color: AppColors.textHint, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}
