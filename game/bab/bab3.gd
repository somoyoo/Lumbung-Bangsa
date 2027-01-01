extends BabDasar
## BAB 3: Dapur Jam Tiga Pagi.
## Halaman z 8..30, ruang masak x -12..12 z -25..8, lorong pendingin x 12..24 z -25..10.

var bar: Orang
var truk: Node3D
var gar: Array[Penjaga] = []
var koki: Array[Orang] = []
var pb: Orang
var tua: Orang
var uap_daftar: Array = []      ## [partikel, pusat, jari, mulai]
var hj: MeshInstance3D
var _tegur := 0.0

func bagian() -> Array: return [pagar, intip, dapur, tong, kejaran]

func bangun() -> void:
	bar = pemain.orang; kam.far = 60; bg.PETAK = 14.0
	_halaman(); _dapur(); _lorong()
	siapkan_kisi(Rect2(-14, -26, 40, 56), .5)
	hj = hujan(380, 8.0); hj.material_override.set_shader_parameter("batas_z", -999.0); hj.visible = false

func _halaman() -> void:
	var b := bg
	b.kotak(Vector3(-16, -.2, 8), Vector3(26, 0, 36), "7a7a78", "aspal", true)
	Alat.pagar_kawat(b, -16, 24, 26, 24); Alat.pagar_kawat(b, -14, 8, -14, 24); Alat.pagar_kawat(b, 18, 12, 18, 24)
	for q in [[-4.9, 17.6, -3.3, 18.9, 1.1], [-3.2, 17.9, -2.2, 18.9, .9], [-9.6, 13.2, -8.4, 14.4, 1.05], [7.6, 19.4, 9.0, 20.6, 1.1]]: Alat.peti(b, q[0], q[1], q[2], q[3], q[4]); sembunyi(q[0], q[1], q[2], q[3])
	b.kotak(Vector3(-4.6, 1.1, 17.8), Vector3(-3.6, 1.7, 18.7), "9a7448", "kayu")
	for q in [[-10.6, 10.0], [-10.0, 9.4], [-2.2, 9.2], [13.4, 15.2]]: Alat.tong(b, q[0], q[1], "4a6a5a")
	sembunyi(-10.9, 9.1, -9.7, 10.3)
	for q in [[-12, 27], [-6, 28.5], [3, 27.5], [9, 28.6], [-9.5, 25.6], [-12.9, 20.5], [1, 25.4]]: Alat.pisang(b, q[0], q[1], .7 + .4 * b.acak())
	# dinding depan dapur
	b.papan("papan_dapur.jpg", Vector3(1.5, 4.1, 8.13), Vector2(5.2, 1.3)); b.papan("bapak.jpg", Vector3(-9.4, 2.6, 8.13), Vector2(1.1, 1.4))
	truk = Alat.truk(self, Vector3(6.4, 0, 12.8), PI / 2); b.solid(AABB(Vector3(3.0, 0, 11.7), Vector3(6.5, 2.5, 2.2)))
	for i in 5: var k := Alat.karung(Color("8a5f50") if i % 2 else Color("a08a6a"), .9, i + 2); add_child(k); k.position = Vector3(1.9 - .5 * (i % 2), .30, 11.9 + i * .52); k.rotation = Vector3(0, i * 1.7, 1.45)
	b.solid(AABB(Vector3(1.0, 0, 11.5), Vector3(1.6, .6, 2.8)))
	noda(Vector3(1.6, .015, 13.2), 3.0); noda(Vector3(.4, .015, 12.1), 1.4)
	for q in [[4.5, 4.4, 9.2, "ffd9a0", 1.8, 9], [-6.5, 3.6, 9.4, "ffcf90", 1.1, 7], [-8, 4, 20, "7f9fe0", .9, 9], [10, 4, 21, "7f9fe0", .8, 9]]: b.lampu(Vector3(q[0], q[1], q[2]), q[3], q[4], q[5], .9)

