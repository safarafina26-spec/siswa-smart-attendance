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
            builder: (context, child) {
              return LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth > 520) {
                    final isDark = _appState.isDarkMode;
                    return Container(
                      color: isDark
                          ? const Color(0xFF020617)
                          : const Color(0xFFE2E8F0),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Container(
                        width: 412,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(32),
                          border: Border.all(
                            color: const Color(0xFF0F172A),
                            width: 6,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF0F172A)
                                  .withOpacity(0.25),
                              blurRadius: 48,
                              offset: const Offset(0, 20),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: MediaQuery(
                          data: MediaQuery.of(context).copyWith(
                            size: Size(400, constraints.maxHeight - 44),
                          ),
                          child: child ?? const SizedBox.shrink(),
                        ),
                      ),
                    );
                  }
                  return child ?? const SizedBox.shrink();
                },
              );
            },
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
