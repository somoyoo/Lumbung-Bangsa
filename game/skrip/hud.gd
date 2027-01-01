extends CanvasLayer
## Semua tampilan di layar: tujuan, mata, kilat, dialog, foto bukti, pilihan, jeda, pengaturan, layar muat, kontrol sentuh.

const MERAH := Color("e0392f")
const KUNING := Color("ffcb3d")
const WARNA := {"BARA": "a9d18e", "LINTANG": "ffcb3d", "JENDERAL": "e0392f", "GARUDA HITAM": "e0392f", "SANGKALA": "e0392f", "PURBASARI": "e07a5f", "POLISI": "d8b04a", "KEMBANG": "9fd8ff", "MBAH RATRI": "d99a6c", "BU SARI": "e07a5f", "MAKHLUK": "9fb0a0", "PENYIAR TVN": "c9c4b6", "WARGA": "e07a5f", "PEMUDA": "c9c4b6"}
var gerak_sentuh := Vector2.ZERO
var lari_sentuh := false
var sentuh := false
var _tebal: Font
var _sedang: Font
var _tema: Theme
var L := {}              ## simpul bernama
var akar: Control
var _kata := 0           ## nomor baris dialog yang sedang tampil
var lewati := false
var _mata := 0.0
var _mata_merah := false
var _main := false
var _ketahuan := 0.0
var _jari_gerak := -1
var _jari_lihat := -1
var _pusat := Vector2.ZERO
var _jari_tombol := {}
var _pilihan_hasil := -1
var _dari_menu := false
var siap_foto := false
var tinggal_waktu := -1.0
var _foto_tutup := false
var _pratinjau: SubViewport

func _ready() -> void:
	layer = 50; process_mode = Node.PROCESS_MODE_ALWAYS
	_tebal = load("res://huruf/PlusJakartaSans-ExtraBold.woff2"); _sedang = load("res://huruf/PlusJakartaSans-SemiBold.woff2")
	_tema = Theme.new(); _tema.default_font = _sedang; _tema.default_font_size = 22
	akar = Control.new(); akar.theme = _tema; akar.mouse_filter = Control.MOUSE_FILTER_IGNORE; akar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); add_child(akar)
	_warna("vinyet", Color.WHITE, "vinyet.png")
	_warna("darah", Color(.35, 0, 0, 0)); _warna("celah", Color.WHITE, "celah.png"); L.celah.visible = false
	_warna("gelap", Color.BLACK); L.gelap.modulate.a = 0
	for k in ["atas", "bawah"]:
		var b := ColorRect.new(); b.color = Color.BLACK; b.mouse_filter = Control.MOUSE_FILTER_IGNORE; akar.add_child(b); L["film_" + k] = b
		b.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE if k == "atas" else Control.PRESET_BOTTOM_WIDE)
	_film(0.0)
	# tujuan
	var t := _kotak("tujuan"); t.position = Vector2(36, 34)
	var g := ColorRect.new(); g.color = MERAH; g.size = Vector2(4, 48); t.add_child(g)
	_label("tujuan_j", "TUJUAN", 15, Color("b9b3a4"), true, t).position = Vector2(16, -1)
	var tl := _label("tujuan_t", "", 24, Color.WHITE, false, t); tl.position = Vector2(16, 16); tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; tl.custom_minimum_size.x = 500
	t.visible = false
	# mata
	var m := Control.new(); m.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); m.position = Vector2(-36, 66); m.size = Vector2(72, 52); m.mouse_filter = Control.MOUSE_FILTER_IGNORE; m.draw.connect(_gambar_mata.bind(m)); akar.add_child(m); L.mata = m; m.visible = false
	# kilat
	var k := Control.new(); k.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT); k.position = Vector2(-240, -90); k.size = Vector2(200, 60); k.mouse_filter = Control.MOUSE_FILTER_IGNORE; akar.add_child(k); L.kilat = k
	var kl := _label("kilat_j", "KILAT KAMERA", 14, Color("b9b3a4"), true, k); kl.size = Vector2(200, 20); kl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	k.draw.connect(func():
		for i in 3: k.draw_style_box(_gaya(KUNING if i < Permainan.kilat else Color(1, 1, 1, .18), 3), Rect2(184 - i * 26, 28, 16, 18)))
	k.visible = false
	# ajakan tombol
	var a := HBoxContainer.new(); a.add_theme_constant_override("separation", 12); a.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM); a.grow_horizontal = Control.GROW_DIRECTION_BOTH; a.position = Vector2(0, -190); akar.add_child(a); L.ajak = a; a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var kk := PanelContainer.new(); var sb := _gaya(Color(.94, .925, .88), 6); sb.content_margin_left = 11; sb.content_margin_right = 11; sb.content_margin_top = 2; sb.content_margin_bottom = 2; kk.add_theme_stylebox_override("panel", sb); a.add_child(kk)
	_label("ajak_k", "E", 22, Color("17151a"), true, kk, false); _label("ajak_t", "", 23, Color.WHITE, true, a)
	a.visible = false
	var kt := _label("ketahuan", "KETAHUAN!", 54, MERAH, true, akar); kt.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); kt.grow_horizontal = Control.GROW_DIRECTION_BOTH; kt.position.y = 92; kt.visible = false
	var wk := _label("waktu", "", 46, KUNING, true, akar); wk.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); wk.grow_horizontal = Control.GROW_DIRECTION_BOTH; wk.position.y = 84; wk.visible = false
	var s := RichTextLabel.new(); s.bbcode_enabled = true; s.fit_content = true; s.scroll_active = false; s.mouse_filter = Control.MOUSE_FILTER_IGNORE; s.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); s.offset_left = 150; s.offset_right = -150; s.offset_top = -96; s.offset_bottom = -20; s.grow_vertical = Control.GROW_DIRECTION_BEGIN
	s.add_theme_font_override("normal_font", _sedang); s.add_theme_font_override("bold_font", _tebal); s.add_theme_font_size_override("normal_font_size", 27); s.add_theme_font_size_override("bold_font_size", 27); s.add_theme_constant_override("outline_size", 8); s.add_theme_color_override("font_outline_color", Color(0, 0, 0, .8)); akar.add_child(s); L.teks = s
	var jd := _label("besar", "", 40, Color.WHITE, true, akar); jd.set_anchors_and_offsets_preset(Control.PRESET_CENTER); jd.grow_horizontal = Control.GROW_DIRECTION_BOTH; jd.grow_vertical = Control.GROW_DIRECTION_BOTH; jd.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; jd.modulate.a = 0
	var pn := _kotak("penunjuk"); pn.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); pn.draw.connect(_gambar_penunjuk.bind(pn)); pn.visible = false
	_buat_judul(); _buat_foto(); _buat_benda(); _buat_pilihan(); _buat_sentuh()
	_warna("putih", Color.WHITE); L.putih.modulate.a = 0
	_buat_jeda(); _buat_muat()
	L.teks.z_index = 5; L.ajak.z_index = 5; L.putih.z_index = 6; L.jeda.z_index = 10; L.muat.z_index = 12
	Permainan.setelan_berubah.connect(_cek_sentuh); _cek_sentuh()

