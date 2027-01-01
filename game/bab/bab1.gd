extends BabDasar
## BAB 1: Surat Sukarela. Kantor polisi pagi, lalu Kampung Lirih malam.

const K := Vector3(200, 0, 0)       ## letak kampung, jauh dari kantor supaya tidak ikut digambar
var pol: Orang
var bar: Orang
var karung: MeshInstance3D
var darah_ubin: MeshInstance3D
var tanpa_tangkap := false
var _gerak_karung := 0.0
var lampu_kampung: Array = []
var benda_kampung: Node3D
var hj: MeshInstance3D

func bagian() -> Array: return [kantor, karungnya, malam]

func bangun() -> void:
	bar = pemain.orang
	_kantor(); kuat_kilat = 4.0; isi_kuat = 0.0
	benda_kampung = Node3D.new(); add_child(benda_kampung); benda_kampung.position = K
	var b := Bangun.new(benda_kampung, 7); Kampung.bangun(b); b.selesai()
	# kisi kampung memakai koordinat dunia
	for a in b.padat: bg.padat.append(AABB(a.position + K, a.size))
	benda_kampung.visible = false

func _kantor() -> void:
	var k := func(a: Vector3, c: Vector3, w: Variant, m := "polos", pd := false): bg.kotak(a, c, w, m, pd)
	k.call(Vector3(-4, -.2, -3.6), Vector3(4, 0, 4.2), "e9e6de", "ubinb", true); k.call(Vector3(-4, 3.1, -3.6), Vector3(4, 3.2, 4.2), "b9b6aa", "plester")
	var D := func(x0, z0, x1, z1, y0 := 0.0, y1 := 3.1):
		if y0 < 1.15: k.call(Vector3(x0, y0, z0), Vector3(x1, minf(1.15, y1), z1), "63787c", "plester")
		if y1 > 1.15: k.call(Vector3(x0, maxf(1.15, y0), z0), Vector3(x1, y1, z1), "ccd0c6", "plester")
		bg.solid(AABB(Vector3(x0, y0, z0), Vector3(x1 - x0, y1 - y0, z1 - z0)))
	D.call(-4.1, -3.7, 4.1, -3.5); D.call(-4.1, 4.1, 4.1, 4.3); D.call(3.95, -3.6, 4.15, 4.2); D.call(-4.15, -3.6, -3.95, -1.4); D.call(-4.15, .8, -3.95, 4.2); D.call(-4.15, -1.4, -3.95, .8, 0, 1.15); D.call(-4.15, -1.4, -3.95, .8, 2.45)
	k.call(Vector3(-4.05, 1.15, -1.4), Vector3(-4.03, 2.45, .8), "dfe6e2", "nyala")
	for i in 6: k.call(Vector3(-4.0, 1.15, -1.4 + i * .44 - .012), Vector3(-3.97, 2.45, -1.4 + i * .44 + .012), "3a3f42", "baja")
	k.call(Vector3(-4.02, 1.78, -1.4), Vector3(-3.95, 1.82, .8), "3a3f42", "baja"); k.call(Vector3(-4.1, 1.08, -1.5), Vector3(-3.88, 1.15, .9), "8a8f8c", "kayu")
	# meja lapor
	k.call(Vector3(-1.25, 0, -.75), Vector3(1.15, .76, -.05), "6e4a2e", "kayu", true); k.call(Vector3(-1.32, .76, -.82), Vector3(1.22, .81, .02), "8a6040", "kayu")
	k.call(Vector3(-1.1, .1, -.045), Vector3(1.0, .68, -.03), "7d5534", "kayu")
	for q in [[-1.0, -.5, .10], [-.95, -.52, .17], [-1.02, -.48, .23]]: bg.putar(Vector3(q[0], .78 + q[2], q[1]), Vector3(.30, .06, .22), ["b9a070", "8a4a3a", "cfc5a8"][int(q[2] * 10) % 3], "kardus", Basis(Vector3.UP, q[2] * 2 - .3))
	bg.silinder(Vector3(.85, .81, -.5), Vector3(.85, .92, -.5), .04, .045, "3a5a6a"); for i in 3: bg.silinder(Vector3(.85, .84, -.5), Vector3(.83 + i * .02, 1.0, -.48 - i * .02), .005, .005, ["1a3a8a", "a02020", "151515"][i], "polos", 5)
	k.call(Vector3(.42, .81, -.62), Vector3(.62, .90, -.48), "2a2c2e", "polos"); k.call(Vector3(.30, .81, -.25), Vector3(.38, .815, -.10), "20242a", "polos")
	k.call(Vector3(-.25, .44, -2.05), Vector3(.25, .50, -1.6), "2e3336", "kain"); k.call(Vector3(-.25, .5, -2.1), Vector3(.25, 1.05, -2.04), "2e3336", "kain"); bg.silinder(Vector3(0, 0, -1.82), Vector3(0, .44, -1.82), .04, .04, "55595c", "baja", 8)
	# lemari arsip (tempat stempel), bangku, papan
	for i in 3: k.call(Vector3(-3.6 + i * .62, 0, -3.5), Vector3(-3.02 + i * .62, 1.5, -2.95), "75808a", "baja", true); for j in 4: k.call(Vector3(-3.56 + i * .62, .06 + j * .36, -2.955), Vector3(-3.06 + i * .62, .38 + j * .36, -2.93), "828e98", "baja"); k.call(Vector3(-3.38 + i * .62, .22 + j * .36, -2.94), Vector3(-3.24 + i * .62, .25 + j * .36, -2.90), "3a3f42", "baja")
	for i in 4: bg.putar(Vector3(-3.3 + i * .5, 1.56 + .03 * (i % 2), -3.25), Vector3(.36, .12, .26), ["b9a070", "cfc5a8"][i % 2], "kardus", Basis(Vector3.UP, i * .5))
	for z in [1.2, 2.9]: k.call(Vector3(3.2, .40, z - .7), Vector3(3.75, .46, z + .7), "7d5534", "kayu", true); for s in [-.6, .6]: k.call(Vector3(3.25, 0, z + s - .03), Vector3(3.7, .4, z + s + .03), "55595c", "baja")
	bg.papan("bapak.jpg", Vector3(0, 2.25, -3.47), Vector2(.85, 1.1)); k.call(Vector3(-.47, 1.66, -3.5), Vector3(.47, 2.84, -3.48), "8a6a2a", "kayu"); bg.papan("papan_polisi.jpg", Vector3(0, 1.38, -3.47), Vector2(1.7, .42)); bg.papan("kalender.jpg", Vector3(-2.4, 2.1, -3.47), Vector2(.4, .56)); bg.papan("dicari.jpg", Vector3(3.94, 1.7, -1.0), Vector2(.5, .7), -PI / 2)
	bg.silinder(Vector3(2.9, 0, -3.1), Vector3(2.9, 2.5, -3.1), .02, .02, "b79a4a", "baja", 8); bg.silinder(Vector3(2.9, 0, -3.1), Vector3(2.9, .05, -3.1), .16, .14, "b79a4a", "baja", 12)
	for i in 4: bg.putar(Vector3(2.9 + .05 * i, 1.75 - .04 * i, -3.05 + .03 * (i % 2)), Vector3(.10, 1.25, .03), "a02a24" if i < 2 else "d8b23a", "kain", Basis(Vector3.BACK, .06 * i))
	for z in [-1.4, 1.8]: k.call(Vector3(-.9, 3.02, z - .07), Vector3(.9, 3.08, z + .07), "f2f6ee", "nyala")
	k.call(Vector3(1.1, 0, 4.06), Vector3(2.1, 2.1, 4.12), "4a5a5e", "kayu")
	pol = Orang.buat("polisi", 1.0); add_child(pol); pol.senyum = 1
	karung = Alat.karung(Color("cdb98c"), .98, 3, true); add_child(karung); karung.position = Vector3(1.75, 0, -1.95); bg.solid(AABB(Vector3(1.45, 0, -2.25), Vector3(.6, 1, .6)))
	for q in [[2.35, -2.7, 5], [3.0, -2.35, 9]]: Alat.karung_tetap(bg, Vector3(q[0], 0, q[1]), Vector3(0, q[2], 0), Color("bda97c"), .9, q[2])
	bg.solid(AABB(Vector3(2.1, 0, -3.0), Vector3(1.2, 1, 1.0)))
	darah_ubin = noda(Vector3(1.72, .012, -1.5), .1, Color(.30, .012, .012, .96)); darah_ubin.set_meta("luas", 0.0)
	bg.lampu(Vector3(0, 2.7, -1.2), "eef4e6", 1.5, 6.0, .9); bg.lampu(Vector3(-3.0, 1.9, -.2), "e8efe6", 1.3, 5.0, .8); bg.lampu(Vector3(.4, 2.6, 2.4), "eef4e6", 1.0, 5.0, .9)