func _dapur() -> void:
	var b := bg; var K := func(x0, y0, z0, x1, y1, z1, c, m := "polos", pd := false): b.kotak(Vector3(x0, y0, z0), Vector3(x1, y1, z1), c, m, pd)
	K.call(-12, -.2, -25, 12, 0, 8, "b9beb4", "ubinb"); b.solid(AABB(Vector3(-12, -.2, -25), Vector3(38, .2, 35))); K.call(-12, 4.4, -25, 12, 4.5, 8, "7d8580", "seng")
	var D := func(x0, z0, x1, z1, y0 := 0.0, y1 := 4.4, pd := true):
		if y0 < 2.0: K.call(x0, y0, z0, x1, minf(2.0, y1), z1, "d5dad0", "ubin")
		if y1 > 2.0: K.call(x0, maxf(2.0, y0), z0, x1, y1, z1, "8f9a90", "plester")
		if pd: b.solid(AABB(Vector3(x0, y0, z0), Vector3(x1 - x0, y1 - y0, z1 - z0)))
	# depan: pintu belakang x -11..-9.8, jendela x -7.6..-5.2
	D.call(-12.1, 7.9, -11, 8.1); D.call(-11, 7.9, -9.8, 8.1, 2.15); D.call(-9.8, 7.9, -7.6, 8.1); D.call(-7.6, 7.9, -5.2, 8.1, 0, 1.15); D.call(-7.6, 7.9, -5.2, 8.1, 2.1); D.call(-5.2, 7.9, 12, 8.1)
	K.call(-7.65, 1.1, 7.86, -5.15, 1.18, 8.16, "5a6058", "baja"); K.call(-6.42, 1.15, 7.97, -6.38, 2.1, 8.03, "5a6058", "baja")
	D.call(-12.1, -25, -11.9, 8); D.call(-12, -25.1, 24.2, -24.9); D.call(11.9, -21.8, 12.1, 8); D.call(11.9, -25, 12.1, -24.0); D.call(11.9, -24.0, 12.1, -21.8, 2.3)
	# meja baja berbaris
	for q in [[-9.8, 2.6, -1.2], [1.2, 2.6, 9.8], [-7.6, -2.4, 1.8], [4.0, -2.4, 11.9], [-11.9, -7.4, -3.2], [-.8, -7.4, 9.6], [-9.6, -12.4, 1.0], [3.4, -12.4, 11.9], [-11.9, -17.4, -2.6], [0.0, -17.4, 9.6]]:
		var x0: float = q[0]; var z: float = q[1]; var x1: float = q[2]
		K.call(x0, .84, z - .45, x1, .90, z + .45, "aab4b4", "baja"); K.call(x0 + .05, .12, z - .38, x1 - .05, .84, z + .38, "77827f", "baja"); b.solid(AABB(Vector3(x0, 0, z - .45), Vector3(x1 - x0, .95, .9))); sembunyi(x0, z - .45, x1, z + .45, .8)
		var x := x0 + .5
		while x < x1 - .5:
			var a := b.acak()
			if a < .30: for i in 1 + int(b.acak() * 4): K.call(x - .13, .90 + i * .065, z - .1, x + .13, .958 + i * .065, z + .12, "e9e2d0", "kardus"); K.call(x - .05, .958 + i * .065, z - .03, x + .05, .961 + i * .065, z + .05, "b8302a")
			elif a < .48: b.silinder(Vector3(x, .9, z), Vector3(x, 1.16, z), .17, .19, "9aa4a4", "baja", 14); b.silinder(Vector3(x, 1.12, z), Vector3(x, 1.14, z), .17, .17, "e6e0cc", "polos", 14)
			elif a < .60: K.call(x - .2, .90, z - .14, x + .2, .925, z + .14, "8a6a44", "kayu"); b.putar(Vector3(x + .02, .94, z), Vector3(.24, .012, .06), "c9d0d0", "baja", Basis(Vector3.UP, .6))
			elif a < .70: b.silinder(Vector3(x, .9, z + .1), Vector3(x, 1.2, z + .1), .05, .04, "b0412f", "polos", 10)
			x += .55
	# panci raksasa di atas tungku
	for q in [[-10.6, -1.2], [-9.6, -4.9], [7.0, .2], [9.4, -5.0], [-6.6, -10.0], [6.4, -10.0], [8.8, -15.0], [-8.6, -15.0]]: _panci(q[0], q[1])
	# pipa & cerobong asap
	for z in [-20.0, -10.0, 0.0]: b.silinder(Vector3(-11.8, 3.9, z), Vector3(11.8, 3.9, z), .16, .16, "8f9690", "baja", 8, false)
	for x in [-8.0, 0.0, 8.0]:
		for z in [0.4, -9.9, -19.5]: K.call(x - .8, 4.05, z - .08, x + .8, 4.12, z + .08, "eef6e4", "nyala"); K.call(x - .85, 4.1, z - .12, x + .85, 4.2, z + .12, "4a5250", "baja")
	# tumpukan kotak jadi & karung beras
	for i in 9: for j in 4 + int(b.acak() * 5): K.call(-4 + i * .46, j * .13, -24.6, -3.58 + i * .46, j * .13 + .12, -24.2, "e9e2d0", "kardus")
	b.solid(AABB(Vector3(-4, 0, -24.7), Vector3(4.2, 1, .6)))
	for q in [[5.6, -23.6], [6.5, -24.0], [-10.9, -23.2]]: var k := Alat.karung(Color("cdb98c"), .95, int(q[0] * 9) % 7); add_child(k); k.position = Vector3(q[0], 0, q[1])
	for q in [[9.9, -23.9], [10.6, -23.4], [9.3, -23.2], [-9.6, -23.8]]: Alat.tong(b, q[0], q[1], "4a6a5a", 1.05, .36)
	sembunyi(8.9, -24.3, 11, -23)
	b.papan("spanduk.jpg", Vector3(0, 3.1, -24.85), Vector2(6.0, 1.2)); b.papan("bapak.jpg", Vector3(-11.85, 2.7, -3.5), Vector2(1.1, 1.4), PI / 2)
	for q in [[-7, 3.6, 3.5], [4, 3.6, 0], [-5, 3.6, -8], [6, 3.6, -9], [-4, 3.6, -18], [7, 3.6, -19]]: b.lampu(Vector3(q[0], q[1], q[2]), "dff0cf", 1.15, 8.5, .9)
	for q in [[-9.8, 1.0, -3], [8.4, 1.0, -2.4], [7.6, 1.0, -12.6]]: b.lampu(Vector3(q[0], q[1], q[2]), "ff6a30", 1.1, 4.5)
	# juru masak
	var i := 0
	for q in [[-5.5, 3.45, PI], [5.2, 3.45, PI], [-2.6, -1.5, PI], [8.0, -3.25, 0], [3.5, -6.55, PI], [-7.5, -8.25, 0], [-4.2, -11.5, PI], [6.9, -13.3, 0], [3.2, -16.5, PI], [-6.5, -18.3, 0]]:
		var o := Orang.buat("koki", .98 + .02 * (i % 3)); add_child(o); o.position = Vector3(q[0], 0, q[1]); o.rotation.y = q[2]; o.gaya = "kerja" if i % 3 else "aduk"; o.angguk = .42; o.rinci = false; koki.append(o); i += 1
		bg.solid(AABB(Vector3(q[0] - .2, 0, q[1] - .2), Vector3(.4, 1.7, .4)))

