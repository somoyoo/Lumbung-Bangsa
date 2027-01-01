class_name BabDasar
extends Node3D
## Dasar semua bab: pemain, penjaga, dialog, kamera adegan, bukti, titik simpan, tertangkap -> ulang.

var bg: Bangun
var pemain: Pemain
var kam: Camera3D
var lingkungan: Environment
var matahari: DirectionalLight3D
var penjaga: Array[Penjaga] = []
var interaksi: Array[Interaksi] = []
var tempat_sembunyi: Array[AABB] = []
var uap: Array = []                 ## [pusat, jari-jari]: menutupi pandangan
var _kisi: AStarGrid2D
var film := true                    ## true = adegan, pemain tidak mengendalikan
var kejar_terus := false            ## penjaga tidak berhenti mengejar
var awal := true                    ## bagian pertama sejak adegan dimuat
var warga_peka := false             ## warga menoleh bila pemain berlari
var amarah := 0.0
var tertangkap_teks := "TERTANGKAP"
var sasaran = null                  ## tujuan saat ini (dipakai penguji otomatis)
var sasaran_aksi := ""
var teman: Node3D                   ## orang yang harus ikut (penguji menjemputnya bila tertinggal)
var uji_lari := false                ## petunjuk untuk penguji: bagian ini harus lari
var _gcam := {}
var _goyang := 0.0
var _t := 0.0
var _sudah := false
var hantam_kilat := Callable()
var kuat_kilat := 7.0
var isi_kuat := .7                   ## cahaya lembut di dekat kamera supaya wajah terbaca saat adegan
var _isi: OmniLight3D
var batas := Rect2()                 ## x,z: pemain tidak bisa berjalan melewati ini (kosong = bebas)
var batas_teks := ""
var _mentok := 0.0
var jalan_keluar: Array = []                ## jalan keluar yang sedang berlaku (lihat keluar_lewat)

func _ready() -> void:
	bg = Bangun.new(self, 31 + Permainan.bab)
	kam = Camera3D.new(); kam.near = .05; kam.far = 90; kam.fov = 58; add_child(kam); kam.current = true
	var w := WorldEnvironment.new(); lingkungan = Environment.new(); w.environment = lingkungan; add_child(w)
	lingkungan.background_mode = Environment.BG_COLOR; lingkungan.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	lingkungan.tonemap_mode = Environment.TONE_MAPPER_FILMIC; lingkungan.tonemap_exposure = 1.15
	matahari = DirectionalLight3D.new(); matahari.shadow_enabled = false; matahari.rotation_degrees = Vector3(-52, 35, 0); matahari.visible = false; matahari.light_specular = .2; add_child(matahari)
	_isi = OmniLight3D.new(); _isi.light_color = Color(1, .93, .84); _isi.omni_range = 3.6; _isi.light_specular = .1; _isi.visible = false; kam.add_child(_isi); _isi.position = Vector3(.5, .35, .1)
	pemain = Pemain.new(); pemain.bab = self; pemain.kam = kam; add_child(pemain)
	bangun(); bg.selesai()
	Permainan.setelan_berubah.connect(_grafis); _grafis()
	while Permainan.berganti: await get_tree().process_frame
	alur()

func _grafis() -> void:
	lingkungan.glow_enabled = not Permainan.rendah(); lingkungan.glow_intensity = .5; lingkungan.glow_bloom = .05; lingkungan.glow_hdr_threshold = .95

func suasana(langit: Variant, ambien: Variant, kuat: float, kabut := 0.03, bulan := 0.0, warna_bulan: Variant = "8fb0e0") -> void:
	lingkungan.background_color = Color(langit); lingkungan.ambient_light_color = Color(ambien); lingkungan.ambient_light_energy = kuat
	lingkungan.fog_enabled = kabut > 0; lingkungan.fog_light_color = Color(langit).lightened(.06); lingkungan.fog_density = kabut; lingkungan.fog_sky_affect = 0
	matahari.visible = bulan > 0; matahari.light_energy = bulan; matahari.light_color = Color(warna_bulan)

# ---- ditulis ulang oleh tiap bab
func bangun() -> void: pass
func bagian() -> Array: return []

func alur() -> void:
	var d := bagian()
	for i in range(mini(Permainan.bagian, d.size() - 1), d.size()):
		Permainan.bagian = i
		if not awal: Permainan.simpan()
		else: Permainan.simpan()
		_sudah = false
		await d[i].call()
		awal = false
	Permainan.bab_berikut()

