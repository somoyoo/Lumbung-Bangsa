extends Node3D
## Menu utama: gudang sepatu di latar, Bara di depan.

var bara: Orang
var kam: Camera3D
var _t := 0.0
var _v: VBoxContainer

func _ready() -> void:
	var b := Bangun.new(self); Gudang.bangun(b); b.selesai()
	var w := WorldEnvironment.new(); var e := Environment.new(); w.environment = e; add_child(w)
	e.background_mode = Environment.BG_COLOR; e.background_color = Color("0b0f1a"); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color("5a78b0"); e.ambient_light_energy = .55; e.fog_enabled = true; e.fog_density = .025; e.fog_light_color = Color("101a30"); e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	bara = Orang.buat("bara"); add_child(bara); bara.position = Vector3(.15, 0, 7.0); bara.rotation.y = .15; bara.gaya = "santai"
	kam = Camera3D.new(); add_child(kam); kam.fov = 36; kam.current = true; kam.near = .05
	b.lampu(Vector3(1.3, 2.0, 7.9), "ffd9b0", 1.1, 3.5); b.lampu(Vector3(-1.2, 2.1, 7.0), "6a90e0", 1.3, 3.5); b.lampu(Vector3(3, 4, 0), "7aa0e0", 2.2, 12); b.lampu(Vector3(-1, 4.5, -12), "8ab0f0", 3.0, 14)
	Suara.latar("hujan_seng", -14); Suara.musik("m_lintang", -4)
	var l := CanvasLayer.new(); add_child(l); var c := Control.new(); c.theme = Hud._tema; c.set_anchors_preset(Control.PRESET_FULL_RECT); l.add_child(c); add_to_group("menu")
	var j := VBoxContainer.new(); j.position = Vector2(84, 96); j.add_theme_constant_override("separation", -38); c.add_child(j)
	Hud._label("m1", "LUMBUNG", 92, Color("f4eee0"), true, j); Hud._label("m2", "BANGSA", 92, Hud.MERAH, true, j)
	Hud._label("m3", "Adikku diculik negara. Namaku Bara.", 24, Color("cfc9bb"), false, c).position = Vector2(88, 310)
	_v = VBoxContainer.new(); _v.position = Vector2(78, 388); _v.add_theme_constant_override("separation", 0); c.add_child(_v)
	Hud.tombol_menu("Mulai", Permainan.mulai_baru, _v, 260)
	Hud.tombol_menu("Lanjutkan", Permainan.lanjutkan, _v, 260).disabled = not Permainan.ada_simpanan()
	Hud.tombol_menu("Pengaturan", Hud.pengaturan, _v, 260)
	Hud.tombol_menu("Keluar", func(): get_tree().quit(), _v, 260)
	Hud._label("m4", "Bagian 1: Nasi Kotak Merah.  Cerita fiksi.  Mengandung horor dan darah. Untuk 17 tahun ke atas.", 16, Color("8f8a7d"), false, c).position = Vector2(88, 604)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	fokus()

func fokus() -> void:
	(_v.get_child(1) if Permainan.ada_simpanan() else _v.get_child(0)).call_deferred("grab_focus")

func _process(dt: float) -> void:
	_t += dt; bara.toleh = -.22 + .16 * sin(_t * .35); bara.angguk = .03 * sin(_t * .5)
	kam.position = Vector3(-.42 + .02 * sin(_t * .3), 1.64 + .01 * sin(_t * .8), 8.25); kam.look_at(Vector3(-.36, 1.60, 7.0))