func _panci(x: float, z: float) -> void:
	bg.kotak(Vector3(x - .75, 0, z - .75), Vector3(x + .75, .42, z + .75), "3a3f3e", "baja"); bg.kotak(Vector3(x - .55, .15, z + .74), Vector3(x + .55, .34, z + .77), "ff8038", "nyala")
	bg.silinder(Vector3(x, .42, z), Vector3(x, 1.38, z), .70, .74, "8e9896", "baja", 20, false); bg.silinder(Vector3(x, 1.30, z), Vector3(x, 1.32, z), .70, .70, "b98a54", "polos", 20); bg.silinder(Vector3(x, 1.34, z), Vector3(x, 1.40, z), .78, .78, "a5afad", "baja", 20, false)
	bg.solid(AABB(Vector3(x - .75, 0, z - .75), Vector3(1.5, 1.4, 1.5))); sembunyi(x - .75, z - .75, x + .75, z + .75, .8)
	var p := kepul(Vector3(x, 1.5, z), 1.5, 9, Color(.86, .90, .86, .34), .8); uap_daftar.append([p, Vector3(x, 1.4, z), 1.7, uap_daftar.size() * 1.3])

func _lorong() -> void:
	var b := bg; var K := func(x0, y0, z0, x1, y1, z1, c, m := "polos", pd := false): b.kotak(Vector3(x0, y0, z0), Vector3(x1, y1, z1), c, m, pd)
	K.call(12, -.2, -25, 24.2, 0, 10, "a9b8bc", "ubinb"); K.call(12, 3.2, -25, 24.2, 3.3, 10, "6a7a80", "baja")
	for q in [[15.9, -25, 16.1, 4.6], [19.9, -21.6, 20.1, 10], [24.0, -25, 24.2, 10]]: K.call(q[0], 0, q[1], q[2], 3.2, q[3], "b5c4c8", "ubin", true)
	K.call(12, 0, 8.1, 20, 3.2, 8.3, "b5c4c8", "ubin", true); K.call(20, 0, 9.9, 21.2, 3.2, 10.1, "b5c4c8", "ubin", true); K.call(22.8, 0, 9.9, 24, 3.2, 10.1, "b5c4c8", "ubin", true); K.call(21.2, 2.3, 9.9, 22.8, 3.2, 10.1, "b5c4c8", "ubin")
	b.papan("keluar.jpg", Vector3(22, 2.62, 9.86), Vector2(.9, .34), PI, 1.2); b.papan("papan_dilarang.jpg", Vector3(11.88, 2.7, -22.9), Vector2(1.5, .6), -PI / 2)
	# karung tergantung di kait, rak beroda, palet
	var n := 0
	for q in [[13.2, -17], [14.6, -14.5], [13.0, -11.5], [14.8, -6], [13.3, -1], [17.3, 3.0], [18.6, -2], [17.2, -6.5], [18.5, -12], [17.4, -17.5], [21.4, -18], [22.8, -13], [21.2, -8], [22.9, -3], [21.5, 2]]:
		var k := Alat.karung(Color("a88a6a") if n % 2 else Color("94604e"), 1.15, n % 6 + 1); add_child(k); k.position = Vector3(q[0], 2.55, q[1]); k.rotation = Vector3(PI, n, 0); n += 1; b.silinder(Vector3(q[0], 2.3, q[1]), Vector3(q[0], 3.2, q[1]), .012, .012, "9aa0a0", "baja", 5, false); noda(Vector3(q[0], .013, q[1]), .9 + .5 * b.acak())
	for q in [[12.2, -8.8, 13.6, -8.0], [14.6, -3.8, 15.9, -3.0], [12.2, 2.0, 13.5, 2.8], [18.4, .4, 19.9, 1.2], [16.1, -9.6, 17.5, -8.8], [18.5, -15.4, 19.9, -14.6], [22.6, -16.2, 24, -15.4], [20.1, -11.2, 21.5, -10.4], [22.4, -6, 24, -5.2], [20.1, -.4, 21.4, .4]]:
		for y in [.25, .95, 1.6]: K.call(q[0], y, q[1], q[2], y + .05, q[3], "9aa6a8", "baja"); K.call(q[0] + .1, y + .05, q[1] + .1, q[2] - .15, y + .42, q[3] - .1, "e0d8c4" if b.acak() < .6 else "b9935e", "kardus")
		for x in [q[0] + .03, q[2] - .03]: for z in [q[1] + .03, q[3] - .03]: K.call(x - .02, 0, z - .02, x + .02, 2.1, z + .02, "77827f", "baja")
		b.solid(AABB(Vector3(q[0], 0, q[1]), Vector3(q[2] - q[0], 2.1, q[3] - q[1])))
	for q in [[14, -20], [14, -4], [18, 2], [18, -12], [22, -20], [22, -6], [22, 6]]: b.lampu(Vector3(q[0], 2.8, q[1]), "bfe0f0" if q[1] != 6 else "ffb080", 1.1, 7.5, .9); K.call(q[0] - .5, 3.12, q[1] - .06, q[0] + .5, 3.18, q[1] + .06, "e6f6ff", "nyala")

