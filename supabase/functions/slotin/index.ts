// API HTTPS untuk demo. Hak akses tabel privat hanya ada pada fungsi database.
function reply(status: number, data: unknown) {
  return Response.json(data, {status, headers: {"Cache-Control": "no-store"}});
}

Deno.serve(async (req: Request) => {
  const url = new URL(req.url);
  let route = url.searchParams.get("r") ?? "";
  const get = ["profil", "saya", "slot", "kegiatan", "pendaftar"];
  const post = ["profil", "daftar", "register", "login", "keluar", "buat", "putus", "isi_demo"];
  if (!(req.method === "GET" && get.includes(route)) &&
      !(req.method === "POST" && post.includes(route))) {
    return reply(404, {error: "Rute tidak tersedia."});
  }
  const session = req.headers.get("Authorization")?.match(/^Bearer ([0-9a-f]{64})$/)?.[1] ?? "";
  if (route !== "register" && route !== "login" && !session) {
    return reply(401, {error: "Silakan masuk."});
  }
  let input: Record<string, unknown> = {id: url.searchParams.get("id")};
  if (req.method === "POST") {
    const reader = req.body?.getReader();
    if (!reader) return reply(422, {error: "Formulir kosong."});
    const decoder = new TextDecoder();
    let text = "", size = 0;
    try {
      while (true) {
        const chunk = await reader.read();
        if (chunk.done) break;
        size += chunk.value.length;
        if (size > 8192) { await reader.cancel(); return reply(413, {error: "Formulir terlalu panjang."}); }
        text += decoder.decode(chunk.value, {stream: true});
      }
      input = JSON.parse(text + decoder.decode());
      if (!input || typeof input !== "object" || Array.isArray(input) ||
          Object.values(input).some(v => typeof v !== "string" && typeof v !== "number")) {
        throw Error();
      }
    } catch { return reply(422, {error: "Periksa isi formulir."}); }
    if (route === "profil") route = "simpan_profil";
  }
  try {
    const key = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
    const rpc = route === "isi_demo" ? "slotin_isi_demo" : ["buat", "pendaftar", "putus"].includes(route) ? "slotin_penyelenggara" : "slotin_demo";
    const result = await fetch(Deno.env.get("SUPABASE_URL") + "/rest/v1/rpc/" + rpc, {
      method: "POST", headers: {apikey: key, Authorization: "Bearer " + key, "Content-Type": "application/json"},
      body: JSON.stringify({r: route, p: input, session_token: session}),
    });
    if (result.ok) {
      const [status, data] = await result.json();
      return reply(status, data);
    }
  } catch { /* Pesan pengguna tidak memuat detail server. */ }
  return reply(503, {error: "Layanan sedang tidak tersedia. Coba lagi."});
});
