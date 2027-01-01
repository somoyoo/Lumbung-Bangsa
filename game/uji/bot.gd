extends Node
## Pemain robot: memainkan seluruh game lewat tombol yang sama dengan pemain sungguhan.
## Argumen sesudah "--": uji mulai=2 bagian=0 sampai=3 foto=5 tangkap simpan dir=/tmp/x

var arg := {}
var t := 0.0
var _bukan_bab := 0.0
var _foto := 0.0
var _rute := PackedVector3Array()
var _ulang := 0.0
var _panas := {}
var _bagian := ""
var _t_bagian := 0.0
var _tahan := {}
var maks := {}
var sudah_tangkap := {}
var tertangkap := 0
var mulai := false
var _jeda_tekan := 0.0
var _uji_simpan := false
var _diam := 0.0
var _pos := Vector3.ZERO
var _macet := 0.0
var selesai := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		var k := a.split("="); arg[k[0]] = k[1] if k.size() > 1 else "1"
	print("[uji] mulai ", arg)
	if arg.has("samping"): process_priority = 100   # sesudah kamera pemain

## "samping": lihat langkah dari samping
func _samping(s) -> void:
	var o: Orang = s.pemain.orang; var b := Vector3(cos(o.rotation.y), 0, -sin(o.rotation.y)) * (1.0 if arg.samping == "1" else -1.0); s._isi.visible = true; s._isi.light_energy = 2.0
	s.kam.global_position = o.global_position + b * 1.9 + Vector3(0, .8, 0); s.kam.look_at(o.global_position + Vector3(0, .85, 0)); s.kam.fov = 62

# ---- ukuran kehalusan gerak: jatah gerak tiap bingkai, loncatan kaki, kaki meluncur, beban skrip
var _hl := {"n": 0, "j": 0.0, "j2": 0.0, "loncat": 0, "luncur": 0.0, "nl": 0, "ms": 0.0, "nm": 0, "msmaks": 0.0}
var _hp := Vector3.ZERO
var _hkaki := {}
func _halus(s, dt: float) -> void:
	_hl.ms += Performance.get_monitor(Performance.TIME_PROCESS) * 1000; _hl.nm += 1
	var o: Orang = s.pemain.orang; var p: Vector3 = o.global_position; var d := Vector2(p.x - _hp.x, p.z - _hp.z).length(); _hp = p
	if s.film or s.pemain.velocity.length() < 1.5 or s.pemain.berlari or s.pemain.get_slide_collision_count() > 0: _hkaki = {}; return
	var v: float = d / dt; _hl.n += 1; _hl.j += v; _hl.j2 += v * v
	var rel := {}; var dunia := {}
	for k in ["lR_h", "lL_h"]: dunia[k] = o.tulang_dunia(k); rel[k] = o.to_local(dunia[k])
	if _hkaki.size():
		for k in rel:
			if absf(rel[k].z - _hkaki.rel[k].z) / dt > 7.0: _hl.loncat += 1
		var b: String = "lR_h" if rel.lR_h.y < rel.lL_h.y else "lL_h"
		_hl.luncur += Vector2(dunia[b].x - _hkaki.dunia[b].x, dunia[b].z - _hkaki.dunia[b].z).length() / dt; _hl.nl += 1
	_hkaki = {"rel": rel, "dunia": dunia}

func catat(x) -> void: print("[uji %7.1f] %s" % [t, x])

func _jari(i: int, pos: Vector2, y: bool) -> void:
	var e := InputEventScreenTouch.new(); e.index = i; e.position = pos; e.pressed = y; Input.parse_input_event(e)

func klik(a: String) -> void:
	# "sentuh": semua lewat jari di layar, seperti di Android
	if arg.has("sentuh"):
		var d := Hud._tombol_sentuh()
		if not d.has(a): catat("TOMBOL SENTUH TIDAK ADA: " + a); return
		for y in [true, false]: _jari.call_deferred(3, d[a][0], y)
		return
	for y in [true, false]: var e := InputEventAction.new(); e.action = a; e.pressed = y; (func(): Input.parse_input_event(e)).call_deferred()

