import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../models/models.dart';
import '../../shared/theme/app_theme.dart';
import '../../shared/widgets/app_scaffold.dart';
import 'tasks_tab.dart';
import 'events_tab.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<AppUser> _relatedUsers = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadRelatedUsers();
  }

  Future<void> _loadRelatedUsers() async {
    final auth = context.read<AuthService>();
    final user = auth.currentUser;
    if (user == null) return;

    final List<AppUser> users = [];

    if (user.role == 'tutor' && user.studentIds != null) {
      for (final uid in user.studentIds!) {
        final s = await auth.getUserData(uid);
        if (s != null) users.add(s);
      }
    } else if (user.role == 'student' && user.tutorId != null) {
      final t = await auth.getUserData(user.tutorId!);
      if (t != null) users.add(t);
    }

    if (user.contactIds != null) {
      for (final uid in user.contactIds!) {
        final c = await auth.getUserData(uid);
        if (c != null && !users.any((u) => u.uid == c.uid)) users.add(c);
      }
    }

    if (mounted) setState(() => _relatedUsers = users);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthService>().currentUser;
    if (user == null) return const SizedBox();

    return AppScaffold(
      title: 'Tâches & Événements',
      selectedIndex: 1,
      body: Column(
        children: [
          Container(
            color: AppTheme.bgSidebar,
            child: TabBar(
              controller: _tabController,
              labelColor: Colors.white,
              unselectedLabelColor: AppTheme.textLight,
              indicatorColor: AppTheme.primary,
              tabs: const [
                Tab(icon: Icon(Icons.check_circle_outline), text: 'Tâches'),
                Tab(icon: Icon(Icons.event_outlined), text: 'Événements'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                TasksTab(user: user, relatedUsers: _relatedUsers),
                EventsTab(user: user, relatedUsers: _relatedUsers),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}
