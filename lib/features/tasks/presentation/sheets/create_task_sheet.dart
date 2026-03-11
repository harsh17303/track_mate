import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../provider/task_provider.dart';

class CreateTaskSheet extends ConsumerStatefulWidget {
  final String cardId;

  const CreateTaskSheet({super.key, required this.cardId});

  @override
  ConsumerState<CreateTaskSheet> createState() => _CreateTaskSheetState();
}

class _CreateTaskSheetState extends ConsumerState<CreateTaskSheet> {
  final _titleController = TextEditingController();
  int _weight = 5;
  TimeOfDay? _dueTime;
  bool _autoReset = true;

  Future<void> _save() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Task title is required')));
      return;
    }

    DateTime? dueDateTime;
    if (_dueTime != null) {
      final now = DateTime.now();
      dueDateTime = DateTime(
        now.year,
        now.month,
        now.day,
        _dueTime!.hour,
        _dueTime!.minute,
      );
    }

    await ref
        .read(taskProvider.notifier)
        .addTask(
          cardId: widget.cardId,
          title: title,
          weight: _weight,
          dueTime: dueDateTime,
          autoReset: _autoReset,
        );

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: AppColors.cardBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const Text(
              'New Task',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _titleController,
              style: const TextStyle(color: AppColors.textPrimary),
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Task Title',
                prefixIcon: Icon(
                  Icons.task_alt_rounded,
                  color: AppColors.textHint,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Weight slider
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Points Weight',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('🔥', style: TextStyle(fontSize: 14)),
                      const SizedBox(width: 4),
                      Text(
                        '$_weight pts',
                        style: const TextStyle(
                          color: AppColors.primaryLight,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: AppColors.primary,
                inactiveTrackColor: AppColors.surfaceLight,
                thumbColor: AppColors.primaryLight,
                overlayColor: AppColors.primary.withOpacity(0.2),
                trackHeight: 4,
              ),
              child: Slider(
                value: _weight.toDouble(),
                min: 1,
                max: 10,
                divisions: 9,
                label: '$_weight',
                onChanged: (v) => setState(() => _weight = v.toInt()),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text(
                  '1',
                  style: TextStyle(color: AppColors.textHint, fontSize: 11),
                ),
                Text(
                  '10',
                  style: TextStyle(color: AppColors.textHint, fontSize: 11),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Due time
            GestureDetector(
              onTap: () async {
                final picked = await showTimePicker(
                  context: context,
                  initialTime: _dueTime ?? TimeOfDay.now(),
                );
                if (picked != null) setState(() => _dueTime = picked);
              },
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.cardBorder, width: 0.5),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      color: AppColors.textHint,
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      _dueTime == null
                          ? 'Set Reminder Time (optional)'
                          : 'Reminder: ${_dueTime!.format(context)}',
                      style: TextStyle(
                        color: _dueTime == null
                            ? AppColors.textHint
                            : AppColors.textPrimary,
                        fontSize: 14,
                      ),
                    ),
                    const Spacer(),
                    if (_dueTime != null)
                      GestureDetector(
                        onTap: () => setState(() => _dueTime = null),
                        child: const Icon(
                          Icons.close,
                          color: AppColors.textHint,
                          size: 16,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Auto reset toggle
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.cardBorder, width: 0.5),
              ),
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Auto Reset Daily',
                  style: TextStyle(color: AppColors.textPrimary, fontSize: 14),
                ),
                subtitle: const Text(
                  'Resets to pending each day',
                  style: TextStyle(color: AppColors.textHint, fontSize: 11),
                ),
                value: _autoReset,
                activeColor: AppColors.primary,
                onChanged: (v) => setState(() => _autoReset = v),
              ),
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Add Task',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }
}
