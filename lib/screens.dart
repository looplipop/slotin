import 'package:flutter/material.dart';

import 'api.dart';
import 'kartu_kampus.dart';
import 'akses_akun.dart';
import 'demo.dart';

part 'alur_kegiatan.dart';
part 'penyelenggara.dart';

final api = Api();
const teal = Color(0xff0f766e);
String pesan(Object e) =>
    e is FormatException ? e.message : 'Terjadi kesalahan. Coba lagi.';
Future<T?> buka<T>(BuildContext c, Widget w) =>
    Navigator.push<T>(c, MaterialPageRoute(builder: (_) => w));
void ganti(BuildContext c, Widget w) =>
    Navigator.pushReplacement(c, MaterialPageRoute(builder: (_) => w));

class Splash extends StatefulWidget {
  const Splash({super.key});
  @override
  State<Splash> createState() => _Splash();
}

class _Splash extends State<Splash> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) ganti(context, const Isian('Masuk'));
    });
  }

  @override
  Widget build(BuildContext context) => const Scaffold(
    backgroundColor: teal,
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.confirmation_number_outlined,
            color: Colors.white,
            size: 56,
          ),
          Text(
            'Slotin',
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            'Temukan kegiatan, amankan slotmu.',
            style: TextStyle(color: Colors.white),
          ),
        ],
      ),
    ),
  );
}

class Isian extends StatefulWidget {
  final String aksi;
  final Json awal;
  final int? slot;
  const Isian(this.aksi, {super.key, this.awal = const {}, this.slot});
  @override
  State<Isian> createState() => _Isian();
}

class _Isian extends State<Isian> {
  final form = GlobalKey<FormState>();
  late final Json nilai = Map.of(widget.awal);
  bool sibuk = false;
  String error = '';
  final sandiTerlihat = <String>{};
  static const labels = {
    'nama': 'Nama lengkap',
    'nim': 'NIM',
    'email': 'Email kampus',
    'sandi': 'Kata sandi',
    'konfirmasi': 'Konfirmasi kata sandi',
    'alasan': 'Alasan mengikuti',
    'kontak': 'Nomor WhatsApp',
    'prodi': 'Program studi',
  };
  List<String> get fields => switch (widget.aksi) {
    'Masuk' => ['email', 'sandi'],
    'Registrasi' => ['nama', 'nim', 'email', 'sandi', 'konfirmasi'],
    'Edit profil' => ['nama', 'kontak', 'prodi'],
    _ => ['alasan', 'kontak'],
  };
  Future<void> cobaDemo({bool penyelenggara = false}) async {
    if (sibuk) return;
    setState(() {
      sibuk = true;
      error = '';
    });
    try {
      await masukDemo(api, penyelenggara: penyelenggara);
      if (mounted) ganti(context, Dashboard(modeDemo: penyelenggara ? 2 : 1));
    } catch (e) {
      if (mounted) setState(() => error = pesan(e));
    } finally {
      if (mounted) setState(() => sibuk = false);
    }
  }

