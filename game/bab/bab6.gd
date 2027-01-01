extends BabDasar
## BAB 6: Pelabuhan Tanpa Nama.
## Dermaga x -20..16 z -36..24, laut di x > 16, ruang kantor lantai dua terpisah di x 60..69 z 0..8.

const WARNA := ["8a3a2c", "2f5a6a", "6a6a3a", "7a4a2a", "3a4a5a", "5a2f2f"]
var bar: Orang
var gar: Array[Penjaga] = []
var sang: Penjaga
var tokoh: Array = []
var siul: AudioStreamPlayer3D
var _tip := false

func bagian() -> Array: return [kolong, halaman, kantor]

func bangun() -> void:
	bar = pemain.orang; kam.far = 75; kuat_kilat = 4.0; bg.PETAK = 20.0
	_dermaga(); _kantor()
	siapkan_kisi(Rect2(-20, -37, 92, 62), .5)

func _dermaga() -> void:
	var b := bg
	b.kotak(Vector3(-24, -1.5, -40), Vector3(16, 0, 28), "8a8a86", "beton", true)
	b.kotak(Vector3(15.6, 0, -40), Vector3(16, .22, 28), "b89a3a", "beton"); b.solid(AABB(Vector3(15.5, 0, -40), Vector3(.6, 3, 68)))
	for z in range(-34, 26, 8): b.silinder(Vector3(15.1, 0, z), Vector3(15.1, .5, z), .16, .2, "3a3d40", "baja", 12); b.solid(AABB(Vector3(14.9, 0, z - .2), Vector3(.4, .6, .4)))
	b.kotak(Vector3(16, -1.3, -60), Vector3(70, -1.2, 60), "1d2a38", "air")
	# kapal
	b.kotak(Vector3(18.0, -1.3, -26), Vector3(27, 3.6, 20), "5a2a22", "seng"); b.kotak(Vector3(17.9, 3.4, -26.2), Vector3(27.1, 4.1, 20.2), "3a3d42", "baja"); b.kotak(Vector3(20, 4.1, -24), Vector3(26, 9.5, -16), "8c8c84", "seng")
	for i in 5: b.kotak(Vector3(19.95, 6.6, -23.4 + i * 1.5), Vector3(20.02, 7.5, -22.4 + i * 1.5), "ffd890" if i % 2 else "3a4a5a", "nyala")
	for i in 9: b.silinder(Vector3(17.92, 1.8, -20 + i * 4.4), Vector3(18.0, 1.8, -20 + i * 4.4), .28, .28, "1a1c20", "baja", 12)
	# tangga kapal dan derek
	b.putar(Vector3(16.9, 1.7, 8.0), Vector3(3.9, .12, 1.3), "6a6e70", "baja", Basis(Vector3.BACK, .95))
	for s in [-1, 1]: for z in [-11.0, -5.0]: b.kotak(Vector3(14.1 + s * .5, 0, z - .2), Vector3(14.5 + s * .5, 11, z + .2), "a8842c", "baja")
	b.kotak(Vector3(2, 10.6, -8.6), Vector3(24, 11.3, -7.4), "a8842c", "baja"); b.silinder(Vector3(8, 5.6, -8), Vector3(8, 10.6, -8), .03, .03, "1a1c20", "baja", 5); b.solid(AABB(Vector3(13.4, 0, -11.3), Vector3(1.7, 3, .6))); b.solid(AABB(Vector3(13.4, 0, -5.3), Vector3(1.7, 3, .6)))
	# deret kontainer
	var n := 0
	for r in [[7, [-14, -5, 4]], [0, [-10, -1, 8]], [-7, [-14, -5, 4]], [-14, [-10, -1, 8]], [-21, [-14, -5, 4]]]:
		for x in r[1]:
			Alat.kontainer(b, x, r[0], WARNA[n % 6], true)
			if n % 3 != 1: Alat.kontainer(b, x + .5 * (n % 2), r[0], WARNA[(n + 2) % 6], true, 2.62)
			n += 1
	for q in [[-18.5, 2.8, -17.1, 4.2, 1.1], [10.4, 5.6, 11.8, 6.8, 1.05], [-3.0, 3.6, -1.9, 4.6, 1.0], [5.0, -4.4, 6.3, -3.2, 1.05], [-8.6, -4.2, -7.4, -3.0, 1.1], [12.2, -14.4, 13.4, -13.0, 1.1], [-16.9, -11.5, -15.6, -10.2, 1.1], [-.4, -11.3, .9, -10.1, 1.05], [7.0, -18.6, 8.3, -17.3, 1.1], [-7.0, -18.4, -5.8, -17.2, 1.05], [10.6, -24.2, 12.0, -23.0, 1.1], [-.5, -26.8, .9, -25.6, 1.1], [2.5, -30.8, 3.8, -29.6, 1.05]]: Alat.peti(b, q[0], q[1], q[2], q[3], q[4]); sembunyi(q[0], q[1], q[2], q[3])
	for q in [[9.4, 11.6], [10.0, 12.1], [-17.9, -3.4], [-17.3, -3.9], [13.0, 1.0], [-3.4, -25.0]]: Alat.tong(b, q[0], q[1], "7a5a2a")
	Alat.pagar_kawat(b, -20, -36, -20, 24); Alat.pagar_kawat(b, -20, 24, 15.5, 24)
	# kantor pelabuhan (luar)
	b.kotak(Vector3(4, 0, -36), Vector3(14.6, 6.2, -32.6), "9a9a90", "plester", true); b.kotak(Vector3(3.7, 6.2, -36.3), Vector3(14.9, 6.5, -32.3), "4a4d50", "baja"); b.kotak(Vector3(9.3, 0, -32.64), Vector3(10.7, 2.2, -32.54), "5a3a2a", "kayu"); b.kotak(Vector3(9.1, 0, -32.62), Vector3(10.9, 2.35, -32.56), "3a3d40", "baja")
	for x in [5, 7.2, 11.6, 13.0]: b.kotak(Vector3(x - .55, 3.9, -32.62), Vector3(x + .55, 5.1, -32.56), "ffd890", "nyala"); b.kotak(Vector3(x - .03, 3.9, -32.6), Vector3(x + .03, 5.1, -32.53), "3a3d40", "baja")
	b.kotak(Vector3(-20, 0, -36), Vector3(4, 3, -35.7), "7a7a70", "seng", true); b.papan("papan_dilarang.jpg", Vector3(7.2, 1.7, -32.5), Vector2(1.5, .6)); b.papan("papan_lumbung.jpg", Vector3(9.9, 3.0, -32.5), Vector2(3.0, .75), 0, .5)
	Alat.truk(self, Vector3(3.4, 0, 14.6), PI / 2); b.solid(AABB(Vector3(.0, 0, 13.5), Vector3(6.6, 2.4, 2.2)))
	for q in [[10.5, 4.6, 12, "ffc98a", 2.2, 11], [-9, 4.4, 11.6, "9ab4e0", 1.1, 10], [12.2, 4.8, 3.4, "ffc98a", 1.8, 10], [-15, 4.6, 3.5, "9ab4e0", 1.2, 10], [-3, 4.6, -3.6, "ffc98a", 1.4, 9], [12.4, 4.8, -8, "ffc98a", 1.5, 9], [-14, 4.6, -10.6, "9ab4e0", 1.2, 10], [3, 4.6, -10.6, "9ab4e0", 1.1, 9], [-2, 4.6, -17.6, "ffc98a", 1.3, 9], [12.4, 4.8, -20, "9ab4e0", 1.3, 10], [-10, 4.4, -27, "9ab4e0", 1.1, 10], [9.8, 3.6, -30.6, "ffd9a0", 2.2, 9]]:
		b.lampu(Vector3(q[0], q[1], q[2]), q[3], q[4], q[5], .9); b.silinder(Vector3(q[0], q[1] + .1, q[2]), Vector3(q[0], q[1] + .3, q[2]), .22, .1, "3a3d40", "baja", 10)

