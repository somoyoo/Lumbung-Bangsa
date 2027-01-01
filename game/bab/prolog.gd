extends BabDasar
## PROLOG: Nasi Kotak Gratis

var lin: Orang
var g1: Orang
var g2: Orang
var bar: Orang
var pintu: Node3D
var kotak: Node3D
var tutup: Node3D
var jari: Node3D
var layar: MeshInstance3D
var bohlam: OmniLight3D
var biji: MeshInstance3D
var cahaya_tv: OmniLight3D
var meja: OmniLight3D
var luar: OmniLight3D
var piring: Node3D
var _malam := false
var hj: MeshInstance3D

func bagian() -> Array: return [sore, malam, cincin]

func bangun() -> void:
	pintu = Rumah.bangun(bg).pintu
	layar = tv(Vector3(-2.680, 1.075, -1.5), Vector2(.60, .45), PI / 2)
	bohlam = bg.lampu(Vector3(-.9, 2.05, .35), "ffc98a", 2.3, 8.0, .9); bohlam.shadow_enabled = false
	cahaya_tv = bg.lampu(Vector3(-2.2, 1.2, -1.5), "ff5a48", .5, 3.5); luar = bg.lampu(Vector3(1.6, 2.0, -4.6), "7aa0e8", 1.6, 5.0); meja = bg.lampu(Vector3(-.4, 1.35, .9), "ffd9a8", 0.0, 1.5)
	biji = MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = .035; s.height = .075; s.radial_segments = 12; s.rings = 6; biji.mesh = s; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(1, .9, .68); biji.material_override = m; add_child(biji); biji.position = Vector3(-.9, 2.13, .35)
	bar = pemain.orang; lin = Orang.buat("lintang", .93); add_child(lin)
	g1 = Orang.buat("garuda", 1.06); g2 = Orang.buat("garuda", 1.04)
	for g in [g1, g2]: add_child(g); g.visible = false; g.gaya = "jaga"; g.pegang(Bangun.benda("bedil"), "chest", Vector3(-.02, -.02, .235), Vector3(.10, -.10, 0))
	kotak = Bangun.benda("kotak_isi"); add_child(kotak); kotak.position = Vector3(-.88, .74, .22)
	tutup = Node3D.new(); kotak.add_child(tutup); tutup.position = Vector3(0, .053, -.075); tutup.add_child(Bangun.benda("kotak_tutup"))
	var lb := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(.15, .08); q.orientation = PlaneMesh.FACE_Y; var lm := StandardMaterial3D.new(); lm.albedo_texture = load("res://tekstur/label_kotak.jpg"); q.material = lm; lb.mesh = q; tutup.add_child(lb); lb.position = Vector3(0, .0045, .075)
	jari = Bangun.benda("jari"); kotak.add_child(jari); jari.position = Vector3(-.052, .046, .020); jari.rotation = Vector3(.30, 0, -1.22); jari.visible = false
	piring = Node3D.new(); add_child(piring); var pb := Bangun.new(piring); pb.silinder(Vector3(0, 0, 0), Vector3(0, .012, 0), .07, .115, "d9d4c6", "polos", 18); pb.silinder(Vector3(0, .014, 0), Vector3(0, .026, 0), .07, .115, "c9d0cc", "polos", 18); pb.selesai(); piring.visible = false
	hj = hujan(380, 7.0); hj.material_override.set_shader_parameter("batas_z", -3.2)
	pemain.jarak_kam = 1.45; pemain.senter_nyala = false; pemain.boleh_lari = false; bar.gaya = "santai"
	kuat_kilat = 4.0; isi_kuat = 0.0; siapkan_kisi(Rect2(-3.5, -3.1, 7, 7), .25)
	_suasana(false)

func _suasana(m: bool) -> void:
	_malam = m; bohlam.visible = not m; biji.visible = not m; cahaya_tv.light_energy = 2.4 if m else .5; cahaya_tv.omni_range = 6.5 if m else 3.5
	if m: suasana("0a0e18", "6a7aa8", .42, 0)
	else: suasana("27344a", "c9b49a", .50, 0)
	luar.light_energy = 2.2 if m else 1.6
	Suara.latar("hujan_seng", -9); Suara.latar("tv", -26)

