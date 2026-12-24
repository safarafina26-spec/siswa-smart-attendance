import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../shared/profile_screen.dart';
import 'attendance_screen.dart';
import 'history_screen.dart';
import 'schedule_screen.dart';
import 'student_home_screen.dart';

/// Shell navigasi utama untuk peran Siswa (5 tab).
class StudentShell extends StatefulWidget {
  const StudentShell({super.key});

  @override
  State<StudentShell> createState() => _StudentShellState();
}

class _StudentShellState extends State<StudentShell> {
  int _currentIndex = 0;
  int _preferredAttendanceTab = 0;

  void _navigateToTab(int index, {int? attendanceMethodTab}) {
    setState(() {
      _currentIndex = index;
      if (attendanceMethodTab != null) {
        _preferredAttendanceTab = attendanceMethodTab;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      StudentHomeScreen(onNavigateTab: _navigateToTab),
      const ScheduleScreen(),
      AttendanceScreen(initialMethodIndex: _preferredAttendanceTab),
      const HistoryScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) => _navigateToTab(idx),
        indicatorColor: AppTheme.primary.withOpacity(0.14),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: AppTheme.primary),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_today_outlined),
            selectedIcon:
                Icon(Icons.calendar_today_rounded, color: AppTheme.primary),
            label: 'Jadwal',
          ),
          NavigationDestination(
            icon: Icon(Icons.qr_code_scanner_outlined),
            selectedIcon:
                Icon(Icons.qr_code_scanner_rounded, color: AppTheme.primary),
            label: 'Absen',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon:
                Icon(Icons.bar_chart_rounded, color: AppTheme.primary),
            label: 'Riwayat',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded, color: AppTheme.primary),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
