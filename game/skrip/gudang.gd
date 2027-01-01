class_name Gudang
extends RefCounted
## Gudang balai kota (dari acuan/kode/gudang.js).

const GUNUNG := [[4.6, -9.5, 5.4, 4.6], [-4.4, -13.0, 4.2, 3.1], [8.6, -1.2, 2.6, 1.8]]
static var _n: FastNoiseLite

static func tinggi(x: float, z: float) -> float:
	if _n == null: _n = FastNoiseLite.new(); _n.frequency = .55; _n.seed = 4
	var h := 0.0
	for g in GUNUNG:
		var d := Vector2(x - g[0], z - g[1]).length() / float(g[2]) * (1 + .14 * _n.get_noise_2d(x * .9 + g[0], z * .9))
		if d < 1: h = maxf(h, g[3] * pow(1 - d, .82) * (1.0 + .16 * _n.get_noise_2d(x * 1.9, z * 1.9)))
	return h

static func bangun(b: Bangun) -> void:
	var K := func(x0, y0, z0, x1, y1, z1, c, m := "polos", pd := false): b.kotak(Vector3(x0, y0, z0), Vector3(x1, y1, z1), c, m, pd)
	var TMB := "aaa294"; var SNG := "93a0ae"; var KY := "9a7448"; var LG := "5a6b76"; var KD := "b9935e"; var RG := "8a4a30"
	K.call(-12, -.2, -21, 12, 0, 17, "a5a39c", "beton", true); K.call(-12, 7, -21, 12, 7.1, 17, SNG, "seng")
	var D := func(x0, z0, x1, z1): K.call(x0, 0, z0, x1, 3.2, z1, TMB, "plester"); K.call(x0, 3.2, z0, x1, 7, z1, SNG, "seng"); b.solid(AABB(Vector3(x0, 0, z0), Vector3(x1 - x0, 7, z1 - z0)))
	D.call(-12, -21, -11.8, 17); D.call(-12, -21, 12, -20.8); D.call(-12, 16.8, -2, 17); D.call(2, 16.8, 12, 17); K.call(-2, 3.4, 16.8, 2, 7, 17, SNG, "seng")
	K.call(11.8, 0, -21, 12, 3.2, 17, TMB, "plester"); K.call(11.8, 3.2, -21, 12, 4.5, 17, SNG, "seng"); K.call(11.8, 6.2, -21, 12, 7, 17, SNG, "seng"); b.solid(AABB(Vector3(11.8, 0, -21), Vector3(.2, 7, 38)))
	var z := -21.0
	for w in [-17.0, -11.5, -6.0, -.5, 5.0, 10.5]:
		K.call(11.8, 4.5, z, 12, 6.2, w, SNG, "seng"); z = w + 2.2
		K.call(11.95, 4.5, w, 11.97, 6.2, w + 2.2, "27466e", "nyala")
		for q in 3: K.call(11.84, 4.5, w + (q + 1) * .55 - .02, 11.94, 6.2, w + (q + 1) * .55 + .02, LG, "baja")
		K.call(11.84, 5.33, w, 11.94, 5.37, w + 2.2, LG, "baja")
	K.call(11.8, 4.5, z, 12, 6.2, 17, SNG, "seng")
	# rangka baja
	for i in 6:
		var zz := -18 + i * 5.5
		for x in [-11.6, 11.5]: K.call(x - .1, 0, zz - .12, x + .1, 6.2, zz + .12, LG, "baja")
		K.call(-11.7, 6.15, zz - .08, 11.7, 6.33, zz + .08, LG, "baja"); K.call(-11.7, 6.72, zz - .06, 11.7, 6.84, zz + .06, LG, "baja")
		for k in 14: var x := -11 + k * 1.6; b.silinder(Vector3(x, 6.3, zz), Vector3(x + .8, 6.75, zz), .03, .03, LG, "baja", 3, false); b.silinder(Vector3(x + .8, 6.75, zz), Vector3(x + 1.6, 6.3, zz), .03, .03, LG, "baja", 3, false)
	# rak + kardus
	var KR := []
	for r in [[-6.2, -7.0, 7.7], [-9.9, -16.0, 12.0], [6.6, 3.5, 13.5], [10.6, 3.5, 12.5]]:
		var x: float = r[0]; var w := .95; var zz: float = r[1]
		while zz <= r[2] + .01:
			for q in [-w / 2, w / 2]: K.call(x + q - .03, 0, zz - .03, x + q + .03, 3.5, zz + .03, RG, "baja")
			zz += 2.1
		for y in [.14, 1.05, 1.96, 2.87]:
			K.call(x - w / 2, y, r[1], x + w / 2, y + .05, r[2], KY, "kayu")
			for q in [-w / 2, w / 2]: K.call(x + q - .02, y - .06, r[1], x + q + .02, y + .06, r[2], RG, "baja")
			var c: float = r[1] + .12
			while c < r[2] - .7:
				var a := b.acak()
				if a < .52: var s := .36 + b.acak() * .34; var h := .26 + b.acak() * .36; K.call(x - w / 2 + .08, y + .05, c, x + w / 2 - .12 - b.acak() * .2, y + .05 + h, c + s, Color(KD).darkened(b.acak() * .25), "kardus"); c += s + .05 + b.acak() * .1
				elif a < .84: KR.append([x, y + .05, c]); c += .34
				else: c += .5
		b.solid(AABB(Vector3(x - w / 2, 0, r[1]), Vector3(w, 3.5, r[2] - r[1])))
	# peti kayu
	for q in [[1.3, 0, 2.6, 2.3, 1.0, 3.6], [2.35, 0, 2.55, 3.4, .92, 3.55], [1.6, 1.0, 2.7, 2.45, 1.75, 3.5], [3.45, 0, 2.7, 4.3, 1.25, 3.5], [-2.6, 0, 11.2, -1.5, .98, 12.2], [-3.4, 0, 10.9, -2.7, .95, 11.7], [-2.9, 0, 3.4, -1.7, 1.0, 4.5], [-2.8, 1.0, 3.5, -2.0, 1.7, 4.3], [2.4, 0, 8.6, 3.5, 1.0, 9.7], [3.55, 0, 8.7, 4.4, 1.2, 9.6], [-1.4, 0, -3.6, -.4, 1.0, -2.6]]:
		K.call(q[0], q[1], q[2], q[3], q[4], q[5], KY, "kayu", true)
		for y in [q[1] + .02, q[4] - .09]: K.call(q[0] - .015, y, q[2] - .015, q[3] + .015, y + .07, q[5] + .015, "6e5030", "kayu")
	for q in [[0, 8.5], [0, -2], [-8, -8]]: b.silinder(Vector3(q[0], 7, q[1]), Vector3(q[0], 4.35, q[1]), .012, .012, "111111", "polos", 4); b.silinder(Vector3(q[0], 4.14, q[1]), Vector3(q[0], 4.36, q[1]), .28, .08, "2e4038", "baja", 14)
	# gunungan
	b.medan(Rect2(-9, -18, 20.6, 19.5), 64, func(x, zq): var h := tinggi(x, zq); return h - .14 if h > .02 else -.06, "3a322c", "kain")
	for i in 21: for j in 20:
		var x := -9.0 + i; var zq := -18.0 + j; var h := tinggi(x + .5, zq + .5)
		if h > .35: b.solid(AABB(Vector3(x, 0, zq), Vector3(1, h, 1)))
	var WR := ["2b282c", "3a332e", "6a4a34", "9a6a42", "b0342c", "3b5a92", "b5b0a6", "e6e0d0", "5a6a4a", "cfa048", "7a808c", "d8684c", "e8b83a"]
	var T := []; var C := []
	var taruh := func(x, y, zz, e: Vector3, w = null): T.append(Transform3D(Basis.from_euler(e).scaled(Vector3.ONE * (1.0 + b.acak() * .35)), Vector3(x, y, zz))); C.append(Color(w if w else WR[int(b.acak() * WR.size())]).srgb_to_linear())
	var n := 0
	while n < 1150:
		var a := b.acak(); var g: Array = GUNUNG[0 if a < .60 else (1 if a < .88 else 2)]; var t := b.acak() * TAU; var r: float = sqrt(b.acak()) * g[2] * 1.02
		var x: float = g[0] + cos(t) * r; var zz: float = g[1] + sin(t) * r; var h := tinggi(x, zz)
		if x > 11.3 or (h < .03 and b.acak() > .25): continue
		taruh.call(x, h + .02 + b.acak() * .08, zz, Vector3((b.acak() - .5) * 2.2, b.acak() * TAU, (b.acak() - .5) * 2.4)); n += 1
	for i in 110:
		var g: Array = GUNUNG[i % 3]; var t := b.acak() * TAU; var r: float = g[2] * (1 + b.acak() * .35); var x: float = g[0] + cos(t) * r; var zz: float = g[1] + sin(t) * r
		if absf(x) > 11 or zz > 1.5 or tinggi(x, zz) > .05 or Vector2(x + 1.4, zz + 6.9).length() < .8: continue
		var s := b.acak() < .55; taruh.call(x, .085 if s else .055, zz, Vector3(0, b.acak() * TAU, 0.0 if s else 1.45))
	for q in KR:
		var f = WR[int(b.acak() * WR.size())]
		for d in [-.07, .07]: taruh.call(q[0] + (b.acak() - .5) * .1, q[1] + .085, q[2] + .12 + d * 1.1, Vector3(0, PI / 2 + (b.acak() - .5) * .25, 0), f)
	var m := StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.roughness = .75
	var mm := b.banyak(Bangun.mesh_benda("sepatu_murah"), T, C, m); mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	b.papan("papan_lumbung.jpg", Vector3(-1, 4.9, -20.72), Vector2(6.4, 2.0)); b.papan("dicari.jpg", Vector3(-5.68, 1.9, 3.2), Vector2(1.2, 1.68), PI / 2)