func _process(dt: float) -> void:
	super(dt)
	# uap menyembur bergantian: menutupi pandangan dua arah
	uap.clear()
	for u in uap_daftar:
		var on := fmod(_t + u[3], 9.0) < 6.2; if u[0].emitting != on: u[0].emitting = on
		if fmod(_t + u[3] - 1.0, 9.0) < 6.4: uap.append([u[1], u[2]])
	if film or Permainan.bagian != 2: return
	# juru masak mendongak bila Bara lewat terlalu dekat tanpa jongkok, atau berlari
	_tegur -= dt
	for o in koki:
		var d := o.global_position.distance_to(pemain.global_position); var kena := (d < 1.15 and not pemain.jongkok) or (d < 4.0 and pemain.berlari)
		o.angguk = -.05 if kena else .42
		if kena and _tegur <= 0: _tegur = 4.0; Suara.efek3d("kaca", o.global_position, -6); dengar(o.global_position, 11.0)

func _luar(y: bool) -> void:
	hj.visible = y
	if y: suasana("0a1018", "6d86b4", .46, .02, .22); Suara.latar("hujan", -12); Suara.latar_henti("lampu")
	else: suasana("101a16", "93a890", .42, .012); Suara.latar_henti("hujan"); Suara.latar("lampu", -24); Suara.latar("uap", -18)
	pemain.bahan_langkah = "langkah_air" if y else "langkah_beton"

