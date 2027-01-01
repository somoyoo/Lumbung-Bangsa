extends Node
## Keadaan permainan: kemajuan, barang bukti, setelan, simpan/muat, pindah bab.

const BERKAS := "user://simpan.json"
const SETELAN := "user://setelan.json"
const BAB := ["prolog", "bab1", "bab2", "bab3", "bab4", "bab5", "bab6", "penutup"]
const JUDUL_BAB := ["PROLOG", "BAB 1", "BAB 2", "BAB 3", "BAB 4", "BAB 5", "BAB 6", "PENUTUP"]
const NAMA_BAB := ["Nasi Kotak Gratis", "Surat Sukarela", "Gudang Sepatu", "Dapur Jam Tiga Pagi", "Kampung Tersenyum", "Yang di Bawah Selokan", "Pelabuhan Tanpa Nama", "Dia Masih Hidup"]
const NAMA_BUKTI := ["Cincin di dalam nasi", "Karung kantor polisi", "Sepatu Lintang", "Sandal Pak Darmo", "Truk tanpa pelat", "Dua kata di lengan", "TV yang menyala tanpa kabel", "Sisa nasi Bu Sari", "Papan nama Rina", "Kuburan tanpa nama", "Foto Sangkala", "Daftar muatan"]

## Tingkat darah. 0 = disembunyikan, 1 = ditahan (bawaan). Ubah di sini atau di menu Pengaturan.
var setelan := {"grafis": 1, "darah": 1, "suara": 0.9, "musik": 0.7, "tetikus": 1.0, "sentuh": 0, "layar_penuh": 1, "penunjuk": 1}
var bab := 0
var bagian := 0
var kilat := 3
var bukti: Array = []
var tanda := {}
var berganti := false
var mode_uji := false
var jumlah_tertangkap := 0

signal setelan_berubah

func _enter_tree() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_tombol("maju", [KEY_W, KEY_UP]); _tombol("mundur", [KEY_S, KEY_DOWN])
	_tombol("kiri", [KEY_A, KEY_LEFT]); _tombol("kanan", [KEY_D, KEY_RIGHT])
	_tombol("lari", [KEY_SHIFT]); _tombol("pakai", [KEY_E]); _tombol("kilat", [KEY_F]); _tombol("jeda", [KEY_ESCAPE])
	mode_uji = "uji" in OS.get_cmdline_user_args()
	baru()
	var s = _baca(BERKAS if false else SETELAN)
	if s is Dictionary:
		for k in setelan:
			if s.has(k): setelan[k] = s[k]
	elif OS.has_feature("mobile"):
		setelan.grafis = 0

func _ready() -> void:
	terapkan(); get_window().size_changed.connect(terapkan_skala)
	# penguji otomatis, hanya bila dijalankan dengan: godot -- uji
	if mode_uji and ResourceLoader.exists("res://uji/bot.gd"): add_child(load("res://uji/bot.gd").new())

func _tombol(nama: String, kunci: Array) -> void:
	InputMap.add_action(nama, 0.3)
	for k in kunci:
		var e := InputEventKey.new()
		e.physical_keycode = k
		InputMap.action_add_event(nama, e)

func baru() -> void:
	bab = 0; bagian = 0; kilat = 3; tanda = {}
	bukti = []; bukti.resize(12); bukti.fill(false)

func jumlah_bukti() -> int:
	return bukti.count(true)

func _baca(p: String):
	if not FileAccess.file_exists(p): return null
	return JSON.parse_string(FileAccess.get_file_as_string(p))

func ada_simpanan() -> bool:
	return _baca(BERKAS) is Dictionary

func simpan() -> void:
	var f := FileAccess.open(BERKAS, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify({"bab": bab, "bagian": bagian, "kilat": kilat, "bukti": bukti, "tanda": tanda}))

func simpan_setelan() -> void:
	var f := FileAccess.open(SETELAN, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(setelan))
	terapkan()

