extends BabDasar
## BAB 2: Gudang Sepatu. Jelajah, menemukan sepatu, sembunyi, lari.

var gd: Penjaga
var bar: Orang
var spt: Node3D
var kaki: Node3D
var lampu_ujung: OmniLight3D
var pintu_besi: Node3D
var pintu_depan: Node3D
var _lihat_n := 0
const LUAR := Vector3(120, 0, 0)

func bagian() -> Array: return [jelajah, sembunyikan, lari]

func bangun() -> void:
	bar = pemain.orang; kam.far = 70
	Gudang.bangun(bg)
	bg.kotak(Vector3(11.74, 0, 14.0), Vector3(11.8, 2.1, 15.1), "4b5a50", "baja"); bg.kotak(Vector3(11.70, 1.0, 14.1), Vector3(11.75, 1.06, 14.25), "b9b9b0", "baja")
	pintu_depan = Node3D.new(); add_child(pintu_depan); var b := Bangun.new(pintu_depan); b.kotak(Vector3(-2.05, .02, 16.68), Vector3(2.05, 3.42, 16.78), "6a7078", "seng"); for x in [-1.9, 0.0, 1.9]: b.kotak(Vector3(x - .05, .02, 16.64), Vector3(x + .05, 3.42, 16.69), "4a5058", "baja")
	b.kotak(Vector3(-.5, 1.0, 16.60), Vector3(-.3, 1.3, 16.66), "b98a30", "baja"); b.selesai(); b._tubuh.queue_free()
	bg.solid(AABB(Vector3(-2, 0, 16.7), Vector3(4, 3.4, .2)))
	pintu_besi = Node3D.new(); add_child(pintu_besi); b = Bangun.new(pintu_besi); b.kotak(Vector3(-9.1, 0, -20.78), Vector3(-7.3, 2.5, -20.70), "5a5048", "baja"); b.selesai(); b._tubuh.queue_free(); bg.kotak(Vector3(-9.1, 0, -20.82), Vector3(-7.3, 2.5, -20.79), "dfe8f0", "nyala")
	# benda yang bisa diperiksa
	_taruh("sepatu_kerja", Vector3(2.75, .925, 3.05), .5); _taruh("sepatu_kerja", Vector3(2.98, .925, 3.10), .8); _taruh("sepatu_bayi", Vector3(-2.1, .985, 11.6), .3); _taruh("sepatu_bayi", Vector3(-1.98, .985, 11.68), .9)
	_taruh("sandal", Vector3(-8.1, .01, -2.4), .3); _taruh("sandal", Vector3(-7.9, .01, -2.55), -.4)
	spt = Node3D.new(); add_child(spt); spt.position = Vector3(-1.4, .01, -6.9); spt.rotation.y = .7; var s := Bangun.benda("sepatu_lintang"); spt.add_child(s); var j := Bangun.benda("jepit"); j.name = "Jepit"; spt.add_child(j); j.position = Vector3(0, .095, .055); j.rotation = Vector3(-.9, 0, .25); j.scale = Vector3.ONE * 1.2
	kaki = Bangun.benda("sepatu_kaki"); add_child(kaki); kaki.visible = false
	for q in [[1.3, 2.55, 4.3, 3.6], [-2.6, 11.2, -1.5, 12.2], [-3.4, 10.9, -2.7, 11.7], [-2.9, 3.4, -1.7, 4.5], [2.4, 8.6, 4.4, 9.7], [-1.4, -3.6, -.4, -2.6], [-6.7, -7.0, -5.7, 7.7], [-10.4, -16, -9.4, 12], [6.1, 3.5, 7.1, 13.5], [10.1, 3.5, 11.1, 12.5]]: sembunyi(q[0], q[1], q[2], q[3], .85)
	for g in Gudang.GUNUNG: var r: float = g[2]; sembunyi(g[0] - r * .72, g[1] - r * .72, g[0] + r * .72, g[1] + r * .72, .8)
	siapkan_kisi(Rect2(-12, -21, 24, 38), .5)
	lampu_ujung = bg.lampu(Vector3(-8, 3.9, -17), "dfe8ff", 0.0, 13, .8)
	for q in [[9.5, 4.6, -8, 1.5], [9.5, 4.6, 7, 1.3], [-9, 4, 2, .5], [0, 5, -1, .8], [0, 4.6, 13.5, .7]]: bg.lampu(Vector3(q[0], q[1], q[2]), "6f95e0", q[3], 12, .8)
	# halaman luar untuk adegan penutup bab
	bg.kotak(LUAR + Vector3(-9, -.2, -4), LUAR + Vector3(9, 0, 12), "6a6a70", "aspal"); bg.kotak(LUAR + Vector3(-9, 0, -4.2), LUAR + Vector3(9, 3.2, -4), "aaa294", "plester"); bg.kotak(LUAR + Vector3(-9, 3.2, -4.2), LUAR + Vector3(9, 6, -4), "93a0ae", "seng"); bg.papan("papan_lumbung.jpg", LUAR + Vector3(-1.5, 3.6, -3.95), Vector2(3.8, 1.2))
	Alat.tong(bg, 117.6, -3.3); Alat.peti(bg, 121.6, -3.7, 122.8, -2.6, 1.0)
	suasana("0a101c", "5f7cb4", .34, .022); Suara.latar("hujan_seng", -10)

