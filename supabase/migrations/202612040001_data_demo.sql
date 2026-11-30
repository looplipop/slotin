begin;
alter table slotin.users add column demo_diisi boolean not null default false;
create function public.slotin_isi_demo(r text,p jsonb,session_token text)
returns jsonb language plpgsql security definer set search_path='' as $$
declare
 u slotin.users%rowtype; k int; s int; pemilik int; peserta int;
 penyelenggara boolean;
 judul text; i int;
 nama text[] := array['Alya','Bagas','Citra','Dimas'];
 status text[] := array['Menunggu','Diterima','Ditolak','Menunggu'];
 divisi text[] := array['Acara','Dokumentasi','Publikasi','Perlengkapan'];
 topik text[] := array['Lokakarya desain','Festival kampus','Diskusi riset'];
 alasan text[] := array['Saya ingin membantu menyusun acara.','Saya tertarik mendokumentasikan kegiatan.','Saya ingin membantu tim publikasi.','Saya siap menyiapkan perlengkapan.'];
begin
 select * into u from slotin.users where token=extensions.digest(session_token,'sha256') and expires>now() for update;
 if u.id is null then return '[401,{"error":"Silakan masuk."}]'; end if;
 if u.email !~ '^(demo|panitia)\.[0-9]{18}@example\.invalid$' then return '[403,{"error":"Khusus akun demo."}]'; end if;
 if u.demo_diisi then return '[200,{"ok":true}]'; end if;
 penyelenggara:=u.email like 'panitia.%';
 if penyelenggara then
   insert into slotin.kegiatan(pembuat,judul,jenis,lokasi,penyelenggara,deskripsi,tenggat,pelaksanaan)
   values(u.id,'Pekan Kreatif · Demo '||u.id,'Kepanitiaan','Aula kampus',u.nama,'DATA UJI. Pendaftaran panitia pekan kreatif.',current_date+7,current_date+10) returning id into k;
 end if;
 for i in 1..(case when penyelenggara then 4 else 3 end) loop
   if penyelenggara then
     insert into slotin.users(nama,nim,email,sandi) values(nama[i]||' (Demo)','u-'||u.id||'-'||i,'contoh-'||u.id||'-'||i||'@example.invalid',extensions.crypt(encode(extensions.gen_random_bytes(32),'hex'),extensions.gen_salt('bf'))) returning id into peserta;
   else
     peserta:=u.id;
     insert into slotin.kegiatan(judul,jenis,lokasi,penyelenggara,deskripsi,tenggat,pelaksanaan) values(topik[i]||' (Demo)','Kepanitiaan','Kampus','Panitia demo','DATA UJI. Riwayat kegiatan contoh.',current_date-1,current_date+3) returning id into k;
   end if;
   insert into slotin.slot(kegiatan,nama,kuota,sisa) values(k,divisi[i],3,case when status[i]='Ditolak' then 3 else 2 end) returning id into s;
   insert into slotin.daftar(mahasiswa,kegiatan,slot,alasan,kontak,status) values(peserta,k,s,alasan[i],'080000000000',status[i]);
 end loop;
 update slotin.users set demo_diisi=true where id=u.id;
 return '[200,{"ok":true}]';
end $$;
revoke all on function public.slotin_isi_demo(text,jsonb,text) from public,anon,authenticated;
grant execute on function public.slotin_isi_demo(text,jsonb,text) to service_role;
commit;