func _kantor() -> void:
	var b := bg; var K := func(x0, y0, z0, x1, y1, z1, c, m := "polos", pd := false): b.kotak(Vector3(x0, y0, z0), Vector3(x1, y1, z1), c, m, pd)
	K.call(60, -.2, 0, 69, 0, 8, "6a5140", "kayu"); K.call(60, 2.8, 0, 69, 2.9, 8, "6a6a60", "kayu")
	K.call(60, 0, -.1, 69, 2.8, 0, "8f9484", "plester", true); K.call(60, 0, 8, 69, 2.8, 8.1, "8f9484", "plester", true); K.call(59.9, 0, 0, 60, 2.8, 8, "8f9484", "plester", true)
	K.call(69, 0, 0, 69.12, 2.8, 2.8, "8f9484", "plester", true); K.call(69, 0, 5.2, 69.12, 2.8, 8, "8f9484", "plester", true); K.call(69, 0, 2.8, 69.12, .8, 5.2, "8f9484", "plester", true); K.call(69, 2.3, 2.8, 69.12, 2.8, 5.2, "8f9484", "plester"); b.solid(AABB(Vector3(69, .8, 2.8), Vector3(.1, 2, 2.4)))
	for z in [2.8, 4.0, 5.2]: K.call(68.97, .8, z - .03, 69.05, 2.3, z + .03, "4a3a2a", "kayu")
	K.call(69.0, .78, 2.75, 69.25, .84, 5.25, "4a3a2a", "kayu")
	# laut dan bulan di luar jendela
	K.call(69.5, -6, -20, 110, -5.9, 30, "24384c", "air"); b.silinder(Vector3(100, 14, 8), Vector3(100.1, 14, 8), 1.6, 1.6, "dfe8f5", "nyala", 24)
	K.call(60.0, 0, 5.9, 60.06, 2.15, 7.1, "5a3a2a", "kayu"); K.call(60.04, 1.0, 6.9, 60.1, 1.06, 7.0, "c9b060", "baja")
	# meja, kursi, lemari arsip, rak
	K.call(63.2, .72, 2.9, 65.6, .78, 4.2, "7a5236", "kayu"); K.call(63.3, 0, 3.0, 63.9, .72, 4.1, "6a452c", "kayu"); K.call(64.9, 0, 3.0, 65.5, .72, 4.1, "6a452c", "kayu"); b.solid(AABB(Vector3(63.2, 0, 2.9), Vector3(2.4, .8, 1.3)))
	K.call(64.1, .42, 1.9, 64.7, .48, 2.5, "3a3d40", "kain"); K.call(64.1, .48, 1.85, 64.7, 1.1, 1.92, "3a3d40", "kain"); b.silinder(Vector3(64.4, 0, 2.2), Vector3(64.4, .42, 2.2), .05, .05, "3a3d40", "baja", 8)
	b.putar(Vector3(64.35, .80, 3.5), Vector3(.34, .035, .46), "b0221c", "kardus", Basis(Vector3.UP, .15)); b.putar(Vector3(64.35, .82, 3.5), Vector3(.10, .01, .28), "e8e0cc", "polos", Basis(Vector3.UP, .15))
	for i in 7: b.putar(Vector3(63.5 + b.acak() * .5, .79 + i * .006, 3.1 + b.acak() * .8), Vector3(.21, .004, .30), "e8e4d6", "polos", Basis(Vector3.UP, b.acak() * 3))
	b.silinder(Vector3(65.2, .78, 3.2), Vector3(65.2, 1.12, 3.2), .015, .015, "3a5a4a", "baja", 6); b.silinder(Vector3(65.2, 1.06, 3.2), Vector3(65.2, 1.2, 3.2), .15, .07, "2f6a50", "baja", 14, false); b.silinder(Vector3(65.2, 1.07, 3.2), Vector3(65.2, 1.1, 3.2), .05, .05, "fff0c0", "nyala", 10)
	for i in 5: K.call(61 + i * .62, 0, .04, 61.58 + i * .62, 1.5, .58, "6a7068", "baja"); for y in [.3, .8, 1.25]: K.call(61.2 + i * .62, y, .58, 61.38 + i * .62, y + .03, .61, "2a2d2c", "baja")
	b.solid(AABB(Vector3(61, 0, 0), Vector3(3.1, 1.5, .6)))
	K.call(66.4, 0, 7.4, 68.6, 2.1, 7.95, "5a3f2c", "kayu"); b.solid(AABB(Vector3(66.4, 0, 7.4), Vector3(2.2, 2.1, .6)))
	for y in [.5, 1.0, 1.5]: for i in 12: K.call(66.5 + i * .17, y, 7.34, 66.63 + i * .17, y + .32, 7.5, ["8a2a22", "3a4a5a", "6a6a3a", "4a3a2a"][int(b.acak() * 4)], "kardus")
	b.papan("bapak.jpg", Vector3(64.6, 1.9, .03), Vector2(.8, 1.02)); b.papan("dicari.jpg", Vector3(63, 1.6, 7.97), Vector2(.6, .84), PI); b.papan("kalender.jpg", Vector3(61.8, 1.6, 7.97), Vector2(.5, .66), PI)
	b.lampu(Vector3(65.1, 1.5, 3.3), "ffdca0", 2.0, 5.5, .9); b.lampu(Vector3(68.4, 1.8, 4.0), "8ab0f0", 1.3, 5); b.lampu(Vector3(61.5, 2.3, 6), "ffcf98", .8, 5)

