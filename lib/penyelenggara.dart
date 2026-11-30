part of 'screens.dart';

class BuatKegiatan extends StatefulWidget {
  const BuatKegiatan({super.key});
  @override
  State<BuatKegiatan> createState() => _BuatKegiatan();
}

class _BuatKegiatan extends State<BuatKegiatan> {
  final form = GlobalKey<FormState>();
  final nilai = <String, String>{};
  bool sibuk = false;
  String error = '';

  Future<void> simpan() async {
    if (sibuk || !form.currentState!.validate()) return;
    form.currentState!.save();
    setState(() {
      sibuk = true;
      error = '';
    });
    try {
      await api.call(
        'buat',
        body: {...nilai, 'kuota': int.parse(nilai['kuota']!)},
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          sibuk = false;
          error = pesan(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Buat kepanitiaan')),
    body: Form(
      key: form,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Pendaftaran dibuka selama tujuh hari.'),
          for (final (key, label, batas) in [
            ('judul', 'Nama kegiatan', 100),
            ('lokasi', 'Lokasi', 80),
            ('deskripsi', 'Deskripsi', 500),
            ('divisi', 'Nama divisi', 50),
            ('kuota', 'Kuota divisi', 3),
          ])
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: TextFormField(
                decoration: InputDecoration(labelText: label),
                maxLength: batas,
                enabled: !sibuk,
                keyboardType: key == 'kuota'
                    ? TextInputType.number
                    : TextInputType.text,
                validator: (v) {
                  final text = v?.trim() ?? '';
                  if (text.isEmpty) return 'Wajib diisi';
                  if (key == 'kuota' &&
                      ((int.tryParse(text) ?? 0) < 1 ||
                          int.parse(text) > 100)) {
                    return 'Masukkan 1–100';
                  }
                  return null;
                },
                onSaved: (v) => nilai[key] = v!.trim(),
              ),
            ),
          if (error.isNotEmpty) Text(error),
          FilledButton(
            onPressed: sibuk ? null : simpan,
            child: Text(sibuk ? 'Menyimpan…' : 'Terbitkan kegiatan'),
          ),
        ],
      ),
    ),
  );
}

class KelolaPendaftar extends StatefulWidget {
  final Json kegiatan;
  const KelolaPendaftar(this.kegiatan, {super.key});
  @override
  State<KelolaPendaftar> createState() => _KelolaPendaftar();
}

class _KelolaPendaftar extends State<KelolaPendaftar> {
  late Future<dynamic> data = muat();
  Future<dynamic> muat() => api.call('pendaftar', id: widget.kegiatan['id']);
  bool sibuk = false;
  Future<void> putus(Json row, String status) async {
    if (sibuk) return;
    final aksi = status == 'Diterima' ? 'Terima' : 'Tolak';
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('$aksi pendaftaran?'),
        content: Text("${row['nama']} · ${row['divisi']}"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(aksi),
          ),
        ],
      ),
    );
    if (konfirmasi != true || !mounted || sibuk) return;
    setState(() => sibuk = true);
    try {
      await api.call(
        'putus',
        body: {
          'id': widget.kegiatan['id'],
          'mahasiswa': row['mahasiswa'],
          'status': status,
        },
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(pesan(e))));
      }
    } finally {
      if (mounted) {
        setState(() {
          sibuk = false;
          data = muat();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Kelola pendaftar'),
      actions: [
        IconButton(
          tooltip: 'Muat ulang',
          onPressed: sibuk ? null : () => setState(() => data = muat()),
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: FutureBuilder(
      future: data,
      builder: (context, s) {
        if (s.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (s.hasError) return Center(child: Text(pesan(s.error!)));
        final rows = s.data as List;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              widget.kegiatan['judul'],
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            if (rows.isEmpty) const Text('Belum ada pendaftar.'),
            for (final row in rows)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        row['nama'],
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(row['divisi']),
                      Text(row['alasan']),
                      const SizedBox(height: 8),
                      LabelKegiatan(row['status']),
                      if (row['status'] == 'Menunggu')
                        ButtonBarPengelola(
                          terima: sibuk ? null : () => putus(row, 'Diterima'),
                          tolak: sibuk ? null : () => putus(row, 'Ditolak'),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}

class ButtonBarPengelola extends StatelessWidget {
  final VoidCallback? terima, tolak;
  const ButtonBarPengelola({super.key, this.terima, this.tolak});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Wrap(
      spacing: 8,
      children: [
        OutlinedButton(onPressed: tolak, child: const Text('Tolak')),
        FilledButton(onPressed: terima, child: const Text('Terima')),
      ],
    ),
  );
}
