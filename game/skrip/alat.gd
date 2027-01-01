class_name Alat
extends RefCounted
## Benda-benda yang dipakai di beberapa bab: karung, tong, truk, rumah kampung, pohon, peti kemas.

static func karung(warna := Color("c9b68c"), tinggi := .95, benih := 1, tulisan := false) -> MeshInstance3D:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var nz := FastNoiseLite.new(); nz.seed = benih; nz.frequency = 1.6
	var pr := [[0.0, .0], [.0, .24], [.05, .31], [.25, .345], [.48, .33], [.66, .27], [.78, .17], [.84, .085], [.90, .10], [1.0, .17], [.97, .0]]; var n := 18
	for j in pr.size():
		for i in n + 1:
			var a := TAU * i / n; var r: float = pr[j][1]; var y: float = pr[j][0] * tinggi
			var g := 1.0 + .22 * nz.get_noise_3d(cos(a) * 1.3, y * 2.0, sin(a) * 1.3) + (.10 * sin(a * 7) if j > 5 and j < 10 else 0.0)
			st.set_smooth_group(0); st.set_color(warna.darkened(.25 if j in [7, 8] else .0)); st.set_uv(Vector2(float(i) / n * 3.0, y * 1.5)); st.add_vertex(Vector3(cos(a) * r * g, y, sin(a) * r * g * .86))
	for j in pr.size() - 1: for i in n:
		var k := j * (n + 1) + i; for q in [k, k + 1, k + n + 1, k + 1, k + n + 2, k + n + 1]: st.add_index(q)
	st.generate_normals()
	var m := MeshInstance3D.new(); m.mesh = st.commit(); var mt: StandardMaterial3D = Bangun.bahan("kain").duplicate(); mt.cull_mode = BaseMaterial3D.CULL_DISABLED; m.material_override = mt
	if tulisan:
		var d := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(.50, .42); q.subdivide_width = 8; q.orientation = PlaneMesh.FACE_Z
		var am := ArrayMesh.new(); var ar := q.get_mesh_arrays(); var v: PackedVector3Array = ar[Mesh.ARRAY_VERTEX]
		for i in v.size(): var a := v[i].x / .33; v[i] = Vector3(sin(a) * .385, v[i].y, cos(a) * .345)
		ar[Mesh.ARRAY_VERTEX] = v; am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); d.mesh = am; d.position.y = tinggi * .40
		var dm := StandardMaterial3D.new(); dm.albedo_texture = load("res://tekstur/karung_tulisan.png"); dm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; dm.roughness = .95; dm.cull_mode = BaseMaterial3D.CULL_DISABLED; d.material_override = dm; d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.add_child(d)
	return m

static func karung_tetap(b: Bangun, pos: Vector3, rot: Vector3, warna: Color, tinggi := .95, benih := 1) -> void:
	var k := karung(warna, tinggi, benih); b.gabung(k.mesh, Transform3D(Basis.from_euler(rot), pos)); k.free()

static func tong(b: Bangun, x: float, z: float, warna: Variant = "3f6a8a", h := .92, r := .30) -> void:
	b.silinder(Vector3(x, 0, z), Vector3(x, h, z), r, r, warna, "baja", 14)
	for y in [.02, h * .33, h * .66, h - .03]: b.silinder(Vector3(x, y, z), Vector3(x, y + .03, z), r + .012, r + .012, Color(warna).darkened(.25), "baja", 14, false)
	b.solid(AABB(Vector3(x - r, 0, z - r), Vector3(2 * r, h, 2 * r)))

static func peti(b: Bangun, x0: float, z0: float, x1: float, z1: float, h: float, y := 0.0) -> void:
	b.kotak(Vector3(x0, y, z0), Vector3(x1, y + h, z1), "9a7448", "kayu", true)
	for q in [y + .02, y + h - .09]: b.kotak(Vector3(x0 - .015, q, z0 - .015), Vector3(x1 + .015, q + .07, z1 + .015), "6e5030", "kayu")