# ---- waktu & kendali
func jeda(s: float) -> void:
	var t := create_tween(); t.tween_interval(s); await t.finished

func main(tuju := "") -> void:
	film = false; pemain.kendali = true; pemain.terlihat_boleh = true
	Hud.film(false); Hud.main(true)
	if tuju != "": tujuan(tuju)

func adegan() -> void:
	film = true; pemain.kendali = false; sasaran = null; _gcam = {}; pemain.velocity = Vector3.ZERO
	pemain.orang.toleh = 0; pemain.orang.angguk = 0
	Hud.main(false); Hud.film(true); Hud.besar_henti()

## tulisan tujuan di tengah adegan
func perintah(t: String) -> void:
	Hud.L.tujuan_t.text = t; Hud.L.tujuan.visible = t != ""; Hud.L.tujuan.modulate = Color.WHITE

func gambar(tek: String, uk: Vector2, sudut := Vector3(-.36, .06, -.03)) -> MeshInstance3D:
	var q := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = uk; var m := StandardMaterial3D.new(); m.albedo_texture = load("res://tekstur/" + tek); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; qm.material = m; q.mesh = qm
	Hud.benda(q, 1.0, "", "", sudut, false); return q

func tujuan(t: String) -> void: Hud.tujuan(t)

func potong(p: Vector3, ke: Vector3, fov := 45.0, goyang := 1.0) -> void:
	if _gcam.has("tw") and _gcam.tw: _gcam.tw.kill()
	_gcam = {"p": p, "k": ke, "f": fov, "g": goyang, "r": 0.0, "tw": null}; _kamera()

func geser(p: Vector3, ke: Vector3, fov: float, dur: float) -> void:
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT); _gcam.tw = t
	t.tween_property(self, "_gcam:p", p, dur); t.tween_property(self, "_gcam:k", ke, dur); t.tween_property(self, "_gcam:f", fov, dur)
	await t.finished

## tunggu satu tombol di tengah adegan
func tekan(aksi: String, label: String) -> void:
	Hud.L.ajak_k.text = "F" if aksi == "kilat" else "E"; Hud.L.ajak_t.text = label; Hud.L.ajak.visible = true; Hud.siap_foto = aksi == "kilat"
	sasaran_aksi = "tekan:" + aksi
	await get_tree().create_timer(.25).timeout
	while get_tree().paused or not Input.is_action_just_pressed(aksi): await get_tree().process_frame
	sasaran_aksi = ""; Hud.L.ajak.visible = false; Hud.siap_foto = false; Hud.lewati = false

var boleh_lirik := false
var lirik := Vector2.ZERO
func tambah_lirik(d: Vector2) -> void:
	if boleh_lirik: lirik = (lirik - d * Permainan.setelan.tetikus).clamp(Vector2(-.7, -.35), Vector2(.7, .45))
func _input(e: InputEvent) -> void:
	if boleh_lirik and e is InputEventMouseMotion: tambah_lirik(e.relative * .0016)

func guncang(k := 1.0) -> void: _goyang = k; pemain.goyang = k * 2.0

func _kamera() -> void:
	if not film or not _gcam.has("p"): return
	var g: float = _gcam.g; var a := Vector3(sin(_t * 1.1) + sin(_t * 2.3) * .5, cos(_t * .9) + sin(_t * 1.9) * .5, sin(_t * .7)) * .008 * g
	a += Vector3(sin(_t * 47), cos(_t * 53), sin(_t * 41)) * .05 * _goyang
	var d: Vector3 = _gcam.k - _gcam.p
	if d.length() < .01: return
	kam.global_position = _gcam.p + a
	kam.look_at(_gcam.k + a * .5, Vector3.UP if absf(d.normalized().y) < .98 else Vector3.FORWARD); kam.rotate_object_local(Vector3.BACK, _gcam.r)
	if boleh_lirik: kam.rotate_object_local(Vector3.UP, lirik.x); kam.rotate_object_local(Vector3.RIGHT, lirik.y)
	kam.fov = _gcam.f

func _process(dt: float) -> void:
	_isi.visible = film and isi_kuat > 0 and _gcam.has("p"); _isi.light_energy = isi_kuat
	_t += dt; _goyang *= exp(-dt * 5.0); _kamera()
	_mentok -= dt
	if film: return
	var m := 0.0; var merah := false
	for p in penjaga:
		if p.aktif():
			m = maxf(m, p.curiga)
			if p.keadaan == Penjaga.KEJAR: merah = true
	if warga_peka: m = maxf(m, amarah)
	Hud.mata(1.0 if merah else m, merah)
	var i := terdekat()
	if i: Hud.ajakan(i.tombol, i.label)
	else: Hud.ajakan("", "")
	Hud.siap_foto = i != null and i.tombol == "F"

