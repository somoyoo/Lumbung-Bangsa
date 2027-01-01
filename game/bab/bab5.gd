extends BabDasar
## BAB 5: Yang di Bawah Selokan.
## Gorong-gorong x -2..54 z -2..46 (petak 4 m), kuburan tanpa nama x 0..48 z 72..114.

const P := 4.0
const JALAN_A := [[0, 0], [6, 0], [6, 4]]
const JALAN_B := [[6, 4], [2, 4], [2, 7], [9, 7], [9, 3], [13, 3], [13, 9], [6, 9], [6, 11]]
const BUNTU := [[[2, 7], [0, 7]], [[9, 7], [11, 7]], [[9, 3], [9, 1]], [[13, 3], [13, 1]], [[13, 9], [13, 11]]]
var bar: Orang
var rina: Penjaga
var kaki: MultiMeshInstance3D
var _ak: Array = []
var _sk2 := 0.0
var _lr := Vector3.ZERO
var ratri: Orang
var kembang: Orang
var truk: Node3D
var sorot: Array = []

func bagian() -> Array: return [gorong, kejaran, tindih, kuburan]

func bangun() -> void:
	bar = pemain.orang; kam.far = 48; kuat_kilat = 3.4
	_gorong(); _kuburan()
	siapkan_kisi(Rect2(-3, -3, 60, 120), .5)