func tahan(a: String, y: bool) -> void:
	if _tahan.get(a, false) == y: return
	_tahan[a] = y
	if arg.has("sentuh"):
		if a == "lari":
			_jari(2, Hud._tombol_sentuh().get("lari", [Vector2(1030, 600)])[0], y)
		else:
			_jari(0, Vector2(150, 570), y)
			if y: var g := InputEventScreenDrag.new(); g.index = 0; g.position = Vector2(150, 480); g.relative = Vector2(0, -90); Input.parse_input_event(g)
		return
	if y: Input.action_press(a)
	else: Input.action_release(a)

func lepas() -> void:
	for a in ["maju", "lari"]: tahan(a, false)

func jepret(nama: String) -> void:
	if DisplayServer.get_name() == "headless" or not arg.has("dir"): return
	get_viewport().get_texture().get_image().save_jpg("%s/%s.jpg" % [arg.dir, nama], .88)

func _process(dt: float) -> void:
	if selesai: return
	t += dt; _jeda_tekan -= dt
	var s := get_tree().current_scene
	if not mulai:
		if t < 1.5 or s == null: return
		mulai = true
		if arg.has("sentuh"): Permainan.setelan.sentuh = 1; Permainan.setelan_berubah.emit()
		if arg.has("foto"): jepret("00_menu")
		if arg.has("mulai"): Permainan.baru(); (func(): if arg.has("penuh"): Permainan.bukti.fill(true)).call(); Permainan.ke_bab(int(arg.mulai), int(arg.get("bagian", 0)))
		else: s._v.get_child(0).pressed.emit()
		return
	_statistik(s)
	if arg.has("halus") and s is BabDasar and not Permainan.berganti: _halus(s, dt)
	if arg.has("samping") and s is BabDasar and not s.film: _samping(s)
	if arg.has("foto"):
		_foto -= dt
		# gambar hanya beberapa bingkai sebelum foto supaya uji cepat (aman karena --fixed-fps, tanpa partikel GPU)
		if DisplayServer.get_name() != "headless": RenderingServer.render_loop_enabled = _foto < .14
		if _foto <= 0 and not Permainan.berganti and s:
			_foto = float(arg.foto); jepret("b%d_%d_%06.1f" % [Permainan.bab, Permainan.bagian, t])
	if Permainan.berganti or s == null: lepas(); return
	if s.name == "Menu":
		if _uji_simpan: _uji_simpan = false; catat("simpan->lanjut: bab %d bagian %d" % [Permainan._baca(Permainan.BERKAS).bab, Permainan._baca(Permainan.BERKAS).bagian]); s._v.get_child(1).pressed.emit(); return
		akhir("SELESAI sampai menu lagi. bukti %d" % Permainan.jumlah_bukti()); return
	if not s is BabDasar:
		_bukan_bab += dt
		if _bukan_bab > 70: akhir("MACET: adegan %s bukan bab" % s.name)
		return
	_bukan_bab = 0
	if arg.has("sampai") and Permainan.bab > int(arg.sampai): akhir("SELESAI bab %s, bukti %d %s" % [arg.sampai, Permainan.jumlah_bukti(), Permainan.bukti]); return
	if arg.has("henti") and Permainan.bagian >= int(arg.henti): akhir("SELESAI bagian"); return
	var b := "%d.%d" % [Permainan.bab, Permainan.bagian]
	if b != _bagian:
		_bagian = b; _t_bagian = t; _rute = PackedVector3Array(); catat("bagian %s  bukti=%d" % [b, Permainan.jumlah_bukti()])
		if arg.has("simpan") and Permainan.bagian == 1: _uji_simpan = true; Permainan.ke_menu(); return
	if t - _t_bagian > float(arg.get("batas", 420)): akhir("MACET di %s pos=%s sasaran=%s aksi=%s" % [b, s.pemain.global_position, s.sasaran, s.sasaran_aksi]); return
	if arg.has("cepat") and Hud.L.teks.text != "" and s.film: Hud.lewati = true
	if s.sasaran_aksi.begins_with("tekan:"):
		lepas()
		if _jeda_tekan <= 0: _jeda_tekan = .7; klik(s.sasaran_aksi.substr(6))
		return
	if Hud.L.foto.visible or Hud.L.benda.visible: lepas(); return
	if Hud.L.pilih.visible: lepas(); Hud._pilihan_hasil = int(arg.get("pilih", 0)); return
	if s.film or not s.pemain.kendali: lepas(); return
	_main(s, dt)