func _taruh(n: String, p: Vector3, y: float) -> Node3D:
	var o := Bangun.benda(n); add_child(o); o.position = p; o.rotation.y = y; return o

func jelajah() -> void:
	adegan(); Hud.gelap(1, 0); pemain.taruh(Vector3(10.9, 0, 14.5), -PI / 2); bar.gaya = "senter"; bar.langsung(); pemain.senter_nyala = false
	potong(Vector3(9.0, 1.5, 15.6), Vector3(10.9, 1.35, 14.5), 42, .8); Suara.efek("derit", -6); Hud.gelap(0, 1.2); await jeda(1.3)
	pemain.senter_nyala = true; Suara.efek("lampu", -10); await jeda(.8)
	# cahaya naik pelan di atas gunungan
	pemain.taruh(Vector3(1.6, 0, 0.2), 2.72); bar.angguk = .15; potong(Vector3(.6, 1.35, 2.2), Vector3(3.4, .9, -6.5), 50, .7); ucap("ep04_01_bara"); create_tween().tween_property(bar, "angguk", -.42, 4.5)
	await geser(Vector3(.5, 1.5, 2.6), Vector3(4.2, 4.0, -8.5), 54, 5.0)
	pemain.taruh(Vector3(10.0, 0, 14.5), -PI / 2); bar.angguk = 0; potong(Vector3(8.5, 1.55, 15.4), Vector3(10.0, 1.45, 14.5), 36, .6); await ucap("ep04_03_bara", bar)
	Suara.musik("m_gelap", -14)
	lihat_benda(Vector3(2.85, 1.0, 3.05), "Sepatu kerja", "sepatu_kerja", "Masih ada debu semen di solnya."); lihat_benda(Vector3(-2.05, 1.05, 11.65), "Sepatu bayi", "sepatu_bayi", "")
	var po := lihat(Vector3(-5.6, 1.7, 3.2), "Poster DICARI", "", "Fotonya jelek.", 2.0); po.dipakai.connect(func(): _hitung())
	if not Permainan.bukti[3]:
		var sd := periksa(Vector3(-8.0, .15, -2.45), "Sandal jepit", _sandal); sd.no_bukti = 4
	var p := periksa(Vector3(-1.4, .25, -6.9), "Periksa", Callable(), true)
	main("Cari jejak Lintang"); sasaran = p.global_position; sasaran_aksi = "E"
	while pemain.global_position.distance_to(p.global_position) > 4.2: await get_tree().physics_frame
	if not film: ucap("ep04_06_bara")
	await tunggu(p)
	# menemukannya
	adegan(); for i in interaksi: i.nyala = false
	pemain.taruh(Vector3(-1.25, 0, -6.05), PI); bar.gaya = "berlutut"; bar.angguk = .3; bar.langsung(); potong(Vector3(-2.4, .75, -6.2), Vector3(-1.35, .55, -6.6), 44, .6); await jeda(1.2)
	var n := Node3D.new(); var a := Bangun.benda("sepatu_lintang"); n.add_child(a); var j := Bangun.benda("jepit"); n.add_child(j); j.position = Vector3(0, .095, .055); j.rotation = Vector3(-.9, 0, .25); a.position.y = -.05; j.position.y -= .05; j.scale = Vector3.ONE * 1.2; spt.visible = false
	Suara.musik("m_lintang", -8); Hud.benda(n, 4.2, "", "", Vector3(.35, 0, 0), true); await jeda(2.0); await ucap("ep04_08_bara"); await jeda(.4); Hud.benda_tutup()
	potong(Vector3(-1.75, 1.0, -7.1), Vector3(-1.25, .98, -6.05), 36, .5); await jeda(.5); await ucap("ep04_07_bara", bar); spt.visible = true; bar.visible = false; potong(Vector3(-1.05, .55, -6.15), Vector3(-1.4, .06, -6.9), 34, .3); await bukti(3, "Darahnya sudah kering."); bar.visible = true; spt.visible = false