func _gorong() -> void:
	var b := bg; var s := {}
	var gali := func(a: Array):
		for i in a.size() - 1:
			var p := Vector2i(a[i][0], a[i][1]); var q := Vector2i(a[i + 1][0], a[i + 1][1]); var d := (q - p).sign()
			while p != q: s[p] = 1; p += d
			s[q] = 1
	gali.call(JALAN_A); gali.call(JALAN_B)
	for x in BUNTU: gali.call(x)
	for c in s:
		var x: float = c.x * P; var z: float = c.y * P
		b.kotak(Vector3(x - 2, -.12, z - 2), Vector3(x + 2, 0, z + 2), "6d7468", "beton"); b.kotak(Vector3(x - 2, 2.9, z - 2), Vector3(x + 2, 3.0, z + 2), "5d6258", "beton")
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n := Vector3(d.x, 0, d.y); var t := Vector3(absf(n.z), 0, absf(n.x)); var m := Vector3(x, 0, z) + n * 2
			if s.has(c + d):
				b.kotak(m - n * 2 - t * .85 + Vector3(0, .012, 0), m + t * .85 + Vector3(0, .02, 0), "31402f", "air")
				# gelang beton tiap sambungan
				for w in [-1, 1]: b.kotak(m + t * w * 2.0 - n * .14, m + t * w * 1.82 + n * .14 + Vector3(0, 2.9, 0), "585c52", "beton")
				b.kotak(m - t * 2 - n * .14 + Vector3(0, 2.74, 0), m + t * 2 + n * .14 + Vector3(0, 2.9, 0), "585c52", "beton")
				continue
			b.kotak(m - t * 2, m + t * 2 + n * .2 + Vector3(0, 2.95, 0), "8b8a78", "bata", true)
			b.kotak(m - t * 2 - n * .35, m + t * 2 + Vector3(0, .10, 0), "5b6156", "beton")
			b.putar(m - n * .28 + Vector3(0, 2.74, 0) + n * .1, Vector3(4.0 if absf(n.z) > 0 else .12, .62, .12 if absf(n.z) > 0 else 4.0), "7a7a6a", "bata", Basis(t, (.78 if n.z + n.x > 0 else -.78) * (1.0 if absf(n.z) > 0 else -1.0)))
			if b.acak() < .35: b.silinder(m - n * .12 - t * 2 + Vector3(0, 1.9, 0), m - n * .12 + t * 2 + Vector3(0, 1.9, 0), .07, .07, "6a5a48", "baja", 8, false)
			elif b.acak() < .3: b.silinder(m - n * .30 + Vector3(0, .9, 0), m + Vector3(0, 1.0, 0), .24, .24, "4a4a44", "baja", 12, false); b.kotak(m - n * .03 - t * .18 + Vector3(0, .1, 0), m - t * -.18 + Vector3(0, .8, 0), "2f3a2a", "air")
	# penunjuk: lampu kuning menandai jalan yang benar, jalan buntu gelap
	for q in [[3, 0], [6, 0], [6, 2.5], [4, 4], [2, 4], [2, 6], [5, 7], [9, 7], [9, 5], [9, 3], [11.5, 3], [13, 3], [13, 6], [13, 9], [9.5, 9], [6, 9]]:
		var v := Vector3(q[0] * P, 2.45, q[1] * P); b.lampu(v, "e8b45a" if q[1] != 0 else "a8c090", 1.5, 7.0, .9); b.kotak(v + Vector3(-.12, .22, -.12), v + Vector3(.12, .36, .12), "ffdc90", "nyala")
	b.lampu(Vector3(24, 2.5, 44), "9ab8e0", 2.0, 7)
	for q in [[1.9, 4, PI / 2, 0], [2, 7.45, PI, 0], [9.45, 7, -PI / 2, 0], [9, 2.55, 0, 0], [13.45, 3, -PI / 2, 0], [13, 9.45, PI, 0], [5.55, 9, PI / 2, 0]]: if q[0] != 1.9: b.papan("keluar.jpg", Vector3(q[0] * P, 1.75, q[1] * P), Vector2(.9, .34), q[2], .9)
	# tangga keluar
	for x in [23.75, 24.25]: b.silinder(Vector3(x, 0, 45.8), Vector3(x, 2.9, 45.8), .03, .03, "8a8f90", "baja", 6)
	for i in 9: b.silinder(Vector3(23.75, .3 + i * .3, 45.8), Vector3(24.25, .3 + i * .3, 45.8), .02, .02, "8a8f90", "baja", 6)
	b.silinder(Vector3(24, 2.86, 45.4), Vector3(24, 2.89, 45.4), .42, .42, "a9c4f0", "nyala", 18)
	# sampah & barang sekolah
	for q in [[10.2, .9, 7, "3a4a6a"], [17.6, -1.1, 21, "6a2f2a"], [25.2, 6.2, 4, "4a4a3a"], [22.9, 11.5, 9, "3a4a6a"]]:
		b.putar(Vector3(q[0], .16, q[1]), Vector3(.34, .30, .18), q[3], "kain", Basis(Vector3.UP, q[2]) * Basis(Vector3.RIGHT, .3)); b.putar(Vector3(q[0] + .05, .2, q[1] + .1), Vector3(.24, .16, .1), Color(q[3]).darkened(.3), "kain", Basis(Vector3.UP, q[2]))
	for q in [[13.0, 1.3], [6.5, 16.9], [34.5, 29.0], [50.8, 14.0], [40.5, 37.0], [9.3, 26.8], [51.2, 31.0]]: Alat.tong(b, q[0], q[1], "55604a", .9, .28)
	for q in [[16, 15.0, 17.2, 15.6, .7], [24.5, 28.6, 25.4, 29.5, .8], [36.9, 18.0, 37.7, 19.0, .8], [44.0, 10.4, 45.0, 11.2, .7], [30.0, 35.0, 31.0, 35.8, .8]]: Alat.peti(b, q[0], q[1], q[2], q[3], q[4])