func _suasana(luar: bool) -> void:
	if luar: suasana("101624", "7f94bc", .64, .016, .30, "a8c0f0"); Suara.latar("ombak", -12)
	else: suasana("0e141f", "8a94a8", .48, .006); Suara.latar("ombak", -20)
	pemain.bahan_langkah = "langkah_beton"

func _process(dt: float) -> void:
	super(dt)
	if sang and not film and Permainan.bagian == 1 and not _tip and sang.global_position.distance_to(pemain.global_position) < 13:
		_tip = true; teks("BARA", "Siulan itu. Sembunyi.")

func kolong() -> void:
	adegan(); _suasana(true); Hud.gelap(1, 0); pemain.senter_nyala = false; Suara.musik("m_gelap", -10); Suara.latar("truk", -4)
	pemain.taruh(Vector3(3.4, 0, 14.9), 0); bar.gaya = "gantung"; bar.takut = .6; bar.toleh = .8; bar.langsung()
	# di kolong truk yang melaju: lampu jalan lewat satu per satu
	var lj := bg.lampu(Vector3(-4, .5, 12.6), "ffc98a", 3.0, 5.0); var tj := create_tween().set_loops(); tj.tween_property(lj, "position:x", 10.0, 1.5).from(-4.0)
	potong(Vector3(4.75, .42, 15.0), Vector3(3.3, .48, 15.25), 46, 2.4); Hud.gelap(0, .8); await ucap("ep14_01_bara"); Suara.efek("tetes", 2); await ucap("ep14_03_bara"); await Hud.gelap(1, .4); tj.kill(); lj.queue_free(); pemain.taruh(Vector3(3.4, 0, 14.9), PI); bar.gaya = "tiarap"; bar.toleh = 0; bar.langsung()
	Suara.latar_henti("truk"); Suara.efek("pintu_besi", -6)
	potong(Vector3(13.5, 3.2, 19.5), Vector3(1, 1.4, 6), 52, .6); geser(Vector3(12.6, 2.6, 18.6), Vector3(3, 1.4, 11), 46, 7); Hud.gelap(0, 1.2); await ucap("ep14_05_bara")
	for q in [[9.0, 11.4, -1.9], [-2.0, 10.6, 1.2]]: var g := Orang.buat("garuda", 1.04); add_child(g); g.position = Vector3(q[0], 0, q[1]); g.rotation.y = q[2]; g.gaya = "jaga"; g.pegang(Bangun.benda("bedil"), "chest", Vector3(-.02, -.02, .235), Vector3(.10, -.10, 0)); g.langsung(); tokoh.append(g)
	potong(Vector3(6.6, 1.5, 12.2), Vector3(9.0, 1.45, 11.4), 44, .6); await ucap("ep14_06_garuda", null)
	# pemuda jatuh dari karung
	var pem := Orang.buat("pemuda", 1.0); add_child(pem); tokoh.append(pem); pem.position = Vector3(3.9, 0, 11.5); pem.rotation.y = .1; pem.gaya = "seret"; pem.takut = 1; pem.langsung(); bg.lampu(Vector3(4.6, 1.7, 12.6), "ffd0a0", 1.3, 4.5)
	var kr := Alat.karung(Color("a08a6a"), .9, 3); add_child(kr); kr.position = Vector3(3.5, .25, 10.0); kr.rotation = Vector3(0, .6, 1.45)
	Suara.efek3d("karung", Vector3(3.8, .3, 11), 6, 30); potong(Vector3(3.3, .42, 13.7), Vector3(3.9, .35, 11.8), 46, .7); await jeda(.5); ucap("ep14_08_bara"); create_tween().tween_property(pem, "position:z", 12.0, 5.0); await jeda(4.6); await ucap("ep14_09_pria", pem, "PEMUDA")
	# Kolonel Sangkala
	var s := Orang.buat("sangkala", 1.06); add_child(s); tokoh.append(s); s.position = Vector3(9.5, 0, 9.6); s.gaya = "santai"; s.langkah_bunyi = "bot"; s.langkah_db = -4; s.langsung(); var gg := Bangun.benda("gergaji"); s.pegang(gg, "aR_h", Vector3(0, -.09, .04), Vector3(1.6, 0, 0)); gg.visible = false
	siul = Suara.putar3d("siulan", s, 2, 30); potong(Vector3(3.1, .45, 13.6), Vector3(5.2, 1.0, 10.4), 54, .7); s.jalan_ke(Vector3(4.7, 0, 10.8), 1.0); await jeda(3.2); gg.visible = true; await ucap("ep14_10_bara"); s.hadap(pem.global_position)
	perintah("Foto wajahnya. Kilat dimatikan"); potong(Vector3(3.5, .55, 13.4), Vector3(4.7, 1.50, 10.8), 32, .5); await tekan("kilat", "Foto Sangkala"); perintah(""); Suara.efek("ketuk", -14); await bukti(11, "Kolonel Sangkala. Dia selalu bersiul.", true, false)
	# kita hanya mendengar
	potong(Vector3(3.72, .32, 12.75), Vector3(3.4, .30, 13.85), 40, .6); bar.takut = 1; geser(Vector3(3.62, .31, 13.0), Vector3(3.4, .33, 13.85), 24, 11); Suara.latar("jantung", -8); await jeda(1.2); Suara.efek("gergaji", -2); await ucap("ep14_12_bara"); await jeda(1.0); siul.stop(); Suara.latar_henti("jantung"); Suara.efek("karung", -4); await jeda(1.2)
	await ucap("ep14_13_bara"); pem.visible = false; kr.visible = false; await Hud.gelap(1, .1); s.position = Vector3(3.7, 0, 9.9); s.rotation.y = 0; gg.visible = false; var ls := bg.lampu(Vector3(4.0, .9, 10.8), "fff0d0", 2.0, 4.5);  s.gaya = "berlutut"; s.langsung(); bar.visible = false
	await jeda(.5); potong(Vector3(3.5, .24, 15.9), Vector3(3.7, .86, 9.9), 27, .6); Hud.gelap(0, .2); Suara.efek("kejut", -4); await ucap("ep15_01_bara"); await Hud.gelap(1, .4); ls.queue_free(); bar.visible = true