func muat() -> bool:
	var s = _baca(BERKAS)
	if not s is Dictionary: return false
	bab = clampi(int(s.get("bab", 0)), 0, BAB.size() - 1); bagian = maxi(0, int(s.get("bagian", 0))); kilat = int(s.get("kilat", 3)); tanda = s.get("tanda", {})
	var b = s.get("bukti", [])
	for i in 12: bukti[i] = bool(b[i]) if i < b.size() else false
	return true

func terapkan_skala() -> void:
	var v := get_viewport()
	# gambar 3D paling tinggi 518 titik (Rendah) atau 720 titik (Sedang), walau layar HP lebih rapat
	var tg := float(DisplayServer.window_get_size().y) if DisplayServer.get_name() != "headless" else 720.0
	v.scaling_3d_scale = clampf((518.0 if int(setelan.grafis) == 0 else 720.0) / maxf(tg, 1.0), .25, 1.0)

func terapkan() -> void:
	var v := get_viewport()
	terapkan_skala()
	v.positional_shadow_atlas_size = 1024 if int(setelan.grafis) == 0 else 2048
	if not OS.has_feature("mobile") and DisplayServer.get_name() != "headless" and not mode_uji and not "layar" in OS.get_cmdline_user_args():
		var m := DisplayServer.WINDOW_MODE_FULLSCREEN if int(setelan.layar_penuh) == 1 else DisplayServer.WINDOW_MODE_WINDOWED
		if DisplayServer.window_get_mode() != m: DisplayServer.window_set_mode(m)
	setelan_berubah.emit()

func rendah() -> bool:
	return int(setelan.grafis) == 0

func darah() -> bool:
	return int(setelan.darah) > 0

# ---- pindah adegan
func mulai_baru() -> void:
	baru(); simpan(); ke_bab(0, 0)

func lanjutkan() -> void:
	if muat(): ke_bab(bab, bagian, false)

func bab_berikut() -> void:
	kilat = 3
	ke_bab(bab + 1, 0)

func ke_bab(i: int, b := 0, catat := true) -> void:
	bab = i; bagian = b
	if catat: simpan()
	pindah("res://bab/%s.tscn" % BAB[i], "%s: %s" % [JUDUL_BAB[i], NAMA_BAB[i]])

func ulang() -> void:
	muat_kilat()
	pindah("res://bab/%s.tscn" % BAB[bab], "", true)

func muat_kilat() -> void:
	var s = _baca(BERKAS)
	if s is Dictionary: kilat = int(s.get("kilat", 3))

func ke_menu() -> void:
	pindah("res://bab/menu.tscn", "")

func pindah(jalur: String, tulisan := "", cepat := false) -> void:
	if berganti: return
	berganti = true
	get_tree().paused = false
	Hud.bersih()
	await Hud.muat_mulai(tulisan, cepat)
	# bab lama dibuang dulu dari memori, baru bab berikutnya dimuat
	var lama := get_tree().current_scene
	if lama:
		get_tree().current_scene = null
		lama.queue_free()
	Suara.hening()
	await get_tree().process_frame
	await get_tree().process_frame
	ResourceLoader.load_threaded_request(jalur)
	while true:
		var p := []
		var st := ResourceLoader.load_threaded_get_status(jalur, p)
		Hud.muat_maju(p[0] * 0.6 if p.size() else 0.0)
		if st != ResourceLoader.THREAD_LOAD_IN_PROGRESS: break
		await get_tree().process_frame
	var ps: PackedScene = ResourceLoader.load_threaded_get(jalur)
	Hud.muat_maju(0.7)
	await get_tree().process_frame
	var baru_ := ps.instantiate()
	get_tree().root.add_child(baru_)
	get_tree().current_scene = baru_
	Hud.muat_maju(1.0)
	await get_tree().process_frame
	await get_tree().process_frame
	berganti = false
	Hud.muat_selesai()