func lihat_benda(p: Vector3, label: String, n: String, isi: String) -> void:
	var i := periksa(p, label, func():
		adegan(); benda(n, 3.2, "", "", Vector3(.3, 0, 0), 3.2)
		if isi != "": await teks("BARA", isi)
		else: await jeda(2.6)
		Hud._foto_tutup = true; Hud.lewati = true; await jeda(.8)
		main(); _hitung())
	i.sekali = true

func _hitung() -> void:
	_lihat_n += 1
	if _lihat_n == 2: await jeda(.6); if not film: ucap("ep04_05_bara")

func _sandal() -> void:
	var s := [sasaran, sasaran_aksi]; adegan(); benda("sandal", 3.6, "", "Ditulis pakai spidol: PAK DARMO", Vector3(.9, 0, 0), 3.4); await ucap("ep04_04_bara"); Hud.lewati = true; await jeda(.3)
	bar.visible = false; potong(Vector3(-7.5, .75, -1.7), Vector3(-8.0, .03, -2.45), 34, .2); Permainan.tanda["sandal"] = true; await bukti(4, "Namanya ditulis spidol. Pak Darmo. Tetangga sebelah rumah."); bar.visible = true; main(); sasaran = s[0]; sasaran_aksi = s[1]

func _penjaga(p: Vector3, jl: Array) -> void:
	if gd: return
	gd = Penjaga.buat(self, "garuda", p, jl)

func sembunyikan() -> void:
	adegan(); Hud.gelap(0, .4); spt.visible = false; lampu_ujung.light_energy = 0; kaki.visible = false
	_penjaga(Vector3(-8.2, 0, -19.6), [Vector4(-7.9, 0, -9.5, 1.0), Vector4(-1.2, 0, -7.0, 2.2), Vector4(.6, 0, -.6, 1.6), Vector4(-4.4, 0, .8, 1.5), Vector4(-4.4, 0, -6.5, .8)]); gd.keadaan = Penjaga.DIAM
	pemain.taruh(Vector3(-1.25, 0, -6.05), PI); bar.gaya = "berlutut"; bar.langsung(); potong(Vector3(-.3, 1.05, -4.9), Vector3(-5.5, 1.5, -14), 48, .6); await jeda(.5)
	Suara.musik(""); Suara.efek("lampu", 2); lampu_ujung.light_energy = 2.6; await jeda(.5); Suara.efek3d("pintu_besi", Vector3(-8, 1, -20), 6, 40); create_tween().tween_property(pintu_besi, "position:x", 1.9, 1.6); await jeda(1.5)
	potong(Vector3(-6.6, 1.35, -16.2), Vector3(-8.2, 1.35, -19.6), 44, .7); gd.orang.jalan_ke(Vector3(-8.2, 0, -19.6), 1); await ucap("ep04_09_garuda"); pemain.taruh(Vector3(-.9, 0, -1.95), PI); bar.gaya = "senter"; await jeda(.2)
	gd.keadaan = Penjaga.PATROLI; Suara.musik("m_sembunyi", -6); Hud.mata_selalu(true); main("Jangan sampai terlihat. Keluar lewat pintu depan"); ucap("ep04_10_bara")
	sasaran = Vector3(2.8, 0, 4.4); sasaran_aksi = ""
	while pemain.global_position.z < 3.9 or gd.keadaan == Penjaga.KEJAR: await get_tree().physics_frame
	sasaran = null
	# tendangan ke gunungan
	adegan(); gd.keadaan = Penjaga.DIAM; await Hud.gelap(1, .25); pemain.taruh(Vector3(2.9, 0, 4.25), PI); bar.gaya = "jongkok"; bar.langsung(); gd.global_position = Vector3(5.9, 0, -.4); gd.rotation.y = 1.9; gd.orang.gaya = "jaga"; gd.orang.langsung(); Hud.gelap(0, .25)
	potong(Vector3(3.6, 1.2, 2.3), Vector3(6.6, .9, -.9), 46, .6); await jeda(.9)
	var t := create_tween(); t.tween_property(gd.orang, "tendang", -.35, .25); t.tween_property(gd.orang, "tendang", 1.0, .1); t.tween_property(gd.orang, "tendang", 0.0, .35); await jeda(.35)
	Suara.efek("tendang", 2); guncang(.4); kaki.visible = true; kaki.global_position = Vector3(6.6, .9, -.6); var g := create_tween(); g.tween_method(func(k: float): kaki.global_position = Vector3(6.6, .9, -.6).lerp(Vector3(4.75, .03, 4.2), k) + Vector3(0, .35 * absf(sin(k * 9.0)) * (1 - k), 0); kaki.rotation = Vector3(k * 13, .6, 1.45 * k), 0.0, 1.0, 1.5); Suara.efek3d("kotak" if false else "ketuk", Vector3(5, 0, 3), -4)
	await jeda(1.2); potong(Vector3(4.05, .42, 5.15), Vector3(4.7, .08, 4.2), 40, .5); await jeda(.5); await ucap("ep04_11_bara")
	bar.gaya = "tutup"; bar.takut = 1; potong(Vector3(3.15, 1.0, 5.35) if false else Vector3(3.5, .95, 3.72), Vector3(2.9, .98, 4.25), 50, 1.6); bar.rotation.y = .6; Suara.efek("jantung", 2); await ucap("ep04_12_bara"); bar.takut = 0; bar.gaya = "senter"
	gd.jalur = [Vector4(5.0, 0, 1.6, .5), Vector4(.2, 0, 1.6, 1.0), Vector4(-4.4, 0, 2.2, 1.4), Vector4(-4.4, 0, 9.4, 1.0), Vector4(-.2, 0, 7.0, 1.6), Vector4(.0, 0, 1.6, .5)]; gd._i = 0; gd.keadaan = Penjaga.PATROLI
	pemain.taruh(Vector3(2.9, 0, 4.25), .2); main("Keluar lewat pintu depan")
	await sampai_z(10.6, false, .6)
	while gd.keadaan == Penjaga.KEJAR: await get_tree().physics_frame

