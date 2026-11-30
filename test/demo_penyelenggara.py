"""Uji dua peran pada server demo Slotin. Menghasilkan akun dan kegiatan DATA UJI."""
import os
import secrets

import requests

url = os.environ.get("SLOTIN_TEST_URL", "http://127.0.0.1:8793/index.php")


def api(route, token=None, body=None, expected=200, **params):
    response = requests.request(
        "GET" if body is None else "POST", url, params={"r": route, **params},
        headers={"Authorization": "Bearer " + token} if token else {},
        json=body, timeout=30,
    )
    assert response.status_code == expected, (route, response.status_code, response.text)
    return response.json()


def akun(prefix):
    nim = str(secrets.randbelow(10**17) + 10**17)
    credentials = {"email": f"{prefix}.{nim}@example.invalid", "sandi": secrets.token_hex(15)}
    api("register", body={**credentials, "nama": "DATA UJI", "nim": nim}, expected=201)
    token = api("login", body=credentials)["token"]
    api("isi_demo", token, {})
    api("isi_demo", token, {})
    return token


panitia = akun("panitia")
mahasiswa = akun("demo")
status = {"Menunggu", "Diterima", "Ditolak"}
riwayat = api("saya", mahasiswa)
assert len(riwayat) == 3 and {x["status"] for x in riwayat} == status
milik = [x for x in api("kegiatan", panitia) if x["milik_saya"]]
assert len(milik) == 1
k = milik[0]["id"]
rows = api("pendaftar", panitia, id=k)
assert len(rows) == 4 and {x["status"] for x in rows} == status
api("pendaftar", mahasiswa, expected=403, id=k)
slot = api("slot", mahasiswa, id=k)[0]
api("daftar", mahasiswa, {"slot": slot["id"], "alasan": "DATA UJI", "kontak": "080000000000"}, expected=201)
rows = api("pendaftar", panitia, id=k)
baru = next(x for x in rows if x["alasan"] == "DATA UJI")
keputusan = {"id": k, "mahasiswa": baru["mahasiswa"], "status": "Diterima"}
api("putus", mahasiswa, keputusan, expected=403)
api("putus", panitia, keputusan)
assert api("saya", mahasiswa)[0]["status"] == "Diterima"
pending = next(x for x in rows if x["nama"] == "Alya (Demo)")
tolak = {**keputusan, "mahasiswa": pending["mahasiswa"], "status": "Ditolak"}
api("putus", panitia, tolak)
api("putus", panitia, tolak, expected=409)
api("isi_demo", panitia, {})
assert api("slot", mahasiswa, id=k)[0]["sisa"] == slot["sisa"]
assert next(x for x in api("pendaftar", panitia, id=k) if x["mahasiswa"] == pending["mahasiswa"])["status"] == "Ditolak"
print("Lulus: data tiga status, isolasi pemilik, penerimaan, penolakan, kuota, dan keputusan tetap tersimpan.")
