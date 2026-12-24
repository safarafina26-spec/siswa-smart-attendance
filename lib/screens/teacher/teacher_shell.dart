import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../state/app_state.dart';
import 'qr_generator_screen.dart';
import 'teacher_approval_screen.dart';
import 'teacher_class_screen.dart';
import 'teacher_dashboard_screen.dart';

/// Shell navigasi utama untuk peran Guru / Admin (4 tab).
class TeacherShell extends StatefulWidget {
  const TeacherShell({super.key});

  @override
  State<TeacherShell> createState() => _TeacherShellState();
}

class _TeacherShellState extends State<TeacherShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final pendingCount = state.leaveRequests
        .where((l) => l.status.name == 'pending')
        .length;

    final pages = [
      TeacherDashboardScreen(
        onNavigateTab: (idx) => setState(() => _currentIndex = idx),
      ),
      const QrGeneratorScreen(),
      const TeacherApprovalScreen(),
      const TeacherClassScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
        indicatorColor: AppTheme.primary.withOpacity(0.14),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon:
                Icon(Icons.dashboard_rounded, color: AppTheme.primary),
            label: 'Dashboard',
          ),
          const NavigationDestination(
            icon: Icon(Icons.qr_code_2_outlined),
            selectedIcon:
                Icon(Icons.qr_code_2_rounded, color: AppTheme.primary),
            label: 'QR Sesi',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: pendingCount > 0,
              label: Text('$pendingCount'),
              child: const Icon(Icons.fact_check_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: pendingCount > 0,
              label: Text('$pendingCount'),
              child:
                  const Icon(Icons.fact_check_rounded, color: AppTheme.primary),
            ),
            label: 'Approval',
          ),
          const NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups_rounded, color: AppTheme.primary),
            label: 'Kelas',
          ),
        ],
      ),
    );
  }
}
