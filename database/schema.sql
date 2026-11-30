CREATE TABLE users (
 id INT PRIMARY KEY AUTO_INCREMENT, nama VARCHAR(80) NOT NULL, nim VARCHAR(24) UNIQUE NOT NULL,
 email VARCHAR(160) UNIQUE NOT NULL, sandi VARCHAR(255) NOT NULL, role ENUM('Mahasiswa','Admin') DEFAULT 'Mahasiswa',
 kontak VARCHAR(20) DEFAULT '', prodi VARCHAR(80) DEFAULT '', demo_diisi BOOLEAN NOT NULL DEFAULT FALSE, token CHAR(64) UNIQUE, expires DATETIME
) ENGINE=InnoDB;
CREATE TABLE postingan (id INT PRIMARY KEY AUTO_INCREMENT, pembuat INT NOT NULL, judul VARCHAR(120), jenis VARCHAR(40), lokasi VARCHAR(100), deskripsi TEXT, tenggat DATE, pelaksanaan DATE, FOREIGN KEY(pembuat) REFERENCES users(id)) ENGINE=InnoDB;
CREATE TABLE slot_postingan (id INT PRIMARY KEY AUTO_INCREMENT, kegiatan INT NOT NULL, nama VARCHAR(60), kuota INT UNSIGNED NOT NULL, sisa INT UNSIGNED NOT NULL, FOREIGN KEY(kegiatan) REFERENCES postingan(id)) ENGINE=InnoDB;
CREATE TABLE pendaftaran (id INT PRIMARY KEY AUTO_INCREMENT, mahasiswa INT NOT NULL, kegiatan INT NOT NULL, slot INT NOT NULL, alasan VARCHAR(500), kontak VARCHAR(20), status VARCHAR(16) DEFAULT 'Menunggu', dibuat TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP, UNIQUE(mahasiswa,kegiatan), FOREIGN KEY(mahasiswa) REFERENCES users(id), FOREIGN KEY(kegiatan) REFERENCES postingan(id), FOREIGN KEY(slot) REFERENCES slot_postingan(id)) ENGINE=InnoDB;
INSERT INTO users(nama,nim,email,sandi) VALUES ('DATA UJI · Panitia','00000000','panitia@example.invalid','!');
INSERT INTO postingan(pembuat,judul,jenis,lokasi,deskripsi,tenggat) VALUES (1,'Seminar desain kampus','Kepanitiaan','Aula kampus','DATA UJI. Bantu panitia menyiapkan acara dan dokumentasi.',DATE_ADD(CURDATE(), INTERVAL 30 DAY)),(1,'Tim desain antarmuka','Tim Lomba','Studio desain','DATA UJI. Bergabung dalam tim desain mahasiswa.',DATE_ADD(CURDATE(), INTERVAL 14 DAY));
INSERT INTO slot_postingan(kegiatan,nama,kuota,sisa) VALUES (1,'Acara',1,1),(1,'Dokumentasi',2,0),(2,'Desainer',3,3);
