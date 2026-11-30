import 'dart:convert';

import 'package:http/http.dart' as http;

typedef Json = Map<String, dynamic>;

class KesalahanApi extends FormatException {
  final int status;
  KesalahanApi(this.status, String message) : super(message);
}

class Api {
  static const base = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://10.0.2.2:8793/index.php',
  );
  String? token;
  Future<dynamic> call(String route, {Json? body, int? id}) async {
    final url = Uri.parse(base).replace(
      queryParameters: {'r': route, if (id != null) 'id': id.toString()},
    );
    final headers = {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    http.Response response;
    try {
      response =
          await (body == null
                  ? http.get(url, headers: headers)
                  : http.post(url, headers: headers, body: jsonEncode(body)))
              .timeout(const Duration(seconds: 8));
    } catch (_) {
      throw FormatException(
        Uri.parse(base).host == '127.0.0.1'
            ? 'Server kampus belum terhubung. Sambungkan HP ke laptop demo melalui USB dan aktifkan koneksi ADB.'
            : 'Server belum dapat dihubungi. Periksa jaringan.',
      );
    }
    final data = jsonDecode(utf8.decode(response.bodyBytes));
    if (response.statusCode >= 400) {
      throw KesalahanApi(
        response.statusCode,
        data['error'] ?? 'Permintaan belum berhasil.',
      );
    }
    return data;
  }
}

class Slot {
  final int id, sisa, kuota;
  final String nama;
  Slot.fromJson(Json j)
    : id = j['id'],
      sisa = j['sisa'],
      kuota = j['kuota'],
      nama = j['nama'];
  double get proporsi => kuota == 0 ? 0 : sisa / kuota;
  bool get tersedia => sisa > 0;
}
