import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/chat_service.dart';
import '../../shared/theme/app_theme.dart';
import '../../shared/widgets/widgets.dart';

class AppScaffold extends StatefulWidget {
  final Widget body;
  final String title;
  final int selectedIndex;
  final List<Widget>? actions;
  final bool showNav;

  const AppScaffold({
    super.key,
    required this.body,
    required this.title,
    this.selectedIndex = 0,
    this.actions,
    this.showNav = true,
  });

  @override
  State<AppScaffold> createState() => _AppScaffoldState();
}

class _AppScaffoldState extends State<AppScaffold> {
  Stream<int>? _unreadStream;
  String? _unreadStreamUid;

  void _navigate(int index) {
    const routes = ['/dashboard', '/taches', '/calendrier', '/messagerie'];
    if (index == widget.selectedIndex) return;
    Navigator.of(context).pushReplacementNamed(routes[index]);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final user = auth.currentUser;

    // Recrée le stream uniquement si l'utilisateur change
    if (user?.uid != _unreadStreamUid) {
      _unreadStreamUid = user?.uid;
      _unreadStream = user != null
          ? context.read<ChatService>().watchUnreadCount(user.uid)
          : null;
    }

    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        backgroundColor: AppTheme.bgSidebar,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Image.asset('assets/icons/dragonball_4_etoiles.png',
                height: 28, errorBuilder: (_, __, ___) => const SizedBox()),
            const SizedBox(width: 8),
            RichText(
              text: const TextSpan(
                children: [
                  TextSpan(
                    text: 'Learn',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 18),
                  ),
                  TextSpan(
                    text: 'At',
                    style: TextStyle(
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 18),
                  ),
                  TextSpan(
                    text: 'Home',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 18),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          if (widget.actions != null) ...widget.actions!,
          // Profile button
          if (user != null)
            GestureDetector(
              onTap: () => _showProfileSheet(context, auth),
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: AppAvatar(
                  photoURL: user.photoURL,
                  initials: user.initials,
                  size: 32,
                ),
              ),
            ),
        ],
      ),
      body: widget.body,
      bottomNavigationBar: widget.showNav
          ? Container(
              decoration: BoxDecoration(
                color: AppTheme.bgSidebar,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _NavItem(
                        icon: Icons.dashboard_outlined,
                        activeIcon: Icons.dashboard,
                        label: 'Dashboard',
                        isActive: widget.selectedIndex == 0,
                        onTap: () => _navigate(0),
                      ),
                      _NavItem(
                        icon: Icons.check_circle_outline,
                        activeIcon: Icons.check_circle,
                        label: 'Tâches',
                        isActive: widget.selectedIndex == 1,
                        onTap: () => _navigate(1),
                      ),
                      _NavItem(
                        icon: Icons.calendar_month_outlined,
                        activeIcon: Icons.calendar_month,
                        label: 'Calendrier',
                        isActive: widget.selectedIndex == 2,
                        onTap: () => _navigate(2),
                      ),
                      StreamBuilder<int>(
                        stream: _unreadStream,
                        builder: (_, snap) {
                          final count = snap.data ?? 0;
                          return Badge(
                            isLabelVisible: count > 0 && widget.selectedIndex != 3,
                            label: Text(
                              count > 9 ? '9+' : '$count',
                              style: const TextStyle(fontSize: 10),
                            ),
                            backgroundColor: AppTheme.danger,
                            child: _NavItem(
                              icon: Icons.chat_bubble_outline,
                              activeIcon: Icons.chat_bubble,
                              label: 'Messages',
                              isActive: widget.selectedIndex == 3,
                              onTap: () => _navigate(3),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            )
          : null,
    );
  }

  void _showProfileSheet(BuildContext context, AuthService auth) {
    final user = auth.currentUser;
    if (user == null) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: AppTheme.border, borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 20),
            AppAvatar(
                photoURL: user.photoURL, initials: user.initials, size: 64),
            const SizedBox(height: 12),
            Text(user.displayName,
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary)),
            Text(user.email,
                style: const TextStyle(
                    fontSize: 13, color: AppTheme.textSecondary)),
            Container(
              margin: const EdgeInsets.symmetric(vertical: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: user.role == 'tutor'
                    ? AppTheme.accent.withValues(alpha: 0.1)
                    : AppTheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                user.role == 'tutor' ? '👨‍🏫 Tuteur' : '🎓 Élève',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: user.role == 'tutor' ? AppTheme.accent : AppTheme.primary,
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: AppTheme.danger),
              title: const Text('Se déconnecter',
                  style: TextStyle(color: AppTheme.danger)),
              onTap: () async {
                Navigator.pop(ctx);
                await auth.logout();
                if (context.mounted) {
                  Navigator.of(context).pushReplacementNamed('/connexion');
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isActive ? activeIcon : icon,
              color: isActive ? AppTheme.primary : AppTheme.textLight,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                color: isActive ? AppTheme.primary : AppTheme.textLight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Public scaffold (no nav)
class PublicScaffold extends StatelessWidget {
  final Widget body;
  final bool showBack;

  const PublicScaffold({super.key, required this.body, this.showBack = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        backgroundColor: AppTheme.bgSidebar,
        elevation: 0,
        automaticallyImplyLeading: showBack,
        leading: showBack
            ? IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        title: Row(
          children: [
            Image.asset('assets/icons/dragonball_4_etoiles.png',
                height: 28, errorBuilder: (_, __, ___) => const SizedBox()),
            const SizedBox(width: 8),
            RichText(
              text: const TextSpan(
                children: [
                  TextSpan(
                      text: 'Learn',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 18)),
                  TextSpan(
                      text: 'At',
                      style: TextStyle(
                          color: AppTheme.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 18)),
                  TextSpan(
                      text: 'Home',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 18)),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pushNamed('/contact'),
            child: const Text('Contact',
                style: TextStyle(color: AppTheme.textLight, fontSize: 13)),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pushNamed('/connexion'),
            child: const Text('Connexion',
                style: TextStyle(color: Colors.white, fontSize: 13)),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: body,
    );
  }
}
