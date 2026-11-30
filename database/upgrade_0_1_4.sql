-- Khusus instalasi lama. Jalankan sekali, sebelum memakai backend PHP versi 0.1.4.
ALTER TABLE postingan ADD COLUMN pelaksanaan DATE NULL;
ALTER TABLE pendaftaran ADD COLUMN dibuat TIMESTAMP NULL DEFAULT NULL;
ALTER TABLE pendaftaran ALTER COLUMN dibuat SET DEFAULT CURRENT_TIMESTAMP;
