<?php
if (!isset($route)) { http_response_code(404); exit; }
if ($route === 'buat' && $post) {
    $judul = field('judul', 100);
    $lokasi = field('lokasi', 80);
    $divisi = field('divisi', 50);
    $deskripsi = field('deskripsi', 500);
    $kuota = filter_var($input['kuota'] ?? null, FILTER_VALIDATE_INT);
    if (!$kuota || $kuota < 1 || $kuota > 100) reply(422, ['error'=>'Kuota harus 1–100.']);
    $db->beginTransaction();
    query("INSERT INTO postingan(pembuat,judul,jenis,lokasi,deskripsi,tenggat) VALUES(?,?,'Kepanitiaan',?,?,DATE_ADD(CURDATE(), INTERVAL 7 DAY))", [$id,$judul,$lokasi,$deskripsi]);
    $kegiatan = (int)$db->lastInsertId();
    query('INSERT INTO slot_postingan(kegiatan,nama,kuota,sisa) VALUES(?,?,?,?)', [$kegiatan,$divisi,$kuota,$kuota]);
    $db->commit();
    reply(201, ['id'=>$kegiatan]);
}
if (($route === 'pendaftar' && !$post) || ($route === 'putus' && $post)) {
    $kegiatan = filter_var($post ? ($input['id'] ?? null) : ($_GET['id'] ?? null), FILTER_VALIDATE_INT);
    if (!query('SELECT id FROM postingan WHERE id=? AND pembuat=?', [$kegiatan,$id])->fetchColumn())
        reply(403, ['error'=>'Kegiatan ini hanya dapat dikelola penyelenggaranya.']);
    if (!$post) {
        $rows = query('SELECT d.mahasiswa,u.nama,s.nama AS divisi,d.alasan,d.status FROM pendaftaran d JOIN users u ON u.id=d.mahasiswa JOIN slot_postingan s ON s.id=d.slot WHERE d.kegiatan=? ORDER BY d.id', [$kegiatan]);
        reply(200, $rows->fetchAll(PDO::FETCH_ASSOC));
    }
    $status = field('status', 10);
    if (!in_array($status, ['Diterima','Ditolak'], true)) reply(422, ['error'=>'Pilihan tidak valid.']);
    $mahasiswa = filter_var($input['mahasiswa'] ?? null, FILTER_VALIDATE_INT);
    $db->beginTransaction();
    $slot = query("SELECT slot FROM pendaftaran WHERE kegiatan=? AND mahasiswa=? AND status='Menunggu' FOR UPDATE", [$kegiatan,$mahasiswa])->fetchColumn();
    if (!$slot) {
        $db->rollBack();
        reply(409, ['error'=>'Pendaftaran sudah berubah. Muat ulang daftar.']);
    }
    query('UPDATE pendaftaran SET status=? WHERE kegiatan=? AND mahasiswa=?', [$status,$kegiatan,$mahasiswa]);
    if ($status === 'Ditolak') query('UPDATE slot_postingan SET sisa=sisa+1 WHERE id=?', [$slot]);
    $db->commit();
    reply(200, ['status'=>$status]);
}
