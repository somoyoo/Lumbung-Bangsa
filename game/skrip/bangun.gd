class_name Bangun
extends RefCounted
## Pembangun ruang: kotak & silinder digabung per bahan dan per petak supaya draw call sedikit.
## Kotak padat otomatis jadi dinding tabrakan dan kisi jalan penjaga.

var PETAK := 12.0
const UBIN := {"polos": 1.0, "beton": 4.0, "plester": 3.0, "seng": 2.6, "kayu": 1.1, "kardus": 0.7, "baja": 1.5, "ubin": 1.9, "ubinb": 1.6, "tanah": 4.0, "aspal": 4.0, "bata": 2.2, "kain": 0.8, "rumput": 3.5, "nyala": 1.0, "air": 3.0, "noda": 1.0}
static var _bahan := {}

var _d := {}
var padat: Array[AABB] = []
var induk: Node3D
var _tubuh: StaticBody3D
var _rng := RandomNumberGenerator.new()

func _init(n: Node3D, benih := 31) -> void:
	induk = n; _rng.seed = benih
	_tubuh = StaticBody3D.new(); _tubuh.collision_layer = 1; n.add_child(_tubuh)

func acak() -> float: return _rng.randf()

static func bahan(n: String) -> StandardMaterial3D:
	if _bahan.has(n): return _bahan[n]
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true
	m.roughness = 0.92; m.metallic_specular = 0.25
	var t: String = {"polos": "", "nyala": "", "baja": "logam", "ubinb": "ubin", "air": "aspal"}.get(n, n)
	if n == "noda": m.albedo_texture = load("res://tekstur/noda.png"); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; t = ""
	if t != "": m.albedo_texture = load("res://tekstur/%s.jpg" % t)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	match n:
		"kain": m.cull_mode = BaseMaterial3D.CULL_DISABLED
		"noda": m.roughness = .25; m.metallic_specular = .6; m.cull_mode = BaseMaterial3D.CULL_DISABLED
		"nyala": m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		"ubinb": m.roughness = 0.28; m.metallic_specular = 0.6
		"baja": m.roughness = 0.6; m.metallic_specular = 0.45
		"aspal": m.roughness = 0.5; m.metallic_specular = 0.5
		"air": m.roughness = 0.08; m.metallic_specular = 0.9; m.albedo_color = Color(0.5, 0.6, 0.6, 0.82); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_bahan[n] = m
	return m

func _k(b: String, p: Vector3) -> Array:
	var k := "%s|%d|%d" % [b, floori(p.x / PETAK), floori(p.z / PETAK)]
	if not _d.has(k): _d[k] = [PackedVector3Array(), PackedVector3Array(), PackedVector2Array(), PackedColorArray(), PackedInt32Array()]
	return _d[k]

func _sisi(a: Array, p: PackedVector3Array, n: Vector3, c: Color, ub: float, uv := PackedVector2Array()) -> void:
	var o: int = a[0].size()
	a[0].append_array(p)
	for i in p.size():
		a[1].append(n); a[3].append(c)
		if uv.size(): a[2].append(uv[i])
		elif absf(n.y) > 0.7: a[2].append(Vector2(p[i].x, p[i].z) / ub)
		elif absf(n.x) > 0.7: a[2].append(Vector2(p[i].z, -p[i].y) / ub)
		else: a[2].append(Vector2(p[i].x, -p[i].y) / ub)
	for i in range(1, p.size() - 1): a[4].append_array(PackedInt32Array([o, o + i, o + i + 1]))

func solid(a: AABB) -> void:
	padat.append(a)
	var s := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = a.size; s.shape = b
	s.position = a.get_center(); _tubuh.add_child(s)

## kotak dari sudut ke sudut
func kotak(a: Vector3, b: Vector3, warna: Variant, bh := "polos", pd := false) -> void:
	var lo := Vector3(minf(a.x, b.x), minf(a.y, b.y), minf(a.z, b.z)); var hi := Vector3(maxf(a.x, b.x), maxf(a.y, b.y), maxf(a.z, b.z))
	# permukaan lebar dipecah per petak supaya batas 8 lampu per benda tidak terasa
	if bh != "nyala" and (hi.x - lo.x > PETAK * 1.5 or hi.z - lo.z > PETAK * 1.5):
		var nx := maxi(1, ceili((hi.x - lo.x) / PETAK)); var nz := maxi(1, ceili((hi.z - lo.z) / PETAK))
		for i in nx: for j in nz:
			_kotak(Vector3(lerpf(lo.x, hi.x, float(i) / nx), lo.y, lerpf(lo.z, hi.z, float(j) / nz)), Vector3(lerpf(lo.x, hi.x, float(i + 1) / nx), hi.y, lerpf(lo.z, hi.z, float(j + 1) / nz)), warna, bh)
	else: _kotak(lo, hi, warna, bh)
	if pd: solid(AABB(lo, hi - lo))

func _kotak(lo: Vector3, hi: Vector3, warna: Variant, bh: String) -> void:
	putar((lo + hi) / 2, hi - lo, warna, bh, Basis.IDENTITY)