func _kuburan() -> void:
	var b := bg
	b.kotak(Vector3(-8, -.2, 64), Vector3(60, 0, 122), "5f6a52", "rumput", true)
	var jalur := [Vector2(5, 76), Vector2(14, 82), Vector2(23, 91), Vector2(33, 97), Vector2(41, 105)]
	for i in jalur.size() - 1:
		for k in 9: var v: Vector2 = jalur[i].lerp(jalur[i + 1], k / 9.0); b.putar(Vector3(v.x, -.085 + .002 * (k % 3), v.y), Vector3(2.0 + b.acak(), .2, 2.0), "6d5a44", "tanah", Basis(Vector3.UP, b.acak() * 3))
	var t := []; var w := []; var pt := []; var pw := []
	var x := 1.5
	while x < 47:
		var z := 72.5
		while z < 113:
			var q := Vector2(x + b.acak() * .7, z + b.acak() * .8); var dek := 99.0
			for i in jalur.size() - 1: dek = minf(dek, Geometry2D.get_closest_point_to_segment(q, jalur[i], jalur[i + 1]).distance_to(q))
			if dek > 1.5 and q.distance_to(Vector2(24, 92)) > 3.0 and q.distance_to(Vector2(41, 106)) > 5.5:
				var s := .8 + .35 * b.acak(); t.append(Transform3D(Basis(Vector3.UP, (b.acak() - .5) * .35) * Basis.from_scale(Vector3(.52, .30, 1.0) * s), Vector3(q.x, -.02, q.y))); w.append(Color("6f5a44").lerp(Color("4f4636"), b.acak()))
				if b.acak() < .55: pt.append(Transform3D(Basis(Vector3.UP, b.acak() * .4) * Basis(Vector3.RIGHT, (b.acak() - .5) * .5), Vector3(q.x, .22, q.y - .95 * s))); pw.append(Color("8a7558").darkened(b.acak() * .4))
			z += 2.7
		x += 1.75
	var sm := SphereMesh.new(); sm.radius = 1; sm.height = 2; sm.radial_segments = 10; sm.rings = 5
	var mt: StandardMaterial3D = Bangun.bahan("tanah").duplicate(); b.banyak(sm, t, w, mt); var bm := BoxMesh.new(); bm.size = Vector3(.10, .55, .03); b.banyak(bm, pt, pw, mt)
	for q in [[21.6, 94.0, 1.25], [9.5, 86.5, 1.1], [30.5, 90.5, 1.2], [16, 99, 1.0], [36.5, 102.5, 1.0], [3, 92, 1.15], [39, 88, 1.1], [26, 107, 1.1]]: Alat.kamboja(b, q[0], q[1], q[2])
	Alat.pagar_bambu(b, -.5, 71, 48.5, 71); Alat.pagar_bambu(b, -.5, 71, -.5, 115); Alat.pagar_bambu(b, 48.5, 71, 48.5, 115); Alat.pagar_bambu(b, -.5, 115, 48.5, 115)
	b.silinder(Vector3(5, 0, 75), Vector3(5, .06, 75), .5, .5, "4a4a44", "baja", 16)
	truk = Alat.truk(self, Vector3(41.5, 0, 108.5), PI / 2); b.solid(AABB(Vector3(38.1, 0, 107.4), Vector3(6.6, 2.4, 2.2)))
	for i in 3: Alat.karung_tetap(b, Vector3(37.6 - .4 * (i % 2), .28, 107.9 + i * .6), Vector3(0, i * 1.7, 1.45), Color("8a5f50"), .9, i + 2)
	sorot = [b.lampu(Vector3(47, 1.4, 108.5), "ffe8b8", 4.5, 11), b.lampu(Vector3(37, 2.2, 106.0), "ff9060", 2.6, 9)]
	for q in [[12, 3.2, 81], [31, 3.4, 97]]: b.lampu(Vector3(q[0], q[1], q[2]), "9ab4e8", .9, 9)

