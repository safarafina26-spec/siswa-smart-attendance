import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../models/attendance_model.dart';
import '../../models/leave_request_model.dart';
import '../../state/app_state.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/status_badge.dart';
import '../shared/notifications_screen.dart';

/// Halaman Dashboard Guru / Wali Kelas untuk memantau kehadiran siswa real-time.
class TeacherDashboardScreen extends StatefulWidget {
  const TeacherDashboardScreen({super.key, required this.onNavigateTab});

  final void Function(int index) onNavigateTab;

  @override
  State<TeacherDashboardScreen> createState() => _TeacherDashboardScreenState();
}

class _TeacherDashboardScreenState extends State<TeacherDashboardScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final teacher = state.currentUser!;
    final students = state.students.where((s) {
      if (_searchQuery.trim().isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return s.name.toLowerCase().contains(q) || s.identifier.contains(q);
    }).toList();

    int hadirCount = 0;
    int terlambatCount = 0;
    for (final s in state.students) {
      final st = state.todayStatusForStudent(s.id);
      if (st == AttendanceStatus.hadir) hadirCount++;
      if (st == AttendanceStatus.terlambat) terlambatCount++;
    }
    final pendingLeaves = state.leaveRequests
        .where((l) => l.status == LeaveStatus.pending)
        .length;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              teacher.name,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            Text(
              teacher.className,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const NotificationsScreen(),
                ),
              );
            },
            icon: const Icon(Icons.notifications_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.55,
            children: [
              StatCard(
                label: 'Total Siswa',
                value: '${state.students.length}',
                color: AppTheme.primary,
                icon: Icons.groups_rounded,
              ),
              StatCard(
                label: 'Hadir Hari Ini',
                value: '$hadirCount',
                color: AppTheme.secondary,
                icon: Icons.check_circle_rounded,
              ),
              StatCard(
                label: 'Terlambat',
                value: '$terlambatCount',
                color: AppTheme.warning,
                icon: Icons.schedule_rounded,
              ),
              StatCard(
                label: 'Izin Menunggu',
                value: '$pendingLeaves',
                color: AppTheme.info,
                icon: Icons.pending_actions_rounded,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => widget.onNavigateTab(1),
                  icon: const Icon(Icons.qr_code_2_rounded),
                  label: const Text('Buka QR Sesi'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => widget.onNavigateTab(2),
                  icon: const Icon(Icons.fact_check_rounded),
                  label: const Text('Tinjau Izin'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Monitoring Kehadiran Hari Ini',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          TextField(
            onChanged: (v) => setState(() => _searchQuery = v),
            decoration: const InputDecoration(
              hintText: 'Cari nama atau NIS siswa...',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
          const SizedBox(height: 12),
          ...students.map((student) {
            final status = state.todayStatusForStudent(student.id);
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppTheme.primaryLight,
                    child: Text(
                      student.initials,
                      style: const TextStyle(
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  title: Text(
                    student.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text('${student.className} • NIS ${student.identifier}'),
                  trailing: StatusBadge.attendance(status),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
