extends BabDasar
## BAB 4: Kampung Tersenyum. Tanpa kejaran: tegangnya dari keharusan berjalan pelan.

var bar: Orang
var sari: Orang
var anak: Orang
var layar: Array = []
var terang: Array = []          ## [posisi, jari-jari] tempat yang terang untuk si anak
var ikut := false
var _berhenti := 0.0
var _ditegur := 0
var _sapa := 6.0
var _gandeng := false

func bagian() -> Array: return [pulang, tanpa_kabel, bu_sari, antar]

func bangun() -> void:
	bar = pemain.orang; kam.far = 62; kuat_kilat = 3.2
	Kampung.bangun(bg, true, false, 2); batas = Rect2(-13.15, -66.5, 26.3, 74); batas_teks = "Belum. Masih ada yang harus kukerjakan di sini."
	_isi_rumah()
	for q in [[-3.1, 1.0, -21.0, 1], [3.1, 1.0, -31.5, -1], [-3.1, 1.0, -41.6, 1], [3.1, 1.0, -52.0, -1]]:   # TV di teras, menghadap jalan
		var x: float = q[0] + .35 * q[3]; bg.kotak(Vector3(x - .28, 0, q[2] - .42), Vector3(x + .28, .6, q[2] + .42), "7d5432", "kayu", true); bg.kotak(Vector3(x - .26, .6, q[2] - .36), Vector3(x + .26, 1.13, q[2] + .36), "3a2a22", "kayu")
		layar.append(tv(Vector3(x + .27 * q[3], .87, q[2]), Vector2(.60, .45), PI / 2 * q[3])); bg.lampu(Vector3(x + .9 * q[3], 1.0, q[2]), "ff4a3a", 1.1, 4.5); Suara.putar3d("tv", layar[-1], -10, 9)
	for q in [[0, 3.2, -6, "ffb766", 1.4, 8], [0, 3.2, -26, "ffb766", 1.3, 8.5], [0, 3.2, -46, "ffb766", 1.3, 8.5], [11.7, 2.4, -25.8, "ffb766", 1.0, 6.5], [11.7, 2.4, -46, "ffb766", 1.0, 6.5], [0, 3.2, -60, "ffd9a0", 1.3, 8]]:
		bg.lampu(Vector3(q[0], q[1], q[2]), q[3], q[4], q[5], .9); terang.append([Vector3(q[0], 0, q[2]), q[5] * .68])
		if q[0] == 0: bg.silinder(Vector3(2.5, 3.3, q[2]), Vector3(.1, 3.4, q[2]), .02, .02, "3a3a3a", "baja", 5); bg.silinder(Vector3(0, 3.28, q[2]), Vector3(0, 3.38, q[2]), .16, .05, "3a4a42", "baja", 10); bg.silinder(Vector3(2.5, 0, q[2]), Vector3(2.5, 3.4, q[2]), .05, .04, "4d4238", "kayu", 6)
	siapkan_kisi(Rect2(-13.5, -68, 27, 76), .5); warga_peka = true; tertangkap_teks = "MEREKA TERSENYUM PADAMU"
	suasana("150c14", "7a6488", .50, .016, .26, "c090b0"); pemain.bahan_langkah = "langkah_tanah"
	_warga()