func _physics_process(dt: float) -> void:
	if film or not warga_peka: return
	if pemain.berlari and pemain.velocity.length() > 1.8:
		var ada := false
		for p in penjaga:
			if p.warga and p.aktif() and p.global_position.distance_to(pemain.global_position) < 20.0:
				ada = true
				if p.keadaan in [Penjaga.PATROLI, Penjaga.MENOLEH]: p.keadaan = Penjaga.MENOLEH; p._jam = 0
		if ada: amarah = minf(1.0, amarah + dt / 1.5)
		if amarah >= 1.0:
			for p in penjaga:
				if p.warga and p.global_position.distance_to(pemain.global_position) < 20.0: p.kejar(p == penjaga[0] or true)
	else: amarah = maxf(0, amarah - dt * .25)

func terdekat() -> Interaksi:
	var t: Interaksi = null; var j := 99.0
	for i in interaksi:
		if not is_instance_valid(i) or not i.nyala: continue
		var k := Vector3(i.global_position.x, pemain.global_position.y, i.global_position.z); var d := k.distance_to(pemain.global_position)
		if d > i.jauh: continue
		if d > .8:
			var a := absf(angle_difference(pemain.yaw, atan2(k.x - pemain.global_position.x, k.z - pemain.global_position.z)))
			if a > 1.25: continue
			d += a * .4
		if i.wajib: d -= .5
		if d < j: j = d; t = i
	return t

func _unhandled_input(e: InputEvent) -> void:
	if film or Permainan.berganti: return
	if e.is_action_pressed("pakai"):
		var i := terdekat()
		if i and i.tombol == "E": _pakai(i)
	elif e.is_action_pressed("kilat"):
		var i := terdekat()
		if i and i.tombol == "F": _pakai(i)
		elif Permainan.bab > 0: kilat()

func _pakai(i: Interaksi) -> void:
	if i.sekali: i.nyala = false
	if i.tombol == "E": Suara.efek("ambil", -8)
	if i.aksi.is_valid(): await i.aksi.call()
	i.dipakai.emit()

func kilat() -> void:
	if Permainan.kilat <= 0: Suara.efek("ketuk", -30); return
	Permainan.kilat -= 1; cahaya_kilat()
	pemain.orang.gaya = "foto"; get_tree().create_timer(.5).timeout.connect(func(): if is_instance_valid(pemain) and pemain.orang.gaya == "foto": pemain.orang.gaya = "senter")
	for p in penjaga:
		var k := p.global_position - pemain.global_position; var d := k.length()
		if p.aktif() and d < 10.0 and (d < 3.0 or absf(angle_difference(pemain.yaw, atan2(k.x, k.z))) < 1.0) and garis_bebas(pemain.global_position + Vector3(0, 1.5, 0), p.global_position + Vector3(0, 1.5, 0)):
			if not p.silau() and not p.tuli and p.keadaan != Penjaga.KEJAR: p.selidiki(pemain.global_position)
	if hantam_kilat.is_valid(): hantam_kilat.call()

func cahaya_kilat(k := 1.0) -> void:
	Suara.efek("kilat", -2); Hud.kilatan()
	var l := OmniLight3D.new(); l.light_energy = kuat_kilat * k; l.omni_range = 14; l.light_color = Color(1, .98, .94); add_child(l); l.global_position = kam.global_position - kam.global_basis.z * 1.0
	var t := create_tween(); t.tween_property(l, "light_energy", 0.0, .4); t.tween_callback(l.queue_free)

# ---- dialog
func ucap(kode: String, orang: Orang = null, nama := "", ganti := "") -> void:
	var q: Array = Suara.daftar.get(kode, ["", kode]); var d := Suara.dialog(kode)
	if orang: orang.bicara = d
	await Hud.ucap(nama if nama != "" else q[0], ganti if ganti != "" else q[1], d + .35)

## kalimat tanpa suara (dicatat di SUARA_KURANG.md)
func teks(nama: String, isi: String, orang: Orang = null) -> void:
	var d := 1.3 + isi.length() * .055
	if orang: orang.bicara = d * .7
	await Hud.ucap(nama, isi, d)