func _process(dt: float) -> void:
	super(dt)
	if not _malam: bohlam.light_energy = 2.3 * (1.0 - (.25 if sin(_t * 1.7) > .93 and sin(_t * 41) > 0 else 0.0))
	else: cahaya_tv.light_energy = 2.4 + .35 * sin(_t * 9.0) * sin(_t * 3.1)

func _duduk() -> void:
	pemain.taruh(Vector3(-.9, 0, 1.13), PI); bar.gaya = "duduk"; bar.langsung()

func sore() -> void:
	adegan(); Hud.gelap(1, 0); _duduk(); lin.visible = false; kotak.visible = false; potong(Vector3(1.95, 1.46, 1.75), Vector3(-.55, 1.02, .05), 50)
	await jeda(1.5)
	await teks("PENYIAR TVN", "Program Makan Bergizi Abadi hari ini menjangkau sepuluh juta anak Nusaraya.")
	lin.visible = true; lin.position = Vector3(1.62, 0, -2.55); lin.rotation.y = -.3; lin.gaya = "bawa"; lin.langsung()
	lin.pegang(kotak, "chest", Vector3(0, -.20, .30)); kotak.visible = true
	Suara.efek("derit", -8); pintu.rotation.y = .0
	Hud.gelap(0, 1.5); bar.toleh = -.9
	await jeda(.8)
	lin.jalan_ke(Vector3(1.1, 0, -1.1), 1.3); geser(Vector3(1.55, 1.38, 1.45), Vector3(-.55, 1.02, .05), 50, 6)
	await jeda(1.2); lin.jalan_ke(Vector3(-.5, 0, -.42), 1.3); ucap("prolog_01_lintang", lin); await jeda(1.5); lin.putar_ke(-.15); bar.toleh = 0; await jeda(.3)
	_kotak_di_meja(); lin.gaya = "raih"; await jeda(.9); lin.gaya = "santai"; lin.angguk = .12
	await jeda(.6)
	potong(Vector3(-.42, 1.17, .02), Vector3(-.88, 1.165, 1.05), 33, .6); await ucap("prolog_02_bara", bar)
	potong(Vector3(-.98, 1.36, .72), Vector3(-.58, 1.435, -.36), 33, .6); lin.toleh = .25; await ucap("prolog_03_lintang", lin); await jeda(.4)
	potong(Vector3(-.42, 1.17, .02), Vector3(-.88, 1.165, 1.05), 33, .6); await ucap("prolog_04_bara", bar)
	potong(Vector3(-.98, 1.36, .72), Vector3(-.58, 1.435, -.36), 33, .6); lin.toleh = 0; lin.angguk = .22; lin.senyum = 1; await jeda(.5); await ucap("prolog_05_lintang", lin); lin.angguk = .1
	# bermain
	pemain.taruh(Vector3(-.05, 0, 1.75), PI); bar.gaya = "santai"; bar.langsung()
	lihat(Vector3(.25, 1.5, -2.9), "Foto keluarga", "prolog_06_bara"); lihat(Vector3(.81, .7, 3.5), "Kamera tua", "", "Punya Ayah. Masih bisa dipakai, asal dipukul dulu.")
	lihat(Vector3(-2.7, 1.1, -1.5), "TV", "", "Jenderal lagi. Salurannya dua puluh. Isinya dia semua."); lihat(Vector3(3.3, 1.4, 3.0), "Kamar Lintang", "", "Jurusan kedokteran. Dia serius.", 2.0)
	var p := periksa(Vector3(3.2, 1.25, .75), "Ambil piring", Callable(), true)
	main("Ambil dua piring"); Hud.besar("WASD untuk jalan, tetikus untuk melihat.  E untuk memeriksa." if not Hud.sentuh else "Geser kiri untuk jalan, geser kanan untuk melihat.  E untuk memeriksa.", 24, 5.0)
	await tunggu(p)
	bar.pegang(piring, "chest", Vector3(0, -.14, .34)); piring.visible = true; bar.gaya = "bawa"
	var t := periksa(Vector3(-.5, .85, .55), "Taruh piring", Callable(), true); tujuan("Bawa piringnya ke meja")
	await tunggu(t)
	for i in interaksi: i.nyala = false
	# kotak dibuka
	adegan(); _duduk(); piring.get_parent().remove_child(piring); add_child(piring); piring.position = Vector3(-1.2, .745, .42); piring.rotation = Vector3.ZERO
	lin.gaya = "raih"; lin.angguk = .3; potong(Vector3(-.52, 1.32, .92), Vector3(-.90, .80, .14), 46, .7)
	await jeda(.8); Suara.efek("karung", -16); jari.visible = true
	create_tween().tween_property(tutup, "rotation:x", -2.05, 1.0).set_trans(Tween.TRANS_CUBIC)
	await jeda(.9); geser(Vector3(-.745, .965, .535), Vector3(-.888, .785, .235), 30, 1.8); meja.light_energy = .35
	await jeda(1.9); lin.gaya = "takut"; lin.takut = 1; lin.senyum = 0; lin.angguk = .28
	potong(Vector3(-1.02, 1.33, .66), Vector3(-.64, 1.43, -.36), 33, .8); Suara.musik("m_gelap", -8); await jeda(.8)
	await ucap("prolog_07_lintang", lin)
	lin.visible = false; bar.visible = false
	potong(Vector3(-.80, 1.02, .50), Vector3(-.888, .785, .232), 32, .8)
	Hud.L.tujuan_t.text = "Foto isi kotaknya"; Hud.L.tujuan.visible = true
	await tekan("kilat", "Foto"); Hud.L.tujuan.visible = false
	await bukti(1)
	lin.visible = true; bar.visible = true; lin.takut = .4; lin.gaya = "hp"; var h := Bangun.benda("hp"); lin.pegang(h, "aR_h", Vector3(0, -.085, .032), Vector3(PI - .15, PI, 0))
	potong(Vector3(-.14, 1.28, -.10), Vector3(-.86, 1.15, 1.0), 40, .9); bar.gaya = "duduk"; await ucap("prolog_08_bara", bar)
	potong(Vector3(-.92, 1.36, .62), Vector3(-.62, 1.40, -.36), 37, .8); lin.angguk = .3; await jeda(.3); Suara.efek("kirim", -4); await jeda(1.2)
	lin.angguk = .02; lin.takut = .6; await jeda(.4); await ucap("prolog_09_lintang", lin); await jeda(.6)
	await Hud.gelap(1, 1.2); h.get_parent().queue_free(); Suara.musik("")