func _garuda(a: Array) -> void:
	for g in gar: penjaga.erase(g); g.queue_free()
	gar.clear()
	for q in a: gar.append(Penjaga.buat(self, "garuda", q[0], q[1]))

func pagar() -> void:
	adegan(); Hud.gelap(1, 0); _luar(true); pemain.senter_nyala = false; bar.gaya = "santai"
	_garuda([[Vector3(2.5, 0, 15.6), [Vector4(1.5, 0, 15.8, 2.0), Vector4(-1.2, 0, 20.8, 2.5), Vector4(-7.2, 0, 20.6, 1.5), Vector4(-6.4, 0, 16.0, 1.6), Vector4(-.6, 0, 15.6, 1.2)]]])
	pemain.taruh(Vector3(-5.0, 0, 27.2), PI); bar.langsung(); potong(Vector3(-4.2, 2.4, 30.5), Vector3(-1, 2.2, 8), 50, .7); geser(Vector3(-4.4, 1.9, 29.6), Vector3(-1, 2.0, 8), 46, 7); Hud.gelap(0, 1.2); await jeda(.6); await ucap("ep05_01_bara")
	var p := periksa(Vector3(-5.0, 1.4, 24.1), "Panjat pagar", Callable(), true); main("Masuk ke dapur pusat")
	await tunggu(p)
	adegan(); pemain.taruh(Vector3(-5, 0, 24.45), PI); bar.gaya = "raih"; potong(Vector3(-3.5, 1.4, 25.6), Vector3(-5, 1.7, 24.2), 46, .8); Suara.efek("kaki_banyak", -14); create_tween().tween_property(bar, "position:y", 1.1, 1.2); await jeda(1.1); await Hud.gelap(1, .2); bar.position.y = 0; pemain.taruh(Vector3(-5.0, 0, 22.6), PI); bar.gaya = "santai"; Hud.gelap(0, .4); ucap("ep05_03_bara")
	var f := periksa(Vector3(1.7, .8, 13.1), "Foto truknya", Callable(), true, "F", 7.2)
	Suara.musik("m_sembunyi", -8); Hud.mata_selalu(true); main("Foto truk itu. Jangan sampai terlihat"); await tunggu(f)
	adegan(); for g in gar: g.keadaan = Penjaga.DIAM
	bar.visible = false; for g in gar: g.visible = false
	potong(Vector3(-2.3, 1.55, 16.4), Vector3(4.2, 1.0, 12.9), 44, .2); await bukti(5, "Tidak ada pelat nomor. Karung-karungnya basah."); bar.visible = true
	potong(Vector3(.0, .9, 14.9), Vector3(2.0, .5, 12.8), 40, .6); ucap("ep05_04_bara"); await jeda(4.2); Suara.efek3d("karung", Vector3(1.7, .3, 13), 4); await ucap("ep05_05_bara")

