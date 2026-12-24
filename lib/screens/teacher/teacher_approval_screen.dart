import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/leave_request_model.dart';
import '../../state/app_state.dart';
import '../../widgets/status_badge.dart';

/// Halaman Approval Pengajuan Izin & Sakit Siswa untuk Guru/Wali Kelas.
class TeacherApprovalScreen extends StatefulWidget {
  const TeacherApprovalScreen({super.key});

  @override
  State<TeacherApprovalScreen> createState() => _TeacherApprovalScreenState();
}

class _TeacherApprovalScreenState extends State<TeacherApprovalScreen> {
  LeaveStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final requests = state.leaveRequests.where((r) {
      if (_filter == null) return true;
      return r.status == _filter;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Persetujuan Izin & Sakit'),
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Semua'),
                  selected: _filter == null,
                  onSelected: (_) => setState(() => _filter = null),
                ),
                const SizedBox(width: 8),
                ...LeaveStatus.values.map(
                  (st) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(st.label),
                      selected: _filter == st,
                      onSelected: (_) => setState(() => _filter = st),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: requests.isEmpty
                ? const Center(child: Text('Tidak ada pengajuan pada filter ini.'))
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: requests.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final req = requests[index];
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      req.studentName,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  StatusBadge.leave(req.status),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${req.className} • ${req.type.label} • ${DateFormatter.formatShortDate(req.startDate)}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(height: 8),
                              Text(req.reason),
                              const SizedBox(height: 6),
                              Text(
                                'Lampiran: ${req.attachmentName}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              if (req.status == LeaveStatus.pending) ...[
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        onPressed: () {
                                          state.decideLeaveRequest(
                                              req.id, LeaveStatus.approved);
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                  'Izin ${req.studentName} disetujui.'),
                                              backgroundColor:
                                                  AppTheme.secondary,
                                            ),
                                          );
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppTheme.secondary,
                                        ),
                                        icon: const Icon(Icons.check_rounded),
                                        label: const Text('Setujui'),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () {
                                          state.decideLeaveRequest(
                                              req.id, LeaveStatus.rejected);
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                  'Izin ${req.studentName} ditolak.'),
                                              backgroundColor: AppTheme.danger,
                                            ),
                                          );
                                        },
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: AppTheme.danger,
                                          side: const BorderSide(
                                              color: AppTheme.danger),
                                        ),
                                        icon: const Icon(Icons.close_rounded),
                                        label: const Text('Tolak'),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
