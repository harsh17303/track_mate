import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/models/card_model.dart';
import '../../provider/card_provider.dart';

class CreateCardSheet extends ConsumerStatefulWidget {
  final CardModel? cardToEdit;

  const CreateCardSheet({super.key, this.cardToEdit});

  @override
  ConsumerState<CreateCardSheet> createState() => _CreateCardSheetState();
}

class _CreateCardSheetState extends ConsumerState<CreateCardSheet> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  LifecycleType _lifecycle = LifecycleType.daily;
  String _selectedColor = '#7C3AED';
  DateTime? _startDate;
  DateTime? _endDate;

  final _lifecycleOptions = [
    (LifecycleType.daily, 'Daily', Icons.wb_sunny_rounded),
    (LifecycleType.weekly, 'Weekly', Icons.date_range_rounded),
    (LifecycleType.monthly, 'Monthly', Icons.calendar_month_rounded),
    (LifecycleType.dateRange, 'Custom Range', Icons.tune_rounded),
    (LifecycleType.oneTime, 'One-time', Icons.check_circle_outline),
  ];

  final _colors = [
    '#7C3AED',
    '#2563EB',
    '#059669',
    '#DC2626',
    '#D97706',
    '#DB2777',
    '#0891B2',
    '#7C3AED',
    '#65A30D',
    '#9333EA',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.cardToEdit != null) {
      final c = widget.cardToEdit!;
      _titleController.text = c.title;
      _descController.text = c.description;
      _lifecycle = c.lifecycleType;
      _selectedColor = c.colorHex;
      _startDate = c.startDate;
      _endDate = c.endDate;
    }
  }

  Color _hexToColor(String hex) {
    try {
      return Color(int.parse('FF${hex.replaceFirst('#', '')}', radix: 16));
    } catch (_) {
      return AppColors.primary;
    }
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Title is required')));
      return;
    }

    if (widget.cardToEdit == null) {
      await ref
          .read(cardProvider.notifier)
          .addCard(
            title: title,
            description: _descController.text.trim(),
            colorHex: _selectedColor,
            lifecycleType: _lifecycle,
            startDate: _startDate,
            endDate: _endDate,
          );
    } else {
      final card = widget.cardToEdit!;
      card.title = title;
      card.description = _descController.text.trim();
      card.colorHex = _selectedColor;
      card.lifecycleType = _lifecycle;
      card.startDate = _startDate;
      card.endDate = _endDate;
      await ref.read(cardProvider.notifier).updateCard(card);
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final accent = _hexToColor(_selectedColor);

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
            // Handle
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
            Text(
              widget.cardToEdit == null ? 'New Card' : 'Edit Card',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 20),

            // Title
            TextField(
              controller: _titleController,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: const InputDecoration(
                labelText: 'Card Title',
                prefixIcon: Icon(
                  Icons.title_rounded,
                  color: AppColors.textHint,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Description
            TextField(
              controller: _descController,
              style: const TextStyle(color: AppColors.textPrimary),
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                prefixIcon: Icon(
                  Icons.notes_rounded,
                  color: AppColors.textHint,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Lifecycle picker
            const Text(
              'Repeat',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _lifecycleOptions.map((opt) {
                final selected = _lifecycle == opt.$1;
                return GestureDetector(
                  onTap: () => setState(() => _lifecycle = opt.$1),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? accent.withOpacity(0.2)
                          : AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: selected ? accent : AppColors.cardBorder,
                        width: selected ? 1.5 : 0.5,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          opt.$3,
                          size: 14,
                          color: selected ? accent : AppColors.textHint,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          opt.$2,
                          style: TextStyle(
                            color: selected ? accent : AppColors.textSecondary,
                            fontSize: 13,
                            fontWeight: selected
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),

            // Date range if custom
            if (_lifecycle == LifecycleType.dateRange) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _DatePickerButton(
                      label: 'Start',
                      date: _startDate,
                      onPicked: (d) => setState(() => _startDate = d),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _DatePickerButton(
                      label: 'End',
                      date: _endDate,
                      onPicked: (d) => setState(() => _endDate = d),
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 20),

            // Color picker
            const Text(
              'Color',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _colors.map((hex) {
                final color = _hexToColor(hex);
                final selected = _selectedColor == hex;
                return GestureDetector(
                  onTap: () => setState(() => _selectedColor = hex),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: selected
                          ? Border.all(color: Colors.white, width: 2.5)
                          : null,
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                color: color.withOpacity(0.5),
                                blurRadius: 8,
                              ),
                            ]
                          : null,
                    ),
                    child: selected
                        ? const Icon(Icons.check, color: Colors.white, size: 16)
                        : null,
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 28),

            // Save button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  widget.cardToEdit == null ? 'Create Card' : 'Save Changes',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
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
    _descController.dispose();
    super.dispose();
  }
}

class _DatePickerButton extends StatelessWidget {
  final String label;
  final DateTime? date;
  final ValueChanged<DateTime> onPicked;

  const _DatePickerButton({
    required this.label,
    this.date,
    required this.onPicked,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date ?? DateTime.now(),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
        );
        if (picked != null) onPicked(picked);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.cardBorder, width: 0.5),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.calendar_today_rounded,
              size: 14,
              color: AppColors.textHint,
            ),
            const SizedBox(width: 6),
            Text(
              date == null
                  ? label
                  : '${date!.day}/${date!.month}/${date!.year}',
              style: TextStyle(
                color: date == null
                    ? AppColors.textHint
                    : AppColors.textPrimary,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