# ---- pembuat kecil
func _gaya(c: Color, r := 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color = c; s.set_corner_radius_all(r); return s

func _warna(n: String, c: Color, gbr := "") -> void:
	var r: Control
	if gbr != "":
		r = TextureRect.new(); r.texture = load("res://tekstur/" + gbr); r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; r.stretch_mode = TextureRect.STRETCH_SCALE
	else: r = ColorRect.new(); r.color = c
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); r.mouse_filter = Control.MOUSE_FILTER_IGNORE; akar.add_child(r); L[n] = r

func _kotak(n: String) -> Control:
	var c := Control.new(); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; akar.add_child(c); L[n] = c; return c

func _label(n: String, t: String, uk: int, c: Color, tebal: bool, induk: Node, bayang := true) -> Label:
	var l := Label.new(); l.text = t; var s := LabelSettings.new(); s.font = _tebal if tebal else _sedang; s.font_size = uk; s.font_color = c
	if bayang: s.shadow_color = Color(0, 0, 0, .8); s.shadow_size = 6; s.shadow_offset = Vector2(0, 1)
	l.label_settings = s; l.mouse_filter = Control.MOUSE_FILTER_IGNORE; induk.add_child(l); L[n] = l; return l

func tombol_menu(t: String, f: Callable, induk: Node, lebar := 300) -> Button:
	var b := Button.new(); b.text = t; b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.custom_minimum_size = Vector2(lebar, 46)
	b.add_theme_font_override("font", _tebal); b.add_theme_font_size_override("font_size", 25)
	var n := _gaya(Color(0, 0, 0, .0)); var h := _gaya(MERAH)
	for s in [n, h]: s.content_margin_left = 14; s.content_margin_right = 14
	for k in ["normal", "disabled"]: b.add_theme_stylebox_override(k, n)
	for k in ["hover", "focus", "pressed", "hover_pressed"]: b.add_theme_stylebox_override(k, h)
	b.add_theme_color_override("font_color", Color("b5b0a3")); b.add_theme_color_override("font_disabled_color", Color(.5, .5, .5, .45))
	for k in ["font_hover_color", "font_focus_color", "font_pressed_color"]: b.add_theme_color_override(k, Color.WHITE)
	b.mouse_entered.connect(func(): if not b.disabled: b.grab_focus())
	b.pressed.connect(func(): Suara.efek("ambil", -12); f.call()); induk.add_child(b); return b

