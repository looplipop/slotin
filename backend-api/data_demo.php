<?php
if (!isset($db, $user) || $route !== 'isi_demo' || !$post) return;
if (!preg_match('/^(demo|panitia)\.[0-9]{18}@example\.invalid$/D', $user['email'], $match)) {
    reply(403, ['error'=>'Khusus akun demo.']);
}
$db->beginTransaction();
if (!query('SELECT demo_diisi FROM users WHERE id=? FOR UPDATE', [$id])->fetchColumn()) {
    $panitia = $match[1] === 'panitia';
    $contoh = [
        ['Alya','Menunggu','Acara','Saya ingin membantu menyusun acara.','Lokakarya desain'],
        ['Bagas','Diterima','Dokumentasi','Saya tertarik mendokumentasikan kegiatan.','Festival kampus'],
        ['Citra','Ditolak','Publikasi','Saya ingin membantu tim publikasi.','Diskusi riset'],
        ['Dimas','Menunggu','Perlengkapan','Saya siap menyiapkan perlengkapan.',''],
    ];
    if ($panitia) {
        query("INSERT INTO postingan(pembuat,judul,jenis,lokasi,deskripsi,tenggat,pelaksanaan) VALUES(?,?,'Kepanitiaan','Aula kampus','DATA UJI. Pendaftaran panitia pekan kreatif.',CURDATE()+INTERVAL 7 DAY,CURDATE()+INTERVAL 10 DAY)",[$id,'Pekan Kreatif · Demo '.$id]);
        $kegiatan = (int)$db->lastInsertId();
    } else {
        $pemilik = query("SELECT id FROM users WHERE email='panitia@example.invalid'")->fetchColumn();
    }
    foreach ($contoh as $i=>[$nama,$status,$divisi,$alasan,$topik]) {
        if ($panitia) {
            query('INSERT INTO users(nama,nim,email,sandi) VALUES(?,?,?,?)', [$nama.' (Demo)',"u-$id-$i","contoh-$id-$i@example.invalid",'!']);
            $peserta = (int)$db->lastInsertId();
        } else {
            if ($topik === '') continue;
            $peserta = $id;
            query("INSERT INTO postingan(pembuat,judul,jenis,lokasi,deskripsi,tenggat,pelaksanaan) VALUES(?,?,'Kepanitiaan','Kampus','DATA UJI. Riwayat kegiatan contoh.',CURDATE()-INTERVAL 1 DAY,CURDATE()+INTERVAL 3 DAY)", [$pemilik,$topik.' (Demo)']);
            $kegiatan = (int)$db->lastInsertId();
        }
        query('INSERT INTO slot_postingan(kegiatan,nama,kuota,sisa) VALUES(?,?,3,?)', [$kegiatan,$divisi,$status==='Ditolak'?3:2]);
        $slot = (int)$db->lastInsertId();
        query('INSERT INTO pendaftaran(mahasiswa,kegiatan,slot,alasan,kontak,status) VALUES(?,?,?,?,?,?)', [$peserta,$kegiatan,$slot,$alasan,'080000000000',$status]);
    }
    query('UPDATE users SET demo_diisi=TRUE WHERE id=?', [$id]);
}
$db->commit();
reply(200,['ok'=>true]);
