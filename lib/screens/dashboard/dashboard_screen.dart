import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../services/auth_service.dart';
import '../../services/task_event_service.dart';
import '../../models/models.dart';
import '../../shared/theme/app_theme.dart';
import '../../shared/widgets/widgets.dart';
import '../../shared/widgets/app_scaffold.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final user = auth.currentUser;
    if (user == null) return const SizedBox();

    return AppScaffold(
      title: 'Dashboard',
      selectedIndex: 0,
      body: RefreshIndicator(
        onRefresh: () async => auth.refreshCurrentUser(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.bgSidebar, Color(0xFF2D4A7A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Bonjour, ${user.firstName} 👋',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Voici un aperçu de votre activité.',
                            style: TextStyle(color: AppTheme.textLight, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    AppAvatar(
                      photoURL: user.photoURL,
                      initials: user.initials,
                      size: 48,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Tasks section
              StreamBuilder<List<Task>>(
                stream: context.read<TaskService>().getUserTasks(user.uid),
                builder: (ctx, snap) {
                  final tasks = (snap.data ?? []).where((t) => !t.completed).toList();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeader(
                        title: 'Mes tâches',
                        icon: Icons.check_circle_outline,
                        actionLabel: 'Voir tout →',
                        onAction: () => Navigator.of(context).pushNamed('/taches'),
                      ),
                      const SizedBox(height: 12),
                      if (tasks.isEmpty)
                        const EmptyState(emoji: '✅', message: 'Aucune tâche en cours.')
                      else
                        ...tasks.take(5).map((t) => _TaskMiniCard(task: t)),
                    ],
                  );
                },
              ),

              const SizedBox(height: 24),

              // Events section
              StreamBuilder<List<CalendarEvent>>(
                stream: context.read<EventService>().getUserEvents(user.uid),
                builder: (ctx, snap) {
                  final now = DateTime.now();
                  final events = (snap.data ?? [])
                      .where((e) => e.date.isAfter(now))
                      .toList();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeader(
                        title: 'Événements à venir',
                        icon: Icons.event_outlined,
                        actionLabel: 'Voir tout →',
                        onAction: () => Navigator.of(context).pushNamed('/taches'),
                      ),
                      const SizedBox(height: 12),
                      if (events.isEmpty)
                        const EmptyState(emoji: '📅', message: 'Aucun événement à venir.')
                      else
                        ...events.take(5).map((e) => _EventMiniCard(event: e)),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _TaskMiniCard extends StatelessWidget {
  final Task task;
  const _TaskMiniCard({required this.task});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                  shape: BoxShape.circle, color: AppTheme.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(task.title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: AppTheme.textPrimary)),
                  if (task.description.isNotEmpty)
                    Text(task.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 12, color: AppTheme.textSecondary)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Row(
              children: [
                const Icon(Icons.schedule_outlined,
                    size: 12, color: AppTheme.textLight),
                const SizedBox(width: 4),
                Text(
                  DateFormat('dd MMM', 'fr_FR').format(task.dueDate),
                  style: const TextStyle(fontSize: 11, color: AppTheme.textLight),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EventMiniCard extends StatelessWidget {
  final CalendarEvent event;
  const _EventMiniCard({required this.event});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                  shape: BoxShape.circle, color: AppTheme.secondary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(event.title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: AppTheme.textPrimary)),
                  if (event.description.isNotEmpty)
                    Text(event.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 12, color: AppTheme.textSecondary)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Row(
              children: [
                const Icon(Icons.calendar_today_outlined,
                    size: 12, color: AppTheme.textLight),
                const SizedBox(width: 4),
                Text(
                  DateFormat('dd MMM', 'fr_FR').format(event.date),
                  style: const TextStyle(fontSize: 11, color: AppTheme.textLight),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
