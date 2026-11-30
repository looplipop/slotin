begin;
create function public.slotin_penyelenggara(r text,p jsonb,session_token text)
returns jsonb language plpgsql security definer set search_path='' as $$
declare
 u slotin.users%rowtype;
 kegiatan_id int;
 jumlah int;
 slot_id int;
 daftar jsonb;
 keputusan text := p->>'status';
begin
 select * into u from slotin.users where token=extensions.digest(session_token,'sha256') and expires>now();
 if u.id is null then return '[401,{"error":"Silakan masuk kembali."}]'; end if;
 if r='buat' then
   jumlah:=(p->>'kuota')::int;
   if coalesce(length(trim(p->>'judul')),0) not between 1 and 100
     or coalesce(length(trim(p->>'lokasi')),0) not between 1 and 80
     or coalesce(length(trim(p->>'divisi')),0) not between 1 and 50
     or coalesce(length(trim(p->>'deskripsi')),0) not between 1 and 500
     or coalesce(jumlah,0) not between 1 and 100 then
     return '[422,{"error":"Periksa isian kegiatan dan kuota."}]';
   end if;
   insert into slotin.kegiatan(pembuat,judul,jenis,lokasi,penyelenggara,deskripsi,tenggat)
   values(u.id,trim(p->>'judul'),'Kepanitiaan',trim(p->>'lokasi'),u.nama,trim(p->>'deskripsi'),current_date+7) returning id into kegiatan_id;
   insert into slotin.slot(kegiatan,nama,kuota,sisa) values(kegiatan_id,trim(p->>'divisi'),jumlah,jumlah);
   return jsonb_build_array(201,jsonb_build_object('id',kegiatan_id));
 end if;
 kegiatan_id:=(p->>'id')::int;
 if not exists(select 1 from slotin.kegiatan where id=kegiatan_id and pembuat=u.id) then
   return '[403,{"error":"Kegiatan ini hanya dapat dikelola penyelenggaranya."}]';
 end if;
 if r='pendaftar' then
   select coalesce(jsonb_agg(jsonb_build_object('mahasiswa',d.mahasiswa,'nama',a.nama,'divisi',s.nama,'alasan',d.alasan,'status',d.status) order by d.dibuat),'[]')
   into daftar from slotin.daftar d join slotin.users a on a.id=d.mahasiswa join slotin.slot s on s.id=d.slot where d.kegiatan=kegiatan_id;
   return jsonb_build_array(200,daftar);
 elsif r='putus' then
   if keputusan is null or keputusan not in ('Diterima','Ditolak') then return '[422,{"error":"Pilihan tidak valid."}]'; end if;
   update slotin.daftar set status=keputusan where kegiatan=kegiatan_id and mahasiswa=(p->>'mahasiswa')::int and status='Menunggu' returning slot into slot_id;
   if slot_id is null then return '[409,{"error":"Pendaftaran sudah berubah. Muat ulang daftar."}]'; end if;
   if keputusan='Ditolak' then update slotin.slot set sisa=sisa+1 where id=slot_id; end if;
   return jsonb_build_array(200,jsonb_build_object('status',keputusan));
 end if;
 return '[404,{"error":"Rute tidak tersedia."}]';
exception when invalid_text_representation or numeric_value_out_of_range then return '[422,{"error":"Periksa isian angka."}]';
end $$;
revoke all on function public.slotin_penyelenggara(text,jsonb,text) from public,anon,authenticated;
grant execute on function public.slotin_penyelenggara(text,jsonb,text) to service_role;
commit;