func _process(dt: float) -> void:
	super(dt)
	if karung: var g := _gerak_karung; karung.rotation = Vector3(.06 * g * sin(_t * 9.0), karung.rotation.y, .09 * g * sin(_t * 6.3)); karung.scale = Vector3(1 + .05 * g * sin(_t * 8.0), 1 - .05 * g * absf(sin(_t * 5.0)), 1 + .05 * g * cos(_t * 7.0))

func _siang() -> void:
	suasana("aeb8b4", "c8d0cc", .62, 0); Suara.latar("lampu", -26); Suara.latar("hujan", -24)
	pemain.senter_nyala = false; bar.gaya = "santai"; pemain.jarak_kam = 1.5; pemain.boleh_lari = false; pemain.bahan_langkah = "langkah_beton"

func _tendang() -> void:
	pol.tendang = 0; var t := create_tween(); t.tween_property(pol, "tendang", -.35, .22); t.tween_property(pol, "tendang", 1.0, .10); t.tween_callback(func(): Suara.efek("tendang", 1); guncang(.25); karung.position.z -= .05); t.tween_property(pol, "tendang", 0.0, .3); await t.finished

func kantor() -> void:
	adegan(); Hud.gelap(1, 0); _siang()
	pemain.taruh(Vector3(-.05, 0, .62), PI); bar.langsung(); pol.position = Vector3(0, 0, -1.32); pol.rotation.y = 0; pol.gaya = "santai"; pol.langsung(); _gerak_karung = 0
	# HP: akun berubah sendiri
	gambar("hp_akun.jpg", Vector2(.62, 1.1)); potong(Vector3(-2.4, 1.7, 3.3), Vector3(.1, 1.2, -1.0), 48)
	await jeda(.5); Suara.efek("getar", -8); Hud.gelap(0, .8); await ucap("ep02_01_bara"); await ucap("ep02_03_bara"); Hud.benda_tutup()
	geser(Vector3(-1.9, 1.65, 2.5), Vector3(.2, 1.2, -1.1), 46, 6.0); await jeda(1.4)
	potong(Vector3(.42, 1.48, -.05), Vector3(0, 1.50, -1.32), 34, .5); pol.gaya = "tunjuk"; await ucap("ep03_03_pria", pol, "POLISI"); pol.gaya = "santai"
	potong(Vector3(-.50, 1.50, -.55), Vector3(-.05, 1.50, .62), 34, .5); await ucap("ep03_04_bara", bar)
	potong(Vector3(.42, 1.48, -.05), Vector3(0, 1.50, -1.32), 32, .5); pol.angguk = .08; await ucap("ep03_05_pria", pol, "POLISI"); pol.angguk = 0
	# karung bergerak
	potong(Vector3(.25, 1.35, .35), Vector3(1.75, .45, -1.95), 34, .6); _gerak_karung = 1; Suara.efek3d("karung", karung.position, 4); await jeda(.7); await ucap("ep03_06_bara")
	potong(Vector3(-.75, 1.62, 1.25), Vector3(.45, 1.15, -1.4), 44, .5)
	var p := await Hud.pilihan(["Tanya soal karung itu", "Diam"])
	Permainan.tanda["karung"] = p
	if p == 0:
		bar.gaya = "tunjuk"; bar.hadap(karung.position); await teks("BARA", "Karung itu isinya apa, Pak?", bar); bar.gaya = "santai"
		potong(Vector3(.42, 1.48, -.05), Vector3(0, 1.50, -1.32), 32, .5); await ucap("ep03_08_pria", pol, "POLISI")
	else: Suara.efek3d("karung", karung.position, 6); _gerak_karung = 1.6; potong(Vector3(.25, 1.35, .35), Vector3(1.75, .45, -1.95), 32, .6); await jeda(1.6)
	potong(Vector3(.35, 1.30, .55), Vector3(1.35, .85, -1.85), 42, .6)
	await pol.jalan_ke(Vector3(1.02, 0, -1.72), 1.3); pol.putar_ke(1.85); pol.toleh = -1.1; await jeda(.5)
	await _tendang(); _gerak_karung = .5; await jeda(.5); await _tendang(); _gerak_karung = 0
	await jeda(.7); pol.toleh = 0
	_merembes(3.0); potong(Vector3(1.0, .62, -.72), Vector3(1.72, .10, -1.75), 42, .5); await ucap("ep03_09_bara")
	pol.jalan_ke(Vector3(0, 0, -1.32), 1.4); await jeda(.9); pol.putar_ke(0)
	potong(Vector3(.22, 1.46, -.28), Vector3(0, 1.52, -1.32), 30, .4); await jeda(.4); await ucap("ep03_10_pria", pol, "POLISI")
	# tanda tangan
	var s := gambar("surat.jpg", Vector2(.82, 1.1)); Hud.L.tujuan_t.text = "Tanda tangan"; Hud.L.tujuan.visible = true
	await tekan("pakai", "Tanda tangan")
	var l := Label3D.new(); l.font = load("res://huruf/PlusJakartaSans-SemiBold.woff2"); l.font_size = 48; l.pixel_size = .0011; l.modulate = Color(.08, .10, .35); l.outline_size = 0; l.position = Vector3(.17, -.395, .004); l.rotation.z = .08; l.shaded = false; s.add_child(l)
	Suara.efek("pena", 0); ucap("ep03_11_bara")
	for i in 12: l.text = "Budi Santoso".left(i + 1); l.position += Vector3(randf_range(-.002, .002), randf_range(-.003, .003), 0); guncang(.10); await jeda(.19)
	await jeda(.6); await teks("BARA", "Bukan namaku. Dia tidak membacanya."); Hud.benda_tutup(); Hud.L.tujuan.visible = false

