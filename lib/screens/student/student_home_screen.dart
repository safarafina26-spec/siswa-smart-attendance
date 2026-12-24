import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/schedule_model.dart';
import '../../state/app_state.dart';
import '../../widgets/attendance_detail_sheet.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/status_badge.dart';
import '../shared/notifications_screen.dart';
import 'leave_request_screen.dart';

/// Halaman Beranda (Dashboard) untuk Siswa.
class StudentHomeScreen extends StatefulWidget {
  const StudentHomeScreen({super.key, required this.onNavigateTab});

  final void Function(int index, {int? attendanceMethodTab}) onNavigateTab;

  @override
  State<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen> {
  late Timer _clockTimer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _now = DateTime.now());
      }
    });
  }

  @override
  void dispose() {
    _clockTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final user = state.currentUser!;
    final todayRecord = state.todayStudentRecord;
    final stats = state.studentStats;

    final todaySchedules = state.schedules
        .where((s) => s.dayIndex == (_now.weekday <= 6 ? _now.weekday : 1))
        .toList();

    final isCheckedIn = todayRecord?.checkInTime != null;
    final isCheckedOut = todayRecord?.checkOutTime != null;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Halo, ${user.name.split(' ').first} 👋',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            Text(
              '${user.className} • NIS ${user.identifier}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.6),
                  ),
            ),
          ],
        ),
        actions: [
          Stack(
            alignment: Alignment.topRight,
            children: [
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
                tooltip: 'Notifikasi',
              ),
              if (state.unreadNotificationCount > 0)
                Positioned(
                  right: 10,
                  top: 10,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: AppTheme.danger,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${state.unreadNotificationCount}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Hero Card Status Hari Ini
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primary, AppTheme.primaryDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primary.withOpacity(0.28),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        todayRecord == null
                            ? 'Belum Absen'
                            : (isCheckedOut
                                ? 'Sudah Pulang'
                                : todayRecord.status.name.toUpperCase()),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Text(
                      DateFormatter.formatFullDate(_now),
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  '${DateFormatter.formatTimeWithSeconds(_now)} WIB',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isCheckedIn
                      ? 'Masuk: ${DateFormatter.formatTime(todayRecord!.checkInTime!)} • Pulang: ${isCheckedOut ? DateFormatter.formatTime(todayRecord.checkOutTime!) : '--:--'}'
                      : 'Batas masuk pukul 07:15 WIB • Radius sekolah 100m',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.88),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      if (isCheckedOut && todayRecord != null) {
                        showAttendanceDetailSheet(context, todayRecord);
                      } else {
                        widget.onNavigateTab(2);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppTheme.primaryDark,
                    ),
                    icon: Icon(
                      isCheckedOut
                          ? Icons.visibility_rounded
                          : Icons.qr_code_scanner_rounded,
                    ),
                    label: Text(
                      isCheckedOut
                          ? 'Lihat Detail Absensi Hari Ini'
                          : (isCheckedIn
                              ? 'Check-Out Pulang Sekarang'
                              : 'Absen Masuk Sekarang'),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Statistik Ringkas
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.55,
            children: [
              StatCard(
                label: 'Hadir',
                value: '${stats['hadir'] ?? 0}',
                color: AppTheme.secondary,
                icon: Icons.check_circle_rounded,
              ),
              StatCard(
                label: 'Terlambat',
                value: '${stats['terlambat'] ?? 0}',
                color: AppTheme.warning,
                icon: Icons.schedule_rounded,
              ),
              StatCard(
                label: 'Izin / Sakit',
                value: '${stats['izinSakit'] ?? 0}',
                color: AppTheme.info,
                icon: Icons.event_note_rounded,
              ),
              StatCard(
                label: 'Persentase Hadir',
                value: '${state.attendancePercentage}%',
                color: AppTheme.primary,
                icon: Icons.insights_rounded,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Aksi Cepat
          Text(
            'Aksi Cepat',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _QuickActionTile(
                icon: Icons.qr_code_2_rounded,
                label: 'Scan QR',
                onTap: () => widget.onNavigateTab(2, attendanceMethodTab: 0),
              ),
              const SizedBox(width: 8),
              _QuickActionTile(
                icon: Icons.location_on_rounded,
                label: 'Absen GPS',
                onTap: () => widget.onNavigateTab(2, attendanceMethodTab: 1),
              ),
              const SizedBox(width: 8),
              _QuickActionTile(
                icon: Icons.edit_calendar_rounded,
                label: 'Ajukan Izin',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const LeaveRequestScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(width: 8),
              _QuickActionTile(
                icon: Icons.history_rounded,
                label: 'Riwayat',
                onTap: () => widget.onNavigateTab(3),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Jadwal Pelajaran Hari Ini
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Jadwal Hari Ini',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              TextButton(
                onPressed: () => widget.onNavigateTab(1),
                child: const Text('Lihat Semua'),
              ),
            ],
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: todaySchedules.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: Text('Tidak ada jadwal pelajaran hari ini.'),
                    )
                  : Column(
                      children: todaySchedules.map((item) {
                        final isOngoing =
                            item.sessionStatus == ScheduleSessionStatus.ongoing;
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: isOngoing
                                  ? AppTheme.secondaryLight
                                  : AppTheme.primaryLight,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.menu_book_rounded,
                              color: isOngoing
                                  ? AppTheme.secondary
                                  : AppTheme.primary,
                            ),
                          ),
                          title: Text(
                            item.subject,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            '${item.startTime} - ${item.endTime} • ${item.room}',
                          ),
                          trailing: StatusBadge(
                            label: item.isAttended
                                ? 'Hadir'
                                : (isOngoing ? 'Berlangsung' : 'Mendatang'),
                            color: item.isAttended || isOngoing
                                ? AppTheme.secondary
                                : AppTheme.primary,
                            backgroundColor: item.isAttended || isOngoing
                                ? AppTheme.secondaryLight
                                : AppTheme.primaryLight,
                          ),
                        );
                      }).toList(),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: AppTheme.primary, size: 20),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
