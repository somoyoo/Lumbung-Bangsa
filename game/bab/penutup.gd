extends BabDasar
## PENUTUP: bawah air, jumlah bukti, lalu adegan tambahan bila 12 bukti lengkap.

var tanpa_tangkap := true
var bar: Orang
var gelembung: Array = []

func bagian() -> Array: return [bawah_air]

func bangun() -> void:
	bar = pemain.orang; pemain.senter_nyala = false; kam.far = 40
	var b := bg
	# berkas cahaya dari permukaan
	var s := Shader.new(); s.code = "shader_type spatial;render_mode unshaded,blend_add,cull_disabled,depth_draw_never,fog_disabled;uniform float k=.16;void fragment(){float a=smoothstep(0.0,.5,UV.x)*smoothstep(1.0,.5,UV.x)*(1.0-UV.y);ALBEDO=vec3(.45,.75,.85);ALPHA=a*a*k*(.8+.2*sin(TIME*.8+UV.x*9.0));}"
	for i in 6:
		var q := MeshInstance3D.new(); var m := QuadMesh.new(); m.size = Vector2(1.0 + .5 * (i % 3), 9); q.mesh = m; var mt := ShaderMaterial.new(); mt.shader = s; q.material_override = mt; add_child(q); q.position = Vector3(-4 + i * 1.6, 2.5, -2.0 - (i % 2)); q.rotation = Vector3(0, .1 * i, -.28)
	# ruangan putih
	b.kotak(Vector3(38, -.1, -3), Vector3(44, 0, 3), "e8ecec", "ubinb"); b.kotak(Vector3(38, 3.2, -3), Vector3(44, 3.3, 3), "f4f6f6", "polos"); b.kotak(Vector3(38, 0, -3.1), Vector3(44, 3.2, -3), "f0f3f3", "ubin"); b.kotak(Vector3(37.9, 0, -3), Vector3(38, 3.2, 3), "f0f3f3", "ubin"); b.kotak(Vector3(44, 0, -3), Vector3(44.1, 3.2, 3), "f0f3f3", "ubin")
	b.kotak(Vector3(40.2, 3.14, -.2), Vector3(41.8, 3.2, .2), "ffffff", "nyala")
	b.papan("goresan.jpg", Vector3(40.9, 1.0, -2.985), Vector2(2.2, 1.24))
	b.lampu(Vector3(41, 2.7, 0), "f4fbff", 1.3, 7, .8)

func _process(dt: float) -> void:
	super(dt)
	for g in gelembung: g.position.y += g.get_meta("v") * dt; g.position.x += sin(_t * 2 + g.get_meta("v") * 30) * .05 * dt; if g.position.y > 3: g.position.y = -2.5
	if bar.visible and _gcam.has("p") and kam.global_position.x < 30: bar.rotation = Vector3(.35 + .10 * sin(_t * .5), _t * .08, .25 + .1 * sin(_t * .37)); bar.position.y = -.3 + .15 * sin(_t * .6) - _t * .02

func bawah_air() -> void:
	adegan(); Hud.gelap(1, 0); suasana("04141c", "3f7f92", .75, .06); isi_kuat = .5; Suara.latar("bawah_air", -6); Suara.musik("m_lintang", -8)
	pemain.set_physics_process(false); pemain.global_position = Vector3.ZERO; bar.gaya = "raih"; bar.langkah_bunyi = ""; bar.langsung()
	var sp := SphereMesh.new(); sp.radius = .02; sp.height = .04; sp.radial_segments = 8; sp.rings = 4; var mt := StandardMaterial3D.new(); mt.albedo_color = Color(.7, .9, 1, .5); mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mt.roughness = .1
	for i in 26: var g := MeshInstance3D.new(); g.mesh = sp; g.material_override = mt; add_child(g); g.position = Vector3(randf_range(-1.6, 1.6), randf_range(-2.5, 3), randf_range(-1.2, 1.2)); g.scale = Vector3.ONE * randf_range(.4, 1.6); g.set_meta("v", randf_range(.2, .5)); gelembung.append(g)
	bg.lampu(Vector3(.8, 2.6, 1.2), "9fe0f0", 2.2, 5)
	potong(Vector3(.6, -.6, 4.4), Vector3(0, .6, 0), 46, .8); geser(Vector3(.3, .5, 2.6), Vector3(0, .8, 0), 40, 11); await Hud.gelap(0, 2.0); await ucap("ep15_12_bara"); await ucap("ep15_13_bara")
	gambar("sisa_kertas.jpg", Vector2(1.5, 1.0), Vector3(-.2, .05, -.06)); await jeda(4.5); Hud.benda_tutup(); await jeda(.4)
	Suara.efek("bukti", -14); Hud.benda(Bangun.benda("jepit"), 18.0, "", "", Vector3(-.2, 0, 0), true); await jeda(3.2); await teks("BARA", "Dia masih hidup."); await jeda(1.2); Hud.benda_tutup(); await Hud.gelap(1, 2.0)
	bar.visible = false; Suara.latar_henti("bawah_air"); Suara.musik(""); await jeda(.8)
	var n := Permainan.jumlah_bukti(); Suara.efek("stempel", -6); await Hud.besar("%d DARI 12 BUKTI DITEMUKAN" % n, 46, 3.0)
	if n >= 12: await _ruang_putih()
	else: await Hud.besar("Ada yang masih tertinggal. Cari semua bukti untuk melihat adegan tambahan", 24, 4.0)
	Permainan.pindah("res://bab/kredit.tscn"); await get_tree().create_timer(600).timeout

func _ruang_putih() -> void:
	suasana("dfe6e8", "ffffff", .62, 0); isi_kuat = 0; for g in gelembung: g.visible = false
	var l := Orang.buat("lintang_polos", .97); add_child(l); l.position = Vector3(40.1, 0, -2.3); l.rotation.y = 2.0; l.gaya = "dudukbumi"; l.langsung()
	# selimut kelabu menutup kakinya
	var sl := MeshInstance3D.new(); var sm := SphereMesh.new(); sm.radial_segments = 16; sm.rings = 8; sl.mesh = sm; var sb := StandardMaterial3D.new(); sb.albedo_color = Color("7f8a90"); sb.roughness = 1; sl.material_override = sb; add_child(sl); sl.position = l.position + Vector3(.909, 0, -.416) * .45 + Vector3(0, .06, 0); sl.rotation.y = 2.0; sl.scale = Vector3(.78, .46, 1.45)
	Suara.latar("lampu", -20); Suara.musik("m_lintang", -10)
	potong(Vector3(42.9, 1.7, 2.3), Vector3(40.7, .7, -2.6), 46, .3); geser(Vector3(42.2, 1.25, 1.1), Vector3(40.5, .7, -2.6), 40, 9); await Hud.gelap(0, 1.5); Suara.efek("pena", -6); await jeda(2.2); Suara.efek("pena", -6); await jeda(3.5)
	l.toleh = -.25; potong(Vector3(41.45, .82, -2.0), Vector3(40.15, .74, -2.3), 36, .3); await jeda(1.6); await teks("LINTANG", "Kakakku pasti datang.", l); await jeda(1.8); await Hud.gelap(1, 1.5)