func lari() -> void:
	adegan(); _penjaga(Vector3(-4.4, 0, 3), []); gd.keadaan = Penjaga.DIAM; Hud.gelap(0, .3); Permainan.kilat = maxi(1, Permainan.kilat); lampu_ujung.light_energy = 2.6; spt.visible = false; Hud.mata_selalu(false)
	pemain.taruh(Vector3(.4, 0, 9.4), 0); bar.gaya = "senter"; bar.langsung(); gd.global_position = Vector3(-4.4, 0, 3.4); gd.rotation.y = 1.0; gd.orang.langsung()
	potong(Vector3(1.1, 1.45, 10.9), Vector3(.35, 1.2, 9.4), 40, .6); Suara.musik("")
	Suara.efek("dering", 2); bar.angguk = .4; bar.takut = 1; await jeda(.9); await ucap("ep02_05_bara"); Suara.efek("dering", 2)
	potong(Vector3(-2.9, 1.5, 4.6), Vector3(-4.3, 1.6, 3.4), 42, .6); gd.orang.hadap(pemain.global_position) if false else gd.look_at(gd.global_position - (pemain.global_position - gd.global_position)); gd.orang.gaya = "sorot"; await jeda(.5); ucap("ep02_06_garuda"); await jeda(1.3)
	bar.takut = 0; bar.angguk = 0; kejar_terus = true; pemain.yaw = 2.6
	var buka := periksa(Vector3(0, 1.2, 16.5), "Geser pintu", Callable(), true, "E", 1.5)
	main("Silaukan dia dengan kilat kamera (F), lalu lari ke pintu!"); gd.keadaan = Penjaga.PATROLI; gd.kejar(); uji_lari = true
	await tunggu(buka)
	pemain.kendali = false; bar.gaya = "raih"; bar.rotation.y = 0; Suara.efek("pintu_besi", 2); create_tween().tween_property(pintu_depan, "position:x", 2.6, 1.3); await jeda(1.15); uji_lari = false
	if Permainan.berganti or _sudah: await jeda(20)
	# luar, hujan
	adegan(); gd.keadaan = Penjaga.DIAM; gd.visible = false; await Hud.gelap(1, .15); Suara.musik(""); Suara.latar_henti("hujan_seng"); Suara.latar("hujan", -6); hujan(460, 7.0); suasana("0c1424", "6a86bc", .55, .03); pemain.senter_nyala = false
	bg.lampu(LUAR + Vector3(-1.2, 3.0, .9), "ffd9a0", 1.8, 6); bg.lampu(LUAR + Vector3(2.4, 2.0, 1.6), "7fa6f0", 1.3, 5)
	pemain.taruh(LUAR + Vector3(0, 0, -2.9), .35); bar.gaya = "hp"; bar.langsung(); var j := Bangun.benda("jepit"); bar.pegang(j, "aR_h", Vector3(0, -.10, .045), Vector3(-1.2, 0, 0)); j.scale = Vector3.ONE * 1.3; bar.angguk = .3; bar.takut = .5
	potong(LUAR + Vector3(1.7, 1.75, .2), LUAR + Vector3(0, 1.25, -2.9), 40, .7); Hud.gelap(0, .8); Suara.musik("m_lintang", -5); await geser(LUAR + Vector3(.85, 1.55, -1.35), LUAR + Vector3(.02, 1.38, -2.9), 36, 3.2); await ucap("ep04_13_bara", bar); await jeda(.8); await Hud.gelap(1, 1.2)
