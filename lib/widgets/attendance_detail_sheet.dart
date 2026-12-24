import 'package:flutter/material.dart';

import '../core/utils/date_formatter.dart';
import '../models/attendance_model.dart';
import 'status_badge.dart';

/// Bottom sheet untuk menampilkan detail lengkap satu catatan absensi.
void showAttendanceDetailSheet(
  BuildContext context,
  AttendanceRecord record,
) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Detail Kehadiran',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                StatusBadge.attendance(record.status),
              ],
            ),
            const SizedBox(height: 16),
            _DetailRow(
              label: 'Tanggal',
              value: DateFormatter.formatFullDate(record.date),
            ),
            _DetailRow(
              label: 'Siswa',
              value: record.studentName,
            ),
            _DetailRow(
              label: 'Jam Masuk',
              value: record.checkInTime != null
                  ? '${DateFormatter.formatTime(record.checkInTime!)} WIB'
                  : '-',
            ),
            _DetailRow(
              label: 'Jam Pulang',
              value: record.checkOutTime != null
                  ? '${DateFormatter.formatTime(record.checkOutTime!)} WIB'
                  : '-',
            ),
            _DetailRow(
              label: 'Metode Absensi',
              value: record.method.label,
            ),
            _DetailRow(
              label: 'Lokasi',
              value: record.locationName ?? '-',
            ),
            if (record.distanceMeters != null)
              _DetailRow(
                label: 'Jarak dari Sekolah',
                value: '${record.distanceMeters!.toStringAsFixed(1)} meter',
              ),
            if (record.note != null && record.note!.isNotEmpty)
              _DetailRow(
                label: 'Catatan',
                value: record.note!,
              ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Tutup'),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.6),
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