# ---- keadaan permainan
func bersih() -> void:
	_kata += 1; L.teks.text = ""; L.tujuan.visible = false; L.mata.visible = false; L.kilat.visible = false; L.ajak.visible = false; L.ketahuan.visible = false; L.foto.visible = false; L.benda.visible = false; L.pilih.visible = false; L.judul.visible = false; L.waktu.visible = false; L.celah.visible = false; L.besar.modulate.a = 0; L.darah.color.a = 0; L.putih.modulate.a = 0
	_film(0.0); _main = false; _mata = 0; _mata_merah = false; _ketahuan = 0; siap_foto = false; tinggal_waktu = -1; _pilihan_hasil = -1
	L.jeda.visible = false; _segar_sentuh()

func main(y: bool) -> void:
	_main = y; L.kilat.visible = y and Permainan.bab > 0; L.tujuan.visible = y and L.tujuan_t.text != ""
	if not y: L.mata.visible = false; L.ajak.visible = false
	if y and not sentuh and not Permainan.mode_uji: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_segar_sentuh()

func tujuan(t: String) -> void:
	L.tujuan_t.text = t; L.tujuan.visible = t != "" and _main
	if t != "":
		L.tujuan.modulate = Color(1.6, 1.3, .6, 0)
		var tw := create_tween(); tw.tween_property(L.tujuan, "modulate", Color(1.5, 1.3, .7, 1), .3); tw.tween_property(L.tujuan, "modulate", Color.WHITE, .8)

func _film(h: float) -> void:
	L.film_atas.offset_bottom = h; L.film_bawah.offset_top = -h

func film(y: bool) -> void:
	create_tween().tween_method(_film, L.film_atas.offset_bottom, 64.0 if y else 0.0, .35)

func mata(v: float, merah: bool) -> void:
	_mata = v; _mata_merah = merah; L.mata.visible = _main and (v > .02 or merah or L.mata.get_meta("selalu", false)); L.mata.queue_redraw()

func mata_selalu(y: bool) -> void:
	L.mata.set_meta("selalu", y)

func _gambar_mata(c: Control) -> void:
	var p := PackedVector2Array()
	for i in 17: p.append(Vector2(6 + i * 3.75, 26 - 17 * sin(PI * i / 16.0)))
	for i in range(15, 0, -1): p.append(Vector2(6 + i * 3.75, 26 + 17 * sin(PI * i / 16.0)))
	c.draw_colored_polygon(p, Color(0, 0, 0, .35))
	if _mata > .02:
		var b := PackedVector2Array(); var y0 := 43 - 34 * clampf(_mata, 0, 1)
		b = PackedVector2Array([Vector2(0, y0), Vector2(72, y0), Vector2(72, 60), Vector2(0, 60)])
		for q in Geometry2D.intersect_polygons(p, b): c.draw_colored_polygon(q, MERAH if _mata_merah else KUNING)
	p.append(p[0]); c.draw_polyline(p, MERAH if _mata_merah else Color.WHITE, 3.0, true); c.draw_circle(Vector2(36, 26), 6, Color("111111"))

func ketahuan() -> void:
	_ketahuan = 1.3; L.ketahuan.visible = true; L.ketahuan.pivot_offset = L.ketahuan.size / 2; L.ketahuan.scale = Vector2(1.5, 1.5)
	create_tween().tween_property(L.ketahuan, "scale", Vector2.ONE, .25).set_trans(Tween.TRANS_BACK)

func ajakan(k: String, t: String) -> void:
	L.ajak.visible = t != "" and _main
	if t != "": L.ajak_k.text = k; L.ajak_t.text = t

func gelap(a: float, dur := .5) -> void:
	if dur <= 0: L.gelap.modulate.a = a; return
	await create_tween().tween_property(L.gelap, "modulate:a", a, dur).finished

func kilatan(w := .35) -> void:
	L.putih.modulate.a = .95; create_tween().tween_property(L.putih, "modulate:a", 0.0, w)

func luka(a: float, dur := .5) -> void:
	create_tween().tween_property(L.darah, "color:a", a, dur)

func besar_henti() -> void:
	if L.has("tw_besar") and L.tw_besar: L.tw_besar.kill()
	L.besar.modulate.a = 0

func celah(y: bool) -> void: L.celah.visible = y

func _process(dt: float) -> void:
	if _ketahuan > 0:
		_ketahuan -= dt
		if _ketahuan <= 0: L.ketahuan.visible = false
	L.waktu.visible = tinggal_waktu >= 0
	if tinggal_waktu >= 0: L.waktu.text = "%d" % ceili(tinggal_waktu)
	if L.benda.visible and L.has("putaran"): L.putaran.rotate_y(dt * .8)
	if L.kilat.visible: L.kilat.queue_redraw()
	if sentuh and L.sentuh.visible: L.sentuh.queue_redraw()
	L.penunjuk.visible = _main and int(Permainan.setelan.penunjuk) == 1
	if L.penunjuk.visible: L.penunjuk.queue_redraw()

