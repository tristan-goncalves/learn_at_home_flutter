import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../services/auth_service.dart';
import '../../services/task_event_service.dart';
import '../../models/models.dart';
import '../../shared/theme/app_theme.dart';
import '../../shared/widgets/widgets.dart';
import '../../shared/widgets/app_scaffold.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _selectedMonth = DateTime.now();
  final DateTime _today = DateTime.now();
  List<Task> _tasks = [];
  List<CalendarEvent> _events = [];

  final List<String> _weekDays = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
  final List<String> _months = [
    'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
    'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre'
  ];

  List<_CalendarDay> _buildCalendar() {
    final year = _selectedMonth.year;
    final month = _selectedMonth.month;
    final firstDay = DateTime(year, month, 1);
    final lastDay = DateTime(year, month + 1, 0);

    int startDay = firstDay.weekday - 1; // Monday = 0
    final days = <_CalendarDay>[];

    // Previous month
    for (int i = startDay - 1; i >= 0; i--) {
      final d = DateTime(year, month, -i);
      days.add(_makeDay(d, false));
    }

    // Current month
    for (int d = 1; d <= lastDay.day; d++) {
      days.add(_makeDay(DateTime(year, month, d), true));
    }

    // Next month
    final remaining = 42 - days.length;
    for (int i = 1; i <= remaining; i++) {
      days.add(_makeDay(DateTime(year, month + 1, i), false));
    }

    return days;
  }

  _CalendarDay _makeDay(DateTime date, bool isCurrentMonth) {
    final isToday = date.year == _today.year && date.month == _today.month && date.day == _today.day;
    final hasTasks = _tasks.any((t) => _sameDay(t.dueDate, date));
    final hasEvents = _events.any((e) => _sameDay(e.date, date));
    return _CalendarDay(date: date, isCurrentMonth: isCurrentMonth, isToday: isToday, hasTasks: hasTasks, hasEvents: hasEvents);
  }

  bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  List<dynamic> get _weekItems {
    final now = DateTime.now();
    final weekday = now.weekday;
    final start = now.subtract(Duration(days: weekday - 1));
    final end = start.add(const Duration(days: 7));

    final items = <dynamic>[
      ..._tasks.where((t) => t.dueDate.isAfter(start) && t.dueDate.isBefore(end)),
      ..._events.where((e) => e.date.isAfter(start) && e.date.isBefore(end)),
    ];
    return items.take(4).toList();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthService>().currentUser;
    if (user == null) return const SizedBox();

    return AppScaffold(
      title: 'Calendrier',
      selectedIndex: 2,
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<Task>>(
              stream: context.read<TaskService>().getUserTasks(user.uid),
              builder: (ctx, taskSnap) {
                _tasks = taskSnap.data ?? [];
                return StreamBuilder<List<CalendarEvent>>(
                  stream: context.read<EventService>().getUserEvents(user.uid),
                  builder: (ctx, eventSnap) {
                    _events = eventSnap.data ?? [];
                    final calDays = _buildCalendar();
                    return SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Month navigation
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.chevron_left, color: AppTheme.textPrimary),
                                onPressed: () => setState(() {
                                  _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1);
                                }),
                              ),
                              Expanded(
                                child: Text(
                                  '${_months[_selectedMonth.month - 1]} ${_selectedMonth.year}',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.chevron_right, color: AppTheme.textPrimary),
                                onPressed: () => setState(() {
                                  _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1);
                                }),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),

                          // Calendar grid
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                children: [
                                  // Week day headers
                                  Row(
                                    children: _weekDays.map((d) => Expanded(
                                      child: Center(child: Text(d,
                                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.textSecondary))),
                                    )).toList(),
                                  ),
                                  const SizedBox(height: 8),
                                  // Days grid
                                  GridView.builder(
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 7, childAspectRatio: 1),
                                    itemCount: calDays.length,
                                    itemBuilder: (_, i) {
                                      final d = calDays[i];
                                      return _DayCell(day: d);
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),

                          // This week section
                          const SectionHeader(title: "Cette semaine", icon: Icons.view_week_outlined),
                          const SizedBox(height: 12),

                          if (_weekItems.isEmpty)
                            const EmptyState(emoji: '🎉', message: 'Aucune tâche ni événement cette semaine !')
                          else
                            ..._weekItems.map((item) {
                              if (item is Task) {
                                return _WeekItem(
                                  title: item.title,
                                  date: item.dueDate,
                                  color: AppTheme.primary,
                                  icon: Icons.check_circle_outline,
                                  isTask: true,
                                );
                              } else if (item is CalendarEvent) {
                                return _WeekItem(
                                  title: item.title,
                                  date: item.date,
                                  color: AppTheme.secondary,
                                  icon: Icons.event_outlined,
                                  isTask: false,
                                );
                              }
                              return const SizedBox();
                            }),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CalendarDay {
  final DateTime date;
  final bool isCurrentMonth;
  final bool isToday;
  final bool hasTasks;
  final bool hasEvents;

  const _CalendarDay({
    required this.date, required this.isCurrentMonth,
    required this.isToday, required this.hasTasks, required this.hasEvents,
  });
}

class _DayCell extends StatelessWidget {
  final _CalendarDay day;
  const _DayCell({required this.day});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(1),
      decoration: BoxDecoration(
        color: day.isToday ? AppTheme.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '${day.date.day}',
            style: TextStyle(
              fontSize: 12,
              fontWeight: day.isToday ? FontWeight.w700 : FontWeight.w400,
              color: day.isToday
                  ? Colors.white
                  : day.isCurrentMonth
                      ? AppTheme.textPrimary
                      : AppTheme.textLight,
            ),
          ),
          if (day.hasTasks || day.hasEvents) ...[
            const SizedBox(height: 2),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (day.hasTasks)
                  Container(width: 4, height: 4,
                      decoration: BoxDecoration(shape: BoxShape.circle,
                          color: day.isToday ? Colors.white.withValues(alpha: 0.8) : AppTheme.primary)),
                if (day.hasEvents) ...[
                  if (day.hasTasks) const SizedBox(width: 2),
                  Container(width: 4, height: 4,
                      decoration: BoxDecoration(shape: BoxShape.circle,
                          color: day.isToday ? Colors.white.withValues(alpha: 0.8) : AppTheme.secondary)),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _WeekItem extends StatelessWidget {
  final String title;
  final DateTime date;
  final Color color;
  final IconData icon;
  final bool isTask;

  const _WeekItem({required this.title, required this.date, required this.color, required this.icon, required this.isTask});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14, color: AppTheme.textPrimary)),
                  Text(DateFormat('EEE dd MMM • HH:mm', 'fr_FR').format(date),
                      style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
              child: Text(isTask ? 'Tâche' : 'Événement',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color)),
            ),
          ],
        ),
      ),
    );
  }
}