func _merembes(d: float) -> void: create_tween().tween_property(darah_ubin, "scale", Vector3(13, 1, 10), d).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)

func karungnya() -> void:
	adegan(); _siang(); _gerak_karung = 0; Hud.gelap(0, .3)
	if awal: darah_ubin.scale = Vector3(13, 1, 10)
	pemain.taruh(Vector3(-.05, 0, .62), PI); bar.gaya = "santai"; pol.position = Vector3(0, 0, -1.32); pol.rotation.y = 0; pol.gaya = "santai"; bar.langsung(); pol.langsung(); siapkan_kisi(Rect2(-4, -3.6, 8, 7.8), .25)
	potong(Vector3(-.95, 1.65, 1.5), Vector3(-.4, 1.1, -1.9), 50, .6); pol.jalan_ke(Vector3(-2.35, 0, -2.45), 1.6)
	await teks("POLISI", "Sebentar, Mas. Stempelnya.", pol); pol.putar_ke(PI); await jeda(.35); pol.gaya = "kerja"
	pemain.boleh_lari = true
	var lolos := [false]
	var p := periksa(Vector3(1.72, .55, -1.62), "Foto tulisan di karung", func(): lolos[0] = true, true, "F", 1.9)
	main("Foto tulisan di karung, sebelum dia berbalik"); sasaran = Vector3(1.9, 0, -.55); sasaran = p.global_position; sasaran_aksi = "F"
	Suara.efek("jantung", -2); var w := 8.0
	while w > 0 and not lolos[0]:
		Hud.tinggal_waktu = w; await get_tree().process_frame
		if get_tree().paused: continue
		w -= get_process_delta_time()
		if fmod(w, 1.0) < .035: Suara.efek("jantung", -6)
	Hud.tinggal_waktu = -1; sasaran = null
	if not lolos[0]:
		pol.gaya = "santai"; pol.hadap(pemain.global_position); await jeda(.1); tertangkap(pol); await jeda(30); return
	adegan(); bar.visible = false; potong(Vector3(1.60, .78, -.72), Vector3(1.75, .44, -1.95), 40, .2)
	await bukti(2, "Tulisannya: GUDANG BALAI KOTA. BARANG SITAAN.")
	bar.visible = true; pemain.taruh(Vector3(-.05, 0, .62), PI); pol.gaya = "santai"; pol.jalan_ke(Vector3(0, 0, -1.32), 1.5); potong(Vector3(-.95, 1.62, 1.35), Vector3(.1, 1.25, -1.5), 46, .5); await jeda(1.0); pol.putar_ke(0); await jeda(.5); Suara.efek("stempel", 2); guncang(.15)
	await teks("POLISI", "Beres. Semoga adiknya bahagia, Mas.", pol); await Hud.gelap(1, 1.0)

