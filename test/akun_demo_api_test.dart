import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:slotin/screens.dart';

void main() {
  testWidgets('Masuk sebagai penyelenggara dan terima satu pendaftar contoh', (
    t,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    final previous = HttpOverrides.current;
    HttpOverrides.global = null;
    addTearDown(() => HttpOverrides.global = previous);
    Future<void> tunggu(Finder target) async {
      for (var i = 0; i < 80; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await t.pump(const Duration(milliseconds: 100));
        if (target.evaluate().isNotEmpty) return;
      }
      fail('Elemen belum muncul: $target');
    }

    await t.pumpWidget(const MaterialApp(home: Isian('Masuk')));
    final demo = find.text('Demo penyelenggara');
    await t.ensureVisible(demo);
    await t.tap(demo);
    final kartu = find.textContaining('Pekan Kreatif');
    await tunggu(kartu);
    await t.pumpAndSettle();
    await t.tap(kartu);
    final terima = find.widgetWithText(FilledButton, 'Terima').first;
    await tunggu(find.widgetWithText(FilledButton, "Terima"));
    await t.pumpAndSettle();
    await t.ensureVisible(terima);
    await t.tap(terima);
    await t.pumpAndSettle();
    await t.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Terima'),
      ),
    );
    await tunggu(find.text('Alya (Demo)'));
    final alya = find.ancestor(
      of: find.text('Alya (Demo)'),
      matching: find.byType(Card),
    );
    await tunggu(find.descendant(of: alya, matching: find.text('Diterima')));
  }, skip: !const bool.fromEnvironment('SLOTIN_UJI_LOKAL'));
}