# ---- interaksi & bukti
func periksa(pos: Vector3, label: String, aksi := Callable(), wajib := false, tombol := "E", jauh := 1.7) -> Interaksi:
	var i := Interaksi.new(); i.label = label; i.aksi = aksi; i.wajib = wajib; i.tombol = tombol; i.jauh = jauh
	add_child(i); i.global_position = pos; interaksi.append(i); return i

func lihat(pos: Vector3, label: String, kode: String, isi := "", jauh := 1.7) -> Interaksi:
	var i := periksa(pos, label, func():
		if kode != "": ucap(kode)
		elif isi != "": teks("BARA", isi), false, "E", jauh)
	i.sekali = false
	return i

func tunggu(i: Interaksi) -> void:
	sasaran = i.global_position; sasaran_aksi = i.tombol
	await i.dipakai
	sasaran = null

func sampai(p: Vector3, r: float) -> void:
	sasaran = p; sasaran_aksi = ""
	while Vector2(pemain.global_position.x - p.x, pemain.global_position.z - p.z).length() > r or film: await get_tree().physics_frame
	sasaran = null

## Ikuti jalur, tetapi tidak harus menginjak setiap titik: titik yang terlewat dianggap selesai, hanya yang terakhir wajib.
## kejadian: {nomor titik: Callable} dijalankan saat titik itu tercapai atau terlewat.
func lewat(titik: Array, r: float, kejadian := {}) -> void:
	var i := 0; sasaran_aksi = ""
	while i < titik.size():
		sasaran = titik[i]; await get_tree().physics_frame
		if film: continue
		var p := Vector3(pemain.global_position.x, 0, pemain.global_position.z); var j := i
		for k in range(i, titik.size()): if p.distance_to(titik[k]) < r: j = k + 1
		if j == i and i + 1 < titik.size() and p.distance_to(titik[i + 1]) < .85 * titik[i].distance_to(titik[i + 1]): j = i + 1
		for k in range(i, j): if kejadian.has(k): kejadian[k].call()
		i = j
	sasaran = null

## Selesai begitu pemain mencapai SALAH SATU jalan keluar: [{"p": titik, "r": jari-jari, "n": arah ke luar}].
## Keluar dari daerah kampung lewat mana pun juga dihitung.
func keluar_lewat(daftar: Array, daerah: Rect2) -> Dictionary:
	jalan_keluar = daftar; sasaran_aksi = ""; var hasil := {}
	while hasil.is_empty():
		await get_tree().physics_frame
		if film: continue
		var p := Vector3(pemain.global_position.x, 0, pemain.global_position.z); var dekat: Dictionary = daftar[0]
		for q in daftar: if p.distance_to(q.p) < p.distance_to(dekat.p): dekat = q
		sasaran = dekat.p
		if p.distance_to(dekat.p) < dekat.r or not daerah.has_point(Vector2(p.x, p.z)): hasil = dekat
	sasaran = null; jalan_keluar = []
	return hasil

## pemain menabrak batas daerah
func mentok() -> void:
	if _mentok > 0 or batas_teks == "" or Hud.L.teks.text != "": return
	_mentok = 7.0; teks("BARA", batas_teks)

func sampai_z(z: float, kurang := true, x := 0.0) -> void:
	sasaran = Vector3(x, 0, z + (-.8 if kurang else .8)); sasaran_aksi = ""
	while film or (pemain.global_position.z > z if kurang else pemain.global_position.z < z): await get_tree().physics_frame
	sasaran = null

func bukti(n: int, ket := "", jepret := true, pakai_kilat := true) -> void:
	var g: Texture2D = null
	if jepret:
		if pakai_kilat: cahaya_kilat(.3)
		await jeda(.06)
		if DisplayServer.get_name() != "headless":
			Hud.visible = false; RenderingServer.render_loop_enabled = true   # penguji mematikan gambar di sela foto
			await RenderingServer.frame_post_draw
			g = ImageTexture.create_from_image(get_viewport().get_texture().get_image())
			Hud.visible = true
	Permainan.bukti[n - 1] = true; Permainan.simpan(); Suara.efek("bukti", -4)
	await Hud.foto(g, n, Permainan.NAMA_BUKTI[n - 1], ket)

func benda(n: Variant, kali: float, judul: String, isi: String, putar := Vector3.ZERO, lama := 4.0, diputar := true) -> void:
	Hud.benda(Bangun.benda(n) if n is String else n, kali, judul, isi, putar, diputar)
	await Hud._tunggu_tutup(lama)
	Hud.benda_tutup()

