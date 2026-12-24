import 'package:flutter/material.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'screens/auth/login_screen.dart';
import 'screens/student/student_shell.dart';
import 'screens/teacher/teacher_shell.dart';
import 'state/app_state.dart';

void main() {
  runApp(const SiswaSmartAttendanceApp());
}

/// Root widget aplikasi Siswa Smart Attendance.
class SiswaSmartAttendanceApp extends StatefulWidget {
  const SiswaSmartAttendanceApp({super.key});

  @override
  State<SiswaSmartAttendanceApp> createState() =>
      _SiswaSmartAttendanceAppState();
}

class _SiswaSmartAttendanceAppState extends State<SiswaSmartAttendanceApp> {
  final AppState _appState = AppState();

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      appState: _appState,
      child: AnimatedBuilder(
        animation: _appState,
        builder: (context, _) {
          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode:
                _appState.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            home: !_appState.isLoggedIn
                ? const LoginScreen()
                : (_appState.isTeacher
                    ? const TeacherShell()
                    : const StudentShell()),
          );
        },
      ),
    );
  }
}
