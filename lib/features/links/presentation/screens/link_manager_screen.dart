import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/models/task_model.dart';
import '../../../links/provider/link_provider.dart';
import '../../../tasks/provider/task_provider.dart';

class LinkManagerScreen extends ConsumerStatefulWidget {
  const LinkManagerScreen({super.key});

  @override
  ConsumerState<LinkManagerScreen> createState() => _LinkManagerScreenState();
}

class _LinkManagerScreenState extends ConsumerState<LinkManagerScreen> {
  @override
  Widget build(BuildContext context) {
    final links = ref.watch(linkProvider);
    final allTasks = ref.watch(taskProvider);

    String taskName(String taskId) {
      final task = allTasks.cast<TaskModel?>().firstWhere(
        (t) => t?.id == taskId,
        orElse: () => null,
      );
      return task?.title ?? 'Unknown Task';
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Link Manager'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_link_rounded),
            tooltip: 'Create Link',
            onPressed: () => _showCreateLinkSheet(context, allTasks),
          ),
        ],
      ),
      body: links.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.link_off_rounded,
                    size: 56,
                    color: AppColors.textHint,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'No links yet',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Links auto-complete tasks when their source is done',
                    style: TextStyle(color: AppColors.textHint, fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => _showCreateLinkSheet(context, allTasks),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.add_link_rounded),
                    label: const Text('Create a Link'),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: links.length,
              itemBuilder: (context, index) {
                final link = links[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: link.isEnabled
                          ? AppColors.primary.withOpacity(0.3)
                          : AppColors.cardBorder,
                      width: 0.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.task_alt_rounded,
                                    color: AppColors.primaryLight,
                                    size: 14,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    taskName(link.sourceId),
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 10),
                              child: Column(
                                children: [
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Container(
                                        width: 1,
                                        height: 14,
                                        color: AppColors.primary,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: AppColors.success.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.check_circle_outline_rounded,
                                    color: AppColors.success,
                                    size: 14,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    taskName(link.targetId),
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 14,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        children: [
                          Switch(
                            value: link.isEnabled,
                            activeColor: AppColors.primary,
                            onChanged: (_) {
                              ref
                                  .read(linkProvider.notifier)
                                  .toggleLink(link.id);
                            },
                          ),
                          GestureDetector(
                            onTap: () => ref
                                .read(linkProvider.notifier)
                                .deleteLink(link.id),
                            child: const Icon(
                              Icons.delete_outline_rounded,
                              color: AppColors.error,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  void _showCreateLinkSheet(BuildContext context, List<TaskModel> allTasks) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CreateLinkSheet(allTasks: allTasks),
    );
  }
}

class _CreateLinkSheet extends ConsumerStatefulWidget {
  final List<TaskModel> allTasks;

  const _CreateLinkSheet({required this.allTasks});

  @override
  ConsumerState<_CreateLinkSheet> createState() => _CreateLinkSheetState();
}

class _CreateLinkSheetState extends ConsumerState<_CreateLinkSheet> {
  String? _sourceId;
  String? _targetId;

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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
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
            'Create Link',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'When the source task is completed, target is auto-completed.',
            style: TextStyle(color: AppColors.textHint, fontSize: 12),
          ),
          const SizedBox(height: 20),
          _TaskDropdown(
            label: '⚡ Source Task (trigger)',
            tasks: widget.allTasks,
            value: _sourceId,
            onChanged: (id) => setState(() => _sourceId = id),
            exclude: _targetId,
          ),
          const SizedBox(height: 12),
          const Center(
            child: Icon(Icons.arrow_downward_rounded, color: AppColors.primary),
          ),
          const SizedBox(height: 12),
          _TaskDropdown(
            label: '✅ Target Task (auto-complete)',
            tasks: widget.allTasks,
            value: _targetId,
            onChanged: (id) => setState(() => _targetId = id),
            exclude: _sourceId,
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _sourceId == null || _targetId == null
                  ? null
                  : () async {
                      await ref
                          .read(linkProvider.notifier)
                          .addLink(sourceId: _sourceId!, targetId: _targetId!);
                      if (context.mounted) Navigator.pop(context);
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Create Link',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskDropdown extends StatelessWidget {
  final String label;
  final List<TaskModel> tasks;
  final String? value;
  final ValueChanged<String?> onChanged;
  final String? exclude;

  const _TaskDropdown({
    required this.label,
    required this.tasks,
    required this.value,
    required this.onChanged,
    this.exclude,
  });

  @override
  Widget build(BuildContext context) {
    final filtered = tasks.where((t) => t.id != exclude).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.cardBorder, width: 0.5),
          ),
          child: DropdownButton<String>(
            value: value,
            isExpanded: true,
            underline: const SizedBox(),
            dropdownColor: AppColors.surfaceLight,
            hint: const Text(
              'Select task',
              style: TextStyle(color: AppColors.textHint),
            ),
            items: filtered
                .map(
                  (t) => DropdownMenuItem(
                    value: t.id,
                    child: Text(
                      t.title,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                      ),
                    ),
                  ),
                )
                .toList(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