func _kotak_di_meja() -> void:
	kotak.get_parent().remove_child(kotak); add_child(kotak); kotak.position = Vector3(-.88, .74, .22); kotak.rotation = Vector3.ZERO; kotak.visible = true

func _buka() -> void:
	if kotak.get_parent() != self: _kotak_di_meja()
	tutup.rotation.x = -2.05; jari.visible = true; piring.visible = true; piring.position = Vector3(-1.2, .745, .42)

func malam() -> void:
	adegan(); Hud.gelap(1, 0); _buka(); _suasana(true); layar.mode = 1; bar.visible = true; bar.gaya = "santai"
	pemain.taruh(Vector3(-.35, 0, 1.9), PI - .45); lin.visible = true; lin.position = Vector3(-1.9, 0, 1.4); lin.rotation.y = 1.9; lin.gaya = "takut"; lin.takut = 1; lin.angguk = .05; lin.langsung(); Suara.musik("m_sembunyi", -12)
	potong(Vector3(-1.35, 1.12, -1.35), Vector3(-2.68, 1.075, -1.5), 38, .7); geser(Vector3(-1.72, 1.10, -1.42), Vector3(-2.68, 1.075, -1.5), 38, 6)
	await jeda(.6); Suara.efek("lampu", -6); Hud.gelap(0, .6); await jeda(.6)
	await ucap("prolog_10_jenderal"); await jeda(.6)
	Suara.efek3d("ketuk", Vector3(1.6, 1.2, -3), 2); await jeda(2.6)
	pemain.laju_kali = .48
	var p := periksa(Vector3(1.62, 1.5, -2.9), "Mengintip lewat celah", Callable(), true)
	main("Lihat siapa di pintu")
	var k := func():
		while p.nyala: await jeda(6.0); if p.nyala: Suara.efek3d("ketuk", Vector3(1.6, 1.2, -3), 2)
	k.call()
	await tunggu(p)
	# celah
	adegan(); bar.visible = false; lin.visible = false; pintu.visible = false; Hud.celah(true); Suara.musik("")
	for g in [g1, g2]: g.visible = true; g.rotation.y = 0
	g1.position = Vector3(1.66, 0, -3.95); g2.position = Vector3(2.5, 0, -4.8); g1.langsung(); g2.langsung(); luar.position = Vector3(1.2, 2.1, -3.1); luar.light_energy = 1.1; luar.omni_range = 4
	potong(Vector3(1.66, 1.66, -2.86), Vector3(1.66, 1.74, -3.9), 44, .4); Suara.efek("jantung", 0)
	await jeda(1.6); g1.miring = .16; Suara.efek("jantung", 2); await jeda(1.2)
	await ucap("prolog_11_garuda"); await jeda(.5)
	# jebol
	Hud.celah(false); pintu.visible = true; potong(Vector3(1.35, 1.55, -.55), Vector3(1.62, 1.45, -3), 60, 1.2); g1.miring = 0; luar.position = Vector3(1.6, 2.0, -4.6); luar.light_energy = 3
	g1.position = Vector3(1.62, 0, -3.8); g1.langsung()
	Suara.efek("jebol", 3); guncang(1.0); create_tween().tween_property(pintu, "rotation:y", 1.95, .16)
	await jeda(.25); g1.jalan_ke(Vector3(1.62, 0, -1.75), 3.4); await jeda(.5); g1.gaya = "raih"; await jeda(.12)
	Suara.efek("tendang", 4); guncang(1.4); Hud.kilatan(.5); Hud.luka(.35, .05); Suara.efek("denging", -4)
	geser(Vector3(.75, .16, .75), Vector3(1.45, .75, -2.4), 60, .6); create_tween().tween_property(self, "_gcam:r", -1.0, .5); await jeda(.5); await Hud.gelap(1, .3)
	# dari lantai
	await jeda(1.2); lin.visible = true; lin.gaya = "seret"; lin.takut = 1; lin.badan.extra_cull_margin = 2.0; lin.position = Vector3(.86, 0, .30); lin.rotation.y = -.22; lin.langsung()
	g1.gaya = "raih"; g1.position = Vector3(1.0, 0, -1.25); g1.rotation.y = -.1; g2.position = Vector3(2.45, 0, -2.1); g2.rotation.y = -.75; g1.langsung(); g2.langsung()
	potong(Vector3(.30, .17, 1.75), Vector3(1.12, .36, -1.3), 58, 2.0); _gcam.r = -.35; boleh_lirik = true; lirik = Vector2.ZERO
	meja.position = Vector3(.2, 1.2, 1.0); meja.light_color = Color(.55, .7, 1); meja.light_energy = .5; meja.omni_range = 3
	Hud.luka(.18, 1.0); Hud.gelap(0, .9); ucap("prolog_12_lintang", lin); Suara.latar("hujan_seng", -4)
	for i in 8:
		Suara.efek3d("karung", lin.global_position, -6); var d := Vector3(.10, 0, -.42); var t := create_tween().set_parallel(); t.tween_property(lin, "position", lin.position + d, .42).set_trans(Tween.TRANS_SINE); t.tween_property(g1, "position", g1.position + d, .5); await jeda(.80)
	await jeda(.3); await Hud.gelap(1, .7); boleh_lirik = false
	for o in [lin, g1, g2]: o.visible = false
	Suara.efek("jantung", -4); await jeda(1.6)