func _isi_rumah() -> void:
	var b := bg; var K := func(x0, y0, z0, x1, y1, z1, c, m := "polos", pd := false): b.kotak(Vector3(x0, y0, z0), Vector3(x1, y1, z1), c, m, pd)
	# rumah Pak Darmo: kosong, dindingnya dicat merah basah
	for q in [[-9.87, -14.0, -9.86, -7.4]]: K.call(q[0], .1, q[1], q[2], 2.6, q[3], "7e1712", "ubinb")
	K.call(-9.8, 0, -14.08, -5.0, 2.5, -14.06, "7e1712", "ubinb")
	K.call(-9.7, 0, -11.4, -9.1, .70, -10.0, "7d5432", "kayu", true); K.call(-9.68, .70, -11.12, -9.18, 1.24, -10.28, "3a2a22", "kayu")
	layar.append(tv(Vector3(-9.165, .97, -10.7), Vector2(.68, .46), PI / 2)); b.lampu(Vector3(-8.2, 1.2, -10.7), "ff3a2c", 2.0, 6.0, .8)
	# kabel tercabut di lantai
	var a := Vector3(-9.1, .04, -10.0)
	for i in 9: var c := Vector3(-9.0 + i * .13, .045, -9.95 + .16 * sin(i * 1.1)); b.silinder(a, c, .012, .012, "111111", "polos", 5); a = c
	b.putar(a + Vector3(.03, .01, 0), Vector3(.07, .035, .045), "e8e2d2", "polos", Basis(Vector3.UP, .5)); for s in [-.011, .011]: b.silinder(a + Vector3(.06, .01, s + .01), a + Vector3(.10, .01, s + .02), .004, .004, "c9b060", "baja", 5)
	K.call(-7.4, .43, -13.2, -6.9, .47, -12.7, "9a6a40", "kayu"); for p in [[-7.38, -13.18], [-6.95, -13.18], [-7.38, -12.75], [-6.95, -12.75]]: K.call(p[0], 0, p[1], p[0] + .04, .43, p[1] + .04, "6b452c", "kayu")
	b.silinder(Vector3(-5.2, .03, -13.3), Vector3(-5.2, .38, -13.3), .16, .18, "b9b9b0", "baja", 14); b.silinder(Vector3(-5.2, .33, -13.3), Vector3(-5.2, .35, -13.3), .165, .165, "7e1712", "ubinb", 14)
	b.noda(Vector3(-5.6, .045, -12.6), 1.0, Color(.42, .05, .04, .9))
	# rumah Bu Sari: meja makan, TV, tikar
	K.call(6.0, .70, -11.5, 7.4, .74, -10.3, "9a6a40", "kayu"); b.solid(AABB(Vector3(6.0, 0, -11.5), Vector3(1.4, .74, 1.2)))
	for p in [[6.05, -11.45], [7.3, -11.45], [6.05, -10.4], [7.3, -10.4]]: K.call(p[0], 0, p[1], p[0] + .05, .70, p[1] + .05, "6b452c", "kayu")
	for q in [[6.4, -10.7, .2], [6.75, -11.15, -.3]]: b.putar(Vector3(q[0], .775, q[1]), Vector3(.30, .055, .22), "efe9da", "kardus", Basis(Vector3.UP, q[2])); b.putar(Vector3(q[0], .804, q[1]), Vector3(.24, .004, .17), "f2efe6", "polos", Basis(Vector3.UP, q[2]))
	for i in 46: b.putar(Vector3(6.45 + b.acak() * .7, .75, -11.0 + b.acak() * .6), Vector3(.012, .008, .022), "f6f3ea", "polos", Basis(Vector3.UP, b.acak() * 3))
	K.call(9.3, 0, -11.4, 9.85, .70, -10.0, "7d5432", "kayu", true); K.call(9.34, .70, -11.12, 9.82, 1.24, -10.28, "3a2a22", "kayu"); layar.append(tv(Vector3(9.325, .97, -10.7), Vector2(.68, .46), -PI / 2)); b.lampu(Vector3(8.4, 1.3, -10.7), "ff5a48", 1.3, 5.0, .8); b.lampu(Vector3(6.2, 2.3, -11.6), "ffd9a8", 1.0, 5.0, .9)
	K.call(4.0, .03, -13.6, 6.2, .05, -12.2, "a8864a", "kain"); K.call(8.2, 0, -13.9, 9.8, .45, -12.6, "9a6a40", "kayu", true); K.call(8.22, .45, -13.88, 9.78, .55, -12.62, "8a5a70", "kain"); b.papan("bapak.jpg", Vector3(6.7, 1.9, -14.07), Vector2(.7, .9)); b.papan("foto.jpg", Vector3(5.0, 1.7, -7.33), Vector2(.4, .3), PI)

func _warga() -> void:
	var n := 0
	for q in [[-1.9, -56.5, .9], [2.0, -51.0, -1.2], [-.6, -45.5, .0], [1.5, -40.5, -.6], [-2.0, -34.5, 1.2], [.9, -30.0, .2], [-1.2, -23.6, .5], [1.9, -18.0, -1.0], [-1.7, -12.9, 1.4], [1.0, -6.5, .1], [11.3, -33.0, 2.6], [12.2, -50.5, .3]]:
		var w := Penjaga.buat(self, ["warga1", "warga2", "warga3", "warga4"][n % 4], Vector3(q[0], 0, q[1]), [], .97 + .02 * (n % 4)); w.warga = true; w.buta = true; w.kebal_kilat = true; w.sudut_awal = q[2]; w.rotation.y = q[2]; w.gaya_jalan = "hormat" if n % 3 == 0 else "santai"; w.gaya_kejar = "raih"; w.orang.gaya = w.gaya_jalan; w.orang.senyum = 1.5; w.orang.rinci = true; w.orang.badan.visibility_range_end = 30; w.v_kejar = 4.15; w.jarak_tangkap = 1.1; n += 1
	hantam_kilat = func():
		if _ditegur == 0 and not film: _ditegur = 1; teks("BARA", "Tidak mempan. Mereka tidak berkedip.")