func intip() -> void:
	adegan(); Hud.gelap(0, .3); _luar(true); pemain.senter_nyala = false; bar.gaya = "santai"; Hud.mata_selalu(false); Suara.musik("m_gelap", -12)
	_garuda([]); pemain.taruh(Vector3(-5.6, 0, 15.2), PI); bar.langsung()
	var p := periksa(Vector3(-6.4, 1.55, 8.3), "Mengintip", Callable(), true); main("Intip lewat jendela dapur"); await tunggu(p)
	adegan(); hj.visible = false; bar.visible = false; _luar(false); lingkungan.ambient_light_energy = .55
	pb = Orang.buat("purbasari", 1.0); add_child(pb); pb.position = Vector3(-7.9, 0, 4.9); pb.rotation.y = .35; pb.senyum = 1; var s := Bangun.benda("sendok"); pb.pegang(s, "aR_h", Vector3(0, -.09, .04), Vector3(PI * .5, 0, 0)); pb.gaya = "hp"; pb.langsung()
	potong(Vector3(-6.0, 1.58, 8.9), Vector3(-7.2, 1.35, 4.0), 46, .6); Suara.efek("pisau", -4); await jeda(1.6); pb.jalan_ke(Vector3(-5.9, 0, 5.3), .9); await ucap("ep05_07_bara")
	pb.putar_ke(0.0); potong(Vector3(-5.55, 1.55, 6.6), Vector3(-5.9, 1.47, 5.3), 36, .5); pb.gaya = "tunjuk"; await ucap("ep05_06_menteri", pb, "PURBASARI"); pb.gaya = "hp"; await jeda(.3)
	potong(Vector3(-2.6, 1.9, 5.6), Vector3(-5.6, 1.0, 3.0), 46, .6); Suara.efek("pisau", -2); await jeda(1.2); await ucap("ep05_11_menteri", pb, "PURBASARI")
	# bayangan di dinding, tidak diperlihatkan
	potong(Vector3(-8.2, 1.5, 4.9), Vector3(-10.9, 1.3, -1.2), 40, .6); Suara.efek("karung", 0); guncang(.15); await ucap("ep05_09_bara"); await Hud.gelap(1, .6); pb.visible = false; bar.visible = true

