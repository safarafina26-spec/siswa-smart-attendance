import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_formatter.dart';
import '../../state/app_state.dart';
import '../../widgets/qr_matrix_view.dart';

/// Halaman Generator QR Code Sesi Absensi untuk Guru/Admin.
class QrGeneratorScreen extends StatefulWidget {
  const QrGeneratorScreen({super.key});

  @override
  State<QrGeneratorScreen> createState() => _QrGeneratorScreenState();
}

class _QrGeneratorScreenState extends State<QrGeneratorScreen> {
  final _titleController =
      TextEditingController(text: 'Absensi Harian XII IPA 1');
  int _durationMinutes = 15;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final session = state.activeQrSession;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Generator QR Sesi'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    session.title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Dibuat oleh ${session.createdBy}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  QrMatrixView(data: session.code, size: 190),
                  const SizedBox(height: 14),
                  SelectableText(
                    session.code,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 3,
                      color: AppTheme.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Berlaku hingga pukul ${DateFormatter.formatTime(session.expiresAt)} WIB',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: session.code));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Kode ${session.code} disalin!'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.copy_rounded),
                    label: const Text('Salin Kode Sesi'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Buat Sesi QR Baru',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Sesi / Mata Pelajaran',
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    value: _durationMinutes,
                    decoration: const InputDecoration(
                      labelText: 'Masa Berlaku QR',
                    ),
                    items: const [
                      DropdownMenuItem(value: 10, child: Text('10 Menit')),
                      DropdownMenuItem(value: 15, child: Text('15 Menit')),
                      DropdownMenuItem(value: 30, child: Text('30 Menit')),
                      DropdownMenuItem(value: 60, child: Text('60 Menit')),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _durationMinutes = v);
                    },
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton.icon(
                    onPressed: () {
                      final created = state.generateNewQrSession(
                        title: _titleController.text,
                        durationMinutes: _durationMinutes,
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                              'Sesi QR baru aktif: ${created.code} (terhubung ke Siswa)'),
                          backgroundColor: AppTheme.secondary,
                        ),
                      );
                    },
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Generate QR Baru'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