  Future<void> kirim() async {
    if (!form.currentState!.validate()) return;
    setState(() {
      sibuk = true;
      error = '';
    });
    try {
      switch (widget.aksi) {
        case 'Masuk':
          final data = await api.call('login', body: nilai);
          api.token = data['token'];
          if (mounted) ganti(context, const Dashboard());
          break;
        case 'Registrasi':
          await api.call(
            'register',
            body: {
              for (final k in fields.where((k) => k != 'konfirmasi'))
                k: nilai[k],
            },
          );
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Akun siap. Silakan masuk.')),
            );
            Navigator.pop(context);
          }
          break;
        case 'Edit profil':
          await api.call('profil', body: {for (final k in fields) k: nilai[k]});
          if (mounted) Navigator.pop(context, true);
          break;
        default:
          await api.call('daftar', body: {...nilai, 'slot': widget.slot});
          if (mounted) Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) setState(() => error = pesan(e));
    } finally {
      if (mounted) setState(() => sibuk = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final akun = widget.aksi == 'Masuk' || widget.aksi == 'Registrasi';
    final isi = Form(
      key: form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!akun)
            KepalaHalaman(
              switch (widget.aksi) {
                'Masuk' => 'Selamat datang kembali',
                'Registrasi' => 'Buat akun mahasiswa',
                'Edit profil' => 'Edit profilmu',
                _ => 'Daftarkan dirimu',
              },
              switch (widget.aksi) {
                'Masuk' => 'Masuk untuk melihat kegiatan dan memilih slot.',
                'Registrasi' => 'Gunakan NIM dan email yang bisa kamu akses.',
                'Edit profil' =>
                  'Perbarui data yang digunakan untuk kegiatan kampus.',
                _ => 'Isi alasan mengikuti kegiatan dan nomor yang bisa dihubungi.',
              },
              Icons.confirmation_number_outlined,
            ),
          for (final k in fields)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: TextFormField(
                initialValue: nilai[k] ?? '',
                decoration: InputDecoration(
                  labelText: labels[k],
                  prefixIcon: akun
                      ? Icon(switch (k) {
                          'email' => Icons.alternate_email,
                          'nama' => Icons.person_outline,
                          'nim' => Icons.badge_outlined,
                          _ => Icons.lock_outline,
                        })
                      : null,
                  suffixIcon: k == 'sandi' || k == 'konfirmasi'
                      ? IconButton(
                          tooltip: sandiTerlihat.contains(k)
                              ? 'Sembunyikan kata sandi'
                              : 'Tampilkan kata sandi',
                          icon: Icon(
                            sandiTerlihat.contains(k)
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                          ),
                          onPressed: () => setState(() {
                            if (!sandiTerlihat.remove(k)) sandiTerlihat.add(k);
                          }),
                        )
                      : null,
                ),
                keyboardType: switch (k) {
                  'email' => TextInputType.emailAddress,
                  'nim' => TextInputType.number,
                  'kontak' => TextInputType.phone,
                  'alasan' => TextInputType.multiline,
                  _ => TextInputType.text,
                },
                maxLines: k == 'alasan' ? 3 : 1,
                autocorrect: !{
                  'email',
                  'sandi',
                  'konfirmasi',
                  'nim',
                  'kontak',
                }.contains(k),
                enableSuggestions: k != 'sandi' && k != 'konfirmasi',
                obscureText:
                    (k == 'sandi' || k == 'konfirmasi') &&
                    !sandiTerlihat.contains(k),
                onChanged: (v) => nilai[k] = v,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Wajib diisi';
                  if (k == 'nim' &&
                      !RegExp(r'^[0-9]{1,24}$').hasMatch(v.trim())) {
                    return 'Masukkan NIM dalam angka';
                  }
                  if (k == 'sandi' &&
                      widget.aksi == 'Registrasi' &&
                      v.length < 8) {
                    return 'Gunakan minimal 8 karakter';
                  }
                  if (k == 'email' &&
                      !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                          .hasMatch(v.trim())) {
                    return 'Periksa email';
                  }
                  if (k == 'konfirmasi' && v != nilai['sandi']) {
                    return 'Kata sandi berbeda';
                  }
                  if (k == 'kontak' &&
                      !RegExp(r'^\+?[0-9]{8,15}$').hasMatch(v)) {
                    return 'Gunakan 8–15 angka';
                  }
                  return null;
                },
              ),
            ),
          if (error.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  error,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: sibuk ? null : kirim,
            child: Text(
              sibuk
                  ? 'Mengirim…'
                  : switch (widget.aksi) {
                      'Edit profil' => 'Simpan',
                      'Form daftar' => 'Kirim pendaftaran',
                      _ => widget.aksi,
                    },
            ),
          ),
          if (widget.aksi == 'Masuk') ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: sibuk ? null : cobaDemo,
              icon: const Icon(Icons.confirmation_number_outlined),
              label: const Text('Demo mahasiswa'),
            ),
            OutlinedButton.icon(
              onPressed: sibuk ? null : () => cobaDemo(penyelenggara: true),
              icon: const Icon(Icons.groups_outlined),
              label: const Text('Demo penyelenggara'),
            ),
          ],
          if (widget.aksi == 'Masuk')
            TextButton(
              onPressed: sibuk
                  ? null
                  : () => buka(context, const Isian('Registrasi')),
              child: const Text('Belum punya akun? Daftar'),
            ),
        ],
      ),
    );
    if (akun) return AksesAkun(daftar: widget.aksi == 'Registrasi', form: isi);
    return Scaffold(
      appBar: AppBar(title: Text(widget.aksi)),
      body: ListView(padding: const EdgeInsets.all(24), children: [isi]),
    );
  }
}

