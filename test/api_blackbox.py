"""Jalankan pada basis data uji baru yang diisi schema.sql."""
import os
import requests
from concurrent.futures import ThreadPoolExecutor
from uuid import uuid4
from threading import Barrier
URL=os.environ.get("SLOTIN_TEST_URL","http://127.0.0.1:8793/index.php")
def call(route, body=None, token=None):
    headers={"Authorization":"Bearer "+token} if token else {}
    return requests.request("POST" if body is not None else "GET",URL,params={"r":route},json=body,headers=headers,timeout=10)
def check(label,condition):
    assert condition,label
    print("Pass |",label)
tokens=[]
for i in range(2):
    n=str(uuid4().int)[:18]
    account=dict(nama="DATA UJI",nim=n,email=n+"@example.invalid",sandi=uuid4().hex)
    check("Registrasi "+str(i+1),call("register",account).status_code==201)
    check("Login salah",call("login",{**account,"sandi":"salah"}).status_code==401)
    response=call("login",account)
    check("Login benar",response.status_code==200)
    tokens.append(response.json()["token"])
a,b=tokens
check("Daftar kegiatan",len(call("kegiatan",token=a).json())==2)
check("Detail slot",requests.get(URL,params={"r":"slot","id":1},headers={"Authorization":"Bearer "+a},timeout=5).json()[0]["nama"]=="Acara")
check("Profil",call("profil",dict(nama="DATA UJI Edit",kontak="080000000000",prodi="Informatika"),a).ok and call("profil",token=a).json()["prodi"]=="Informatika")
data=dict(slot=1,kontak="080000000000",alasan="DATA UJI")
check("Alasan kosong",call("daftar",{**data,"alasan":""},a).status_code==422)
check("Nomor salah",call("daftar",{**data,"kontak":"xxx"},a).status_code==422)
check("Slot penuh",call("daftar",{**data,"slot":2},a).status_code==409)
gate=Barrier(2)
def submit(t):
    gate.wait()
    return call("daftar",data,t).status_code
with ThreadPoolExecutor(2) as pool:
    codes=list(pool.map(submit,tokens))
check("Dua permintaan slot terakhir "+str(codes),sorted(codes)==[201,409])
check("Daftar kedua kegiatan",call("daftar",{**data,"slot":3},a).status_code==201)
check("Duplikat ketika kuota masih ada",call("daftar",{**data,"slot":3},a).status_code==409)
check("Kegiatan Saya hanya milik akun",len(call("saya",token=a).json())==1+(codes[0]==201) and len(call("saya",token=b).json())==(codes[1]==201))
