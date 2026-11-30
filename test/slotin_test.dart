import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:slotin/main.dart';
import 'package:slotin/api.dart';

void main() {
  test('Kuota ditampilkan sebagai proporsi dan slot penuh ditutup', () {
    final slot = Slot.fromJson({
      'id': 1,
      'sisa': 0,
      'kuota': 2,
      'nama': 'Acara',
    });
    expect(slot.tersedia, isFalse);
    expect(slot.proporsi, 0);
  });
  testWidgets('Splash ke login, periksa kolom wajib dan buka registrasi', (
    t,
  ) async {
    await t.pumpWidget(const MainApp());
    expect(find.text('Slotin'), findsOneWidget);
    await t.pump(const Duration(seconds: 3));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await t.pump();
    expect(find.text('Wajib diisi'), findsNWidgets(2));
    await t.ensureVisible(find.text('Belum punya akun? Daftar'));
    await t.tap(find.text('Belum punya akun? Daftar'));
    await t.pumpAndSettle();
    expect(find.text('Nama lengkap'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    expect(find.text('Selamat datang kembali'), findsOneWidget);
  });
}