func cincin() -> void:
	adegan(); Hud.gelap(1, 0); _buka(); _suasana(true); layar.mode = 3; cahaya_tv.visible = false; lin.visible = false; bar.visible = false; pintu.rotation.y = 1.95; luar.light_energy = 3.0; Hud.luka(.12, .1); pemain.laju_kali = 1
	lingkungan.ambient_light_energy = .5
	potong(Vector3(.34, .17, 1.62), Vector3(1.2, .3, -1.2), 58, 2.2); _gcam.r = -.35; Hud.gelap(.15, 1.4); await jeda(1.5)
	var P := [Vector3(.20, .42, 1.50), Vector3(-.02, .74, 1.28), Vector3(-.35, 1.12, 1.02)]; var Q := [Vector3(.9, .4, -.8), Vector3(.1, .6, -.1), Vector3(-.88, .80, .24)]
	Hud.L.tujuan_t.text = "Bangun"; Hud.L.tujuan.visible = true
	for i in 3:
		await tekan("pakai", ["Bangun", "Bangun lagi", "Berdiri"][i])
		Suara.efek("jantung", -2); Hud.gelap(.7, .15); guncang(.5); await jeda(.2 + .45 * i)
		Hud.gelap(.0, .5); create_tween().tween_property(self, "_gcam:r", -.35 + .12 * (i + 1), .9 + .5 * i); await geser(P[i], Q[i], [56, 50, 44][i], .8 + .6 * i)
		if i < 2: geser(P[i] - Vector3(0, .12, 0), Q[i], 54, .5); await jeda(.3)
	Hud.L.tujuan_t.text = "Lihat cincinnya"
	await tekan("pakai", "Lihat cincinnya"); Hud.L.tujuan.visible = false; Suara.musik("m_lintang", -6)
	Hud.benda(_cincin_besar(), 1.0, "", "", Vector3(.62, 0, 0), true); await jeda(2.6); await ucap("prolog_13_bara"); await jeda(1.0); Hud.benda_tutup()
	var q := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2(1.5, 1.12); var m := StandardMaterial3D.new(); m.albedo_texture = load("res://tekstur/dasar_kotak.jpg"); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(.8, .78, .75); qm.material = m; q.mesh = qm
	Hud.benda(q, 1.0, "", "", Vector3(-.35, .12, .05), false); await ucap("ep01_15_bara"); Hud.benda_tutup()
	bar.visible = true; _duduk(); bar.angguk = .22; _luka(); meja.position = Vector3(-1.6, 1.45, .45); meja.light_color = Color(.82, .92, .86); meja.light_energy = .9; meja.omni_range = 2.5; suasana("0a0e18", "7f8f86", .5, 0)
	var h := bg.lampu(Vector3(-.3, 1.0, .5), "ffb48a", .22, 1.4)
	potong(Vector3(-.50, 1.17, -.06), Vector3(-.89, 1.15, 1.02), 34, .8); geser(Vector3(-.66, 1.16, .20), Vector3(-.89, 1.15, 1.02), 34, 6); await jeda(.8); bar.angguk = -.05
	await ucap("prolog_14_bara", bar); await jeda(.5); h.queue_free()
	Hud.gelap(1, .05); Hud.luka(0, .1); Suara.efek("jebol", 0); Suara.musik(""); await Hud.judul(3.5)

