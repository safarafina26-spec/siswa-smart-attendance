import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/attendance_model.dart';
import '../models/leave_request_model.dart';

/// Badge status yang seragam untuk kehadiran maupun pengajuan izin.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    required this.backgroundColor,
    this.icon,
  });

  factory StatusBadge.attendance(AttendanceStatus? status) {
    if (status == null) {
      return const StatusBadge(
        label: 'Belum Absen',
        color: AppTheme.textSecondaryLight,
        backgroundColor: Color(0xFFF1F5F9),
        icon: Icons.hourglass_empty_rounded,
      );
    }
    switch (status) {
      case AttendanceStatus.hadir:
        return const StatusBadge(
          label: 'Hadir',
          color: AppTheme.secondary,
          backgroundColor: AppTheme.secondaryLight,
          icon: Icons.check_circle_rounded,
        );
      case AttendanceStatus.terlambat:
        return const StatusBadge(
          label: 'Terlambat',
          color: AppTheme.warning,
          backgroundColor: AppTheme.warningLight,
          icon: Icons.schedule_rounded,
        );
      case AttendanceStatus.izin:
        return const StatusBadge(
          label: 'Izin',
          color: AppTheme.info,
          backgroundColor: AppTheme.infoLight,
          icon: Icons.event_note_rounded,
        );
      case AttendanceStatus.sakit:
        return const StatusBadge(
          label: 'Sakit',
          color: AppTheme.info,
          backgroundColor: AppTheme.infoLight,
          icon: Icons.medical_services_rounded,
        );
      case AttendanceStatus.alpha:
        return const StatusBadge(
          label: 'Alpha',
          color: AppTheme.danger,
          backgroundColor: AppTheme.dangerLight,
          icon: Icons.cancel_rounded,
        );
    }
  }

  factory StatusBadge.leave(LeaveStatus status) {
    switch (status) {
      case LeaveStatus.pending:
        return const StatusBadge(
          label: 'Menunggu',
          color: AppTheme.warning,
          backgroundColor: AppTheme.warningLight,
          icon: Icons.hourglass_top_rounded,
        );
      case LeaveStatus.approved:
        return const StatusBadge(
          label: 'Disetujui',
          color: AppTheme.secondary,
          backgroundColor: AppTheme.secondaryLight,
          icon: Icons.verified_rounded,
        );
      case LeaveStatus.rejected:
        return const StatusBadge(
          label: 'Ditolak',
          color: AppTheme.danger,
          backgroundColor: AppTheme.dangerLight,
          icon: Icons.block_rounded,
        );
    }
  }

  final String label;
  final Color color;
  final Color backgroundColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
