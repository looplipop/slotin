begin;
alter table slotin.kegiatan add column pelaksanaan date, add column pembuat int references slotin.users;
update slotin.kegiatan set pelaksanaan=tenggat+7 where penyelenggara='Panitia demo Slotin';
with baru as (
  insert into slotin.kegiatan(judul,jenis,lokasi,penyelenggara,deskripsi,tenggat,pelaksanaan) values
  ('Panitia Seminar Cyber Security','Kepanitiaan','Aula Gedung Teknik','HIMA Teknik Informatika','Kegiatan demo. Bantu menyiapkan seminar keamanan siber di kampus.',current_date+20,current_date+28),
  ('KKN Tematik Desa Digital','KKN','Balai desa','LPPM','Kegiatan demo pendampingan literasi digital masyarakat.',current_date+25,current_date+34),
  ('Kuesioner Perilaku Belajar','Kuesioner','Daring','Tim riset kampus','Kegiatan demo untuk mahasiswa yang bersedia menjadi responden penelitian.',current_date+28,current_date+32)
  returning id,jenis)
insert into slotin.slot(kegiatan,nama,kuota,sisa) select b.id,v.nama,v.kuota,v.sisa from baru b join (values
 ('Kepanitiaan','Acara',5,5),('Kepanitiaan','Dokumentasi',3,3),('Kepanitiaan','Konsumsi',4,0),
 ('KKN','Pendamping',14,14),('Kuesioner','Responden',50,50)) as v(jenis,nama,kuota,sisa) on v.jenis=b.jenis;
create or replace function public.slotin_demo(r text, p jsonb, session_token text)
returns jsonb language plpgsql security definer set search_path='' as $$
declare
 u slotin.users%rowtype; s slotin.slot%rowtype; data jsonb; secret text;
 email text := lower(trim(p->>'email')); pw text := p->>'sandi';
 nama text := trim(p->>'nama'); nim text := trim(p->>'nim');
 kontak text := trim(p->>'kontak'); alasan text := trim(p->>'alasan'); prodi text := trim(p->>'prodi');
 attempts int; http_status int := 200;
begin
 if r in ('login','register') then
   insert into slotin.batas as b values(r,date_trunc('minute', now()),1)
   on conflict(aksi) do update set mulai=excluded.mulai,
     jumlah=case when b.mulai=excluded.mulai then least(b.jumlah+1,121) else 1 end
   returning jumlah into attempts;
   if attempts > (case when r='register' then 30 else 120 end) then
     return jsonb_build_array(429,jsonb_build_object('error','Terlalu banyak percobaan. Coba lagi dalam satu menit.'));
   end if;
   if email is null or length(email)>160 or email !~ '^[^@[:space:]]+@[^@[:space:]]+[.][^@[:space:]]+$'
     or pw is null or octet_length(pw) not between 8 and 72 then
     return '[422,{"error":"Periksa email dan kata sandi (8–72 bita)."}]';
   end if;
   if r='register' then
     if coalesce(length(nama),0) not between 1 and 80 or coalesce(nim,'') !~ '^[0-9]{1,24}$' then
       return '[422,{"error":"Periksa nama dan NIM."}]';
     end if;
     insert into slotin.users(nama,nim,email,sandi) values(nama,nim,email,extensions.crypt(pw,extensions.gen_salt('bf',10)));
     return '[201,{"ok":true}]';
   end if;
   select * into u from slotin.users a where a.email=lower(trim(p->>'email'));
   if u.id is null or u.sandi<>extensions.crypt(pw,u.sandi) then
     return '[401,{"error":"Email atau kata sandi salah."}]';
   end if;
   secret:=encode(extensions.gen_random_bytes(32),'hex');
   update slotin.users set token=extensions.digest(secret,'sha256'), expires=now()+interval '8 hours' where id=u.id;
   return jsonb_build_array(200,jsonb_build_object('token',secret));
 end if;
 select * into u from slotin.users a where a.token=extensions.digest(session_token,'sha256') and a.expires>now();
 if u.id is null then return '[401,{"error":"Silakan masuk kembali."}]'; end if;
 case r
 when 'profil' then
   data:=jsonb_build_object('nama',u.nama,'nim',u.nim,'email',u.email,'kontak',u.kontak,'prodi',u.prodi);
 when 'simpan_profil' then
   if coalesce(length(nama),0) not between 1 and 80 or coalesce(length(prodi),0) not between 1 and 80 or coalesce(kontak,'') !~ '^[+]?[0-9]{8,15}$' then
     return '[422,{"error":"Periksa nama, program studi, dan nomor kontak."}]';
   end if;
   update slotin.users set nama=trim(p->>'nama'),prodi=trim(p->>'prodi'),kontak=trim(p->>'kontak') where id=u.id;
   data:='{"ok":true}';
 when 'keluar' then
   update slotin.users set token=null,expires=null where id=u.id and token=extensions.digest(session_token,'sha256');
   data:='{"ok":true}';
 when 'kegiatan' then
   select coalesce(jsonb_agg(to_jsonb(k) - 'pembuat' || jsonb_build_object(
     'milik_saya', coalesce(k.pembuat=u.id,false),
     'total_kuota', (select coalesce(sum(t.kuota),0) from slotin.slot t where t.kegiatan=k.id),
     'total_sisa', (select coalesce(sum(t.sisa),0) from slotin.slot t where t.kegiatan=k.id)
   ) order by k.tenggat,k.id),'[]') into data from slotin.kegiatan k where k.tenggat>=current_date or k.pembuat=u.id;
 when 'slot' then
   select coalesce(jsonb_agg(to_jsonb(t) order by t.id),'[]') into data from slotin.slot t where t.kegiatan=(p->>'id')::int;
 when 'saya' then
   select coalesce(jsonb_agg(jsonb_build_object('judul',k.judul,'nama',t.nama,'status',d.status,'jenis',k.jenis,'penyelenggara',k.penyelenggara,'dibuat',d.dibuat::date) order by d.dibuat desc),'[]') into data
   from slotin.daftar d join slotin.kegiatan k on k.id=d.kegiatan join slotin.slot t on t.id=d.slot where d.mahasiswa=u.id;
 when 'daftar' then
   if coalesce(length(alasan),0) not between 1 and 500 or coalesce(kontak,'') !~ '^[+]?[0-9]{8,15}$' then
     return '[422,{"error":"Periksa alasan dan nomor kontak."}]';
   end if;
   select t.* into s from slotin.slot t join slotin.kegiatan k on k.id=t.kegiatan where t.id=(p->>'slot')::int and k.tenggat>=current_date and k.pembuat is distinct from u.id for update of t;
   if s.id is null or s.sisa=0 then return '[409,{"error":"Slot sudah penuh atau ditutup."}]'; end if;
   insert into slotin.daftar(mahasiswa,kegiatan,slot,alasan,kontak) values(u.id,s.kegiatan,s.id,alasan,kontak);
   update slotin.slot set sisa=sisa-1 where id=s.id;
   http_status:=201;data:='{"status":"Menunggu"}';
 else return '[404,{"error":"Rute tidak ditemukan."}]';
 end case;
 return jsonb_build_array(http_status,data);
exception when unique_violation then return '[409,{"error":"Data sudah terdaftar."}]';
when invalid_text_representation or numeric_value_out_of_range then return '[422,{"error":"Pilihan tidak valid."}]';
end $$;
commit;