func malam() -> void:
	adegan(); Hud.gelap(1, 0); benda_kampung.visible = true; isi_kuat = .6; pol.visible = false; karung.visible = false
	suasana("0c1220", "55688f", .50, .016, .30); Suara.latar_henti("lampu"); Suara.latar_henti("hujan"); Suara.latar("jangkrik", -16); Suara.latar("angin", -20); Suara.musik("m_sembunyi", -12)
	kam.far = 60; siapkan_kisi(Rect2(K.x - 13.5, -62, 27, 70), .5); warga_peka = true; tertangkap_teks = "MEREKA MEMEGANGIMU"
	pemain.boleh_lari = true; pemain.senter_nyala = false; pemain.jarak_kam = 1.9; pemain.bahan_langkah = "langkah_tanah"; bar.gaya = "santai"
	var b2 := Bangun.new(self)
	for q in [[-2.2, 2.6, -5.5, "ffb766", 1.5, 7.5], [2.2, 2.6, -16.0, "ffb766", 1.3, 8], [-11.6, 2.3, -14.5, "7f9fe0", 1.0, 6.5], [1.5, 2.7, -28.3, "ffb766", 1.2, 7.5], [11.7, 2.4, -32, "7f9fe0", 1.0, 7], [11.7, 2.4, -46, "ffb766", 1.0, 7], [11.7, 2.2, -59.2, "ffc65a", 1.3, 6.5], [-12.4, 2.1, -25.8, "ffc65a", 1.4, 6], [-12.4, 2.1, -49.4, "ffc65a", 1.4, 6], [0, 3.1, -59.5, "ffc65a", 1.3, 7.5]]: b2.lampu(K + Vector3(q[0], q[1], q[2]), q[3], q[4], q[5], .9)
	# tetangga di jalan, semua menatap rumah Bara
	var n := 0
	for q in [[-1.3, -8.5], [1.0, -9.6], [-.2, -12.0], [1.6, -6.2], [-1.6, -5.0], [-.9, -16.2], [1.2, -18.6], [.2, -21.0]]:
		var w := _warga(n, Vector3(q[0], 0, q[1])); n += 1; w.jarak_lihat = 6.0; w.sudut_awal = atan2(-5.5 - q[0], -1.0 - q[1]); w.rotation.y = w.sudut_awal
	# yang berjaga di gang
	var a := _warga(1, Vector3(-8, 0, -15.6)); a.jalur = _jl([[-4.5, -15.6, 2.5], [-11.6, -15.6, 2.5]]); a.jarak_lihat = 6.5
	var c := _warga(4, Vector3(11.7, 0, -38.0)); c.jalur = _jl([[11.8, -47.5, 2.5], [11.8, -33.8, 2.0], [8.0, -35.6, 3.0]]); c.jarak_lihat = 6.5
	var d := _warga(3, Vector3(6, 0, -56)); d.jalur = _jl([[11.8, -56.6, 2.0], [0, -57.2, 2.0]]); d.jarak_lihat = 6.5
	for q in [[-10.5, -5.6, -10.5, -5.6], [-13.1, -11.6, -12.1, -10.4], [-11.4, -22.6, -10.4, -21.4], [10.3, -40.6, 11.4, -39.4], [12.0, -30.2, 13.0, -29.0], [12.0, -37.1, 13.0, -35.9], [10.5, -53.1, 11.5, -51.9], [2.0, -21.1, 3.1, -19.3], [10.6, -33.2, 10.6, -33.2], [12.9, -43.6, 12.9, -43.6]]: sembunyi(K.x + q[0], q[1], K.x + q[2], q[3], .95)
	# pembuka: HP mereka
	potong(K + Vector3(-2.2, 1.75, 2.2), K + Vector3(.1, 1.35, -9), 46, .8); pemain.taruh(K + Vector3(-11.5, 0, 3.2), PI); geser(K + Vector3(-1.9, 1.6, .2), K + Vector3(.1, 1.35, -9), 42, 9.0)
	Hud.gelap(0, 1.5); await ucap("ep02_08_bara")
	gambar("hp_bara.jpg", Vector2(.62, 1.1)); await ucap("ep02_11_bara"); Hud.benda_tutup()
	main("Keluar lewat gapura atau pagar bolong. Jangan lari"); pemain._ikut(1)
	# pintu keluar mana pun langsung melanjutkan cerita
	var q: Dictionary = await keluar_lewat(Kampung.pintu(K), Rect2(K.x - 13.5, -62.2, 27, 78))
	adegan(); Suara.efek("bukti", -10); await Hud.gelap(1, .25)
	var pos: Vector3 = q.p + q.n * 1.9; var sisi := Vector3(-q.n.z, 0, q.n.x)
	pemain.taruh(pos, atan2(q.n.x, q.n.z) + .25); bar.gaya = "santai"; bar.langsung(); potong(pos + q.n * 2.3 + sisi * .75 + Vector3(0, 1.5, 0), pos + Vector3(0, 1.42, 0) + sisi * .25, 42, .8); Hud.gelap(0, .5); await jeda(.5)
	await ucap("ep02_13_bara", bar); await teks("BARA", "Tulisan di karung itu: gudang balai kota. Aku mulai dari sana.", bar); await Hud.gelap(1, 1.0)

