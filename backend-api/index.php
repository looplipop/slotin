<?php
declare(strict_types=1);
header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store');
function reply(int $status, mixed $data): never {
    http_response_code($status);
    echo json_encode($data, JSON_UNESCAPED_UNICODE);
    exit;
}
function query(string $sql, array $args=[]): PDOStatement {
    global $db;
    $q=$db->prepare($sql);
    $q->execute($args);
    return $q;
}
function field(string $key,int $max): string {
    global $input;
    $v=$input[$key]??null;
    if (!is_string($v) || trim($v)==='' || strlen($v)>$max) reply(422,['error'=>"Periksa kolom $key."]);
    return $key === 'sandi' ? $v : trim($v);
}
try {
    $db=new PDO(getenv('SLOTIN_DSN'),getenv('SLOTIN_USER'),getenv('SLOTIN_PASSWORD') ?: null,[PDO::ATTR_ERRMODE=>PDO::ERRMODE_EXCEPTION,PDO::ATTR_EMULATE_PREPARES=>false]);
    $route=$_GET['r']??'';
    $post=$_SERVER['REQUEST_METHOD']==='POST';
    if (!in_array($_SERVER['REQUEST_METHOD'], ['GET', 'POST'], true)) {
        reply(405, ['error' => 'Metode permintaan tidak tersedia.']);
    }
    $input = $post ? json_decode(file_get_contents('php://input'), true) : [];
    if (!is_array($input)) {
        reply(422, ['error' => 'Isi permintaan harus berupa objek JSON.']);
    }
    if ($route==='register' && $post) {
        $name=field('nama',80); $nim=field('nim',24); $email=field('email',160); $pw=field('sandi',72);
        if (!ctype_digit($nim)||!filter_var($email,FILTER_VALIDATE_EMAIL)||strlen($pw)<8) reply(422,['error'=>'Periksa NIM, email dan sandi minimal 8 karakter.']);
        query('INSERT INTO users(nama,nim,email,sandi) VALUES(?,?,?,?)',[$name,$nim,$email,password_hash($pw,PASSWORD_DEFAULT)]);
        reply(201,['ok'=>true]);
    }
    if ($route==='login' && $post) {
        $u=query('SELECT id,sandi FROM users WHERE email=?',[field('email',160)])->fetch(PDO::FETCH_ASSOC);
        $pw=field('sandi',72);
        if (!$u||!password_verify($pw,$u['sandi'])) reply(401,['error'=>'Email atau kata sandi salah.']);
        $token=bin2hex(random_bytes(32));
        query('UPDATE users SET token=?,expires=DATE_ADD(NOW(),INTERVAL 8 HOUR) WHERE id=?',[hash('sha256',$token),$u['id']]);
        reply(200,['token'=>$token]);
    }
    $auth=$_SERVER['HTTP_AUTHORIZATION']??'';
    if (!preg_match('/^Bearer ([0-9a-f]{64})$/D',$auth,$m)) reply(401,['error'=>'Silakan masuk.']);
    $user=query('SELECT id,nama,nim,email,role,kontak,prodi FROM users WHERE token=? AND expires>NOW()',[hash('sha256',$m[1])])->fetch(PDO::FETCH_ASSOC);
    if (!$user) reply(401,['error'=>'Sesi berakhir.']);
    $id=$user['id'];
    if ($route === 'keluar' && $post) {
        query('UPDATE users SET token=NULL, expires=NULL WHERE id=? AND token=?', [$id, hash('sha256', $m[1])]);
        reply(200, ['ok' => true]);
    }
    if ($route==='profil') {
        if ($post) {
            $contact=field('kontak',20);
            if (!preg_match('/^\+?[0-9]{8,15}$/D',$contact)) reply(422,['error'=>'Nomor kontak tidak valid.']);
            query('UPDATE users SET nama=?,kontak=?,prodi=? WHERE id=?',[field('nama',80),$contact,field('prodi',80),$id]);
            reply(200,['ok'=>true]);
        }
        reply(200,$user);
    }
    if ($route === 'isi_demo' && $post) require __DIR__.'/data_demo.php';
    require __DIR__.'/penyelenggara.php';
    if ($route==='kegiatan' && !$post) reply(200,query('SELECT p.*,u.nama AS penyelenggara,p.pembuat=? AS milik_saya, COALESCE((SELECT SUM(s.sisa) FROM slot_postingan s WHERE s.kegiatan=p.id),0) AS total_sisa, COALESCE((SELECT SUM(s.kuota) FROM slot_postingan s WHERE s.kegiatan=p.id),0) AS total_kuota FROM postingan p JOIN users u ON u.id=p.pembuat WHERE tenggat>=CURDATE() OR p.pembuat=? ORDER BY tenggat',[$id,$id])->fetchAll(PDO::FETCH_ASSOC));
    if ($route==='slot' && !$post) reply(200,query('SELECT * FROM slot_postingan WHERE kegiatan=?',[$_GET['id']??0])->fetchAll(PDO::FETCH_ASSOC));
    if ($route==='saya' && !$post) reply(200,query('SELECT p.judul,p.jenis,u.nama AS penyelenggara,s.nama,d.status,DATE(d.dibuat) AS dibuat FROM pendaftaran d JOIN postingan p ON p.id=d.kegiatan JOIN users u ON u.id=p.pembuat JOIN slot_postingan s ON s.id=d.slot WHERE mahasiswa=? ORDER BY d.id DESC',[$id])->fetchAll(PDO::FETCH_ASSOC));
    if ($route==='daftar' && $post) {
        $reason=field('alasan',500); $contact=field('kontak',20);
        if (!preg_match('/^\+?[0-9]{8,15}$/D',$contact)) reply(422,['error'=>'Nomor kontak tidak valid.']);
        $slotId = filter_var($input['slot'] ?? null, FILTER_VALIDATE_INT, [
            'options' => ['min_range' => 1],
        ]);
        if ($slotId === false) {
            reply(422, ['error' => 'Pilih slot yang tersedia.']);
        }
        $db->beginTransaction();
        $slot=query('SELECT s.id,s.kegiatan,s.sisa FROM slot_postingan s JOIN postingan p ON s.kegiatan=p.id WHERE s.id=? AND p.pembuat<>? AND p.tenggat>=CURDATE() FOR UPDATE',[$slotId,$id])->fetch(PDO::FETCH_ASSOC);
        if (!$slot||$slot['sisa']<1) { $db->rollBack(); reply(409,['error'=>'Slot penuh atau kegiatan tidak tersedia.']); }
        query('INSERT INTO pendaftaran(mahasiswa,kegiatan,slot,alasan,kontak) VALUES(?,?,?,?,?)',[$id,$slot['kegiatan'],$slot['id'],$reason,$contact]);
        query('UPDATE slot_postingan SET sisa=sisa-1 WHERE id=?',[$slot['id']]);
        $db->commit();
        reply(201,['status'=>'Menunggu']);
    }
    reply(404,['error'=>'Rute tidak tersedia.']);
} catch (Throwable $e) {
    if (isset($db)&&$db->inTransaction()) $db->rollBack();
    if ($e instanceof PDOException && ($e->errorInfo[1]??0)===1062) reply(409,['error'=>'Data sudah terdaftar.']);
    reply(503,['error'=>'Layanan belum tersedia.']);
}