func dapur() -> void:
	adegan(); _luar(false); Hud.gelap(1, 0); Hud.mata_selalu(true); pemain.senter_nyala = false; bar.gaya = "santai"; bar.visible = true; if pb: pb.visible = false
	_garuda([[Vector3(0, 0, 0), [Vector4(0, 0, .2, 1.5), Vector4(0, 0, 5.2, 1.0), Vector4(-8.2, 0, 5.2, 2.0), Vector4(0, 0, 5.2, .6), Vector4(0, 0, .2, .8), Vector4(2.9, 0, -4.8, 1.6), Vector4(-2.0, 0, -5.0, 1.5), Vector4(2.9, 0, -4.8, .5)]],
		[Vector3(2.0, 0, -15), [Vector4(2.1, 0, -14.9, 1.4), Vector4(-4.8, 0, -14.9, 2.2), Vector4(2.1, 0, -14.9, .6), Vector4(2.1, 0, -10, 1.2), Vector4(-2, 0, -9.9, 2.0), Vector4(2.1, 0, -10, .6), Vector4(2.1, 0, -14.9, .6), Vector4(-1.2, 0, -20.6, 2.0), Vector4(6.5, 0, -20.6, 1.6), Vector4(-1.2, 0, -20.6, .5)]]])
	for g in gar: g.jarak_lihat = 9.0
	pemain.taruh(Vector3(-10.4, 0, 6.9), PI); bar.langsung(); await jeda(.2); Hud.gelap(0, .8); Suara.musik("m_sembunyi", -6); main("Selinap ke ujung dapur. Uap panci menutupi pandangan")
	await sampai(Vector3(10.4, 0, -21.6), 1.5)
	while _dikejar(): await get_tree().physics_frame

func _dikejar() -> bool:
	for g in gar: if g.keadaan == Penjaga.KEJAR: return true
	return false

func tong() -> void:
	adegan(); _luar(false); Hud.mata_selalu(false); Suara.musik(""); _garuda([]); Hud.gelap(0, .2); pemain.senter_nyala = false
	tua = Orang.buat("kokitua", .99); add_child(tua); pemain.taruh(Vector3(10.5, 0, -21.9), PI); bar.gaya = "santai"; bar.langsung(); tua.position = Vector3(10.5, 0, -20.9); tua.rotation.y = PI; tua.gaya = "raih"; tua.langsung()
	for p in [Vector3(10.2, 1.7, -23.8)]: bg.lampu(p, "dfeecb", .8, 4.0)
	potong(Vector3(9.9, 1.5, -23.7), Vector3(10.45, 1.45, -21.6), 42, .8); await jeda(.5); ucap("ep05_13_bara"); await jeda(2.4)
	Suara.efek("kejut", 0); guncang(1.0); tua.position = Vector3(10.42, 0, -21.58); bar.takut = 1; tua.langsung(); Hud.gelap(.55, .1); await jeda(.7); await ucap("ep06_01_bara")
	# ternyata menolong
	pemain.taruh(Vector3(9.95, 0, -22.35), .9); bar.gaya = "jongkok"; bar.takut = .6; bar.langsung(); tua.position = Vector3(10.95, 0, -21.95); tua.rotation.y = -2.0; tua.gaya = "berlutut"; tua.langsung(); Hud.gelap(0, .6)
	potong(Vector3(9.2, 1.35, -21.1), Vector3(10.6, .85, -22.2), 44, .6); await ucap("ep06_03_bara")
	potong(Vector3(10.15, 1.12, -22.5), Vector3(10.92, 1.02, -21.95), 40, .5); tua.angguk = -.05; await ucap("ep06_04_bara", null); tua.bicara = 0; tua.takut = 3.5; await ucap("ep06_05_bara"); tua.takut = .4; await ucap("ep06_06_bara")
	var pis := Node3D.new(); var pb2 := Bangun.new(pis); pb2.kotak(Vector3(-.012, -.05, -.012), Vector3(.012, .05, .012), "3a2a20", "kayu"); pb2.kotak(Vector3(-.003, .05, -.016), Vector3(.003, .22, .016), "c9d0d0", "baja"); add_child(pis); pb2.selesai(); tua.pegang(pis, "aR_h", Vector3(0, -.09, .04), Vector3(1.2, 0, 0)); tua.gaya = "kerja"; tua.angguk = .35; Suara.musik("m_gelap", -8); await ucap("ep06_07_bara")
	tua.gaya = "berlutut"; pis.visible = false
	perintah("Foto lengannya"); var g := gambar("lengan.jpg", Vector2(1.55, .87), Vector3(-.30, 0, .03)); await tekan("kilat", "Foto"); perintah(""); cahaya_kilat(); await jeda(.1)
	Permainan.bukti[5] = true; Permainan.simpan(); Hud.benda_tutup(); Suara.efek("bukti", -4); await Hud.foto(load("res://tekstur/lengan.jpg"), 6, Permainan.NAMA_BUKTI[5], "PULAU SUNYI.")
	_garuda([[Vector3(5.2, 0, -20.9), []], [Vector3(4.0, 0, -20.4), []]]); for q in gar: q.keadaan = Penjaga.DIAM; q.rotation.y = 1.5; q.orang.gaya = "sorot"; q.orang.langsung()
	Suara.musik(""); potong(Vector3(8.1, 1.3, -22.4), Vector3(5.0, 1.45, -20.8), 46, .8); await ucap("ep06_09_garuda")
	# tembakan: hanya layar putih, bunyi, dan topinya jatuh
	potong(Vector3(9.35, 1.0, -22.9), Vector3(10.0, .98, -22.35), 42, .8); bar.rotation.y = -2.3; await jeda(.5); Suara.efek("tembak", 4); Hud.kilatan(.5); guncang(1.6); Hud.luka(.32, .05); bar.takut = 1; bar.gaya = "tutup"; Suara.efek("denging", -2); tua.gaya = "rebah"; tua.position = Vector3(11.0, 0, -22.9); tua.langsung(); await jeda(1.3); noda(Vector3(10.9, .014, -22.5), 1.6)
	await ucap("ep06_10_bara"); tua.visible = false