# ---------------- makhluk
func _makhluk(pos: Vector3, y: float) -> void:
	if rina: penjaga.erase(rina); rina.queue_free(); kaki.queue_free()
	rina = Penjaga.buat(self, "lintang_polos", pos, [], 1.12); rina.rotation.y = y; rina.gaya_jalan = "rangkak"; rina.gaya_kejar = "rangkak"; rina.gaya_silau = "rangkak"; rina.orang.gaya = "rangkak"; rina.orang.position.y = .22; rina.orang.rinci = true
	rina.orang.menganga = 1.0; rina.orang.takut = 1.0; rina.lama_silau = 2.0; rina.jarak_tangkap = 1.5; rina.v_kejar = 3.8; rina.tuli = true; rina.keadaan = Penjaga.DIAM
	var m: StandardMaterial3D = Orang.bahan().duplicate(); m.albedo_color = Color(.66, .72, .64); m.roughness = .45; rina.orang.badan.material_override = m; rina.orang.langsung()
	var nm := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(.13, .045); nm.mesh = q; var nt := StandardMaterial3D.new(); nt.albedo_texture = load("res://tekstur/nama_rina.jpg"); q.material = nt; rina.orang.pegang(nm, "chest", Vector3(.075, .10, .135), Vector3(-.1, .2, 0))
	for t in ["lR_u", "lL_u"]: rina.orang._sk.set_bone_pose_scale(rina.orang._t[t], Vector3.ONE * .01)
	# tubuh panjang dari seragam-seragam yang dijahit
	var g := Node3D.new(); var b := Bangun.new(g); rina.add_child(g)
	var sp := SphereMesh.new(); sp.radius = .5; sp.height = 1.0; sp.radial_segments = 12; sp.rings = 7
	for i in 7:
		var st := SurfaceTool.new(); st.append_from(sp, 0, Transform3D(Basis(Vector3.UP, .2 * (i % 3 - 1)) * Basis.from_scale(Vector3(.70 if i == 0 else .58 - .03 * i, .66 if i == 0 else .48 - .025 * i, .92 if i == 0 else .74)), Vector3(.06 * (i % 2) - .03, .70 - .02 * i, (-.10 if i == 0 else -.28) - .42 * i))); var am := st.commit(); var ar := am.surface_get_arrays(0); var c := PackedColorArray(); c.resize(ar[0].size()); c.fill(Color(["4a4f58", "565b62", "6d6a60", "474c55", "77736a", "504c46", "5c5f60"][i])); ar[Mesh.ARRAY_COLOR] = c; var am2 := ArrayMesh.new(); am2.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); b.gabung(am2, Transform3D.IDENTITY)
	for i in 6: for k in 7: var a := -1.5 + k * .5; var r := .29 - .014 * i; b.putar(Vector3(sin(a) * r, .70 - .02 * i + cos(a) * (.235 - .012 * i), -.49 - .42 * i), Vector3(.016, .016, .11), "1c0f0d", "polos", Basis(Vector3.BACK, -a))
	b._tubuh.queue_free(); b.selesai()
	# kaki manusia, banyak sekali
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tb := func(p: Vector3, k: Vector3, r0: float, r1: float, c: Color):
		var d := (k - p).normalized(); var u := d.cross(Vector3(0, 0, 1)).normalized(); var v := d.cross(u)
		for i in 8:
			var a := TAU * i / 8; var e := TAU * (i + 1) / 8; var n0 := u * cos(a) + v * sin(a); var n1 := u * cos(e) + v * sin(e)
			for z in [[p, n0, r0], [k, n1, r1], [k, n0, r1], [p, n0, r0], [p, n1, r0], [k, n1, r1]]: st.set_normal(z[1]); st.set_color(c); st.add_vertex(z[0] + z[1] * z[2])
	tb.call(Vector3.ZERO, Vector3(.40, .22, 0), .085, .062, Color(.78, .74, .68)); tb.call(Vector3(.39, .24, 0), Vector3(.58, -.52, 0), .062, .038, Color(.95, .9, .84)); tb.call(Vector3(.56, -.46, 0), Vector3(.575, -.52, 0), .044, .044, Color(.9, .9, .9)); tb.call(Vector3(.53, -.55, -.03), Vector3(.60, -.56, .17), .042, .036, Color(.16, .15, .16))
	var ma := StandardMaterial3D.new(); ma.vertex_color_use_as_albedo = true; ma.vertex_color_is_srgb = true; ma.roughness = .6; ma.cull_mode = BaseMaterial3D.CULL_DISABLED
	var ts := []; var ws := []; _ak = []
	for i in 18: ts.append(Transform3D.IDENTITY); ws.append(Color("b98a6a").lerp(Color("8f8a7c"), randf())); _ak.append([(1.0 if i % 2 else -1.0), -.10 - .31 * floorf(i / 2.0), randf() * .6 + i * 1.9, .9 + randf() * .22])
	kaki = bg.banyak(st.commit(), ts, ws, ma); remove_child(kaki) if kaki.get_parent() == self else kaki.get_parent().remove_child(kaki); rina.add_child(kaki); _gerak_kaki(0)
	_lr = pos

