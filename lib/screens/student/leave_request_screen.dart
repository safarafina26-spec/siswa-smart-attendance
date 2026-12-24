import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/leave_request_model.dart';
import '../../state/app_state.dart';
import '../../widgets/status_badge.dart';

/// Halaman Pengajuan Izin, Sakit, atau Dispensasi untuk Siswa.
class LeaveRequestScreen extends StatefulWidget {
  const LeaveRequestScreen({super.key});

  @override
  State<LeaveRequestScreen> createState() => _LeaveRequestScreenState();
}

class _LeaveRequestScreenState extends State<LeaveRequestScreen> {
  LeaveType _selectedType = LeaveType.sakit;
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now();
  final _reasonController = TextEditingController();
  String _attachmentName = 'surat_keterangan.pdf';

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime.now().subtract(const Duration(days: 7)),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
          if (_endDate.isBefore(_startDate)) _endDate = _startDate;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  void _submit() {
    final state = AppStateScope.of(context);
    final result = state.submitLeaveRequest(
      type: _selectedType,
      startDate: _startDate,
      endDate: _endDate,
      reason: _reasonController.text,
      attachmentName: _attachmentName,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result.message),
        backgroundColor: result.success ? AppTheme.secondary : AppTheme.danger,
      ),
    );

    if (result.success) {
      _reasonController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final userId = state.currentUser?.id;
    final myRequests = state.leaveRequests
        .where((l) => userId == null || l.studentId == userId)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengajuan Izin & Sakit'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Buat Pengajuan Baru',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<LeaveType>(
                    segments: const [
                      ButtonSegment(
                          value: LeaveType.sakit, label: Text('Sakit')),
                      ButtonSegment(value: LeaveType.izin, label: Text('Izin')),
                      ButtonSegment(
                          value: LeaveType.dispensasi,
                          label: Text('Dispensasi')),
                    ],
                    selected: {_selectedType},
                    onSelectionChanged: (set) {
                      setState(() => _selectedType = set.first);
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickDate(true),
                          icon: const Icon(Icons.date_range_rounded, size: 18),
                          label: Text(
                            'Mulai: ${DateFormatter.formatShortDate(_startDate)}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickDate(false),
                          icon: const Icon(Icons.event_rounded, size: 18),
                          label: Text(
                            'Sampai: ${DateFormatter.formatShortDate(_endDate)}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _reasonController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Alasan / Keterangan',
                      hintText: 'Tuliskan alasan izin atau sakit secara jelas...',
                    ),
                  ),
                  const SizedBox(height: 10),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.attach_file_rounded),
                    title: Text(_attachmentName),
                    subtitle: const Text('Simulasi lampiran bukti surat'),
                    trailing: TextButton(
                      onPressed: () {
                        setState(() {
                          _attachmentName =
                              'bukti_${_selectedType.name}_${DateTime.now().millisecond}.jpg';
                        });
                      },
                      child: const Text('Ganti File'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.send_rounded),
                    label: const Text('Kirim Pengajuan'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Riwayat Pengajuan Saya',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          if (myRequests.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(18),
                child: Text('Belum ada riwayat pengajuan izin.'),
              ),
            )
          else
            ...myRequests.map(
              (req) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${req.type.label} • ${DateFormatter.formatShortDate(req.startDate)}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w800),
                            ),
                            StatusBadge.leave(req.status),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(req.reason),
                        const SizedBox(height: 6),
                        Text(
                          'Lampiran: ${req.attachmentName}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
