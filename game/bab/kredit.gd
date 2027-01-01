extends Node3D
## Kredit: teks berjalan, lalu kembali ke menu.

const ISI := [["LUMBUNG BANGSA", 64], ["Bagian 1: Nasi Kotak Merah", 28], ["", 40], ["Cerita, tokoh, dan suara", 20], ["Serial LUMBUNG BANGSA, episode 1-15", 28], ["", 30], ["Tokoh", 20], ["Bara Darsa", 26], ["Lintang Darsa", 26], ["Mbah Ratri", 26], ["Kembang", 26], ["Bu Sari dan anaknya", 26], ["Pak Darmo", 26], ["Rina Kartika", 26], ["Menteri Purbasari", 26], ["Kolonel Sangkala", 26], ["Garuda Hitam", 26], ["Bapak Bangsa", 26], ["", 30], ["Dibuat dengan Godot Engine 4.4.1", 24], ["Efek suara dan musik dibuat khusus untuk game ini", 24], ["", 30], ["Semua tokoh, tempat, dan kejadian dalam cerita ini fiksi.", 24], ["", 60], ["Adikku diculik negara. Namaku Bara.", 30]]
var _v: VBoxContainer
var _y := 740.0
var _habis := false

func _ready() -> void:
	var l := CanvasLayer.new(); add_child(l); var bg := ColorRect.new(); bg.color = Color("07090d"); bg.set_anchors_preset(Control.PRESET_FULL_RECT); l.add_child(bg)
	var c := Control.new(); c.theme = Hud._tema; c.set_anchors_preset(Control.PRESET_FULL_RECT); l.add_child(c)
	_v = VBoxContainer.new(); _v.size = Vector2(1280, 10); _v.position = Vector2(0, _y); _v.add_theme_constant_override("separation", 10); c.add_child(_v)
	for i in ISI.size():
		if ISI[i][0] == "": var s := Control.new(); s.custom_minimum_size.y = ISI[i][1]; _v.add_child(s); continue
		var t := Hud._label("kr%d" % i, ISI[i][0], ISI[i][1], Color("f4eee0") if ISI[i][1] > 22 else Color("b8442f"), ISI[i][1] > 40, _v, false); t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Hud._label("kr_l", "Tekan sembarang tombol untuk lewati", 15, Color("6f6a5f"), false, c, false).position = Vector2(24, 690)
	Suara.musik("m_lintang", -4); Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _process(dt: float) -> void:
	_y -= dt * 46; _v.position.y = _y; _v.size.x = get_viewport().get_visible_rect().size.x
	if _y < -_v.size.y - 20: _selesai()

func _unhandled_input(e: InputEvent) -> void:
	if _y < 560 and (e is InputEventKey or e is InputEventMouseButton or e is InputEventScreenTouch) and e.is_pressed(): _selesai()

func _selesai() -> void:
	if _habis or Permainan.berganti: return
	_habis = true; Permainan.bab = 0; Permainan.bagian = 0; Permainan.ke_menu()