## rumah kampung padat (tidak bisa dimasuki). jendela: daftar sisi "+x","-x","+z","-z"
static func gubuk(b: Bangun, x0: float, z0: float, x1: float, z1: float, cat: Variant, jendela: Array = [], nyala := "e8a850", h := 2.6) -> void:
	var W := Color(cat); var KT := "5e3f28"
	b.kotak(Vector3(x0, 0, z0), Vector3(x1, .7, z1), W.darkened(.35), "plester"); b.kotak(Vector3(x0, .7, z0), Vector3(x1, h, z1), W, "plester"); b.solid(AABB(Vector3(x0, 0, z0), Vector3(x1 - x0, h + 1, z1 - z0)))
	b.kotak(Vector3(x0 - .05, 0, z0 - .05), Vector3(x1 + .05, .14, z1 + .05), "77726a", "beton")
	for q in [[x0, z0], [x1, z0], [x0, z1], [x1, z1]]: b.kotak(Vector3(q[0] - .07, 0, q[1] - .07), Vector3(q[0] + .07, h, q[1] + .07), KT, "kayu")
	# atap pelana, bubungan searah z
	var xm := (x0 + x1) / 2; var lb := (x1 - x0) / 2 + .55; var t := 1.15; var sud := atan2(t, lb); var pj := sqrt(t * t + lb * lb) + .1
	for s in [-1.0, 1.0]: b.putar(Vector3(xm + s * lb / 2, h + t / 2 - .02, (z0 + z1) / 2), Vector3(pj, .05, z1 - z0 + .9), Color("8f8a86").lerp(Color("8a4f3a"), .35 + .3 * b.acak()), "seng", Basis(Vector3.BACK, -s * sud))
	for z in [z0, z1]:
		for i in 5: var y := h + t * i / 5.0 - .02; var w := lb * (1 - (i + .5) / 5.0) - .28; if w > 0: b.kotak(Vector3(xm - w, y, z - .04), Vector3(xm + w, y + t / 5.0, z + .04), W.darkened(.2), "kayu")
	for s in jendela:
		var c: Variant = nyala if b.acak() < .75 else "1a2230"
		if s[1] == "x":
			var x := (x1 if s[0] == "+" else x0); var d := .03 if s[0] == "+" else -.03
			for z in ([lerpf(z0, z1, .28), lerpf(z0, z1, .74)] if z1 - z0 > 5 else [(z0 + z1) / 2]):
				b.kotak(Vector3(x - absf(d) + d, 1.05, z - .5), Vector3(x + absf(d) + d, 1.95, z + .5), KT, "kayu"); b.kotak(Vector3(x + d, 1.11, z - .44), Vector3(x + d * 2.2, 1.89, z + .44), c, "nyala")
				b.kotak(Vector3(x + d * 1.5, 1.05, z - .025), Vector3(x + d * 2.6, 1.95, z + .025), KT, "kayu"); b.kotak(Vector3(x + d * 1.5, 1.47, z - .5), Vector3(x + d * 2.6, 1.52, z + .5), KT, "kayu")
		else:
			var z := (z1 if s[0] == "+" else z0); var d := .03 if s[0] == "+" else -.03; var x := xm
			b.kotak(Vector3(x - .5, 1.05, z - absf(d) + d), Vector3(x + .5, 1.95, z + absf(d) + d), KT, "kayu"); b.kotak(Vector3(x - .44, 1.11, z + d), Vector3(x + .44, 1.89, z + d * 2.2), c, "nyala"); b.kotak(Vector3(x - .025, 1.05, z + d * 1.5), Vector3(x + .025, 1.95, z + d * 2.6), KT, "kayu")

static func pintu_hias(b: Bangun, x: float, z: float, sisi: String, warna: Variant = "6f4a30") -> void:
	var d := .05 if sisi[0] == "+" else -.05
	if sisi[1] == "x": b.kotak(Vector3(x - .02, .14, z - .5), Vector3(x + d, 2.15, z + .5), "4a3020", "kayu"); b.kotak(Vector3(x, .14, z - .43), Vector3(x + d * 1.5, 2.08, z + .43), warna, "kayu")
	else: b.kotak(Vector3(x - .5, .14, z - .02), Vector3(x + .5, 2.15, z + d), "4a3020", "kayu"); b.kotak(Vector3(x - .43, .14, z), Vector3(x + .43, 2.08, z + d * 1.5), warna, "kayu")

