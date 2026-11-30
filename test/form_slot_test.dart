import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:slotin/api.dart';
import 'package:slotin/screens.dart';

void main() {
  const kegiatan = {'judul': 'Seminar', 'penyelenggara': 'Panitia uji'};
  Slot slot(int id, int sisa) =>
      Slot.fromJson({'id': id, 'nama': 'Divisi $id', 'sisa': sisa, 'kuota': 3});

  testWidgets('Form memilih divisi tersedia dan memeriksa isian', (t) async {
    await t.pumpWidget(
      MaterialApp(
        home: FormSlot(kegiatan, [slot(1, 0), slot(2, 2), slot(3, 3)]),
      ),
    );
    expect(
      t
          .widget<RadioListTile<int>>(find.byType(RadioListTile<int>).first)
          .enabled,
      false,
    );
    await t.tap(find.text('Divisi 3'));
    await t.pump();
    expect(
      t.widget<RadioGroup<int>>(find.byType(RadioGroup<int>)).groupValue,
      3,
    );
    await t.tap(find.text('Kirim pendaftaran'));
    await t.pump();
    expect(find.text('Tulis alasan mengikuti kegiatan'), findsOneWidget);
    expect(find.text('Gunakan 8–15 angka'), findsOneWidget);
  });

  testWidgets('Kirim nonaktif ketika seluruh divisi penuh', (t) async {
    await t.pumpWidget(MaterialApp(home: FormSlot(kegiatan, [slot(1, 0)])));
    expect(t.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
  });
}
