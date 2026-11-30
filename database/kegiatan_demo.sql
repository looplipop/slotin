-- Data tambahan opsional untuk demonstrasi empat kategori. Kuota lama dipertahankan.
START TRANSACTION;
INSERT INTO postingan(pembuat,judul,jenis,lokasi,deskripsi,tenggat,pelaksanaan)
SELECT u.id,d.judul,d.jenis,d.lokasi,d.deskripsi,CURDATE()+INTERVAL 25 DAY,CURDATE()+INTERVAL 32 DAY
FROM users u CROSS JOIN (
 SELECT 'Panitia Seminar Cyber Security' AS judul,'Kepanitiaan' AS jenis,'Aula Gedung Teknik' AS lokasi,'DATA UJI. Bantu panitia menyiapkan seminar keamanan siber.' AS deskripsi
 UNION ALL SELECT 'KKN Tematik Desa Digital','KKN','Balai desa','DATA UJI. Dampingi warga dalam kegiatan literasi digital.'
 UNION ALL SELECT 'Kuesioner Perilaku Belajar','Kuesioner','Daring','DATA UJI. Berpartisipasilah sebagai responden penelitian kampus.'
) d WHERE u.email='panitia@example.invalid'
 AND NOT EXISTS (SELECT 1 FROM postingan p WHERE p.pembuat=u.id AND p.judul=d.judul);
INSERT INTO slot_postingan(kegiatan,nama,kuota,sisa)
SELECT p.id,d.nama,d.kuota,d.sisa FROM postingan p JOIN users u ON u.id=p.pembuat
JOIN (
 SELECT 'Panitia Seminar Cyber Security' AS judul,'Acara' AS nama,5 AS kuota,5 AS sisa
 UNION ALL SELECT 'Panitia Seminar Cyber Security','Dokumentasi',3,3
 UNION ALL SELECT 'Panitia Seminar Cyber Security','Konsumsi',4,0
 UNION ALL SELECT 'KKN Tematik Desa Digital','Pendamping',14,14
 UNION ALL SELECT 'Kuesioner Perilaku Belajar','Responden',50,50
) d ON d.judul=p.judul WHERE u.email='panitia@example.invalid'
 AND NOT EXISTS (SELECT 1 FROM slot_postingan s WHERE s.kegiatan=p.id AND s.nama=d.nama);
COMMIT;