static func pagar_bambu(b: Bangun, x0: float, z0: float, x1: float, z1: float, h := 1.9) -> void:
	var p := Vector2(x1 - x0, z1 - z0); var n := maxi(1, int(p.length() / .16))
	for i in n + 1: var q := Vector2(x0, z0) + p * i / n; var hh := h - .1 + .2 * b.acak(); b.kotak(Vector3(q.x - .035, 0, q.y - .035), Vector3(q.x + .035, hh, q.y + .035), Color("8a7448").darkened(.3 * b.acak()), "kayu")
	for y in [.45, h - .45]: b.kotak(Vector3(minf(x0, x1) - .05, y, minf(z0, z1) - .05), Vector3(maxf(x0, x1) + .05, y + .05, maxf(z0, z1) + .05), "5e4a2c", "kayu")
	b.solid(AABB(Vector3(minf(x0, x1) - .06, 0, minf(z0, z1) - .06), Vector3(absf(p.x) + .12, h, absf(p.y) + .12)))

static func tiang_listrik(b: Bangun, x: float, z: float) -> void:
	b.silinder(Vector3(x, 0, z), Vector3(x, 6.2, z), .11, .08, "4d4238", "kayu", 8); b.kotak(Vector3(x - .8, 5.6, z - .05), Vector3(x + .8, 5.72, z + .05), "4d4238", "kayu"); b.solid(AABB(Vector3(x - .12, 0, z - .12), Vector3(.24, 6, .24)))

static func kabel(b: Bangun, p: Vector3, q: Vector3, turun := .5) -> void:
	var a := p
	for i in range(1, 9): var t := i / 8.0; var c := p.lerp(q, t) - Vector3(0, turun * 4 * t * (1 - t), 0); b.silinder(a, c, .012, .012, "0c0c0e", "polos", 3, false); a = c

static func pisang(b: Bangun, x: float, z: float, s := 1.0) -> void:
	b.silinder(Vector3(x, 0, z), Vector3(x + .05, 1.7 * s, z), .11 * s, .08 * s, "5f6a3c", "kayu", 7)
	for i in 7:
		var a := TAU * i / 7 + b.acak(); var d := Vector3(cos(a), 0, sin(a)); var p := Vector3(x + .05, 1.7 * s, z)
		var e1 := p + d * .5 * s + Vector3(0, .5 * s, 0); var e2 := p + d * 1.25 * s + Vector3(0, .25 * s, 0)
		for q in [[p, e1], [e1, e2]]:
			var w: Vector3 = (q[1] - q[0]); b.putar((q[0] + q[1]) / 2, Vector3(.26 * s, .015, w.length()), Color("4c6a34").darkened(.3 * b.acak()), "rumput", Basis.looking_at(-w.normalized(), Vector3.UP))

static func jemuran(b: Bangun, x0: float, z0: float, x1: float, z1: float) -> void:
	for q in [[x0, z0], [x1, z1]]: b.silinder(Vector3(q[0], 0, q[1]), Vector3(q[0], 1.95, q[1]), .03, .03, "6a5a3a", "kayu", 6)
	b.silinder(Vector3(x0, 1.9, z0), Vector3(x1, 1.9, z1), .008, .008, "999999", "polos", 4, false)
	var W := ["b9b2a2", "7a4a48", "4a5a72", "8a7a4a", "c8c0b0"]; var n := int(Vector2(x1 - x0, z1 - z0).length() / .62)
	for i in n:
		var t := (i + .5) / n; var p := Vector3(lerpf(x0, x1, t), 0, lerpf(z0, z1, t)); var h := .7 + .5 * b.acak()
		b.putar(p + Vector3(0, 1.9 - h / 2, 0), Vector3(.48, h, .025), W[int(b.acak() * 5)], "kain", Basis(Vector3.UP, atan2(x1 - x0, z1 - z0) + PI / 2))