## kotak dari pusat + ukuran, boleh diputar
func putar(c: Vector3, s: Vector3, warna: Variant, bh := "polos", B := Basis.IDENTITY) -> void:
	var col := Color(warna) if warna is String else (warna as Color)
	var a := _k(bh, c); var ub: float = UBIN[bh]; var h := s / 2
	for q in [[Vector3.RIGHT, Vector3.UP, Vector3.FORWARD], [Vector3.LEFT, Vector3.UP, Vector3.BACK], [Vector3.UP, Vector3.FORWARD, Vector3.RIGHT], [Vector3.DOWN, Vector3.BACK, Vector3.RIGHT], [Vector3.BACK, Vector3.UP, Vector3.RIGHT], [Vector3.FORWARD, Vector3.UP, Vector3.LEFT]]:
		var n: Vector3 = q[0]; var u: Vector3 = q[1]; var v: Vector3 = q[2]
		var P := PackedVector3Array()
		for e in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
			P.append(c + B * ((n + u * e[0] + v * e[1]) * h))
		var uv := PackedVector2Array()
		if B != Basis.IDENTITY:
			for e in [[-1, -1], [1, -1], [1, 1], [-1, 1]]: uv.append(Vector2(v.abs().dot(h) * e[1], u.abs().dot(h) * e[0]) / ub)
		_sisi(a, P, B * n, col, ub, uv)

func silinder(p: Vector3, q: Vector3, r0: float, r1: float, warna: Variant, bh := "polos", n := 10, tutup := true) -> void:
	var col := Color(warna) if warna is String else (warna as Color)
	var a := _k(bh, (p + q) / 2); var ub: float = UBIN[bh]; var d := (q - p).normalized()
	var u := d.cross(Vector3.RIGHT if absf(d.x) < 0.8 else Vector3.UP).normalized(); var v := d.cross(u); var L := p.distance_to(q)
	for i in n:
		var t0 := TAU * i / n; var t1 := TAU * (i + 1) / n
		var e0 := u * cos(t0) + v * sin(t0); var e1 := u * cos(t1) + v * sin(t1)
		var o: int = a[0].size()
		a[0].append_array(PackedVector3Array([p + e0 * r0, q + e0 * r1, q + e1 * r1, p + e1 * r0]))
		a[1].append_array(PackedVector3Array([e0, e0, e1, e1])); for k in 4: a[3].append(col)
		a[2].append_array(PackedVector2Array([Vector2(t0 * r0 / ub, 0), Vector2(t0 * r0 / ub, L / ub), Vector2(t1 * r0 / ub, L / ub), Vector2(t1 * r0 / ub, 0)]))
		a[4].append_array(PackedInt32Array([o, o + 1, o + 2, o, o + 2, o + 3]))
	if tutup:
		for z in [[q, r1, d, 1], [p, r0, -d, -1]]:
			var P := PackedVector3Array()
			for i in n:
				var t: float = TAU * i / n * z[3]
				P.append(z[0] + (u * cos(t) + v * sin(t)) * z[1])
			P.reverse()
			_sisi(a, P, z[2], col, ub)

## medan segitiga bebas (gundukan, tanah bergelombang). f(x,z) -> tinggi
func medan(r: Rect2, n: int, f: Callable, warna: Variant, bh: String) -> void:
	var col := Color(warna) if warna is String else (warna as Color); var ub: float = UBIN[bh]
	var a := _k(bh, Vector3(r.get_center().x, 0, r.get_center().y)); var o: int = a[0].size(); var s := r.size / n; var e := 0.12
	for j in n + 1: for i in n + 1:
		var x := r.position.x + s.x * i; var z := r.position.y + s.y * j
		a[0].append(Vector3(x, f.call(x, z), z)); a[1].append(Vector3(f.call(x - e, z) - f.call(x + e, z), 2 * e, f.call(x, z - e) - f.call(x, z + e)).normalized())
		a[2].append(Vector2(x, z) / ub); a[3].append(col)
	for j in n: for i in n:
		var k := o + j * (n + 1) + i
		a[4].append_array(PackedInt32Array([k, k + 1, k + n + 1, k + 1, k + n + 2, k + n + 1]))

## gabungkan mesh lain ke kumpulan bahan (supaya tidak menambah draw call)
func gabung(m: Mesh, T: Transform3D, bh := "kain") -> void:
	var r := m.surface_get_arrays(0); var a := _k(bh, T.origin); var o: int = a[0].size(); var v: PackedVector3Array = r[Mesh.ARRAY_VERTEX]; var n: PackedVector3Array = r[Mesh.ARRAY_NORMAL]; var ix: PackedInt32Array = r[Mesh.ARRAY_INDEX]
	for i in v.size(): a[0].append(T * v[i]); a[1].append((T.basis * n[i]).normalized()); a[3].append(r[Mesh.ARRAY_COLOR][i] if r[Mesh.ARRAY_COLOR] else Color.WHITE)
	a[2].append_array(r[Mesh.ARRAY_TEX_UV])
	for i in ix: a[4].append(o + i)

