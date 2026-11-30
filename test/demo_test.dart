import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:slotin/api.dart';
import 'package:slotin/demo.dart';

class DemoApi extends Api {
  final akun = <String, String>{};
  @override
  Future<dynamic> call(String route, {Json? body, int? id}) async {
    if (route == 'isi_demo') return {'ok': true};
    final email = body!['email'] as String;
    if (route == 'register') {
      if (akun.containsKey(email)) throw KesalahanApi(409, 'Duplikat');
      akun[email] = body['sandi'];
      return {'ok': true};
    }
    if (akun[email] != body['sandi']) throw KesalahanApi(401, 'Gagal masuk');
    return {'token': 'token-uji'};
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Demo kembali ke akun perangkat yang sama; instalasi lain mendapat identitas baru', () async {
    FlutterSecureStorage.setMockInitialValues({});
    final api = DemoApi();
    await masukDemo(api);
    expect(api.token, 'token-uji');
    api.token = null;
    await masukDemo(api);
    expect(api.akun.length, 1);
    FlutterSecureStorage.setMockInitialValues({});
    await masukDemo(api);
    expect(api.akun.length, 2);
    await masukDemo(api, penyelenggara: true);
    await masukDemo(api, penyelenggara: true);
    expect(api.akun.length, 3);
  });
}