static func gerobak(b: Bangun, x: float, z: float) -> void:
	b.kotak(Vector3(x - .5, .55, z - .85), Vector3(x + .5, 1.1, z + .85), "7a3a30", "kayu"); b.kotak(Vector3(x - .55, 1.08, z - .9), Vector3(x + .55, 1.13, z + .9), "4d3524", "kayu")
	for s in [-.56, .56]: b.silinder(Vector3(x + s - .03, .36, z + .3), Vector3(x + s + .03, .36, z + .3), .36, .36, "2a2522", "polos", 14)
	for q in [[-.45, -.8], [.45, -.8], [-.45, .8], [.45, .8]]: b.kotak(Vector3(x + q[0] - .03, 0, z + q[1] - .03), Vector3(x + q[0] + .03, 2.0, z + q[1] + .03), "4d3524", "kayu")
	b.kotak(Vector3(x - .65, 2.0, z - 1.0), Vector3(x + .65, 2.05, z + 1.0), "a4483a", "seng"); b.solid(AABB(Vector3(x - .55, 0, z - .9), Vector3(1.1, 1.2, 1.8)))

## truk pengangkut; hidung ke +z. Kembalikan simpul supaya bisa bergerak
static func truk(induk: Node3D, pos: Vector3, y := 0.0) -> Node3D:
	var n := Node3D.new(); induk.add_child(n); n.position = pos; n.rotation.y = y; var b := Bangun.new(n)
	var C := "4a5348"; var H := "17181a"
	b.kotak(Vector3(-.95, .62, -3.3), Vector3(.95, .78, 2.9), H, "baja"); b.kotak(Vector3(-1.08, .78, -3.35), Vector3(1.08, .90, 1.15), "4d4a44", "kayu")
	# kabin
	b.kotak(Vector3(-1.02, .7, 1.35), Vector3(1.02, 1.55, 2.95), C, "baja"); b.kotak(Vector3(-.98, 1.55, 1.35), Vector3(.98, 2.35, 2.45), C, "baja"); b.kotak(Vector3(-.88, 1.62, 2.44), Vector3(.88, 2.25, 2.47), "0d141c", "ubinb")
	for s in [-1, 1]: b.kotak(Vector3(s * .985 - .01, 1.62, 1.55), Vector3(s * .985 + .01, 2.2, 2.3), "0d141c", "ubinb"); b.silinder(Vector3(s * .72, 1.05, 2.95), Vector3(s * .72, 1.05, 2.99), .15, .15, "fff2c8", "nyala", 14); b.kotak(Vector3(s * .9 - .08, 1.0, -3.37), Vector3(s * .9 + .08, 1.12, -3.34), "a01410", "nyala")
	b.kotak(Vector3(-1.05, .5, 2.9), Vector3(1.05, .74, 3.05), H, "baja"); b.kotak(Vector3(-.5, .95, 2.95), Vector3(.5, 1.35, 2.98), H, "baja")
	for i in 5: b.kotak(Vector3(-.48, .98 + i * .075, 2.97), Vector3(.48, 1.01 + i * .075, 3.0), "6a6e6a", "baja")
	# bak terpal
	for s in [-1, 1]: b.kotak(Vector3(s * 1.05 - .03, .9, -3.3), Vector3(s * 1.05 + .03, 1.55, 1.1), C, "baja"); b.kotak(Vector3(s * 1.04 - .02, 1.55, -3.25), Vector3(s * 1.04 + .02, 2.45, 1.1), "3a3f34", "kain")
	b.kotak(Vector3(-1.06, 2.42, -3.25), Vector3(1.06, 2.50, 1.1), "3a3f34", "kain"); b.kotak(Vector3(-1.05, .9, 1.06), Vector3(1.05, 2.45, 1.12), "3a3f34", "kain")
	for z in [-2.4, -1.45, 2.2]:
		for s in [-1, 1]: b.silinder(Vector3(s * .78, .46, z), Vector3(s * 1.06, .46, z), .46, .46, H, "polos", 18); b.silinder(Vector3(s * 1.06, .46, z), Vector3(s * 1.07, .46, z), .2, .2, "6a6e6a", "baja", 10)
		b.silinder(Vector3(-.8, .46, z), Vector3(.8, .46, z), .06, .06, H, "baja", 6)
	b.selesai(); return n