## belah ketupat kuning kecil di arah tujuan; menempel di tepi layar bila tujuan di belakang
func _gambar_penunjuk(c: Control) -> void:
	var s := get_tree().current_scene
	if not s is BabDasar or s.film or s.sasaran == null: return
	var p: Vector3 = s.sasaran; var d := Vector2(p.x - s.pemain.global_position.x, p.z - s.pemain.global_position.z).length()
	if d < 1.5: return
	p.y += .35 if s.sasaran_aksi != "" else 1.5
	var k: Camera3D = s.kam; var u := c.size; var tepi := Rect2(Vector2(70, 130), u - Vector2(140, 270)); var q := k.unproject_position(p)
	var l := k.global_transform.affine_inverse() * p; var di_tepi := l.z > -.1 or not tepi.has_point(q)
	if l.z > -.1: q = Vector2(tepi.end.x if l.x > 0 else tepi.position.x, u.y * .42)
	elif not tepi.has_point(q) and sentuh: q.y = minf(q.y, u.y * .42)
	q = q.clamp(tepi.position, tepi.end)
	var w := Color(KUNING, .9); var r := 8.0
	c.draw_colored_polygon(PackedVector2Array([q + Vector2(0, -r - 2), q + Vector2(r + 2, 0), q + Vector2(0, r + 2), q + Vector2(-r - 2, 0)]), Color(0, 0, 0, .55))
	c.draw_colored_polygon(PackedVector2Array([q + Vector2(0, -r), q + Vector2(r, 0), q + Vector2(0, r), q + Vector2(-r, 0)]), w)
	if di_tepi and absf(q.x - u.x / 2) > u.x * .3:
		var a := signf(q.x - u.x / 2); c.draw_colored_polygon(PackedVector2Array([q + Vector2(a * 26, 0), q + Vector2(a * 15, -8), q + Vector2(a * 15, 8)]), w)
	var t := "%d m" % roundi(d); var lb := _tebal.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
	c.draw_string_outline(_tebal, q + Vector2(-lb / 2, 28), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 6, Color(0, 0, 0, .7)); c.draw_string(_tebal, q + Vector2(-lb / 2, 28), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, w)

# ---- dialog
func ucap(tokoh: String, isi: String, lama: float) -> void:
	_kata += 1; var no := _kata; lewati = false
	var c: String = WARNA.get(tokoh, "e9e4d6")
	L.teks.text = "[center]" + ("[color=#%s][b]%s:[/b][/color]  " % [c, tokoh.capitalize().replace("Tvn", "TVN")] if tokoh != "" else "") + isi + "[/center]"
	var t := 0.0
	while t < lama and no == _kata and not (lewati and t > .25):
		await get_tree().process_frame
		if not get_tree().paused: t += get_process_delta_time()
	if no == _kata: L.teks.text = ""
	if lewati: Suara.dialog_henti()
	lewati = false

func besar(t: String, uk := 40, lama := 2.5, warna := Color.WHITE) -> void:
	if L.has("tw_besar") and L.tw_besar: L.tw_besar.kill()
	L.besar.text = t; L.besar.offset_top = -40 if uk > 30 else 90; L.besar.offset_bottom = L.besar.offset_top + 80; L.besar.label_settings.font_size = uk; L.besar.label_settings.font_color = warna
	var tw := create_tween(); L["tw_besar"] = tw; L.besar.modulate.a = 0; tw.tween_property(L.besar, "modulate:a", 1.0, .6); tw.tween_interval(lama); tw.tween_property(L.besar, "modulate:a", 0.0, .6)
	await tw.finished

func _buat_judul() -> void:
	var c := VBoxContainer.new(); c.set_anchors_and_offsets_preset(Control.PRESET_CENTER); c.grow_horizontal = 2; c.grow_vertical = 2; c.add_theme_constant_override("separation", -26); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; akar.add_child(c); L.judul = c
	_label("jd1", "LUMBUNG", 120, Color("f4eee0"), true, c).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label("jd2", "BANGSA", 120, MERAH, true, c).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; c.visible = false

func judul(lama := 4.0) -> void:
	L.judul.visible = true; L.judul.modulate.a = 0
	var tw := create_tween(); tw.tween_property(L.judul, "modulate:a", 1.0, .1); tw.tween_interval(lama); tw.tween_property(L.judul, "modulate:a", 0.0, 1.0)
	await tw.finished
	L.judul.visible = false

