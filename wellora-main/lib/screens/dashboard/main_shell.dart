import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/app_state.dart';
import '../../widgets/widgets.dart';
import 'dashboard_tab.dart';
import 'diet_tab.dart';
import '../notifications/notifications_screen.dart';
import '../profile/profile_tab.dart';

class MainShell extends StatefulWidget {
  final int initialTab;
  const MainShell({super.key, this.initialTab = 0});

  static _MainShellState? of(BuildContext context) =>
      context.findAncestorStateOfType<_MainShellState>();

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _tab;

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = context.read<AppState>();
      state.listenWorkouts();
      state.listenNutrition();
      state.listenNotifications();
    });
  }

  void switchTab(int index) => setState(() => _tab = index);

  void _onNavTap(int index) => setState(() => _tab = index);

  @override
  Widget build(BuildContext context) {
    final unread = context.select<AppState, int>((s) => s.unreadCount);

    // We pass a key so tabs stay alive when switching
    const tabs = [
      DashboardTab(),
      DietTab(),
      NotificationsScreen(),
      ProfileTab(),
    ];

    return Scaffold(
      body: IndexedStack(index: _tab, children: tabs),
      bottomNavigationBar: WNavBar(
        index: _tab,
        badgeCount: unread,
        onTap: _onNavTap,
      ),
    );
  }
}