class Dashboard extends StatefulWidget {
  final int modeDemo;
  const Dashboard({super.key, this.modeDemo = 0});
  @override
  State<Dashboard> createState() => _Dashboard();
}

class _Dashboard extends State<Dashboard> {
  late int tab = widget.modeDemo == 0 ? 0 : 1;
  String? jenisAktif;
  late bool sayaBuat = widget.modeDemo == 2;
  static const judul = ['Beranda', 'Kegiatan Saya', 'Notifikasi', 'Profil'];
  late Future<dynamic> data;
  @override
  void initState() {
    super.initState();
    load();
  }

  void load() {
    data = switch (tab) {
      0 => Future.wait([api.call('kegiatan'), api.call('profil')]),
      1 => api.call(sayaBuat ? 'kegiatan' : 'saya'),
      2 => api.call('saya'),
      3 => api.call('profil'),
      _ => Future.value(null),
    };
  }

  void pilih(int i) => setState(() {
    tab = i;
    load();
  });
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: tab == 0 ? null : AppBar(title: Text(judul[tab])),
    bottomNavigationBar: NavigationBar(
      selectedIndex: tab,
      onDestinationSelected: pilih,
      destinations: [
        for (final (i, icon) in [
          Icons.home_outlined,
          Icons.event_note,
          Icons.notifications_none,
          Icons.person_outline,
        ].indexed)
          NavigationDestination(icon: Icon(icon), label: judul[i]),
      ],
    ),
    body: FutureBuilder(
      future: data,
      builder: (c, s) {
        if (s.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (s.hasError) {
          return Center(
            child: TextButton(
              onPressed: () => pilih(tab),
              child: Text('${pesan(s.error!)} Coba lagi'),
            ),
          );
        }
        if (tab == 2) {
          final riwayat = s.data as List;
          if (riwayat.isEmpty) {
            return const Center(child: Text('Belum ada notifikasi'));
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final daftar in riwayat)
                Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.notifications_outlined,
                      color: teal,
                    ),
                    title: Text(daftar['judul']),
                    subtitle: Text(
                      "${daftar['nama']} · Status pendaftaran: ${daftar['status']}",
                    ),
                  ),
                ),
            ],
          );
        }
        if (tab == 3) {
          final u = s.data as Json;
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              KepalaHalaman(
                u['nama'],
                u['prodi'].toString().isEmpty ? 'Mahasiswa' : u['prodi'],
                Icons.account_circle_outlined,
              ),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    for (final entry in {
                      'NIM': u['nim'],
                      'Email': u['email'],
                      'Kontak': u['kontak'],
                    }.entries)
                      ListTile(
                        dense: true,
                        title: Text(entry.key),
                        subtitle: SelectableText(
                          entry.value.toString().isEmpty
                              ? 'Belum diisi'
                              : entry.value.toString(),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () async {
                  await buka(context, Isian('Edit profil', awal: u));
                  if (mounted) pilih(3);
                },
                child: const Text('Edit profil'),
              ),
              TextButton(
                onPressed: () async {
                  try {
                    await api.call('keluar', body: {});
                  } catch (_) {
                    // Saat luring, sesi lokal tetap ditutup.
                  } finally {
                    api.token = null;
                    if (context.mounted) ganti(context, const Isian('Masuk'));
                  }
                },
                child: const Text('Keluar'),
              ),
            ],
          );
        }
        final home = tab == 0;
        final items = home ? s.data[0] as List : s.data as List;
        final nama = home ? s.data[1]['nama'].toString().trim() : '';
        final kategori = {
          for (final item in items)
            if (home) item['jenis'] as String,
        };
        final filter = kategori.contains(jenisAktif) ? jenisAktif : null;
        final tampil = items.where((e) {
          if (home) {
            return (filter == null || e['jenis'] == filter) &&
                (DateTime.tryParse(e['tenggat'])
                        ?.isBefore(DateUtils.dateOnly(DateTime.now())) !=
                    true);
          }
          return !sayaBuat || e['milik_saya'] == true || e['milik_saya'] == 1;
        }).toList();
        return SafeArea(
          child: RefreshIndicator(
            onRefresh: () async {
              pilih(tab);
              try {
                await data;
              } catch (_) {}
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                if (home) ...[
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Halo, ${nama.split(' ').first}',
                          style: Theme.of(c).textTheme.headlineSmall,
                        ),
                      ),
                      IconButton.filledTonal(
                        tooltip: 'Buka profil',
                        onPressed: () => pilih(3),
                        icon: Text(
                          nama.isEmpty
                              ? '?'
                              : nama.characters.first.toUpperCase(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Kegiatan untuk kamu',
                    style: Theme.of(c).textTheme.headlineSmall,
                  ),
                  const Text('Kesempatan baru, pengalaman berarti.'),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final v in <String?>[null, ...kategori])
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: Text(v ?? 'Semua'),
                              selected: v == filter,
                              showCheckmark: false,
                              onSelected: (_) => setState(() => jenisAktif = v),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${tampil.length} kegiatan tersedia'),
                      Text(
                        tanggalKampus(
                          DateUtils.dateOnly(DateTime.now()).toIso8601String(),
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: false, label: Text('Saya daftar')),
                      ButtonSegment(value: true, label: Text('Saya buat')),
                    ],
                    selected: {sayaBuat},
                    onSelectionChanged: (v) => setState(() {
                      sayaBuat = v.first;
                      load();
                    }),
                  ),
                  const SizedBox(height: 12),
                  if (sayaBuat)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: FilledButton.icon(
                        icon: const Icon(Icons.add),
                        label: const Text('Buat kegiatan'),
                        onPressed: () async {
                          final ok = await buka<bool>(
                            context,
                            const BuatKegiatan(),
                          );
                          if (ok == true && mounted) pilih(1);
                        },
                      ),
                    ),
                  Text(
                    sayaBuat
                        ? '${tampil.length} kegiatan dibuat'
                        : '${tampil.length} pendaftaran',
                  ),
                ],
                const SizedBox(height: 8),
                if (tampil.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.event_note_outlined,
                          color: teal,
                          size: 36,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          home
                              ? 'Belum ada kegiatan terbuka'
                              : sayaBuat
                              ? 'Belum ada kegiatan yang kamu buat'
                              : 'Kamu belum mengambil slot',
                        ),
                        if (!home && !sayaBuat)
                          TextButton(
                            onPressed: () => pilih(0),
                            child: const Text('Jelajahi kegiatan'),
                          ),
                      ],
                    ),
                  ),
                for (final item in tampil)
                  KartuAgenda(
                    item: item,
                    pendaftaran: !home && !sayaBuat,
                    onTap: home || sayaBuat
                        ? () async {
                            if (!home && sayaBuat) {
                              await buka(context, KelolaPendaftar(item));
                              if (mounted) pilih(1);
                              return;
                            }
                            final ok = await buka<bool>(context, Detail(item));
                            if (!mounted || !context.mounted) return;
                            if (ok == true) {
                              sayaBuat = false;
                              pilih(1);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Pendaftaran terkirim'),
                                ),
                              );
                            } else {
                              pilih(tab);
                            }
                          }
                        : null,
                  ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
