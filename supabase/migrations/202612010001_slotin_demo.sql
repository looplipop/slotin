begin;
create extension if not exists pgcrypto with schema extensions;
create schema slotin;
revoke all on schema slotin from public, anon, authenticated;
create table slotin.users (
 id integer generated always as identity primary key, nama text not null,
 nim text not null unique, email text not null unique, sandi text not null,
 kontak text not null default '', prodi text not null default '',
 token bytea unique, expires timestamptz
);
create table slotin.kegiatan (
 id integer generated always as identity primary key, judul text not null,
 jenis text not null, lokasi text not null, penyelenggara text not null,
 deskripsi text not null, tenggat date not null
);
create table slotin.slot (
 id integer generated always as identity primary key, kegiatan integer references slotin.kegiatan not null,
 nama text not null, kuota int not null check(kuota>0), sisa int not null check(sisa between 0 and kuota)
);
create table slotin.daftar (
 mahasiswa int not null references slotin.users, kegiatan int not null references slotin.kegiatan,
 slot int not null references slotin.slot, alasan text not null, kontak text not null,
 status text not null default 'Menunggu', dibuat timestamptz not null default now(), primary key(mahasiswa,kegiatan)
);
-- Satu penghitung per aksi membatasi beban percobaan autentikasi pada demo publik.
create table slotin.batas (aksi text primary key, mulai timestamptz not null, jumlah int not null);
insert into slotin.kegiatan(judul,jenis,lokasi,penyelenggara,deskripsi,tenggat) values
('Tim desain antarmuka','Tim lomba','Studio desain','Panitia demo Slotin','Kegiatan simulasi. Pilih peran untuk menyusun prototipe aplikasi kampus.',current_date+90),
('Seminar desain kampus','Kepanitiaan','Aula kampus','Panitia demo Slotin','Kegiatan simulasi. Bergabunglah dengan divisi acara atau dokumentasi.',current_date+120);
insert into slotin.slot(kegiatan,nama,kuota,sisa) values(1,'Desainer',60,60),(2,'Acara',40,40),(2,'Dokumentasi',20,20);

create function public.slotin_demo(r text, p jsonb, session_token text)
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
   select coalesce(jsonb_agg(to_jsonb(k) order by k.tenggat,k.id),'[]') into data from slotin.kegiatan k where k.tenggat>=current_date;
 when 'slot' then
   select coalesce(jsonb_agg(to_jsonb(t) order by t.id),'[]') into data from slotin.slot t where t.kegiatan=(p->>'id')::int;
 when 'saya' then
   select coalesce(jsonb_agg(jsonb_build_object('judul',k.judul,'nama',t.nama,'status',d.status) order by d.dibuat desc),'[]') into data
   from slotin.daftar d join slotin.kegiatan k on k.id=d.kegiatan join slotin.slot t on t.id=d.slot where d.mahasiswa=u.id;
 when 'daftar' then
   if coalesce(length(alasan),0) not between 1 and 500 or coalesce(kontak,'') !~ '^[+]?[0-9]{8,15}$' then
     return '[422,{"error":"Periksa alasan dan nomor kontak."}]';
   end if;
   select t.* into s from slotin.slot t join slotin.kegiatan k on k.id=t.kegiatan where t.id=(p->>'slot')::int and k.tenggat>=current_date for update of t;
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
revoke all on function public.slotin_demo(text,jsonb,text) from public, anon, authenticated;
grant execute on function public.slotin_demo(text,jsonb,text) to service_role;
commit;