# ---- mengendap-endap
func garis_bebas(a: Vector3, b: Vector3) -> bool:
	if get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, 1)): return false
	for u in uap:
		if Geometry3D.get_closest_point_to_segment(u[0], a, b).distance_to(u[0]) < u[1]: return false
	return true

func dekat_sembunyi(p: Vector3) -> bool:
	for a in tempat_sembunyi:
		if a.has_point(Vector3(p.x, a.get_center().y, p.z)): return true
	return false

## daerah jongkok otomatis di sekeliling benda
func sembunyi(x0: float, z0: float, x1: float, z1: float, lebar := .9) -> void:
	tempat_sembunyi.append(AABB(Vector3(x0 - lebar, 0, z0 - lebar), Vector3(x1 - x0 + 2 * lebar, 2, z1 - z0 + 2 * lebar)))

func ada_penjaga_aktif() -> bool:
	for p in penjaga:
		if p.aktif() and not p.warga: return true
	return false

func dengar(p: Vector3, jauh: float) -> void:
	for q in penjaga: q.dengar(p, jauh)

func ketahuan(p: Penjaga) -> void:
	Suara.efek("kejut", -3); Hud.ketahuan(); guncang(.5)
	if not p.warga: Suara.musik("m_kejar", -4)
	elif p.orang.visible: Suara.dialog("ep02_09_wanita")

func tertangkap(p: Node3D = null) -> void:
	if _sudah or Permainan.berganti or film: return
	_sudah = true; Permainan.jumlah_tertangkap += 1
	pemain.kendali = false; film = true; _gcam = {}; Hud.main(false); Suara.efek("tendang", 0); guncang(1.0)
	if p:
		pemain.orang.hadap(p.global_position); pemain.orang.gaya = "takut"; pemain.orang.takut = 1
		var a := pemain.global_position; var b := p.global_position; var d := (b - a).normalized()
		potong(a + Vector3(-d.z, 0, d.x) * .9 - d * .8 + Vector3(0, 1.5, 0), b + Vector3(0, 1.55, 0), 50, 3)
	Hud.luka(.4, .2)
	await jeda(.7)
	await Hud.gelap(1, .2)
	await Hud.besar(tertangkap_teks, 54, .5, Hud.MERAH)
	Permainan.ulang()

func siapkan_kisi(r: Rect2, sel := .5) -> void: _kisi = bg.kisi(r, sel)

func rute(a: Vector3, b: Vector3) -> PackedVector3Array:
	var o := PackedVector3Array()
	if _kisi == null: o.append(b); return o
	var i := _sel(a); var j := _sel(b)
	var p := _kisi.get_point_path(i, j, true)
	for k in range(1, p.size()): o.append(Vector3(p[k].x, 0, p[k].y))
	if o.size() and not _kisi.is_point_solid(j) and _sel(Vector3(p[-1].x, 0, p[-1].y)) == j: o[-1] = Vector3(b.x, 0, b.z)
	return _ringkas(a, o)

func _sel(p: Vector3) -> Vector2i:
	var c := Vector2i(((Vector2(p.x, p.z) - _kisi.offset) / _kisi.cell_size).round()).clamp(Vector2i.ZERO, _kisi.region.size - Vector2i.ONE)
	if not _kisi.is_point_solid(c): return c
	for r in range(1, 7):
		var ter := c; var td := 1e9
		for x in range(-r, r + 1): for y in range(-r, r + 1):
			var q := c + Vector2i(x, y)
			if _kisi.is_in_boundsv(q) and not _kisi.is_point_solid(q):
				var d := (_kisi.get_point_position(q) - Vector2(p.x, p.z)).length()
				if d < td: td = d; ter = q
		if td < 1e9: return ter
	return c

## buang titik antara bila garis lurusnya bebas
func _ringkas(a: Vector3, p: PackedVector3Array) -> PackedVector3Array:
	var o := PackedVector3Array(); var s := a; var i := 0
	while i < p.size():
		var j := mini(i + 6, p.size() - 1)
		while j > i and not _lurus(s, p[j]): j -= 1
		o.append(p[j]); s = p[j]; i = j + 1
	return o

func _lurus(a: Vector3, b: Vector3) -> bool:
	var n := ceili(a.distance_to(b) / .2)
	for i in n + 1:
		var q := a.lerp(b, float(i) / maxi(n, 1)); var c := Vector2i(((Vector2(q.x, q.z) - _kisi.offset) / _kisi.cell_size).round())
		if not _kisi.is_in_boundsv(c) or _kisi.is_point_solid(c): return false
	return true