static func kontainer(b: Bangun, x: float, z: float, warna: Variant, arah_x := false, y := 0.0) -> void:
	var px := 6.0 if arah_x else 2.4; var pz := 2.4 if arah_x else 6.0; var C := Color(warna)
	b.kotak(Vector3(x - px / 2, y + .05, z - pz / 2), Vector3(x + px / 2, y + 2.55, z + pz / 2), C, "seng", y < 1)
	for q in [[-1, -1], [1, -1], [-1, 1], [1, 1]]: b.kotak(Vector3(x + q[0] * px / 2 - .07, y, z + q[1] * pz / 2 - .07), Vector3(x + q[0] * px / 2 + .07, y + 2.6, z + q[1] * pz / 2 + .07), C.darkened(.35), "baja")
	for yy in [y, y + 2.5]:
		for s in [-1, 1]:
			b.kotak(Vector3(x - px / 2, yy, z + s * pz / 2 - .05), Vector3(x + px / 2, yy + .12, z + s * pz / 2 + .05), C.darkened(.35), "baja"); b.kotak(Vector3(x + s * px / 2 - .05, yy, z - pz / 2), Vector3(x + s * px / 2 + .05, yy + .12, z + pz / 2), C.darkened(.35), "baja")
	for s in [-.5, .5]:
		if arah_x: b.kotak(Vector3(x + px / 2, y + .1, z + s - .02), Vector3(x + px / 2 + .07, y + 2.45, z + s + .02), "9a9a94", "baja")
		else: b.kotak(Vector3(x + s - .02, y + .1, z + pz / 2), Vector3(x + s + .02, y + 2.45, z + pz / 2 + .07), "9a9a94", "baja")

static func pagar_kawat(b: Bangun, x0: float, z0: float, x1: float, z1: float, h := 2.6) -> void:
	var p := Vector2(x1 - x0, z1 - z0); var n := maxi(1, int(p.length() / 2.5)); var d := p.normalized()
	for i in n + 1: var q := Vector2(x0, z0) + p * i / n; b.silinder(Vector3(q.x, 0, q.y), Vector3(q.x, h, q.y), .035, .035, "7a7f80", "baja", 6)
	var L := p.length(); var a := Vector3(x0, 0, z0); var D := Vector3(d.x, 0, d.y)
	var t := 0.0
	while t < L:   # anyaman renggang
		var w := minf(.55, L - t); b.silinder(a + D * t, a + D * (t + w) + Vector3(0, h * .96, 0), .006, .006, "8a8f90", "polos", 3, false); b.silinder(a + D * (t + w), a + D * t + Vector3(0, h * .96, 0), .006, .006, "8a8f90", "polos", 3, false); t += .55
	for y in [.1, h * .5, h, h + .16, h + .32]: b.silinder(a + Vector3(0, y, 0), a + D * L + Vector3(0, y, 0), .008, .008, "8a8f90", "polos", 3, false)
	b.solid(AABB(Vector3(minf(x0, x1) - .05, 0, minf(z0, z1) - .05), Vector3(absf(p.x) + .1, h, absf(p.y) + .1)))

static func kamboja(b: Bangun, x: float, z: float, s := 1.0) -> void:
	var R := func(f: Callable, p: Vector3, d: Vector3, r: float, l: int):
		var q := p + d * (.95 - l * .17) * s; b.silinder(p, q, r, r * .72, "7d756a", "kayu", 6, false)
		if l >= 3:
			for i in 5: var a := TAU * i / 5; var e := Vector3(cos(a), .25, sin(a)).normalized(); b.putar(q + e * .16 * s, Vector3(.09 * s, .012, .34 * s), "3f5c36", "rumput", Basis.looking_at(-e, Vector3.UP))
			if b.acak() < .6: b.putar(q + Vector3(0, .08, 0), Vector3(.10, .05, .10) * s, "f1ead2", "polos", Basis(Vector3.UP, .7))
			return
		for i in 2 + (1 if l == 0 else 0): var a := TAU * (i / (3.0 if l == 0 else 2.0)) + b.acak() * 1.4; f.call(f, q, (d + Vector3(cos(a), .15, sin(a)) * .85).normalized(), r * .72, l + 1)
	R.call(R, Vector3(x, 0, z), Vector3(.12, 1, .05).normalized(), .15 * s, 0); b.solid(AABB(Vector3(x - .2, 0, z - .2), Vector3(.4, 2, .4)))
