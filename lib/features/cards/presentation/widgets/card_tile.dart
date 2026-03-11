import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/models/card_model.dart';
import '../../../tasks/provider/task_provider.dart';

class CardTile extends ConsumerWidget {
  final CardModel card;
  final VoidCallback? onLongPress;

  const CardTile({super.key, required this.card, this.onLongPress});

  Color get accentColor {
    try {
      final hex = card.colorHex.replaceFirst('#', '');
      return Color(int.parse('FF$hex', radix: 16));
    } catch (_) {
      return AppColors.primary;
    }
  }

  String get lifecycleLabel {
    switch (card.lifecycleType) {
      case LifecycleType.daily:
        return 'Daily';
      case LifecycleType.weekly:
        return 'Weekly';
      case LifecycleType.monthly:
        return 'Monthly';
      case LifecycleType.dateRange:
        return 'Custom';
      case LifecycleType.oneTime:
        return 'One-time';
    }
  }

  IconData get lifecycleIcon {
    switch (card.lifecycleType) {
      case LifecycleType.daily:
        return Icons.wb_sunny_rounded;
      case LifecycleType.weekly:
        return Icons.date_range_rounded;
      case LifecycleType.monthly:
        return Icons.calendar_month_rounded;
      case LifecycleType.dateRange:
        return Icons.date_range_outlined;
      case LifecycleType.oneTime:
        return Icons.check_circle_outline;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allTasks = ref.watch(tasksByCardProvider(card.id));
    final total = allTasks.length;
    final done = allTasks.where((t) => t.status.name == 'completed').length;
    final progress = total == 0 ? 0.0 : done / total;

    return GestureDetector(
      onTap: () => context.push('/cards/${card.id}'),
      onLongPress: onLongPress,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: accentColor.withOpacity(0.35), width: 1),
          boxShadow: [
            BoxShadow(
              color: accentColor.withOpacity(0.12),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // Icon circle
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: accentColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          lifecycleIcon,
                          color: accentColor,
                          size: 18,
                        ),
                      ),
                      const Spacer(),
                      // Lifecycle badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: accentColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: accentColor.withOpacity(0.3),
                            width: 0.5,
                          ),
                        ),
                        child: Text(
                          lifecycleLabel,
                          style: TextStyle(
                            color: accentColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    card.title,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (card.description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      card.description,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const Spacer(),
                  // Progress
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '$done/$total tasks',
                            style: const TextStyle(
                              color: AppColors.textHint,
                              fontSize: 11,
                            ),
                          ),
                          Text(
                            '${(progress * 100).toInt()}%',
                            style: TextStyle(
                              color: accentColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: progress,
                          backgroundColor: accentColor.withOpacity(0.15),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            accentColor,
                          ),
                          minHeight: 5,
                        ),
                      ),
                    ],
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
