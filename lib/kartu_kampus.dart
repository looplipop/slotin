import 'package:flutter/material.dart';

const hijau = Color(0xff104e49);

String tanggalKampus(String nilai) {
  final hari = DateTime.tryParse(nilai);
  if (hari == null) return nilai;
  const bulan = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];
  return '${hari.day} ${bulan[hari.month - 1]} ${hari.year}';
}

class KepalaHalaman extends StatelessWidget {
  final String judul, keterangan;
  final IconData ikon;
  const KepalaHalaman(this.judul, this.keterangan, this.ikon, {super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: hijau,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(ikon, color: const Color(0xffffc56b), size: 24),
            const SizedBox(width: 8),
            const Text(
              'Slotin',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          judul,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 25,
            height: 1.16,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          keterangan,
          style: const TextStyle(color: Color(0xffd7eee7), height: 1.4),
        ),
      ],
    ),
  );
}

class Tenggat extends StatelessWidget {
  final String nilai;
  const Tenggat(this.nilai, {super.key});
  @override
  Widget build(BuildContext context) {
    final bagian = tanggalKampus(nilai).split(' ');
    return Semantics(
      label: 'Batas pendaftaran ${tanggalKampus(nilai)}',
      excludeSemantics: true,
      child: Container(
        width: 54,
        padding: const EdgeInsets.symmetric(vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xffe1f2ec),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              bagian.first,
              style: const TextStyle(
                fontSize: 19,
                color: hijau,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (bagian.length > 1)
              Text(
                bagian[1],
                style: const TextStyle(color: hijau, fontSize: 12),
              ),
          ],
        ),
      ),
    );
  }
}