func _luka() -> void:
	if not Permainan.darah(): return
	var n := Node3D.new(); var m := StandardMaterial3D.new(); m.albedo_color = Color(.30, .02, .015); m.roughness = .3
	for i in 9: var s := MeshInstance3D.new(); var q := SphereMesh.new(); q.radius = .0055 - .0003 * i; q.height = .016; q.radial_segments = 6; q.rings = 3; s.mesh = q; s.material_override = m; n.add_child(s); s.position = Vector3(.052 - .0002 * i * i, .062 - i * .011, .077 + .0006 * i)
	bar.pegang(n, "head", Vector3.ZERO)

func _cincin_besar() -> Node3D:
	var n := Node3D.new(); var g := StandardMaterial3D.new(); g.albedo_color = Color("e0a83c"); g.metallic = .35; g.roughness = .35
	var a := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = .5; c.bottom_radius = .5; c.height = .32; c.cap_top = false; c.cap_bottom = false; a.mesh = c; a.material_override = g; n.add_child(a)
	var b := MeshInstance3D.new(); var d := CylinderMesh.new(); d.top_radius = .465; d.bottom_radius = .465; d.height = .32; d.cap_top = false; d.cap_bottom = false; b.mesh = d; var m := StandardMaterial3D.new(); m.albedo_texture = load("res://tekstur/cincin.jpg"); m.cull_mode = BaseMaterial3D.CULL_FRONT; m.uv1_scale = Vector3(-1, 2, 1); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(.85, .8, .7); b.material_override = m; n.add_child(b)
	for s in [-1, 1]: var t := MeshInstance3D.new(); var o := TorusMesh.new(); o.inner_radius = .46; o.outer_radius = .505; o.rings = 48; o.ring_segments = 10; t.mesh = o; t.material_override = g; t.position.y = s * .16; n.add_child(t)
	return n