func _main(s: BabDasar, dt: float) -> void:
	var p: Vector3 = s.pemain.global_position
	var musuh: Penjaga = null; var jm := 1e9; var dikejar := false
	for g in s.penjaga:
		if g.aktif():
			var d := g.global_position.distance_to(p)
			if d < jm: jm = d; musuh = g
			if g.keadaan == Penjaga.KEJAR: dikejar = true
	# sengaja tertangkap sekali per bab
	if arg.has("tangkap") and musuh and not sudah_tangkap.has(Permainan.bab) and not s.get("tanpa_tangkap"):
		# hanya kalau penjaganya memang bisa dicapai (bukan di balik pagar)
		var r := s._kisi.get_point_path(s._sel(p), s._sel(musuh.global_position), true) if s._kisi else PackedVector2Array()
		if r.size() and r[-1].distance_to(Vector2(musuh.global_position.x, musuh.global_position.z)) < 2.5: _ke(s, musuh.global_position, true, dt, false); return
	var tuju = s.sasaran; var aksi := s.sasaran_aksi
	if not dikejar and not s.uji_lari:
		for i in s.interaksi:
			if is_instance_valid(i) and i.nyala and i.no_bukti > 0 and not Permainan.bukti[i.no_bukti - 1]: tuju = i.global_position; aksi = "E"
	if arg.has("pintu") and s.jalan_keluar.size(): tuju = s.jalan_keluar[int(arg.pintu) % s.jalan_keluar.size()].p
	if arg.has("ke"): var q: PackedStringArray = arg.ke.split(","); tuju = Vector3(float(q[0]), 0, float(q[1])); aksi = ""   # sengaja keluyuran
	if s.teman and s.teman.global_position.distance_to(p) > 2.9: tuju = s.teman.global_position; aksi = ""
	if tuju == null: lepas(); return
	var i := s.terdekat()
	if aksi != "" and i and i.global_position.distance_to(tuju) < .3:
		lepas()
		if _jeda_tekan <= 0: _jeda_tekan = .6; klik("pakai" if aksi == "E" else "kilat")
		return
	if dikejar and musuh and jm < 5.5 and Permainan.kilat > 0 and musuh.keadaan == Penjaga.KEJAR and not musuh.kebal_kilat and _jeda_tekan <= 0:
		s.pemain.yaw = atan2(musuh.global_position.x - p.x, musuh.global_position.z - p.z); _jeda_tekan = 1.0; klik("kilat"); return
	_ke(s, tuju, s.uji_lari or (dikejar and not s.warga_peka), dt, not s.uji_lari and not dikejar)

func _ke(s: BabDasar, tuju: Vector3, lari: bool, dt: float, hati: bool) -> void:
	var p: Vector3 = s.pemain.global_position
	_ulang -= dt
	if _ulang <= 0 or _rute.is_empty():
		_ulang = .35
		if hati: _panaskan(s)
		elif _panas.size(): _dingin(s)
		_rute = PackedVector3Array()
		if s._kisi:
			for q in s._kisi.get_point_path(s._sel(p), s._sel(tuju), true): _rute.append(Vector3(q.x, 0, q.y))
		else: _rute.append(tuju)
	while _rute.size() > 1 and Vector2(_rute[0].x - p.x, _rute[0].z - p.z).length() < .45: _rute.remove_at(0)
	if _rute.is_empty(): lepas(); return
	var q := _rute[0] if _rute.size() > 1 else tuju
	if hati and s._kisi:
		var sini := _panas.has(s._sel(p)); var nanti := false
		for k in mini(4, _rute.size()): nanti = nanti or _panas.has(s._sel(_rute[k]))
		if nanti and not sini and _diam < 25: _diam += dt; lepas(); return
	_diam = maxf(0, _diam - dt * .3)
	s.pemain.yaw = atan2(q.x - p.x, q.z - p.z); s.pemain.pitch = -.06
	tahan("maju", true); tahan("lari", lari or arg.has("lari"))
	_macet = _macet + dt if p.distance_to(_pos) < .02 else 0.0
	if _macet > .8: s.pemain.yaw += randf_range(-1.6, 1.6)
	if _macet > 1.3: _macet = 0
	_pos = p