func _jl(a: Array) -> Array:
	var o := []
	for q in a: o.append(Vector4(K.x + q[0], 0, q[1], q[2]))
	return o

func _warga(i: int, p: Vector3) -> Penjaga:
	var w := Penjaga.buat(self, ["warga1", "warga2", "warga3", "warga4", "busari"][i % 5], K + p, [], .97 + .02 * (i % 4)); w.warga = true; w.gaya_jalan = "hp"; w.gaya_kejar = "raih"; w.orang.gaya = "hp"; w.v_jalan = .8; w.v_kejar = 3.9; w.jarak_tangkap = 1.1; w.kerucut = .55
	var h := Bangun.benda("hp"); w.orang.pegang(h, "aR_h", Vector3(0, -.085, .032), Vector3(PI - .15, PI, 0))
	var s := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(.066, .142); var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_texture = load("res://tekstur/hp_bara.jpg"); m.cull_mode = BaseMaterial3D.CULL_DISABLED; q.material = m; s.mesh = q; h.add_child(s); s.position.z = .0062
	# cahaya HP di wajah (murah: bidang tembus cahaya)
	var g := MeshInstance3D.new(); var gq := QuadMesh.new(); gq.size = Vector2(.7, .7); var gm := StandardMaterial3D.new(); gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; gm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; gm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; gm.albedo_texture = load("res://tekstur/cahaya.png"); gm.albedo_color = Color(.55, .7, 1, .35); g.mesh = gq; g.material_override = gm; w.orang.add_child(g); g.position = Vector3(0, 1.45, .28)
	return w
