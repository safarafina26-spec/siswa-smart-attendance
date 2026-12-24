import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:siswa_smart_attendance/main.dart';

void main() {
  testWidgets('Alur login, absensi siswa, dan mode guru berfungsi tuntas',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SiswaSmartAttendanceApp());
    await tester.pumpAndSettle();

    // Halaman login tampil dengan tombol akses cepat
    expect(find.text('Siswa Smart Attendance'), findsOneWidget);
    expect(find.text('Mode Siswa'), findsOneWidget);
    expect(find.text('Mode Guru'), findsOneWidget);

    // Masuk sebagai Siswa
    await tester.tap(find.text('Mode Siswa'));
    await tester.pumpAndSettle();
    expect(find.text('Absen Masuk Sekarang'), findsOneWidget);

    // Navigasi ke tab Absen
    await tester.tap(find.text('Absen'));
    await tester.pumpAndSettle();
    expect(find.text('Absensi Cerdas'), findsOneWidget);

    // Lakukan simulasi scan QR & Check-In
    await tester.tap(find.text('Simulasi Scan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check-In QR'));
    await tester.pumpAndSettle();

    // Navigasi ke Profil & beralih ke Mode Guru
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Beralih ke Mode Guru / Admin'));
    await tester.pumpAndSettle();

    expect(find.text('Monitoring Kehadiran Hari Ini'), findsOneWidget);
    expect(find.text('Approval'), findsOneWidget);

    // Buka tab Approval dan setujui satu pengajuan izin
    await tester.tap(find.text('Approval'));
    await tester.pumpAndSettle();
    expect(find.text('Persetujuan Izin & Sakit'), findsOneWidget);
    expect(find.text('Setujui'), findsWidgets);
  });
}