# ---- hiasan hidup
func hujan(jumlah := 420, r := 9.0) -> MeshInstance3D:
	var m := ArrayMesh.new(); var s := []; s.resize(Mesh.ARRAY_MAX); var v := PackedVector3Array(); var u := PackedVector2Array(); var c := PackedColorArray()
	for i in jumlah:
		var q := Color(randf(), randf(), randf())
		for k in [[-1, 0], [1, 0], [1, 1], [-1, 0], [1, 1], [-1, 1]]: v.append(Vector3.ZERO); u.append(Vector2(k[0], k[1])); c.append(q)
	s[Mesh.ARRAY_VERTEX] = v; s[Mesh.ARRAY_TEX_UV] = u; s[Mesh.ARRAY_COLOR] = c; m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, s)
	var sh := Shader.new(); sh.code = "shader_type spatial;render_mode unshaded,blend_add,cull_disabled,depth_draw_never,skip_vertex_transform,fog_disabled;uniform float r=9.0;uniform float batas_z=-999.0;uniform float batas_x=-999.0;varying float a;void vertex(){vec3 c=CAMERA_POSITION_WORLD;vec3 q=vec3(COLOR.r,COLOR.g,COLOR.b)*vec3(2.0*r,7.0,2.0*r);q.y-=TIME*(8.0+COLOR.r*3.0);vec3 p=mod(q-c,vec3(2.0*r,7.0,2.0*r))-vec3(r,3.0,r)+c;vec3 d=normalize(cross(p-c,vec3(0,1,0)));a=(p.z<batas_z||batas_z<-900.0)?1.0:0.0;p+=d*UV.x*.0035+vec3(.02,1,0)*UV.y*.30;VERTEX=(VIEW_MATRIX*vec4(p,1.0)).xyz;NORMAL=vec3(0,0,1);}void fragment(){ALBEDO=vec3(.55,.66,.82);ALPHA=.20*a*(1.0-abs(UV.y-.5));}"
	var mt := ShaderMaterial.new(); mt.shader = sh; mt.set_shader_parameter("r", r)
	var i := MeshInstance3D.new(); i.mesh = m; i.material_override = mt; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; i.custom_aabb = AABB(Vector3(-500, -50, -500), Vector3(1000, 100, 1000)); add_child(i)
	return i

func kepul(pos: Vector3, besar := 1.2, jumlah := 10, warna := Color(.85, .87, .9, .30), naik := .6) -> CPUParticles3D:
	var p := CPUParticles3D.new(); var q := QuadMesh.new(); q.size = Vector2.ONE * besar
	var m := StandardMaterial3D.new(); m.albedo_texture = load("res://tekstur/uap.png"); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; m.vertex_color_use_as_albedo = true; m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	q.material = m; p.mesh = q; p.amount = jumlah; p.lifetime = 3.2; p.preprocess = 3; p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE; p.emission_sphere_radius = besar * .3; p.direction = Vector3.UP; p.spread = 25; p.initial_velocity_min = naik * .6; p.initial_velocity_max = naik; p.gravity = Vector3.ZERO; p.angle_max = 360; p.scale_amount_min = .7; p.scale_amount_max = 1.5
	var g := Gradient.new(); g.set_color(0, Color(warna, 0)); g.set_color(1, Color(warna, 0)); g.add_point(.3, warna); p.color_ramp = g; p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(p); p.global_position = pos; return p

func noda(pos: Vector3, besar := 1.0, warna := Color(.22, .015, .012, .92), dinding := false, y := 0.0) -> MeshInstance3D:
	var i := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2.ONE * besar
	if not dinding: q.orientation = PlaneMesh.FACE_Y
	var m := StandardMaterial3D.new(); m.albedo_texture = load("res://tekstur/noda.png"); m.albedo_color = warna; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.roughness = .25; m.metallic_specular = .6
	i.mesh = q; i.material_override = m; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(i); i.global_position = pos; i.rotation.y = y if dinding else randf() * TAU
	i.visible = Permainan.darah()
	return i

func tv(pos: Vector3, uk := Vector2(.60, .45), y := 0.0) -> MeshInstance3D:
	var t := bg.papan("tv_a.jpg", pos, uk, y, 1.1); t.set_script(load("res://skrip/tv.gd")); t.set_process(true); return t
