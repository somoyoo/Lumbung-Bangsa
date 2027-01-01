class_name Rumah
extends RefCounted
## Rumah kecil Bara dan Lintang (dari acuan/kode/rumah.js). o = titik asal, bisa dipakai lagi di Bab 4.

static func bangun(b: Bangun, o := Vector3.ZERO, luar := true) -> Dictionary:
	var K := func(x0, y0, z0, x1, y1, z1, c, m := "polos", pd := false): b.kotak(o + Vector3(x0, y0, z0), o + Vector3(x1, y1, z1), c, m, pd)
	var atas := "d8cba2"; var bawah := "8f9c78"; var KY := "9a6a40"; var KT := "6b452c"
	K.call(-3.5, -.15, -3.1, 3.5, 0, 3.9, "b79a7c", "ubin", true); K.call(-3.5, 2.75, -3.1, 3.5, 2.85, 3.9, "7d684c", "kayu")
	for i in 5: K.call(-3.5, 2.60, -2.4 + i * 1.3 - .06, 3.5, 2.75, -2.4 + i * 1.3 + .06, KT, "kayu")
	var D := func(x0, z0, x1, z1, y0 := 0.0, y1 := 2.75):
		if y0 < 1.1: K.call(x0, y0, z0, x1, minf(1.1, y1), z1, bawah, "plester")
		if y1 > 1.1: K.call(x0, maxf(1.1, y0), z0, x1, y1, z1, atas, "plester")
		b.solid(AABB(o + Vector3(x0, y0, z0), Vector3(x1 - x0, y1 - y0, z1 - z0)))
	D.call(-3.6, -3.1, -3.4, 3.9); D.call(3.4, -3.1, 3.6, 3.9); D.call(-3.5, 3.8, 3.5, 4.0)
	D.call(-3.5, -3.1, -2.1, -3.0); D.call(-2.1, -3.1, -.7, -3.0, 0, 1.0); D.call(-2.1, -3.1, -.7, -3.0, 2.0); D.call(-.7, -3.1, 1.2, -3.0); D.call(1.2, -3.1, 2.1, -3.0, 2.05); D.call(2.1, -3.1, 3.5, -3.0)
	for q in [[-2.14, .96, -.66, 1.02], [-2.14, 1.98, -.66, 2.04], [-2.14, .96, -2.07, 2.04], [-.73, .96, -.66, 2.04], [-1.42, 1, -1.38, 2], [-2.1, 1.48, -.7, 1.52]]: K.call(q[0], q[1], -3.13, q[2], q[3], -2.97, KT, "kayu")
	b.solid(AABB(o + Vector3(-2.1, 1, -3.1), Vector3(1.4, 1, .1)))
	K.call(1.14, 0, -3.13, 1.2, 2.11, -2.97, KT, "kayu"); K.call(2.1, 0, -3.13, 2.16, 2.11, -2.97, KT, "kayu"); K.call(1.14, 2.05, -3.13, 2.16, 2.12, -2.97, KT, "kayu")
	# meja & kursi
	K.call(-1.55, .705, 0, -.25, .74, .8, KY, "kayu"); b.solid(AABB(o + Vector3(-1.55, 0, 0), Vector3(1.3, .74, .8)))
	for a in [-.58, .58]: for c in [-.33, .33]: K.call(-.9 + a - .03, 0, .4 + c - .03, -.9 + a + .03, .705, .4 + c + .03, KT, "kayu")
	K.call(-1.5, .62, .04, -.3, .705, .06, KT, "kayu"); K.call(-1.5, .62, .74, -.3, .705, .76, KT, "kayu")
	for q in [[-.9, 1.16, 1.0], [-1.85, .3, -1.0]]:
		var a: float = q[0]; var c: float = q[1]; var s: float = q[2]
		K.call(a - .21, .43, c - .21, a + .21, .465, c + .21, KY, "kayu")
		for p in [-.18, .18]: for r in [-.18, .18]: K.call(a + p - .02, 0, c + r - .02, a + p + .02, .95 if r * s > 0 else .43, c + r + .02, KT, "kayu")
		K.call(a - .2, .62, c + s * .18 - .012, a + .2, .72, c + s * .18 + .012, KY, "kayu"); K.call(a - .2, .82, c + s * .18 - .012, a + .2, .93, c + s * .18 + .012, KY, "kayu")
	# bufet + TV tabung
	K.call(-3.38, 0, -2.1, -2.86, .78, -.9, KY, "kayu", true); K.call(-3.39, .78, -2.13, -2.83, .81, -.87, KT, "kayu")
	for q in [-1.79, -1.21]: K.call(-2.865, .08, q - .27, -2.845, .72, q + .27, "7d5432", "kayu")
	K.call(-3.25, .81, -1.86, -2.70, 1.34, -1.14, "4a3428", "kayu"); K.call(-2.71, .84, -1.84, -2.69, 1.31, -1.16, "171414")
	b.silinder(o + Vector3(-3, 1.34, -1.5), o + Vector3(-3.2, 1.72, -1.75), .006, .004, "9aa0a4", "polos", 5); b.silinder(o + Vector3(-3, 1.34, -1.5), o + Vector3(-2.95, 1.74, -1.2), .006, .004, "9aa0a4", "polos", 5)
	# rak piring
	for h in [1.15, 1.52]: K.call(3.08, h, .3, 3.4, h + .025, 1.5, KT, "kayu")
	K.call(3.02, 0, .25, 3.4, .86, 1.55, KY, "kayu", true)
	for i in 7: b.silinder(o + Vector3(3.26, 1.30, .42 + i * .085), o + Vector3(3.275, 1.30, .435 + i * .085), .115, .115, ["d9d4c6", "c2c9c8", "a9bac2"][i % 3], "polos", 14)
	for i in 5: b.silinder(o + Vector3(3.22, 1.545, .45 + i * .2), o + Vector3(3.22, 1.65, .45 + i * .2), .032, .038, ["b04a3a", "d9d4c6", "5b7c8a"][i % 3])
	b.silinder(o + Vector3(3.2, .86, .6), o + Vector3(3.2, 1.02, .6), .13, .13, "8d9296", "baja", 14); b.silinder(o + Vector3(3.2, .86, 1.1), o + Vector3(3.2, .95, 1.1), .15, .16, "3b3b3e", "polos", 14)
	# sudut kamar Lintang
	K.call(2.3, 0, 2.3, 3.38, .42, 3.78, KY, "kayu", true); K.call(2.32, .42, 2.32, 3.36, .50, 3.76, "9fb0c9", "kain"); K.call(2.45, .50, 3.35, 3.25, .60, 3.72, "e6e0d2", "kain"); K.call(2.32, .49, 2.34, 3.36, .53, 3.0, "c9757a", "kain")
	b.silinder(o + Vector3(2.15, 2.3, 2.15), o + Vector3(3.4, 2.3, 2.15), .012, .012, "8a8a8a", "baja", 6)
	for i in 5: K.call(2.16 + i * .085, .25, 2.12 + (i % 2) * .05, 2.25 + i * .085, 2.28, 2.16 + (i % 2) * .05, "b9868a", "kain")
	b.papan("kampus.jpg", o + Vector3(3.385, 1.55, 3.0), Vector2(.55, .77), -PI / 2)
	# kardus + kamera tua
	K.call(.5, 0, 3.3, 1.2, .5, 3.75, "a98a5e", "kardus", true)
	K.call(.72, .5, 3.45, .90, .60, 3.55, "26231f"); K.call(.72, .585, 3.445, .90, .62, 3.555, "a8a294"); b.silinder(o + Vector3(.81, .55, 3.45), o + Vector3(.81, .55, 3.38), .04, .037, "141314"); b.silinder(o + Vector3(.81, .55, 3.381), o + Vector3(.81, .55, 3.377), .028, .028, "5b7390")
	# tas, sandal, hiasan
	b.putar(o + Vector3(2.55, .13, -2.6), Vector3(.34, .26, .16), "3d4a5c", "kain", Basis(Vector3.UP, .4)); b.putar(o + Vector3(2.58, .10, -2.51), Vector3(.22, .14, .06), "4b5a70", "kain", Basis(Vector3.UP, .4))
	for q in [[.75, -2.72, .1], [.90, -2.70, -.05]]: b.putar(o + Vector3(q[0], .014, q[1]), Vector3(.095, .022, .25), "4b719a", "polos", Basis(Vector3.UP, q[2])); b.putar(o + Vector3(q[0], .032, q[1] + .05), Vector3(.07, .012, .02), "c9c3b4", "polos", Basis(Vector3.UP, q[2]))
	b.papan("foto.jpg", o + Vector3(.25, 1.56, -2.975), Vector2(.40, .30)); b.papan("kalender.jpg", o + Vector3(.82, 1.62, -2.985), Vector2(.34, .48))
	for q in [[0, .165, .46, .03], [0, -.165, .46, .03], [.215, 0, .03, .36], [-.215, 0, .03, .36]]: b.putar(o + Vector3(.25 + q[0], 1.56 + q[1], -2.985), Vector3(q[2], q[3], .03), KT)
	b.silinder(o + Vector3(-.9, 2.62, .35), o + Vector3(-.9, 2.17, .35), .006, .012, "1a1a1a", "polos", 6)
	if luar:
		K.call(-14, -.3, -16, 14, -.12, -3.1, "6a5e50", "tanah")
		for q in [[-7, -9, 4], [1, -11, 5], [7.5, -8.5, 4]]: K.call(q[0] - q[2] / 2.0, -.1, q[1] - 2, q[0] + q[2] / 2.0, 2.5, q[1], "7a6e5c", "plester"); K.call(q[0] - q[2] / 2.0 - .3, 2.5, q[1] - 2.3, q[0] + q[2] / 2.0 + .3, 2.62, q[1] + .4, "8a929a", "seng")
		for i in 36:
			var a := -5 + i * .28
			if absf(a - 1.65) > .9: K.call(a, -.1, -6.03, a + .06, .95 + .08 * b.acak(), -5.99, KT, "kayu")
	# daun pintu, engsel di x=1.2
	var p := Node3D.new(); b.induk.add_child(p); p.position = o + Vector3(1.2, 0, -3.03); var pb := Bangun.new(p)
	for i in 6: pb.putar(Vector3(.075 + i * .15, 1.02, 0), Vector3(.146, 2.03, .035), Color("8a5c38").darkened(.05 + .08 * (i % 3)), "kayu")
	for h in [.35, 1.05, 1.75]: pb.putar(Vector3(.45, h, .028), Vector3(.84, .10, .022), KT, "kayu")
	pb.silinder(Vector3(.82, 1.0, .02), Vector3(.82, 1.0, .07), .022, .018, "b79a4a"); pb.selesai(); pb._tubuh.queue_free()
	return {"pintu": p}