func _dingin(s: BabDasar) -> void:
	for c in _panas:
		if s._kisi.is_in_boundsv(c): s._kisi.set_point_weight_scale(c, 1.0)
	_panas = {}

func _panaskan(s: BabDasar) -> void:
	if s._kisi == null: return
	_dingin(s)
	for g in s.penjaga:
		if not g.aktif() or g.buta: continue
		var r := g.jarak_lihat + 1.0; var c: Vector2 = s._kisi.cell_size
		for x in range(-ceili(r / c.x), ceili(r / c.x) + 1): for y in range(-ceili(r / c.y), ceili(r / c.y) + 1):
			var v := Vector3(x * c.x, 0, y * c.y); var d := v.length()
			if d > r: continue
			if d > 2.2 and absf(wrapf(atan2(v.x, v.z) - g.rotation.y, -PI, PI)) > g.kerucut + .25: continue
			var k := Vector2i(((Vector2(g.global_position.x + v.x, g.global_position.z + v.z) - s._kisi.offset) / c).round())
			if s._kisi.is_in_boundsv(k) and not _panas.has(k) and s.garis_bebas(g.global_position + Vector3(0, 1.6, 0), g.global_position + v + Vector3(0, 1.2, 0)): _panas[k] = 1; s._kisi.set_point_weight_scale(k, 14.0)

func _statistik(s) -> void:
	if Permainan.jumlah_tertangkap > tertangkap:
		tertangkap = Permainan.jumlah_tertangkap; sudah_tangkap[Permainan.bab] = 1; catat("TERTANGKAP di bab %d bagian %d -> ulang" % [Permainan.bab, Permainan.bagian])
	if s == null or Permainan.berganti: return
	var m: Dictionary = maks.get_or_add(Permainan.bab, {"gambar": 0, "segitiga": 0, "statis_mb": 0.0, "video_mb": 0.0, "rss_mb": 0.0})
	if RenderingServer.render_loop_enabled and s is BabDasar:
		var v := get_viewport().get_viewport_rid(); var g := [0, 0]
		for k in [RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW]:
			g[0] += RenderingServer.viewport_get_render_info(v, k, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME); g[1] += RenderingServer.viewport_get_render_info(v, k, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME)
		if g[0] > m.gambar: m.gambar = g[0]; m["di"] = "%d@%.0f" % [Permainan.bagian, t]; m["benda"] = RenderingServer.viewport_get_render_info(v, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)
		m.segitiga = maxi(m.segitiga, g[1])
	m.statis_mb = maxf(m.statis_mb, OS.get_static_memory_usage() / 1048576.0); m.video_mb = maxf(m.video_mb, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576.0)
	if Engine.get_process_frames() % 60 == 0:
		var f := FileAccess.open("/proc/self/status", FileAccess.READ)
		for i in 30:
			var l := f.get_line() if f else ""
			if l.begins_with("VmRSS"): m.rss_mb = maxf(m.rss_mb, l.to_int() / 1024.0)

func akhir(x: String) -> void:
	selesai = true; lepas(); catat(x)
	for b in maks: print("[stat] bab %d %s" % [b, maks[b]])
	if _hl.n > 0: var r: float = _hl.j / _hl.n; print("[halus] laju rata2 %.2f m/d, naik-turun %.0f%%, kaki meloncat %d dari %d bingkai, telapak meluncur %.2f m/d, skrip %.2f ms" % [r, 100 * sqrt(maxf(0, _hl.j2 / _hl.n - r * r)) / r, _hl.loncat, _hl.n, _hl.luncur / maxi(1, _hl.nl), _hl.ms / _hl.nm])
	print("[uji] tertangkap: ", sudah_tangkap.keys())
	get_tree().quit(0 if x.begins_with("SELESAI") else 3)