func _process(dt: float) -> void:
	super(dt)
	if film: return
	if ikut: _anak(minf(dt, .1))
	# mereka diam, hanya kepalanya yang mengikuti
	for w in penjaga:
		if w.keadaan == Penjaga.PATROLI:
			var k := pemain.global_position - w.global_position; var d := k.length()
			w.orang.toleh = clampf(wrapf(atan2(k.x, k.z) - w.rotation.y, -PI, PI), -1.25, 1.25) if d < 7.5 else 0.0
	_sapa -= dt
	if _sapa < 0:
		_sapa = randf_range(6.5, 11.0); var w: Penjaga = null
		for q in penjaga: if w == null or q.global_position.distance_to(pemain.global_position) < w.global_position.distance_to(pemain.global_position): w = q
		if w and w.global_position.distance_to(pemain.global_position) < 14:
			w.orang.bicara = 2.5; var s := Suara.putar3d("ep08_04_monster", w, -7, 9, true); s.stream.loop = false; s.pitch_scale = randf_range(.9, 1.12); s.finished.connect(s.queue_free)

func _terang(p: Vector3) -> bool:
	for t in terang: if Vector2(p.x - t[0].x, p.z - t[0].z).length() < t[1]: return true
	return false

func _anak(dt: float) -> void:
	var p := anak.global_position; var k := pemain.global_position - p; k.y = 0; var d := k.length()
	var gelap := not _terang(p); var mau := d > 1.15 and d < (3.3 if gelap else 7.0)
	anak.takut = lerpf(anak.takut, .9 if gelap and d > 2.0 else .25, dt * 3); anak.gaya = "takut" if gelap and d > 3.3 else "santai"
	if mau:
		var r := rute(p, pemain.global_position); var q := r[0] if r.size() else pemain.global_position; var a := q - p; a.y = 0
		if a.length() < .3 and r.size() > 1: a = r[1] - p; a.y = 0
		anak.rotation.y = lerp_angle(anak.rotation.y, atan2(a.x, a.z), 1 - exp(-dt * 7)); anak.global_position += a.normalized() * minf((1.45 if gelap else 1.7) * dt, a.length()); _berhenti = 0
	else:
		if d > .2: anak.rotation.y = lerp_angle(anak.rotation.y, atan2(k.x, k.z), 1 - exp(-dt * 4))
		if d > 2.6:
			_berhenti += dt
			if _berhenti > 2.2: _berhenti = -9.0; teks("ANAK", ["Gelap, Kak.", "Kak, tunggu.", "Aku takut, Kak."][randi() % 3], anak)

func _mulai(musik: String) -> void:
	adegan(); pemain.senter_nyala = false; bar.gaya = "santai"; Suara.latar("jangkrik", -18); Suara.latar("tv", -24); Suara.musik(musik, -10); Hud.mata_selalu(true)

func pulang() -> void:
	_mulai("m_gelap"); Hud.gelap(1, 0); pemain.taruh(Vector3(0, 0, -64.5), 0); bar.langsung()
	for l in layar: l.mode = 1
	potong(Vector3(1.3, 1.9, -67.5), Vector3(0, 2.0, -56), 50, .7); Hud.gelap(0, 1.4); geser(Vector3(1.0, 1.7, -66.4), Vector3(0, 1.8, -56), 46, 7); await ucap("ep07_01_bara"); ucap("ep07_03_jenderal")
	potong(Vector3(-1.2, 1.6, -54.6), Vector3(-1.9, 1.58, -56.5), 38, .5); await jeda(3.2); potong(Vector3(.8, 1.62, -46.8 + 3.2), Vector3(-.6, 1.58, -45.5), 42, .5); await jeda(3.0)
	main("Pulang. Ambil barang Ayah. Jangan lari")
	await jeda(1.0); teks("BARA", "Selama aku berjalan, mereka diam.")
	await lewat([Vector3(-.4, 0, -26), Vector3(-1.6, 0, -13.2), Vector3(-2.4, 0, -5.2), Vector3(-4.8, 0, -4.4)], 1.7, {0: func(): ucap("ep07_04_bara"), 1: func(): _rumah_darmo()})
	tujuan("Masuk ke rumah. Cari barang Ayah di dekat kardus")
	var p := periksa(Vector3(-5.7, .68, 3.25), "Barang Ayah", Callable(), true); lihat(Vector3(-3.2, 1.3, 3.0), "Kamar Lintang", "", "Posternya masih di sana. Kasurnya masih rapi.", 2.0); lihat(Vector3(-7.4, .9, .5), "Meja makan", "", "Dua piring. Tidak jadi dipakai.")
	await tunggu(p)
	adegan(); bar.gaya = "berlutut"; pemain.taruh(Vector3(-5.5, 0, 2.5), -.25); bar.langsung(); potong(Vector3(-4.3, 1.15, 3.35), Vector3(-5.45, .85, 2.75), 44, .6); await jeda(.6); await teks("BARA", "Buku catatan Ayah. Dia menulis soal pabrik beras. Sepuluh tahun lalu.", bar); Suara.efek("kertas", -2); await teks("BARA", "Halaman terakhirnya disobek.", bar); bar.gaya = "santai"