func _pasukan() -> void:
	for t in tokoh: t.queue_free()
	tokoh.clear()
	for g in gar: penjaga.erase(g); g.queue_free()
	gar.clear()
	for q in [[Vector3(6, 0, 3.5), [Vector4(-12, 0, 3.5, 1.6), Vector4(11, 0, 3.5, 2.0)]], [Vector3(-6, 0, -3.5), [Vector4(11, 0, -3.5, 1.6), Vector4(-15.6, 0, -3.5, 2.0)]], [Vector3(6, 0, -10.5), [Vector4(-12, 0, -10.5, 2.0), Vector4(10.8, 0, -10.5, 1.6)]], [Vector3(-4, 0, -17.5), [Vector4(10.8, 0, -17.5, 1.6), Vector4(-15, 0, -17.5, 2.0), Vector4(-15, 0, -25, 1.5), Vector4(-15, 0, -17.5, .6)]]]:
		var g := Penjaga.buat(self, "garuda", q[0], q[1]); g.jarak_lihat = 9.5; gar.append(g)
	sang = Penjaga.buat(self, "sangkala", Vector3(5, 0, -27), [Vector4(10.5, 0, -26.8, 1.8), Vector4(-9, 0, -27, 2.0), Vector4(-9, 0, -24.5, .2), Vector4(-.6, 0, -24.4, .6), Vector4(-.6, 0, -17.5, 1.0), Vector4(8, 0, -24.5, 1.4)], 1.06); sang.kebal_kilat = true; sang.v_jalan = 1.0; sang.v_kejar = 4.05; sang.jarak_lihat = 10.5; sang.gaya_jalan = "santai"; sang.gaya_kejar = "raih"; sang.orang.gaya = "santai"; sang.orang.pegang(Bangun.benda("gergaji"), "aR_h", Vector3(0, -.09, .04), Vector3(1.6, 0, 0)); gar.append(sang)
	siul = Suara.putar3d("siulan", sang, 2, 22)
	hantam_kilat = func():
		if sang and not film and sang.global_position.distance_to(pemain.global_position) < 9 and Permainan.bagian == 1: teks("BARA", "Kilat tidak mempan. Topengnya menutup mata.")