## noda darah di lantai (dilewati bila setelan darah = disembunyikan)
func noda(p: Vector3, besar := 1.0, w := Color(.22, .015, .012, .92)) -> void:
	if not Permainan.darah(): return
	var t := acak() * TAU; var P := PackedVector3Array(); var u := Vector3(cos(t), 0, sin(t)) * besar / 2; var v := Vector3(-sin(t), 0, cos(t)) * besar / 2
	for e in [[-1, -1], [1, -1], [1, 1], [-1, 1]]: P.append(p + u * e[0] + v * e[1])
	_sisi(_k("noda", p), P, Vector3.UP, w, 1.0, PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]))

func selesai() -> void:
	for k in _d:
		var a: Array = _d[k]; var m := ArrayMesh.new(); var s := []; s.resize(Mesh.ARRAY_MAX)
		s[Mesh.ARRAY_VERTEX] = a[0]; s[Mesh.ARRAY_NORMAL] = a[1]; s[Mesh.ARRAY_TEX_UV] = a[2]; s[Mesh.ARRAY_COLOR] = a[3]; s[Mesh.ARRAY_INDEX] = a[4]
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, s)
		var i := MeshInstance3D.new(); i.mesh = m; i.material_override = bahan(k.get_slice("|", 0)); induk.add_child(i)
		if k.begins_with("nyala") or k.begins_with("air") or k.begins_with("noda"): i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_d.clear()

## papan/poster bergambar. y = arah hadap (radian, 0 = ke +z)
func papan(gbr: String, pos: Vector3, uk: Vector2, y := 0.0, nyala := 0.0, x := 0.0) -> MeshInstance3D:
	var m := QuadMesh.new(); m.size = uk
	var s := StandardMaterial3D.new(); s.albedo_texture = load("res://tekstur/" + gbr); s.roughness = 0.9; s.metallic_specular = 0.2
	if gbr.ends_with(".png"): s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	if nyala > 0: s.emission_enabled = true; s.emission_texture = s.albedo_texture; s.emission_energy_multiplier = nyala; s.albedo_color = Color(0.1, 0.1, 0.1)
	m.material = s
	var i := MeshInstance3D.new(); i.mesh = m; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	induk.add_child(i); i.position = pos; i.rotation = Vector3(x, y, 0)
	return i

func lampu(pos: Vector3, warna: Variant, kuat: float, jauh: float, redup := 1.2) -> OmniLight3D:
	var l := OmniLight3D.new(); l.light_color = Color(warna) if warna is String else (warna as Color); l.light_energy = kuat; l.omni_range = jauh; l.omni_attenuation = redup; l.light_specular = 0.3
	induk.add_child(l); l.position = pos
	return l

## kisi jalan untuk penjaga (dan penguji otomatis)
func kisi(r: Rect2, sel := 0.5, badan := 0.30) -> AStarGrid2D:
	var g := AStarGrid2D.new(); g.region = Rect2i(0, 0, ceili(r.size.x / sel), ceili(r.size.y / sel)); g.cell_size = Vector2(sel, sel); g.offset = r.position + Vector2(sel, sel) / 2
	g.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES; g.update()
	for a in padat:
		if a.position.y > 1.3 or a.end.y < 0.25: continue
		var lo := (Vector2(a.position.x, a.position.z) - Vector2(badan, badan) - g.offset) / sel; var hi := (Vector2(a.end.x, a.end.z) + Vector2(badan, badan) - g.offset) / sel
		for i in range(maxi(0, ceili(lo.x)), mini(g.region.size.x - 1, floori(hi.x)) + 1):
			for j in range(maxi(0, ceili(lo.y)), mini(g.region.size.y - 1, floori(hi.y)) + 1): g.set_point_solid(Vector2i(i, j))
	return g

static func benda(n: String) -> Node3D:
	var o: Node3D = load("res://model/%s.glb" % n).instantiate()
	for m in o.find_children("*", "MeshInstance3D"): m.material_override = bahan_benda()
	return o

static func bahan_benda() -> StandardMaterial3D:
	if _bahan.has("_benda"): return _bahan["_benda"]
	var m := StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true; m.roughness = 0.62; m.metallic_specular = 0.4
	_bahan["_benda"] = m
	return m

## tumpukan banyak benda sama dalam satu draw call
func banyak(mesh: Mesh, t: Array, warna: Array, mat: Material = null) -> MultiMeshInstance3D:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = warna.size() > 0; mm.mesh = mesh; mm.instance_count = t.size()
	for i in t.size():
		mm.set_instance_transform(i, t[i])
		if warna.size(): mm.set_instance_color(i, warna[i])
	var n := MultiMeshInstance3D.new(); n.multimesh = mm; n.material_override = mat if mat else bahan_benda(); induk.add_child(n)
	return n

static func mesh_benda(n: String) -> Mesh:
	var o: Node = load("res://model/%s.glb" % n).instantiate()
	var m: Mesh = o.find_children("*", "MeshInstance3D")[0].mesh
	o.free()
	return m