func _gerak_kaki(dt: float) -> void:
	if rina == null or not is_instance_valid(rina): return
	var g := rina.global_position.distance_to(_lr); _lr = rina.global_position
	if g < 1.0: _sk2 += g * 3.4
	_sk2 += dt * .5
	for i in _ak.size():
		var k: Array = _ak[i]; var f: float = _sk2 + k[2]; var naik := maxf(0, sin(f)) * .30; var B: Basis = Basis(Vector3.UP, 0.0 if k[0] > 0 else PI) * Basis(Vector3.UP, cos(f) * .38 * k[0]) * Basis(Vector3.BACK, naik)
		kaki.multimesh.set_instance_transform(i, Transform3D(B * Basis.from_scale(Vector3.ONE * k[3]), Vector3(.17 * k[0], .58 * k[3] + naik * .1, k[1])))

func _process(dt: float) -> void:
	super(dt); _gerak_kaki(dt)
	if rina and not film and rina.keadaan == Penjaga.KEJAR:
		var d := rina.global_position.distance_to(pemain.global_position)
		rina.v_kejar = 5.2 if d > 15 else (4.15 if d > 7 else 3.7); rina.orang.angguk = -.25

func _suasana(luar: bool) -> void:
	if luar: suasana("0a0f18", "6f86b0", .50, .022, .42, "a8c0f0"); Suara.latar("angin", -14); Suara.latar("jangkrik", -20); Suara.latar_henti("tetes")
	else: suasana("080b09", "8a9a86", .46, .026); Suara.latar("tetes", -14); Suara.latar_henti("angin"); Suara.latar_henti("jangkrik")
	pemain.bahan_langkah = "langkah_tanah" if luar else "langkah_air"

func gorong() -> void:
	adegan(); _suasana(false); Suara.musik("m_gelap", -12); pemain.senter_nyala = true; bar.gaya = "senter"
	pemain.taruh(Vector3(-.4, 0, 0), PI / 2); bar.langsung(); potong(Vector3(5.0, .6, .9), Vector3(-.4, 1.3, 0), 50, .7); geser(Vector3(4.0, 1.0, .8), Vector3(-.4, 1.4, 0), 42, 6); Hud.gelap(0, 1.2); await jeda(.8)
	await teks("BARA", "Jalan besar penuh patroli. Aku lewat bawah.", bar)
	main("Ikuti gorong-gorong. Lampu kuning menandai jalan")
	lihat(Vector3(10.2, .3, .9), "Tas sekolah", "", "Tas sekolah. Isinya masih lengkap. Buku, penggaris, bekal."); lihat(Vector3(17.6, .3, -1.1), "Tas sekolah", "", "Tas lagi. Ada berapa anak yang dibawa lewat sini?"); lihat(Vector3(25.2, .3, 6.2), "Sobekan seragam", "", "Seragam sekolah Lintang. Bukan ukuran Lintang.")
	await sampai(Vector3(14.5, 0, 0), 1.6); Suara.efek3d("kaki_banyak", Vector3(24, 1, 6), 0, 40); guncang(.12)
	await sampai(Vector3(22.6, 0, 0), 1.6); Suara.efek3d("kaki_banyak", Vector3(24, 1, 20), 2, 40); ucap("ep09_01_bara")
	await sampai(Vector3(24, 0, 14.6), 1.5)

func kejaran() -> void:
	adegan(); _suasana(false); Hud.gelap(0, .3); pemain.senter_nyala = true; bar.gaya = "senter"; bar.takut = .5; Permainan.kilat = 3; Suara.musik("")
	_makhluk(Vector3(24, 0, 1.2), 0); pemain.taruh(Vector3(24, 0, 14.6), 0); bar.langsung()
	potong(Vector3(24.5, 1.35, 16.2), Vector3(23.9, 1.45, 10.0), 50, .8); Suara.efek3d("geram", Vector3(24, 1, 4), 4, 40); await jeda(.9); bar.putar_ke(PI, .7); rina.orang.menganga = .2
	create_tween().tween_property(rina, "global_position:z", 7.2, 3.4); Suara.efek("kaki_banyak", -4); await ucap("ep09_03_bara")
	potong(Vector3(24.35, .62, 9.9), Vector3(24, .72, 7.6), 46, .8); create_tween().tween_property(rina.orang, "menganga", 1.3, 1.4); rina.orang.angguk = -.35; Suara.efek("jerit_makhluk", 0); guncang(.5); await ucap("ep09_05_bara")
	pemain.taruh(Vector3(24, 0, 15.6), -PI / 2); bar.langsung(); rina.keadaan = Penjaga.PATROLI; kejar_terus = true; uji_lari = true; Suara.musik("m_kejar", -3); main("LARI! Ikuti lampu kuning")
	rina.kejar(false); var bunyi := Suara.putar3d("kaki_banyak", rina, 2, 20); Hud.besar("F: kilat kamera menghentikannya dua detik", 24, 4.0); ucap("ep09_06_bara")
	for i in range(1, JALAN_B.size()): await sampai(Vector3(JALAN_B[i][0] * P, 0, JALAN_B[i][1] * P), 2.0)
	uji_lari = false; bunyi.stop()