func _rumah_darmo() -> void:
	if Permainan.tanda.get("sandal", false): teks("BARA", "Rumah Pak Darmo. Aku sudah menemukan sandalnya.")
	else: teks("BARA", "Rumah Pak Darmo kosong. Pintunya terbuka.")

func tanpa_kabel() -> void:
	_mulai("m_gelap"); for l in layar: l.mode = 1
	Hud.gelap(0, .3); pemain.taruh(Vector3(-5.6, 0, 2.0), PI); bar.langsung(); Suara.efek3d("tv", Vector3(-9, 1, -10.7), 6, 30)
	main("Ada suara dari rumah Pak Darmo. Periksa")
	await sampai(Vector3(-6.0, 0, -10.7), 2.0); ucap("ep07_12_bara")
	lihat(Vector3(-5.2, .4, -13.3), "Ember cat", "", "Catnya merah. Baunya bukan cat.")
	var f := periksa(Vector3(-9.0, .5, -10.3), "Foto TV dan kabelnya", Callable(), true, "F", 3.2); await tunggu(f)
	adegan(); bar.visible = false; potong(Vector3(-7.0, 1.15, -9.6), Vector3(-9.1, .62, -10.6), 42, .3); await bukti(7, "Kabelnya tergeletak di lantai. Layarnya tetap menyala."); bar.visible = true
	pemain.taruh(Vector3(-7.2, 0, -10.7), -PI / 2); bar.langsung(); potong(Vector3(-7.9, 1.05, -10.5), Vector3(-9.17, .97, -10.7), 34, .4); await ucap("ep07_05_bara")
	layar[4].mode = 2; Suara.efek("kejut", -4); guncang(.3); geser(Vector3(-8.5, 1.0, -10.65), Vector3(-9.17, .97, -10.7), 34, 4); await ucap("ep07_08_jenderal"); await jeda(.4)
	Suara.efek3d("jerit_makhluk", Vector3(8, 1, -10), -14, 30, 1.7); await teks("BARA", "Itu suara anak Bu Sari."); layar[4].mode = 1

func bu_sari() -> void:
	_mulai("m_gelap"); for l in layar: l.mode = 1
	Hud.gelap(0, .3); _keluarga(); pemain.taruh(Vector3(-4.4, 0, -10.7), PI / 2); bar.langsung()
	main("Pergi ke rumah Bu Sari di seberang jalan"); await sampai(Vector3(4.2, 0, -10.7), 1.3)
	adegan(); pemain.taruh(Vector3(4.3, 0, -10.7), PI / 2); bar.langsung()
	potong(Vector3(4.6, 1.5, -9.5), Vector3(6.9, 1.2, -11.9), 46, .6); await ucap("ep08_01_bara"); sari.bicara = 4
	potong(Vector3(6.55, 1.5, -10.95), Vector3(6.75, 1.50, -11.95), 34, .5); await ucap("ep08_04_monster", sari, "BU SARI")
	potong(Vector3(5.9, 1.25, -10.7), Vector3(7.1, 1.02, -11.9), 50, .6); await ucap("ep08_08_bara", null); await ucap("ep08_09_monster", sari, "BU SARI"); sari.toleh = 0
	potong(Vector3(4.9, 1.45, -11.6), Vector3(4.3, 1.45, -10.7), 38, .5); await teks("BARA", "Jangan dimakan. Ikut Kakak. Pelan-pelan.", bar)
	main("Foto nasinya, lalu ajak anak itu"); var f := periksa(Vector3(6.55, .85, -10.9), "Foto sisa nasi", Callable(), true, "F", 2.4); await tunggu(f)
	adegan(); bar.visible = false; potong(Vector3(5.9, 1.25, -10.1), Vector3(6.6, .78, -10.95), 40, .3); await bukti(8, "Dua kotak. Dia menghabiskannya siang tadi."); bar.visible = true
	main("Ajak anak itu"); var p := periksa(anak.global_position + Vector3(0, .8, 0), "Ulurkan tangan", Callable(), true, "E", 2.0); await tunggu(p)
	adegan(); pemain.taruh(Vector3(8.15, 0, -11.95), -PI / 2); bar.gaya = "berlutut"; bar.langsung(); anak.rotation.y = 1.4; anak.gaya = "santai"; potong(Vector3(8.6, 1.15, -11.35), Vector3(7.45, .98, -11.87), 40, .6); anak.toleh = 0; await teks("ANAK", "Ibu kapan berhenti senyum, Kak?", anak); potong(Vector3(7.0, 1.0, -11.35), Vector3(8.1, .92, -11.95), 42, .5); await jeda(.6); await teks("BARA", "Pegang jaketku. Jangan lari, ya.", bar)

