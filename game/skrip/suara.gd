extends Node
## Pemutar suara: dialog, efek, latar berputar, musik.

var _dialog: AudioStreamPlayer
var _musik: AudioStreamPlayer
var _musik_nama := ""
var _latar := {}
var _kolam: Array[AudioStreamPlayer] = []
var daftar := {}
var _simpanan := {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for n in ["Musik", "Efek", "Dialog"]:
		AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count - 1, n)
	_dialog = AudioStreamPlayer.new(); _dialog.bus = "Dialog"; add_child(_dialog)
	_musik = AudioStreamPlayer.new(); _musik.bus = "Musik"; add_child(_musik)
	for i in 14:
		var p := AudioStreamPlayer.new(); p.bus = "Efek"; add_child(p); _kolam.append(p)
	var f := FileAccess.open("res://suara/daftar_suara.tsv", FileAccess.READ)
	while f and not f.eof_reached():
		var k := f.get_line().split("\t")
		if k.size() >= 3: daftar[k[0].trim_suffix(".ogg")] = [k[1], k[2]]
	Permainan.setelan_berubah.connect(_volume); _volume()

func _volume() -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(0.0001, float(Permainan.setelan.suara))))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Musik"), linear_to_db(maxf(0.0001, float(Permainan.setelan.musik))))

func ambil(nama: String) -> AudioStream:
	if not _simpanan.has(nama): _simpanan[nama] = load("res://efek/%s.ogg" % nama)
	return _simpanan[nama]

func efek(nama: String, db := 0.0, nada := 1.0) -> void:
	for p in _kolam:
		if not p.playing:
			p.stream = ambil(nama); p.volume_db = db; p.pitch_scale = nada; p.play(); return

func efek3d(nama: String, pos: Vector3, db := 0.0, jarak := 18.0, nada := 1.0) -> AudioStreamPlayer3D:
	var s := get_tree().current_scene
	if s == null or not s is Node3D: return null
	var p := AudioStreamPlayer3D.new()
	p.stream = ambil(nama); p.volume_db = db; p.max_distance = jarak * 2.0; p.unit_size = jarak * 0.28; p.pitch_scale = nada; p.bus = "Efek"
	s.add_child(p); p.global_position = pos; p.finished.connect(p.queue_free); p.play()
	return p

## suara berputar yang menempel pada sebuah simpul
func putar3d(nama: String, induk: Node3D, db := 0.0, jarak := 14.0, dialog := false) -> AudioStreamPlayer3D:
	var p := AudioStreamPlayer3D.new()
	var st: AudioStream = (load("res://suara/%s.ogg" % nama) if dialog else ambil(nama)).duplicate()
	st.loop = true
	p.stream = st; p.volume_db = db; p.max_distance = jarak * 2.0; p.unit_size = jarak * 0.28; p.bus = "Efek"; p.autoplay = true
	induk.add_child(p)
	return p

func latar(nama: String, db := 0.0) -> void:
	if _latar.has(nama):
		create_tween().tween_property(_latar[nama], "volume_db", db, 0.8); return
	var p := AudioStreamPlayer.new()
	var st: AudioStream = ambil(nama).duplicate(); st.loop = true
	p.stream = st; p.bus = "Efek"; p.volume_db = -50; add_child(p); p.play(); _latar[nama] = p
	create_tween().tween_property(p, "volume_db", db, 1.0)

func latar_henti(nama: String) -> void:
	if not _latar.has(nama): return
	var p = _latar[nama]; _latar.erase(nama)
	var t := create_tween(); t.tween_property(p, "volume_db", -60, 0.9); t.tween_callback(p.queue_free)

func musik(nama: String, db := 0.0) -> void:
	if nama == _musik_nama: return
	_musik_nama = nama
	var t := create_tween()
	t.tween_property(_musik, "volume_db", -50.0, 0.5)
	t.tween_callback(func():
		if nama == "": _musik.stop(); return
		var st: AudioStream = ambil(nama).duplicate(); st.loop = true
		_musik.stream = st; _musik.play())
	if nama != "": t.tween_property(_musik, "volume_db", db, 0.7)

func dialog(kode: String) -> float:
	var st: AudioStream = load("res://suara/%s.ogg" % kode)
	_dialog.stream = st; _dialog.play()
	return st.get_length()

func dialog_henti() -> void:
	_dialog.stop()

func hening() -> void:
	for k in _latar.keys(): latar_henti(k)
	musik(""); _dialog.stop(); _simpanan.clear()