# ---- foto bukti
func _buat_foto() -> void:
	var c := _kotak("foto"); c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); c.visible = false
	var r := ColorRect.new(); r.color = Color(0, 0, 0, .55); r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); r.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.add_child(r)
	var b := ColorRect.new(); b.color = Color("ece5d6"); b.size = Vector2(752, 484); b.set_anchors_and_offsets_preset(Control.PRESET_CENTER); b.position = Vector2(-376, -298); b.size = Vector2(752, 484); b.pivot_offset = Vector2(376, 242); b.rotation = -.045; b.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.add_child(b); L.foto_b = b
	var t := TextureRect.new(); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; t.position = Vector2(20, 18); t.size = Vector2(712, 400); t.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(t); L.foto_g = t
	for q in [["foto_n", 23, KUNING, -128], ["foto_t", 32, Color.WHITE, -102], ["foto_k", 20, Color("d8d2c4"), -56]]:
		var l := _label(q[0], "", q[1], q[2], q[0] != "foto_k", c); l.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); l.offset_top = q[3]; l.offset_bottom = q[3] + 44; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

func foto(gambar: Texture2D, no: int, nama: String, ket := "") -> void:
	L.teks.text = ""; L.foto_g.texture = gambar; L.foto_g.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED if gambar == null or gambar.get_width() > 1100 else (TextureRect.STRETCH_KEEP_ASPECT_CENTERED if gambar.get_height() > gambar.get_width() else TextureRect.STRETCH_SCALE); L.foto_n.text = "BUKTI %d DARI 12" % no; L.foto_t.text = nama; L.foto_k.text = ket
	L.foto.visible = true; L.foto_b.scale = Vector2(1.15, 1.15); create_tween().tween_property(L.foto_b, "scale", Vector2.ONE, .35).set_trans(Tween.TRANS_CUBIC)
	await _tunggu_tutup(3.6 + ket.length() * .04)
	L.foto.visible = false

func _tunggu_tutup(maks: float) -> void:
	_foto_tutup = false; lewati = false; var t := 0.0
	while t < maks and not (lewati and t > .7):
		await get_tree().process_frame
		if not get_tree().paused: t += get_process_delta_time()
	lewati = false

# ---- melihat benda dari dekat
func _buat_benda() -> void:
	var c := _kotak("benda"); c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); c.visible = false
	var r := ColorRect.new(); r.color = Color(.01, .015, .03, .80); r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); r.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.add_child(r)
	var v := SubViewportContainer.new(); v.stretch = true; v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); v.offset_top = 64; v.offset_bottom = -150; v.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.add_child(v)
	var s := SubViewport.new(); s.transparent_bg = true; s.own_world_3d = true; s.render_target_update_mode = SubViewport.UPDATE_DISABLED; v.add_child(s); _pratinjau = s
	var k := Camera3D.new(); k.fov = 30; s.add_child(k); k.look_at_from_position(Vector3(0, .9, 2.3), Vector3.ZERO)
	for q in [[Vector3(1.6, 1.8, 1.6), Color(1, .86, .66), 2.4], [Vector3(-1.8, .6, -.6), Color(.35, .55, 1), 2.2], [Vector3(1.0, -1, -1.4), Color(1, .3, .2), .8]]:
		var l := OmniLight3D.new(); l.position = q[0]; l.light_color = q[1]; l.light_energy = q[2]; l.omni_range = 6; s.add_child(l)
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color(.5, .55, .7); e.environment.ambient_light_energy = .35; s.add_child(e)
	var p := Node3D.new(); s.add_child(p); L.putaran = p
	for q in [["bn_a", Control.PRESET_TOP_WIDE, 0, 64], ["bn_b", Control.PRESET_BOTTOM_WIDE, -150, 0]]:
		var b := ColorRect.new(); b.color = Color(0, 0, 0, .8); b.set_anchors_and_offsets_preset(q[1]); b.offset_top = q[2]; b.offset_bottom = q[3]; b.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.add_child(b)
	var j := _label("bn_j", "", 21, KUNING, true, c); j.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE); j.offset_top = 18; j.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for q in [["bn_t", 25, Color("e9e4d6"), -128, false], ["bn_u", 32, Color.WHITE, -82, true]]:
		var l := _label(q[0], "", q[1], q[2], q[4], c); l.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); l.offset_top = q[3]; l.offset_bottom = q[3] + 44; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

func benda(o: Node3D, kali: float, jd: String, t: String, putar := Vector3.ZERO, diputar := true) -> void:
	for n in L.putaran.get_children(): n.queue_free()
	L.putaran.rotation = Vector3.ZERO; L.putaran.add_child(o); o.scale = Vector3.ONE * kali; o.rotation = putar; L.putaran.set_process(diputar)
	L.bn_j.text = jd; L.bn_t.text = t; L.bn_u.text = ""; L.benda.visible = true; _pratinjau.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	if not diputar: L["_simpan"] = L.putaran; L.erase("putaran")

