import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/attendance_model.dart';
import '../../state/app_state.dart';
import '../../widgets/qr_matrix_view.dart';
import '../../widgets/status_badge.dart';

/// Halaman Absensi Cerdas dengan 3 metode: QR Code, GPS Lokasi, dan Selfie.
class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key, this.initialMethodIndex = 0});

  final int initialMethodIndex;

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _qrInputController = TextEditingController();
  bool _selfieCaptured = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: widget.initialMethodIndex.clamp(0, 2),
    );
  }

  @override
  void didUpdateWidget(covariant AttendanceScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialMethodIndex != widget.initialMethodIndex) {
      _tabController.animateTo(widget.initialMethodIndex.clamp(0, 2));
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _qrInputController.dispose();
    super.dispose();
  }

  void _submitAttendance(AttendanceMethod method) {
    final state = AppStateScope.of(context);
    final result = state.performAttendance(
      method: method,
      qrCodeInput: _qrInputController.text,
      selfieTaken: _selfieCaptured,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result.message),
        backgroundColor: result.success ? AppTheme.secondary : AppTheme.danger,
      ),
    );

    if (result.success && method == AttendanceMethod.selfie) {
      setState(() => _selfieCaptured = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final todayRecord = state.todayStudentRecord;
    final isCheckedIn = todayRecord?.checkInTime != null;
    final isCheckedOut = todayRecord?.checkOutTime != null;
    final activeQr = state.activeQrSession;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Absensi Cerdas'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.qr_code_scanner_rounded), text: 'QR Code'),
            Tab(icon: Icon(Icons.my_location_rounded), text: 'GPS Lokasi'),
            Tab(icon: Icon(Icons.camera_alt_rounded), text: 'Selfie'),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isCheckedOut
                              ? 'Absensi Hari Ini Selesai'
                              : (isCheckedIn
                                  ? 'Siap untuk Check-Out Pulang'
                                  : 'Siap untuk Check-In Masuk'),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isCheckedIn
                              ? 'Jam Masuk: ${DateFormatter.formatTime(todayRecord!.checkInTime!)} WIB'
                              : 'Batas tepat waktu: 07:15 WIB',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    StatusBadge.attendance(todayRecord?.status),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SwitchListTile.adaptive(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Simulasi Jam Terlambat (> 07:15)',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              value: state.simulateLateTime,
              onChanged: state.toggleSimulatedLateTime,
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Tab 1: QR Code
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          children: [
                            const Text(
                              'Pindai QR Sesi Kelas',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Sesi Aktif Guru: ${activeQr.title}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 14),
                            QrMatrixView(data: activeQr.code, size: 160),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryLight,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'Kode Aktif: ${activeQr.code}',
                                style: const TextStyle(
                                  color: AppTheme.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextField(
                              controller: _qrInputController,
                              textCapitalization: TextCapitalization.characters,
                              decoration: const InputDecoration(
                                labelText: 'Masukkan Kode Sesi QR',
                                hintText: 'Contoh: SSA-8492',
                                prefixIcon: Icon(Icons.qr_code_rounded),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () {
                                      _qrInputController.text = activeQr.code;
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                              'QR ${activeQr.code} berhasil dipindai!'),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.center_focus_strong),
                                    label: const Text('Simulasi Scan'),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: isCheckedOut
                                        ? null
                                        : () => _submitAttendance(
                                            AttendanceMethod.qr),
                                    child: Text(isCheckedIn
                                        ? 'Check-Out'
                                        : 'Check-In QR'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                // Tab 2: GPS Lokasi
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          children: [
                            Icon(
                              state.simulateInRadius
                                  ? Icons.verified_user_rounded
                                  : Icons.wrong_location_rounded,
                              size: 56,
                              color: state.simulateInRadius
                                  ? AppTheme.secondary
                                  : AppTheme.danger,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              AppConstants.schoolName,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Koordinat: ${AppConstants.schoolLatitude}, ${AppConstants.schoolLongitude}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 16),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: state.simulateInRadius
                                    ? AppTheme.secondaryLight
                                    : AppTheme.dangerLight,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    '${state.simulatedDistanceMeters.toStringAsFixed(1)} meter',
                                    style: TextStyle(
                                      fontSize: 26,
                                      fontWeight: FontWeight.w800,
                                      color: state.simulateInRadius
                                          ? AppTheme.secondary
                                          : AppTheme.danger,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    state.simulateInRadius
                                        ? 'Dalam Radius Sekolah (Maks 100m)'
                                        : 'Di Luar Radius Sekolah (> 100m)',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: state.simulateInRadius
                                          ? AppTheme.secondary
                                          : AppTheme.danger,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: state.toggleSimulatedRadius,
                                    child: Text(
                                      state.simulateInRadius
                                          ? 'Uji Luar Radius'
                                          : 'Uji Dalam Radius',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: isCheckedOut
                                        ? null
                                        : () => _submitAttendance(
                                            AttendanceMethod.gps),
                                    child: Text(isCheckedIn
                                        ? 'Check-Out GPS'
                                        : 'Check-In GPS'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                // Tab 3: Selfie
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          children: [
                            const Text(
                              'Verifikasi Foto Selfie',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Foto disertai watermark waktu & lokasi sekolah.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 14),
                            Container(
                              height: 190,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: _selfieCaptured
                                    ? AppTheme.secondaryLight
                                    : AppTheme.primaryLight,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: _selfieCaptured
                                      ? AppTheme.secondary
                                      : AppTheme.primary.withOpacity(0.4),
                                  width: 1.5,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    _selfieCaptured
                                        ? Icons.check_circle_rounded
                                        : Icons.face_retouching_natural_rounded,
                                    size: 54,
                                    color: _selfieCaptured
                                        ? AppTheme.secondary
                                        : AppTheme.primary,
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    _selfieCaptured
                                        ? 'Foto Selfie Siap Dikirim\n${DateFormatter.formatTime(DateTime.now())} WIB • ${AppConstants.schoolName}'
                                        : 'Kamera Depan Siap',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: _selfieCaptured
                                          ? AppTheme.secondary
                                          : AppTheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () {
                                      setState(() => _selfieCaptured = true);
                                    },
                                    icon: const Icon(Icons.camera_alt_rounded),
                                    label: const Text('Ambil Foto'),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: isCheckedOut
                                        ? null
                                        : () => _submitAttendance(
                                            AttendanceMethod.selfie),
                                    child: Text(isCheckedIn
                                        ? 'Check-Out'
                                        : 'Kirim Selfie'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
