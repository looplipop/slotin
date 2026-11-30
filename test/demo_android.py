"""Dokumentasikan aplikasi debug pada satu emulator uji dengan ADB."""
import os, subprocess, time, re, xml.etree.ElementTree as ET
from io import BytesIO
from PIL import Image
from pathlib import Path
from uuid import uuid4
OUT=Path(__file__).resolve().parents[1]/"docs/screenshots"
OUT.mkdir(exist_ok=True)
def adb(*args):
    return subprocess.check_output(["adb",*args],timeout=20)
def shot(name):
    print(f"{time.monotonic():.2f} {name}",flush=True)
    (OUT/(name+".png")).write_bytes(adb("exec-out","screencap","-p"))
    time.sleep(float(os.environ.get("SLOTIN_DEMO_PAUSE","0")) if name not in {"01-splash","08-terkirim"} else 0)
def nodes():
    adb("shell","uiautomator","dump","/sdcard/window.xml")
    return ET.fromstring(adb("shell","cat","/sdcard/window.xml")).findall(".//node")
def tap(node):
    x,y,r,b=map(int,re.findall(r"\d+",node.get("bounds")))
    adb("shell","input","tap",str((x+r)//2),str((y+b)//2))
def click(label):
    for _ in range(4):
        for n in reversed(nodes()):
            if any(label in value.splitlines() for value in (n.get("text",""), n.get("content-desc",""))):
                tap(n);time.sleep(.5);return
    raise RuntimeError("Elemen tidak ditemukan: "+label)
def fields(values):
    for i,v in enumerate(values):
        items=[n for n in nodes() if n.get("class")=="android.widget.EditText"]
        tap(items[i])
        adb("shell","input","text",v)
        adb("shell","input","keyevent","4")
        time.sleep(.3)
def capture_splash():
    # Tunggu sampai Flutter menggambar warna latar splash setelah layar native.
    for _ in range(16):
        png=adb("exec-out","screencap","-p")
        with Image.open(BytesIO(png)) as im:
            rgb=im.getpixel((im.width//4,im.height//3))[:3]
        if sum(abs(a-b) for a,b in zip(rgb,(15,118,110))) < 24:
            (OUT/"01-splash.png").write_bytes(png)
            return
        time.sleep(.1)
    raise RuntimeError("Splash Flutter belum tertangkap")
def main():
    adb("shell","am","force-stop","id.slotin.kampus")
    adb("shell","am","start","-n","id.slotin.kampus/com.example.slotin.MainActivity")
    capture_splash()
    time.sleep(4)
    shot("02-login");click("Masuk");shot("03-validasi")
    click("Belum punya akun? Daftar");shot("04-registrasi")
    n=str(uuid4().int)[:12];mail="uji"+n+"@example.invalid";pw=uuid4().hex
    fields(["DATA%sUJI",n,mail,pw,pw]);click("Registrasi");time.sleep(1)
    fields([mail,pw]);click("Masuk");time.sleep(2);shot("05-beranda")
    click("Tim desain antarmuka");shot("06-detail");click("Daftar");shot("07-form")
    fields(["DATA%sUJI","080000000000"]);click("Kirim pendaftaran");time.sleep(.5);shot("08-terkirim")
    time.sleep(4)
    require("Menunggu")
    shot("09-kegiatan-saya")
    click("Profil");shot("10-profil");click("Edit profil");shot("11-edit-profil")
    for i,v in [(1,"080000000000"),(2,"Informatika")]:
        items=[n for n in nodes() if n.get("class")=="android.widget.EditText"]
        tap(items[i]);adb("shell","input","text",v);adb("shell","input","keyevent","4")
    click("Simpan");require("Informatika");shot("12-profil-tersimpan")
    click("Notifikasi");require("Belum ada notifikasi");shot("13-notifikasi")
    click("Beranda")
def require(fragment):
    for _ in range(3):
        if any(fragment in (n.get("content-desc","")+n.get("text","")) for n in nodes()):
            return
    raise RuntimeError("Tampilan tidak memuat "+fragment)
if __name__=="__main__":main()
