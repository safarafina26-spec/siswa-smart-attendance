import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../models/schedule_model.dart';
import '../../state/app_state.dart';
import '../../widgets/status_badge.dart';

/// Halaman Jadwal Pelajaran Siswa (Senin - Sabtu).
class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  static const List<String> _dayNames = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
  ];

  int _selectedDay = DateTime.now().weekday <= 6 ? DateTime.now().weekday : 1;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final items = state.schedules
        .where((s) => s.dayIndex == _selectedDay)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Jadwal Pelajaran'),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 54,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: _dayNames.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final dayNum = index + 1;
                final selected = dayNum == _selectedDay;
                return ChoiceChip(
                  label: Text(_dayNames[index]),
                  selected: selected,
                  onSelected: (_) => setState(() => _selectedDay = dayNum),
                );
              },
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? const Center(child: Text('Tidak ada jadwal di hari ini.'))
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final isOngoing =
                          item.sessionStatus == ScheduleSessionStatus.ongoing;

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
                                  Text(
                                    '${item.startTime} - ${item.endTime} WIB',
                                    style: const TextStyle(
                                      color: AppTheme.primary,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                    ),
                                  ),
                                  StatusBadge(
                                    label: item.isAttended
                                        ? 'Sudah Absen Mapel'
                                        : (isOngoing
                                            ? 'Sedang Berlangsung'
                                            : (item.sessionStatus ==
                                                    ScheduleSessionStatus
                                                        .completed
                                                ? 'Selesai'
                                                : 'Mendatang')),
                                    color: item.isAttended || isOngoing
                                        ? AppTheme.secondary
                                        : AppTheme.primary,
                                    backgroundColor:
                                        item.isAttended || isOngoing
                                            ? AppTheme.secondaryLight
                                            : AppTheme.primaryLight,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                item.subject,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${item.teacherName} • ${item.room}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              if (!item.isAttended && isOngoing) ...[
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: double.infinity,
                                  child: OutlinedButton.icon(
                                    onPressed: () {
                                      state.markScheduleAttended(item.id);
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                              'Kehadiran ${item.subject} dicatat!'),
                                          backgroundColor: AppTheme.secondary,
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.check_rounded),
                                    label: const Text('Konfirmasi Hadir Mapel'),
                                  ),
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
