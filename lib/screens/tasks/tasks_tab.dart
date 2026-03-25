import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../services/task_event_service.dart';
import '../../models/models.dart';
import '../../shared/theme/app_theme.dart';
import '../../shared/widgets/widgets.dart';

class TasksTab extends StatelessWidget {
  final AppUser user;
  final List<AppUser> relatedUsers;
  const TasksTab({super.key, required this.user, required this.relatedUsers});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Task>>(
      stream: context.read<TaskService>().getUserTasks(user.uid),
      builder: (ctx, snap) {
        final tasks = snap.data ?? [];
        return Scaffold(
          backgroundColor: AppTheme.bg,
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => showTaskModal(context, user, relatedUsers),
            icon: const Icon(Icons.add),
            label: const Text('Ajouter'),
            backgroundColor: AppTheme.primary,
          ),
          body: tasks.isEmpty
              ? const EmptyState(
                  emoji: '✅',
                  message: 'Aucune tâche.\nAppuyez sur + pour commencer.')
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
                  itemCount: tasks.length,
                  itemBuilder: (_, i) =>
                      TaskCard(task: tasks[i], user: user, relatedUsers: relatedUsers),
                ),
        );
      },
    );
  }
}

class TaskCard extends StatelessWidget {
  final Task task;
  final AppUser user;
  final List<AppUser> relatedUsers;
  const TaskCard({super.key, required this.task, required this.user, required this.relatedUsers});

  @override
  Widget build(BuildContext context) {
    final taskService = context.read<TaskService>();
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: () => taskService.toggleComplete(task.id!, !task.completed),
                  child: Icon(
                    task.completed ? Icons.check_circle : Icons.radio_button_unchecked,
                    color: task.completed ? AppTheme.accent : AppTheme.border,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    task.title,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: task.completed ? AppTheme.textLight : AppTheme.textPrimary,
                      decoration: task.completed ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 18, color: AppTheme.textSecondary),
                  onPressed: () => showTaskModal(context, user, relatedUsers, task: task),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 4),
                IconButton(
                  icon: const Icon(Icons.delete_outline, size: 18, color: AppTheme.danger),
                  onPressed: () => _confirmDelete(context, task.id!),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            if (task.description.isNotEmpty) ...[
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.only(left: 32),
                child: Text(task.description,
                    style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
              ),
            ],
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(left: 32),
              child: Row(
                children: [
                  const Icon(Icons.schedule_outlined, size: 13, color: AppTheme.textLight),
                  const SizedBox(width: 4),
                  Text(
                    DateFormat('dd MMM yyyy • HH:mm', 'fr_FR').format(task.dueDate),
                    style: const TextStyle(fontSize: 12, color: AppTheme.textLight),
                  ),
                  if (task.createdBy != null && task.createdBy != user.uid) ...[
                    const SizedBox(width: 8),
                    const Icon(Icons.person_outline, size: 13, color: AppTheme.warning),
                    const SizedBox(width: 4),
                    const Text('Par votre tuteur',
                        style: TextStyle(fontSize: 12, color: AppTheme.warning)),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer la tâche'),
        content: const Text('Voulez-vous vraiment supprimer cette tâche ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await context.read<TaskService>().deleteTask(id);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }
}

void showTaskModal(BuildContext context, AppUser user, List<AppUser> relatedUsers, {Task? task}) {
  final titleCtrl = TextEditingController(text: task?.title ?? '');
  final descCtrl = TextEditingController(text: task?.description ?? '');
  DateTime? dueDate = task?.dueDate;
  String targetUserId = task?.userId ?? user.uid;
  String error = '';
  bool loading = false;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setModalState) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4,
                  decoration: BoxDecoration(color: AppTheme.border, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 20),
              Text(task == null ? 'Nouvelle tâche' : 'Modifier la tâche',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 20),
              if (error.isNotEmpty) ...[ErrorBanner(message: error), const SizedBox(height: 12)],
              const Text('Titre *', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.textSecondary)),
              const SizedBox(height: 6),
              TextField(controller: titleCtrl, decoration: const InputDecoration(hintText: 'Titre de la tâche')),
              const SizedBox(height: 12),
              const Text('Description', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.textSecondary)),
              const SizedBox(height: 6),
              TextField(controller: descCtrl, maxLines: 3, decoration: const InputDecoration(hintText: 'Description...')),
              const SizedBox(height: 12),
              const Text('Date limite *', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.textSecondary)),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: ctx,
                    initialDate: dueDate ?? DateTime.now(),
                    firstDate: DateTime.now().subtract(const Duration(days: 365)),
                    lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
                  );
                  if (picked != null && ctx.mounted) {
                    final time = await showTimePicker(context: ctx, initialTime: TimeOfDay.now());
                    if (time != null) {
                      setModalState(() => dueDate = DateTime(picked.year, picked.month, picked.day, time.hour, time.minute));
                    }
                  }
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppTheme.border, width: 2),
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.white,
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined, size: 16, color: AppTheme.textSecondary),
                      const SizedBox(width: 8),
                      Text(
                        dueDate != null ? DateFormat('dd MMM yyyy • HH:mm', 'fr_FR').format(dueDate!) : 'Sélectionner une date',
                        style: TextStyle(color: dueDate != null ? AppTheme.textPrimary : AppTheme.textLight),
                      ),
                    ],
                  ),
                ),
              ),
              if (user.role == 'tutor' && relatedUsers.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text('Assigner à', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.textSecondary)),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: relatedUsers.any((u) => u.uid == targetUserId) ? targetUserId : user.uid,
                  decoration: const InputDecoration(),
                  items: [
                    DropdownMenuItem(value: user.uid, child: const Text('Moi-même')),
                    ...relatedUsers.map((u) => DropdownMenuItem(value: u.uid, child: Text(u.displayName))),
                  ],
                  onChanged: (v) => setModalState(() => targetUserId = v ?? user.uid),
                ),
              ],
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler'))),
                  const SizedBox(width: 12),
                  Expanded(child: ElevatedButton(
                    onPressed: loading ? null : () async {
                      if (titleCtrl.text.trim().isEmpty || dueDate == null) {
                        setModalState(() => error = 'Veuillez remplir le titre et la date.');
                        return;
                      }
                      setModalState(() => loading = true);
                      try {
                        final data = Task(
                          id: task?.id,
                          title: titleCtrl.text.trim(),
                          description: descCtrl.text.trim(),
                          dueDate: dueDate!,
                          completed: task?.completed ?? false,
                          userId: targetUserId,
                          createdAt: task?.createdAt ?? DateTime.now(),
                          createdBy: targetUserId != user.uid ? user.uid : null,
                        );
                        final svc = ctx.read<TaskService>();
                        if (task?.id != null) {
                          await svc.updateTask(task!.id!, data);
                        } else {
                          await svc.addTask(data);
                        }
                        if (ctx.mounted) {
                          Navigator.pop(ctx);
                          showToast(context, task == null ? 'Tâche créée ✓' : 'Tâche modifiée ✓');
                        }
                      } catch (e) {
                        setModalState(() { error = 'Erreur : ${e.toString()}'; loading = false; });
                      }
                    },
                    child: loading
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Colors.white)))
                        : Text(task == null ? 'Créer' : 'Sauvegarder'),
                  )),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
