import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:slotin/screens.dart';

void main() {
  testWidgets('Alur widget dengan API lokal nyata', (t) async {
    final previous = HttpOverrides.current;
    HttpOverrides.global = null;
    addTearDown(() => HttpOverrides.global = previous);
    Future<void> tunggu(String text) async {
      for (int i = 0; i < 60; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await t.pump(const Duration(milliseconds: 100));
        if (find.text(text).evaluate().isNotEmpty) return;
      }
      fail('Layar belum menampilkan $text');
    }

    await t.runAsync(() async {
      final nim = DateTime.now().microsecondsSinceEpoch.toString();
      final akun = {
        'nama': 'DATA UJI',
        'nim': nim,
        'email': '$nim@example.invalid',
        'sandi': 'Demo-${Random.secure().nextInt(1000000000)}',
      };
      await api.call('register', body: akun);
      api.token = (await api.call('login', body: akun))['token'];
    });
    await t.pumpWidget(const MaterialApp(home: Dashboard()));
    await tunggu('Kegiatan untuk kamu');
    await t.tap(find.text('Kuesioner').first);
    await t.pump();
    await t.tap(find.text('Kuesioner Perilaku Belajar'));
    await tunggu('Daftar');
    await t.tap(find.text('Daftar'));
    await tunggu('Form daftar');
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextFormField).first, 'DATA UJI antarmuka');
    await t.enterText(find.byType(TextFormField).last, '080000000000');
    await t.tap(find.text('Kirim pendaftaran'));
    await tunggu('Saya daftar');
    await tunggu('Menunggu');
    await t.tap(find.text('Saya buat'));
    await tunggu('Belum ada kegiatan yang kamu buat');
  }, skip: !const bool.fromEnvironment('SLOTIN_UJI_LOKAL'));
}
