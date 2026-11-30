import 'dart:convert';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'api.dart';

/// Gunakan kembali akun demo yang sama selama data aplikasi masih tersimpan.
Future<void> masukDemo(Api api, {bool penyelenggara = false}) async {
  const storage = FlutterSecureStorage();
  final jenis = penyelenggara ? 'panitia' : 'demo';
  final key = '$jenis:${Uri.parse(Api.base).host}';
  final saved = await storage.read(key: key);
  late final Json account;
  if (saved == null) {
    final rng = Random.secure();
    final nim = List.generate(18, (_) => rng.nextInt(10)).join();
    account = {
      'nama': penyelenggara ? 'Panitia Demo' : 'Mahasiswa Demo',
      'nim': nim,
      'email': '$jenis.$nim@example.invalid',
      'sandi': base64UrlEncode(List.generate(27, (_) => rng.nextInt(256))),
    };
    await storage.write(key: key, value: jsonEncode(account));
  } else {
    account = jsonDecode(saved) as Json;
  }
  final login = {'email': account['email'], 'sandi': account['sandi']};
  if (saved != null) {
    try {
      api.token = (await api.call('login', body: login))['token'];
      await api.call('isi_demo', body: {});
      return;
    } on KesalahanApi catch (e) {
      if (e.status != 401) rethrow;
      // Pulihkan percobaan sebelumnya yang terputus sebelum akun tercatat.
    }
  }
  await api.call('register', body: account);
  api.token = (await api.call('login', body: login))['token'];
  await api.call('isi_demo', body: {});
}