func kejaran() -> void:
	adegan(); _luar(false); Hud.luka(.10, .3); Hud.gelap(0, .15); pemain.senter_nyala = true; bar.gaya = "senter"; bar.takut = 0; if tua: tua.visible = false
	Permainan.kilat = maxi(2, Permainan.kilat); kejar_terus = true; pemain.licin = true
	_garuda([[Vector3(5.6, 0, -21.3), []], [Vector3(4.2, 0, -20.6), []]]); pemain.taruh(Vector3(11.2, 0, -22.9), PI / 2); bar.langsung()
	Suara.musik("m_kejar", -4); main("LARI!"); for g in gar: g.kejar(g == gar[0]); g.v_kejar = 3.75 if g == gar[0] else 3.55
	ucap("ep06_11_bara"); uji_lari = true
	await sampai(Vector3(14, 0, -18), 2.2); await sampai(Vector3(14, 0, 6.4), 2.0); tujuan("Jangan berhenti. Lantainya licin"); ucap("ep06_12_bara")
	await sampai(Vector3(18, 0, 6.2), 2.0); await sampai(Vector3(18, 0, -22.9), 2.0); tujuan("Pintu keluar di ujung lorong")
	await sampai(Vector3(22, 0, -22.9), 2.0); await sampai(Vector3(22, 0, 10.8), 1.6)
	uji_lari = false; adegan(); _garuda([]); pemain.licin = false; await Hud.gelap(1, .2); Hud.luka(0, .2); _luar(true); Suara.musik("")
	pemain.taruh(Vector3(-9.5, 0, 27.0), .5); pemain.senter_nyala = false; bar.gaya = "jongkok"; bar.takut = .6; bar.langsung(); bg.lampu(Vector3(-8.2, 1.9, 28.6), "9ab8f0", 1.3, 4.5)
	potong(Vector3(-8.3, 1.15, 28.9), Vector3(-9.5, .95, 27.0), 40, .7); Hud.gelap(0, 1.0); geser(Vector3(-8.7, 1.08, 28.3), Vector3(-9.5, .98, 27.0), 36, 7); await jeda(1.0); await ucap("ep06_13_bara", bar); await jeda(.6); await Hud.gelap(1, 1.2)