func _keluarga() -> void:
	if sari: return
	sari = Orang.buat("busari", .98); add_child(sari); sari.position = Vector3(6.75, 0, -11.95); sari.rotation.y = .1; sari.gaya = "hormat"; sari.senyum = 1.9; sari.langsung(); anak = Orang.buat("anak", .76); add_child(anak); anak.position = Vector3(7.5, 0, -11.85); anak.rotation.y = -1.5; anak.gaya = "raih"; anak.takut = .8; anak.langsung(); bg.solid(AABB(Vector3(6.5, 0, -12.2), Vector3(.5, 1.5, .5)))

func antar() -> void:
	_mulai("m_sembunyi"); _keluarga(); Hud.gelap(0, .4); for l in layar: l.mode = 2
	pemain.taruh(Vector3(4.4, 0, -10.7), -PI / 2); bar.langsung(); anak.position = Vector3(5.4, 0, -10.3); anak.rotation.y = -PI / 2; anak.gaya = "santai"; anak.toleh = 0; anak.langsung(); anak.langkah_bunyi = "langkah_tanah"; anak.langkah_db = -24; ikut = true; teman = anak; pemain.laju_kali = .82; pemain.senter_nyala = true
	# sekarang mereka menutup jalan utama: harus lewat gang
	var n := 0
	for q in [[-1.2, -17.0], [-.2, -17.6], [.8, -17.1], [1.7, -17.8]]: penjaga[n + 2].global_position = Vector3(q[0], 0, q[1]); penjaga[n + 2].rumah = Vector3(q[0], 0, q[1]); penjaga[n + 2].sudut_awal = 0; n += 1
	batas_teks = "Tunggu. Dia tertinggal."
	main("Antar anak itu keluar lewat gapura atau pagar bolong")
	Hud.besar("Di tempat gelap dia hanya mau jalan kalau kamu dekat", 24, 4.5)
	get_tree().create_timer(14.0).timeout.connect(func(): if ikut and not film: ucap("ep08_13_bara"))
	while true:
		await keluar_lewat(Kampung.pintu(Vector3.ZERO, 2), Rect2(-13.5, -62.2, 27, 78))
		if anak.global_position.distance_to(pemain.global_position) < 3.2: break
		mentok(); sasaran = anak.global_position
		while anak.global_position.distance_to(pemain.global_position) > 3.0: sasaran = anak.global_position; await get_tree().physics_frame
	sasaran = null; ikut = false; teman = null; adegan(); pemain.laju_kali = 1; await Hud.gelap(1, .4); pemain.taruh(Vector3(.5, 0, -65.2), PI - .5); bar.gaya = "berlutut"; bar.langsung(); anak.position = Vector3(.2, 0, -66.0); anak.rotation.y = .35; anak.gaya = "santai"; anak.takut = .3; anak.langsung(); pemain.senter_nyala = false
	bg.lampu(Vector3(-.9, 1.9, -64.9), "ffd9a8", 1.1, 4.5); potong(Vector3(-1.5, 1.05, -65.1), Vector3(.35, .80, -65.6), 42, .6); Hud.gelap(0, .8); Suara.musik("m_lintang", -7)
	await teks("BARA", "Rumah bibimu di seberang rel, kan? Lampunya kelihatan dari sini.", bar); await teks("ANAK", "Kakak tidak ikut?", anak); await teks("BARA", "Aku harus jemput adikku dulu.", bar)
	anak.jalan_ke(Vector3(-1.5, 0, -71.5), 1.2); potong(Vector3(1.4, 1.5, -63.6), Vector3(-.6, .9, -69), 46, .7); await jeda(2.4); Suara.efek3d("geram", Vector3(0, 0, -72), -6, 30); await jeda(1.4); await Hud.gelap(1, 1.2)
