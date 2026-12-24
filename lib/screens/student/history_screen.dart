import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/attendance_model.dart';
import '../../state/app_state.dart';
import '../../widgets/attendance_detail_sheet.dart';
import '../../widgets/status_badge.dart';

/// Halaman Riwayat & Rekap Statistik Kehadiran Siswa.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  AttendanceStatus? _filterStatus;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final records = state.studentRecords.where((r) {
      if (_filterStatus == null) return true;
      return r.status == _filterStatus;
    }).toList();

    final pct = state.attendancePercentage;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat & Statistik'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Persentase Kehadiran',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w800),
                      ),
                      Text(
                        '$pct%',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.secondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: pct / 100,
                      minHeight: 10,
                      backgroundColor: AppTheme.primaryLight,
                      color: AppTheme.secondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Total ${state.studentRecords.length} hari tercatat pada bulan berjalan.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Semua'),
                  selected: _filterStatus == null,
                  onSelected: (_) => setState(() => _filterStatus = null),
                ),
                const SizedBox(width: 8),
                ...AttendanceStatus.values.map(
                  (status) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(status.label),
                      selected: _filterStatus == status,
                      onSelected: (_) => setState(() => _filterStatus = status),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (records.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text('Tidak ada data absensi untuk filter ini.'),
              ),
            )
          else
            ...records.map(
              (record) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: ListTile(
                    onTap: () => showAttendanceDetailSheet(context, record),
                    leading: CircleAvatar(
                      backgroundColor: AppTheme.primaryLight,
                      child: const Icon(
                        Icons.event_available_rounded,
                        color: AppTheme.primary,
                      ),
                    ),
                    title: Text(
                      DateFormatter.formatFullDate(record.date),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      'Masuk: ${record.checkInTime != null ? DateFormatter.formatTime(record.checkInTime!) : '--:--'} • ${record.method.label}',
                    ),
                    trailing: StatusBadge.attendance(record.status),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
