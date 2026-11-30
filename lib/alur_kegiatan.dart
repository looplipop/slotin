part of 'screens.dart';

class LabelKegiatan extends StatelessWidget {
  final String nilai;
  const LabelKegiatan(this.nilai, {super.key});
  @override
  Widget build(BuildContext context) {
    final (warna, ikon) = switch (nilai.toLowerCase()) {
      'kkn' => (const Color(0xffdcf8e6), Icons.eco_outlined),
      'kuesioner' => (const Color(0xfffff0c8), Icons.assignment_outlined),
      'menunggu' => (const Color(0xffffe9ac), Icons.schedule),
      'diterima' => (const Color(0xffc8f1dc), Icons.check),
      'ditolak' => (const Color(0xffffdada), Icons.close),
      'kepanitiaan' => (const Color(0xffdfebff), Icons.groups_outlined),
      _ => (const Color(0xffeee5ff), Icons.flag_outlined),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: warna,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ikon, size: 14, color: const Color(0xff233644)),
          const SizedBox(width: 4),
          Text(
            nilai,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class KartuAgenda extends StatelessWidget {
  final Json item;
  final bool pendaftaran;
  final VoidCallback? onTap;
  const KartuAgenda({
    super.key,
    required this.item,
    required this.pendaftaran,
    this.onTap,
  });
  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                LabelKegiatan(item['jenis']),
                if (pendaftaran) LabelKegiatan(item['status']),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              item['judul'],
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            Text(item['penyelenggara']),
            const SizedBox(height: 10),
            if (pendaftaran)
              Text(
                "Slot ${item['nama']}${item['dibuat'] == null ? '' : ' · Didaftarkan ${tanggalKampus(item['dibuat'])}'}",
              )
            else ...[
              Text("Daftar sampai ${tanggalKampus(item['tenggat'])}"),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      "${item['total_sisa']} dari ${item['total_kuota']} slot tersisa",
                      style: const TextStyle(
                        color: teal,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Icon(Icons.arrow_forward, color: teal, size: 18),
                ],
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

class Detail extends StatefulWidget {
  final Json kegiatan;
  const Detail(this.kegiatan, {super.key});
  @override
  State<Detail> createState() => _Detail();
}

class _Detail extends State<Detail> {
  late Future<List<Slot>> data;
  @override
  void initState() {
    super.initState();
    data = muat();
  }

  Future<List<Slot>> muat() async => [
    for (final j in await api.call('slot', id: widget.kegiatan['id']))
      Slot.fromJson(j),
  ];
  @override
  Widget build(BuildContext context) {
    final k = widget.kegiatan;
    return Scaffold(
      appBar: AppBar(title: const Text('Detail kegiatan')),
      body: FutureBuilder<List<Slot>>(
        future: data,
        builder: (context, s) {
          if (s.hasError) {
            return Center(
              child: TextButton(
                onPressed: () => setState(() => data = muat()),
                child: Text('${pesan(s.error!)} Coba lagi'),
              ),
            );
          }
          if (!s.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final slots = s.data!;
          final bisa =
              slots.any((v) => v.tersedia) &&
              k['milik_saya'] != true &&
              k['milik_saya'] != 1 &&
              !DateTime.parse(k['tenggat'])
                  .isBefore(DateUtils.dateOnly(DateTime.now()));
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        LabelKegiatan(k['jenis']),
                        Text(k['penyelenggara']),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      k['judul'],
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: Column(
                        children: [
                          for (final (ikon, label, isi) in [
                            (
                              Icons.event_outlined,
                              'Pelaksanaan',
                              k['pelaksanaan'] == null
                                  ? 'Belum dijadwalkan'
                                  : tanggalKampus(k['pelaksanaan']),
                            ),
                            (
                              Icons.location_on_outlined,
                              'Lokasi',
                              k['lokasi'].toString(),
                            ),
                            (
                              Icons.calendar_today_outlined,
                              'Tenggat pendaftaran',
                              tanggalKampus(k['tenggat']),
                            ),
                          ])
                            ListTile(
                              dense: true,
                              leading: Icon(ikon, color: teal),
                              title: Text(label),
                              subtitle: Text(isi),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Deskripsi',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(k['deskripsi']),
                    const SizedBox(height: 16),
                    Text(
                      'Slot tersedia',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    for (final slot in slots)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(child: Text(slot.nama)),
                                Text(
                                  slot.tersedia
                                      ? '${slot.sisa}/${slot.kuota} tersisa'
                                      : 'Penuh · 0/${slot.kuota}',
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            LinearProgressIndicator(
                              value: slot.proporsi,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              AksiBawah(
                'Daftar',
                bisa
                    ? () async {
                        final ok = await buka<bool>(
                          context,
                          FormSlot(k, slots),
                        );
                        if (!context.mounted) return;
                        if (ok == true) {
                          Navigator.pop(context, true);
                        } else {
                          setState(() => data = muat());
                        }
                      }
                    : null,
              ),
            ],
          );
        },
      ),
    );
  }
}

class AksiBawah extends StatelessWidget {
  final String label;
  final VoidCallback? aksi;
  const AksiBawah(this.label, this.aksi, {super.key});
  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
      child: SizedBox(
        width: double.infinity,
        child: FilledButton(onPressed: aksi, child: Text(label)),
      ),
    ),
  );
}

class FormSlot extends StatefulWidget {
  final Json kegiatan;
  final List<Slot> slots;
  const FormSlot(this.kegiatan, this.slots, {super.key});
  @override
  State<FormSlot> createState() => _FormSlot();
}

class _FormSlot extends State<FormSlot> {
  final form = GlobalKey<FormState>();
  String alasan = '', kontak = '', error = '';
  bool sibuk = false;
  late List<Slot> slots = widget.slots;
  late int? pilihan = slots.where((s) => s.tersedia).firstOrNull?.id;
  Future<void> kirim() async {
    if (sibuk || pilihan == null || !form.currentState!.validate()) return;
    setState(() {
      sibuk = true;
      error = '';
    });
    try {
      await api.call(
        'daftar',
        body: {
          'slot': pilihan,
          'alasan': alasan.trim(),
          'kontak': kontak.trim(),
        },
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => error = pesan(e));
      if (e is KesalahanApi && e.status == 409) {
        try {
          final rows = await api.call('slot', id: widget.kegiatan['id']);
          if (mounted) {
            setState(() {
              slots = [for (final row in rows) Slot.fromJson(row)];
              if (!slots.any((s) => s.tersedia && s.id == pilihan)) {
                pilihan = slots.where((s) => s.tersedia).firstOrNull?.id;
              }
            });
          }
        } catch (_) {
          /* Pesan konflik tetap terlihat. */
        }
      }
    } finally {
      if (mounted) setState(() => sibuk = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Form daftar')),
    body: Column(
      children: [
        Expanded(
          child: Form(
            key: form,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.groups_outlined, color: teal),
                    title: Text(widget.kegiatan['judul']),
                    subtitle: Text(widget.kegiatan['penyelenggara']),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Pilih slot',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                RadioGroup<int>(
                  groupValue: pilihan,
                  onChanged: (id) {
                    if (!sibuk) setState(() => pilihan = id);
                  },
                  child: Column(
                    children: [
                      for (final s in slots)
                        Card(
                          color: s.id == pilihan
                              ? const Color(0xffcef7ee)
                              : s.tersedia
                              ? Colors.white
                              : const Color(0xffe5eaf0),
                          child: RadioListTile<int>(
                            value: s.id,
                            enabled: s.tersedia && !sibuk,
                            title: Text(s.nama),
                            secondary: Text(
                              s.tersedia
                                  ? '${s.sisa}/${s.kuota} tersisa'
                                  : 'Penuh',
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Alasan mengikuti',
                  ),
                  maxLines: 3,
                  maxLength: 500,
                  onChanged: (v) => alasan = v,
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Tulis alasan mengikuti kegiatan'
                      : null,
                ),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Nomor WhatsApp',
                  ),
                  keyboardType: TextInputType.phone,
                  onChanged: (v) => kontak = v,
                  validator: (v) =>
                      RegExp(r'^[+]?[0-9]{8,15}$').hasMatch(v?.trim() ?? '')
                      ? null
                      : 'Gunakan 8–15 angka',
                ),
                if (error.isNotEmpty)
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      error,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        AksiBawah(
          sibuk ? 'Mengirim…' : 'Kirim pendaftaran',
          sibuk || pilihan == null ? null : kirim,
        ),
      ],
    ),
  );
}