func benda_tutup() -> void:
	if L.has("_simpan"): L["putaran"] = L["_simpan"]; L.erase("_simpan")
	for n in L.putaran.get_children(): n.queue_free()
	L.benda.visible = false; _pratinjau.render_target_update_mode = SubViewport.UPDATE_DISABLED

# ---- pilihan
func _buat_pilihan() -> void:
	var v := VBoxContainer.new(); v.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM); v.grow_horizontal = 2; v.grow_vertical = 0; v.offset_bottom = -110; v.offset_top = -230; akar.add_child(v); L.pilih = v; v.visible = false

func pilihan(daftar: Array) -> int:
	for c in L.pilih.get_children(): c.queue_free()
	_pilihan_hasil = -1
	for i in daftar.size():
		var b := tombol_menu("%d   %s" % [i + 1, daftar[i]], func(): _pilihan_hasil = i, L.pilih, 520)
		b.get_theme_stylebox("normal").bg_color = Color(0, 0, 0, .65)
		if i == 0: b.call_deferred("grab_focus")
	L.pilih.visible = true; _tetikus(true)
	while _pilihan_hasil < 0: await get_tree().process_frame
	L.pilih.visible = false; _tetikus(false)
	return _pilihan_hasil

func _tetikus(y: bool) -> void:
	if Permainan.mode_uji or sentuh: return
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if y else Input.MOUSE_MODE_CAPTURED

# ---- jeda & pengaturan
func _buat_jeda() -> void:
	var c := _kotak("jeda"); c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); c.mouse_filter = Control.MOUSE_FILTER_STOP; c.visible = false
	var r := ColorRect.new(); r.color = Color(.01, .012, .02, .86); r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); r.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.add_child(r)
	var v := VBoxContainer.new(); v.position = Vector2(84, 110); v.add_theme_constant_override("separation", 4); c.add_child(v); L.jeda_isi = v

func buka_jeda() -> void:
	_dari_menu = false; get_tree().paused = true; _isi_jeda(); L.jeda.visible = true; _tetikus(true); _segar_sentuh()

func _kosong(v: Node) -> void:
	for n in v.get_children(): v.remove_child(n); n.queue_free()

func _isi_jeda() -> void:
	var v: VBoxContainer = L.jeda_isi; _kosong(v)
	_label("jj", "JEDA", 54, Color("f4eee0"), true, v); _label("jb", "%s: %s      Bukti %d dari 12" % [Permainan.JUDUL_BAB[Permainan.bab], Permainan.NAMA_BAB[Permainan.bab], Permainan.jumlah_bukti()], 20, Color("b9b3a4"), false, v)
	tombol_menu("Lanjut", tutup_jeda, v).call_deferred("grab_focus")
	tombol_menu("Ulang dari bagian ini", func(): tutup_jeda(); Permainan.ulang(), v)
	tombol_menu("Barang bukti", _isi_bukti, v); tombol_menu("Pengaturan", pengaturan.bind(false), v)
	tombol_menu("Ke menu utama", func(): tutup_jeda(); Permainan.ke_menu(), v)
	_label("jk", "WASD jalan   Shift lari (berisik)   E periksa   F kilat kamera   Esc jeda" if not sentuh else "Geser kiri: jalan   Geser kanan: kamera", 17, Color("8f8a7d"), false, v)

func _isi_bukti() -> void:
	var v: VBoxContainer = L.jeda_isi; _kosong(v)
	_label("jj", "BARANG BUKTI", 40, KUNING, true, v)
	var g := GridContainer.new(); g.columns = 2; g.add_theme_constant_override("h_separation", 60); g.add_theme_constant_override("v_separation", 8); v.add_child(g)
	for i in 12: _label("b%d" % i, "%d.  %s" % [i + 1, Permainan.NAMA_BUKTI[i] if Permainan.bukti[i] else "?????"], 22, Color.WHITE if Permainan.bukti[i] else Color(.5, .5, .5, .6), false, g)
	tombol_menu("Kembali", _isi_jeda, v).call_deferred("grab_focus")

func tutup_jeda() -> void:
	L.jeda.visible = false; get_tree().paused = false
	if _dari_menu: return
	_tetikus(false); _segar_sentuh()