func tindih() -> void:
	adegan(); _suasana(false); kejar_terus = false; Suara.musik(""); pemain.senter_nyala = false
	_makhluk(Vector3(24, 0, 43.75), PI); rina.orang.position.y = .48; rina.orang.angguk = .15; pemain.taruh(Vector3(24, 0, 43.2), 0); bar.gaya = "rebah"; bar.takut = 1; bar.langsung(); Suara.efek("tendang", 2); Hud.gelap(1, 0); guncang(1.2); await jeda(.4); Hud.gelap(0, .25); Suara.efek("geram", 2)
	bg.lampu(Vector3(25.4, 1.3, 42.2), "c8d4e8", 1.5, 4.5)
	potong(Vector3(25.8, .95, 41.5), Vector3(24, .92, 42.9), 50, 1.2); await ucap("ep09_08_bara"); Suara.latar("jantung", -4)
	potong(Vector3(24.1, .42, 41.9), Vector3(24, 1.16, 42.95), 42, 1.0); rina.orang.menganga = 1.2; await jeda(1.2)
	rina.orang.menganga = .35; perintah("Papan nama di dadanya"); gambar("nama_rina.jpg", Vector2(1.5, .52)); await tekan("kilat", "Foto"); perintah(""); cahaya_kilat(.5); await jeda(.1)
	Permainan.bukti[8] = true; Permainan.simpan(); Hud.benda_tutup(); Suara.efek("bukti", -4); await Hud.foto(load("res://tekstur/nama_rina.jpg"), 9, Permainan.NAMA_BUKTI[8], "Teman sekelas Lintang."); await ucap("ep09_04_bara")
	rina.orang.takut = .9; rina.orang.menganga = .12; rina.orang.miring = .35; await ucap("ep09_11_monster", rina.orang, "RINA"); await jeda(.5)
	potong(Vector3(25.5, 1.1, 41.2), Vector3(24, .5, 43.6), 50, .7); create_tween().tween_property(rina, "global_position", Vector3(24, -.9, 47.5), 4.2); Suara.efek("kaki_banyak", -8); Suara.latar_henti("jantung"); await ucap("ep09_12_bara"); rina.visible = false
	bar.gaya = "dudukbumi"; bar.langsung(); Suara.musik("m_lintang", -8); potong(Vector3(24.9, .85, 44.6), Vector3(24, .62, 43.3), 42, .6); await ucap("ep09_13_bara", bar); await Hud.gelap(1, .8)