func halaman() -> void:
	adegan(); _suasana(true); _pasukan(); bar.visible = true; Hud.gelap(1, 0); pemain.senter_nyala = false; bar.gaya = "santai"; bar.takut = 0; pemain.taruh(Vector3(-11, 0, 16.5), PI); bar.langsung()
	potong(Vector3(-15.5, 5.6, 20.0), Vector3(2, .5, -16), 56, .5); geser(Vector3(-13.5, 3.6, 19.5), Vector3(0, 1.0, -10), 52, 3.6); Hud.gelap(0, .8); await jeda(3.7)
	Suara.musik("m_sembunyi", -7); Hud.mata_selalu(true); main("Masuk ke kantor pelabuhan. Kalau ada siulan, sembunyi"); Hud.besar("Sangkala tidak bisa dibutakan dengan kilat", 24, 4.5)
	await sampai(Vector3(9.9, 0, -31.4), 1.5)
	while gar.any(func(g): return g.keadaan == Penjaga.KEJAR): await get_tree().physics_frame
	var p := periksa(Vector3(9.9, 1.1, -32.3), "Buka pintu", Callable(), true, "E", 2.0); await tunggu(p); adegan(); Suara.efek("derit", -4); await Hud.gelap(1, .4)

func kantor() -> void:
	adegan(); _suasana(false); Hud.mata_selalu(false); Suara.musik("m_gelap", -12)
	for g in gar: penjaga.erase(g); g.queue_free()
	gar.clear(); sang = null; for t in tokoh: t.queue_free()
	tokoh.clear()
	pemain.senter_nyala = true; bar.gaya = "senter"; bar.takut = 0; bar.visible = true; pemain.taruh(Vector3(61.0, 0, 6.3), PI / 2 + .5); bar.langsung(); Hud.gelap(1, 0)
	potong(Vector3(67.6, 2.0, 1.2), Vector3(61.6, 1.0, 5.6), 54, .6); Hud.gelap(0, .8); await ucap("ep15_03_bara")
	lihat(Vector3(62.5, 1.0, .7), "Lemari arsip", "", "Terkunci. Labelnya cuma angka tahun. Dua puluh tahun."); lihat(Vector3(63, 1.5, 7.7), "Poster", "", "Wajahku lagi."); lihat(Vector3(67.4, 1.2, 7.3), "Rak buku", "", "Buku resep. Semuanya buku resep.")
	main("Cari daftar muatan kapal"); var p := periksa(Vector3(64.35, .85, 3.6), "Map merah", Callable(), true, "E", 1.9); await tunggu(p)
	adegan(); pemain.taruh(Vector3(64.35, 0, 4.75), PI); bar.gaya = "bawa"; bar.angguk = .35; bar.langsung(); Suara.efek("kertas", 0); potong(Vector3(65.9, 1.75, 5.4), Vector3(64.3, .95, 3.9), 46, .5); await ucap("ep15_04_bara"); await ucap("ep15_05_bara")
	gambar("daftar.jpg", Vector2(.94, 1.33), Vector3(-.12, .04, -.02)); await ucap("ep15_06_bara"); await ucap("ep15_07_bara"); await ucap("ep15_08_bara"); perintah("Foto daftarnya"); await tekan("kilat", "Foto"); perintah(""); cahaya_kilat(.4); await jeda(.1)
	Permainan.bukti[11] = true; Permainan.simpan(); Hud.benda_tutup(); Suara.efek("bukti", -4); await Hud.foto(load("res://tekstur/daftar.jpg"), 12, Permainan.NAMA_BUKTI[11], "Kebal. Jangan dimasak.")
	# dia sudah di belakang
	Suara.musik(""); sang = Penjaga.buat(self, "sangkala", Vector3(61.2, 0, 6.5), [], 1.06); sang.rotation.y = 2.2; sang.keadaan = Penjaga.DIAM; sang.kebal_kilat = true; sang.gaya_jalan = "santai"; sang.gaya_kejar = "santai"; sang.orang.gaya = "santai"; sang.orang.pegang(Bangun.benda("gergaji"), "aR_h", Vector3(0, -.09, .04), Vector3(1.6, 0, 0)); sang.orang.langsung(); gar.append(sang); sang.lampu.visible = false
	Suara.efek3d("siulan", Vector3(61, 1.5, 6.5), 2, 20); potong(Vector3(64.9, 1.55, 3.35), Vector3(63.6, 1.42, 5.1), 50, .6); bar.takut = 1; bar.gaya = "santai"; bar.angguk = 0; await jeda(2.0); await ucap("ep15_09_sangkala", null)
	potong(Vector3(62.8, 1.5, 5.6), Vector3(61.2, 1.6, 6.5), 36, .6); Suara.efek("kejut", -2); await jeda(1.0)
	pemain.taruh(Vector3(64.6, 0, 4.9), PI / 2); pemain.senter_nyala = false; bar.langsung(); kejar_terus = true; sang.keadaan = Penjaga.PATROLI; sang.v_kejar = .85; sang.kejar(false); Suara.musik("m_kejar", -4); main("Jendela!"); uji_lari = true
	var j := periksa(Vector3(68.9, 1.2, 4.0), "Lompat ke laut", Callable(), true, "E", 1.9); await tunggu(j); uji_lari = false; kejar_terus = false
	adegan(); sang.keadaan = Penjaga.DIAM; pemain.taruh(Vector3(68.3, 0, 4.0), PI / 2); bar.gaya = "raih"; bar.langsung(); Suara.musik(""); potong(Vector3(66.0, 1.7, 3.0), Vector3(69.0, 1.3, 4.0), 52, .8); ucap("ep15_11_bara"); await jeda(4.6)
	Suara.efek("kaca", 2); guncang(1.0); create_tween().tween_property(bar, "global_position", Vector3(71.2, -1.5, 4.0), .7).set_trans(Tween.TRANS_QUAD); await jeda(.6); await Hud.gelap(1, .12); Suara.efek("cebur", 2); await jeda(1.6)