func pengaturan(dari_menu := true) -> void:
	_dari_menu = dari_menu; L.jeda.visible = true
	var v: VBoxContainer = L.jeda_isi; _kosong(v); _label("jj", "PENGATURAN", 40, Color("f4eee0"), true, v)
	var S: Dictionary = Permainan.setelan
	var baris := [["Grafis", "grafis", ["Rendah", "Sedang"]], ["Darah", "darah", ["Disembunyikan", "Ditahan"]], ["Penunjuk arah", "penunjuk", ["Mati", "Nyala"]], ["Kontrol sentuh", "sentuh", ["Otomatis", "Nyala", "Mati"]]]
	if not OS.has_feature("mobile"): baris.append(["Layar penuh", "layar_penuh", ["Tidak", "Ya"]])
	for q in baris:
		var b := tombol_menu("%s:  %s" % [q[0], q[2][int(S[q[1]])]], func(): pass, v, 560)
		b.pressed.connect(func():
			S[q[1]] = (int(S[q[1]]) + 1) % q[2].size(); b.text = "%s:  %s" % [q[0], q[2][S[q[1]]]]; Permainan.simpan_setelan())
	for q in [["Suara", "suara", 0.0, 1.0], ["Musik", "musik", 0.0, 1.0], ["Kecepatan kamera", "tetikus", .3, 2.5]]:
		var h := HBoxContainer.new(); h.custom_minimum_size = Vector2(0, 44); v.add_child(h)
		var l := _label("s_" + q[1], "  " + q[0], 24, Color("b5b0a3"), true, h); l.custom_minimum_size.x = 290
		var s := HSlider.new(); s.min_value = q[2]; s.max_value = q[3]; s.step = .05; s.value = float(S[q[1]]); s.custom_minimum_size = Vector2(270, 44); h.add_child(s)
		s.value_changed.connect(func(x): S[q[1]] = x; Permainan.simpan_setelan())
	tombol_menu("Kembali", func():
		if _dari_menu: L.jeda.visible = false; get_tree().call_group("menu", "fokus")
		else: _isi_jeda(), v).call_deferred("grab_focus")

# ---- layar muat
func _buat_muat() -> void:
	var c := _kotak("muat"); c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); c.visible = false
	var r := ColorRect.new(); r.color = Color("08090c"); r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); r.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.add_child(r)
	var v := VBoxContainer.new(); v.set_anchors_and_offsets_preset(Control.PRESET_CENTER); v.grow_horizontal = 2; v.grow_vertical = 2; v.add_theme_constant_override("separation", 6); c.add_child(v)
	_label("mu_a", "", 26, KUNING, true, v).horizontal_alignment = 1; _label("mu_b", "", 54, Color("f4eee0"), true, v).horizontal_alignment = 1
	var p := ProgressBar.new(); p.show_percentage = false; p.custom_minimum_size = Vector2(420, 6); p.max_value = 1.0; p.add_theme_stylebox_override("background", _gaya(Color(1, 1, 1, .12))); p.add_theme_stylebox_override("fill", _gaya(MERAH)); v.add_child(p); L.mu_p = p

func muat_mulai(t: String, cepat: bool) -> void:
	var k := t.split(": "); L.mu_a.text = k[0] if k.size() > 1 else ""; L.mu_b.text = k[1] if k.size() > 1 else ("" if cepat else "Memuat...")
	L.mu_p.value = 0; L.mu_p.visible = not cepat; L.muat.visible = true; L.muat.modulate.a = 0
	L.muat.set_meta("lama", 0.0 if cepat else (2.2 if k.size() > 1 else .2)); L.muat.set_meta("t0", Time.get_ticks_msec())
	await create_tween().tween_property(L.muat, "modulate:a", 1.0, .15 if cepat else .5).finished
	L.gelap.modulate.a = 0

func muat_maju(x: float) -> void: L.mu_p.value = x

func muat_selesai() -> void:
	var sisa: float = L.muat.get_meta("lama") - (Time.get_ticks_msec() - L.muat.get_meta("t0")) / 1000.0
	if sisa > 0 and not Permainan.mode_uji: await get_tree().create_timer(sisa).timeout
	await create_tween().tween_property(L.muat, "modulate:a", 0.0, .5).finished
	if not Permainan.berganti: L.muat.visible = false

# ---- masukan
func _input(e: InputEvent) -> void:
	if e.is_action_pressed("jeda") and not Permainan.berganti:
		var s := get_tree().current_scene
		if L.jeda.visible:
			if not _dari_menu: tutup_jeda()
		elif s is BabDasar: buka_jeda()
	if get_tree().paused: return
	if e.is_action_pressed("pakai"): lewati = true
	if L.pilih.visible and e is InputEventKey and e.pressed:
		if e.physical_keycode in [KEY_1, KEY_KP_1]: _pilihan_hasil = 0
		elif e.physical_keycode in [KEY_2, KEY_KP_2] and L.pilih.get_child_count() > 1: _pilihan_hasil = 1
	if sentuh: _sentuhan(e)