func kuburan() -> void:
	adegan(); if rina: rina.visible = false
	_suasana(true); Hud.gelap(1, 0); pemain.senter_nyala = true; bar.gaya = "senter"; bar.takut = 0; Suara.musik("m_gelap", -10); truk.visible = false; for l in sorot: l.visible = false
	for q in [[15, .5, 84], [26, .5, 96], [8, .5, 90]]: kepul(Vector3(q[0], q[1], q[2]), 5.0, 7, Color(.55, .65, .8, .10), .15)
	pemain.taruh(Vector3(5, 0, 76.6), .9); bar.langsung(); potong(Vector3(1.8, 3.4, 73.2), Vector3(18, .3, 90), 56, .5); geser(Vector3(2.6, 2.6, 74.2), Vector3(18, .3, 90), 50, 6); Hud.gelap(0, 1.4); await ucap("ep12_01_bara")
	main("Foto kuburan ini"); lihat(Vector3(8.2, .4, 77.6), "Patok kayu", "", "Tidak ada nama. Cuma nomor."); lihat(Vector3(16.6, .4, 82.2), "Gundukan kecil", "", "Yang ini pendek sekali.")
	var f := periksa(Vector3(15.2, .6, 84.6), "Foto kuburan", Callable(), true, "F", 3.0); await tunggu(f)
	adegan(); bar.visible = false; potong(Vector3(13.4, 2.1, 80.6), Vector3(19, .1, 88.5), 52, .2); await bukti(10, "Ratusan gundukan. Tidak satu pun bernama."); bar.visible = true
	ratri = Orang.buat("ratri", .95); add_child(ratri); ratri.position = Vector3(25.0, 0, 92.6); ratri.rotation.y = -2.4; ratri.langsung(); bg.lampu(Vector3(23.3, 2.4, 92.6), "ffd2a0", 1.2, 5.5)
	main("Cari jalan keluar dari kuburan"); await sampai(Vector3(22.6, 0, 90.6), 1.5)
	adegan(); pemain.taruh(Vector3(23.6, 0, 91.3), .8); bar.langsung(); pemain.senter_nyala = false; bar.gaya = "santai"; ratri.hadap(pemain.global_position)
	potong(Vector3(23.8, 1.6, 89.9), Vector3(24.5, 1.38, 92.2), 42, .6); await ucap("ep12_04_mbah", ratri); await ucap("ep12_05_bara")
	potong(Vector3(24.0, 1.42, 92.0), Vector3(25.0, 1.46, 92.6), 34, .5); await ucap("ep12_06_mbah", ratri); await ucap("ep12_07_mbah", ratri)
	kembang = Orang.buat("kembang", 1.0); add_child(kembang); kembang.position = Vector3(21.6, .22, 92.9); kembang.jadi_hantu(); kembang.rotation.y = 2.2; kembang.langsung(); Suara.musik("m_lintang", -9); Suara.efek("denging", -14); bg.lampu(Vector3(22.3, 2.0, 92.0), "a8d0ff", .8, 4)
	bar.hadap(kembang.global_position); ratri.hadap(kembang.global_position); potong(Vector3(25.4, 1.5, 90.6), Vector3(21.9, 1.25, 92.7), 46, .6); create_tween().set_loops(8).tween_property(kembang, "position:y", .30, 1.6).from(.2); await ucap("ep13_03_bara"); await ucap("ep13_04_mbah", ratri)
	potong(Vector3(22.6, 1.55, 91.9), Vector3(21.6, 1.70, 92.9), 40, .5); await ucap("ep13_05_kembang", kembang); await jeda(.4); await ucap("ep13_07_kembang", kembang)
	potong(Vector3(22.6, 1.5, 92.3), Vector3(23.6, 1.48, 91.3), 38, .5); await ucap("ep13_08_bara", bar); potong(Vector3(22.6, 1.55, 91.9), Vector3(21.6, 1.70, 92.9), 34, .5); await ucap("ep13_09_kembang", kembang); await ucap("ep13_13_kembang", kembang)
	truk.visible = true; for l in sorot: l.visible = true
	Suara.efek3d("truk", Vector3(41, 1, 108), 2, 60); potong(Vector3(31, 2.2, 97.5), Vector3(41.5, 1.2, 108.5), 44, .5); await jeda(2.6); kembang.visible = false
	pemain.taruh(Vector3(25.2, 0, 93.9), .7); pemain.senter_nyala = true; bar.gaya = "senter"; bar.langsung(); ratri.hadap(pemain.global_position)
	Suara.putar3d("truk", truk, -4, 26); main("Ikuti truk daging itu"); lihat(Vector3(25.0, 1.3, 92.6), "Mbah Ratri", "", "Dia sudah menutup mata. Mulutnya masih mengunyah.")
	var p := periksa(Vector3(40.8, .7, 107.2), "Masuk ke kolong truk", Callable(), true, "E", 2.0); await tunggu(p)
	adegan(); pemain.taruh(Vector3(40.8, 0, 106.4), 0); bar.gaya = "jongkok"; bar.langsung(); potong(Vector3(38.6, 1.1, 104.3), Vector3(41.2, .9, 107.8), 46, .7); Suara.efek("truk", -2); bar.jalan_ke(Vector3(40.8, 0, 107.3), .8); await jeda(1.6); await Hud.gelap(1, 1.0)