func _notification(w: int) -> void:
	if w == NOTIFICATION_WM_GO_BACK_REQUEST or (w == NOTIFICATION_APPLICATION_FOCUS_OUT and OS.has_feature("mobile")):
		if is_node_ready() and get_tree().current_scene is BabDasar and not L.jeda.visible and not Permainan.berganti: buka_jeda()

# ---- kontrol sentuh (Android)
func _cek_sentuh() -> void:
	var s := int(Permainan.setelan.sentuh)
	sentuh = s == 1 or (s == 0 and OS.has_feature("mobile"))
	_segar_sentuh()

func _buat_sentuh() -> void:
	var c := _kotak("sentuh"); c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); c.draw.connect(_gambar_sentuh.bind(c)); c.visible = false

func _segar_sentuh() -> void:
	if not L.has("sentuh"): return
	L.sentuh.visible = sentuh and not (L.has("jeda") and L.jeda.visible)
	if not _main or not L.sentuh.visible: gerak_sentuh = Vector2.ZERO; lari_sentuh = false; _jari_gerak = -1; _jari_lihat = -1

func _tombol_sentuh() -> Dictionary:
	var u := akar.size
	var d := {"jeda": [Vector2(u.x - 52, 50), 30, "II"]}
	if get_tree().current_scene is BabDasar: d["pakai"] = [Vector2(u.x - 110, u.y - 190), 58, "E"]
	if _main:
		d["lari"] = [Vector2(u.x - 250, u.y - 120), 50, "LARI"]
		if Permainan.bab > 0 or siap_foto: d["kilat"] = [Vector2(u.x - 240, u.y - 260), 46, "F"]
	elif siap_foto: d["kilat"] = [Vector2(u.x - 240, u.y - 260), 46, "F"]
	return d

func _gambar_sentuh(c: Control) -> void:
	if not get_tree().current_scene is BabDasar: return
	var d := _tombol_sentuh()
	for k in d:
		var on: bool = k in _jari_tombol.values()
		c.draw_circle(d[k][0], d[k][1], Color(1, 1, 1, .30 if on else .10)); c.draw_arc(d[k][0], d[k][1], 0, TAU, 40, KUNING if k == "kilat" else Color(1, 1, 1, .55), 2.5, true)
		var uk := 30 if d[k][2].length() < 3 else 20; var w := _tebal.get_string_size(d[k][2], HORIZONTAL_ALIGNMENT_LEFT, -1, uk)
		c.draw_string(_tebal, d[k][0] + Vector2(-w.x / 2, uk * .36), d[k][2], HORIZONTAL_ALIGNMENT_LEFT, -1, uk, Color(1, 1, 1, .9))
	if _main:
		var p := _pusat if _jari_gerak >= 0 else Vector2(150, akar.size.y - 150)
		c.draw_arc(p, 78, 0, TAU, 48, Color(1, 1, 1, .35), 2.5, true); c.draw_circle(p + Vector2(gerak_sentuh.x, -gerak_sentuh.y) * 62, 32, Color(1, 1, 1, .28))

func _sentuhan(e: InputEvent) -> void:
	if not get_tree().current_scene is BabDasar or L.jeda.visible or L.pilih.visible: return
	if e is InputEventScreenTouch:
		if e.pressed:
			var d := _tombol_sentuh()
			for k in d:
				if e.position.distance_to(d[k][0]) < d[k][1] * 1.25:
					_jari_tombol[e.index] = k
					if k == "lari": lari_sentuh = true
					else: _aksi(k, true)
					return
			if not _main and not get_tree().current_scene.boleh_lirik: return
			if _main and e.position.x < akar.size.x * .45 and _jari_gerak < 0: _jari_gerak = e.index; _pusat = e.position
			elif _jari_lihat < 0: _jari_lihat = e.index
		else:
			if _jari_tombol.has(e.index):
				var k: String = _jari_tombol[e.index]; _jari_tombol.erase(e.index)
				if k == "lari": lari_sentuh = false
				else: _aksi(k, false)
			if e.index == _jari_gerak: _jari_gerak = -1; gerak_sentuh = Vector2.ZERO
			if e.index == _jari_lihat: _jari_lihat = -1
	elif e is InputEventScreenDrag:
		if e.index == _jari_gerak:
			var v: Vector2 = (e.position - _pusat) / 70.0; gerak_sentuh = Vector2(v.x, -v.y).limit_length(1.0)
		elif e.index == _jari_lihat:
			var s := get_tree().current_scene
			if s is BabDasar and s.pemain and s.pemain.kendali: s.pemain.putar_kamera(e.relative * .0052)
			elif s is BabDasar: s.tambah_lirik(e.relative * .003)

func _aksi(n: String, tekan: bool) -> void:
	var ev := InputEventAction.new(); ev.action = n; ev.pressed = tekan; Input.parse_input_event(ev)
