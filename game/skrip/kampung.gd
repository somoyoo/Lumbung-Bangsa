class_name Kampung
extends RefCounted
## Kampung Lirih. Jalan utama searah z (x -2..2). Dipakai Bab 1 (malam dikepung) dan Bab 4 (kampung tersenyum).
## Kiri: rumah Bara (z -3..4), rumah Pak Darmo (z -14..-7), lalu rumah lain. Kanan: rumah Bu Sari (z -14..-7).

const PANJANG := 60.0
## jalan keluar kampung: p = titik, n = arah ke luar
const GAPURA := {"p": Vector3(0, 0, -61.4), "r": 2.3, "n": Vector3(0, 0, -1)}
const LUBANG := [
	{"p": Vector3(13.0, 0, -60.1), "r": 1.6, "n": Vector3(1, 0, 0)},
	{"p": Vector3(-13.0, 0, -50.0), "r": 1.6, "n": Vector3(-1, 0, 0)},
	{"p": Vector3(-13.0, 0, -26.4), "r": 1.6, "n": Vector3(-1, 0, 0)}]   ## ujung gang belakang rumah Bara (hanya Bab 1)

static func pintu(k: Vector3, n_lubang := 3) -> Array:
	var d := []
	for q in [GAPURA] + LUBANG.slice(0, n_lubang): d.append({"p": q.p + k, "r": q.r, "n": q.n})
	return d

static func bangun(b: Bangun, terbuka := false, sumbat := true, n_lubang := 3) -> Dictionary:
	b.PETAK = 15.0
	b.kotak(Vector3(-22, -.2, -72), Vector3(22, 0, 16), "75685a", "tanah", true); b.kotak(Vector3(-1.7, 0, -66), Vector3(1.7, .015, 12), "8c8880", "aspal")
	var r := Rumah.bangun(b, Vector3(-6.5, 0, 0), false)
	_atap(b, -10.1, -3.1, -2.9, 4.0, 2.85)
	for z in [-3.12, 4.0]: b.kotak(Vector3(-10.1, 0, z - .01), Vector3(-9.0, 2.8, z + .01), "cdbf98", "plester")
	var C := ["b7c0a8", "c9b48e", "a9b4bd", "c2a59a", "b8b49a", "9fb0a4"]
	# kiri
	if terbuka: dalam(b, -10.0, -14.2, -3.2, -7.2, "c9b48e", "+x")
	else: Alat.gubuk(b, -10.0, -14.2, -3.2, -7.2, "c9b48e", ["+x", "-x"])
	for i in 4: var z := -17.0 - i * 10.2; Alat.gubuk(b, -10.0, z - 7.4, -3.2, z, C[(i + 2) % 6], ["+x", "-x", "+z"] if i % 2 else ["+x", "-z"]); Alat.pintu_hias(b, -3.2, z - 3.7, "+x")
	# kanan
	Alat.gubuk(b, 3.2, -3.4, 10.0, 4.0, "c2a59a", ["-x", "+x"]); Alat.pintu_hias(b, 3.2, .3, "-x")
	if terbuka: dalam(b, 3.2, -14.2, 10.0, -7.2, "b7c0a8", "-x")
	else: Alat.gubuk(b, 3.2, -14.2, 10.0, -7.2, "b7c0a8", ["-x", "+x"]); Alat.pintu_hias(b, 3.2, -10.7, "-x")
	for i in 4: var z := -17.0 - i * 10.2; Alat.gubuk(b, 3.2, z - 7.4, 10.0, z, C[(i + 4) % 6], ["-x", "+x", "-z"] if i % 2 else ["-x", "+z"]); Alat.pintu_hias(b, 3.2, z - 3.7, "-x")
	# pagar belakang, ujung kampung
	var z0 := 8.0
	for q in [LUBANG[2], LUBANG[1]].slice(3 - n_lubang): Alat.pagar_bambu(b, -13.4, z0, -13.4, q.p.z + .95); z0 = q.p.z - .95
	Alat.pagar_bambu(b, -13.4, z0, -13.4, -62)
	for q in LUBANG.slice(0, n_lubang): _bolong(b, q.p.x + signf(q.p.x) * .4, q.p.z, 1.9 if q.p.x > 0 else .95)
	Alat.pagar_bambu(b, 13.4, 8, 13.4, -58.2); Alat.pagar_bambu(b, -13.4, 8, 13.4, 8, 2.2); Alat.pagar_bambu(b, -13.4, -62, -2.4, -62); Alat.pagar_bambu(b, 2.4, -62, 13.4, -62)
	if sumbat:
		Alat.pagar_bambu(b, -13.4, -28.6, -10.0, -28.6, 2.1); Alat.pagar_bambu(b, 10.0, -22.5, 13.4, -22.5, 2.1)
	# gapura
	for s in [-1, 1]: b.kotak(Vector3(s * 2.6 - .25, 0, -62.3), Vector3(s * 2.6 + .25, 3.4, -61.7), "b0a890", "plester", true)
	b.kotak(Vector3(-3.1, 3.3, -62.2), Vector3(3.1, 3.9, -61.8), "9a3a30", "plester"); b.papan("spanduk.jpg", Vector3(0, 2.75, -61.6), Vector2(4.4, .9))
	for z in [-5.6, -25.6, -46.0]: Alat.tiang_listrik(b, 2.5, z)
	Alat.kabel(b, Vector3(2, 5.7, -5.6), Vector3(2, 5.7, -25.6)); Alat.kabel(b, Vector3(3, 5.7, -5.6), Vector3(3, 5.7, -25.6)); Alat.kabel(b, Vector3(2, 5.7, -25.6), Vector3(2, 5.7, -46)); Alat.kabel(b, Vector3(1.9, 5.7, -5.6), Vector3(-5, 3.6, 0), .3)
	for q in [[-16, -6], [-15.5, -20], [-16, -37], [16, -12], [15.5, -30], [15, -48], [-16, 4], [-6, 11], [5, 10.5], [-8, -65], [7, -66]]: Alat.pisang(b, q[0], q[1], 1.2 + .5 * b.acak())
	# benda di gang belakang dan jalan
	for q in [[-10.5, -5.6], [-12.9, -19.5], [10.6, -33.2], [12.9, -43.6]]: Alat.tong(b, q[0], q[1], ["3f6a8a", "8a4a3a"][int(b.acak() * 2)])
	_kayu(b, -12.6, -11.0); _kayu(b, 12.5, -36.5); _kayu(b, -10.9, -22.0); _kayu(b, 11.0, -52.5)
	Alat.peti(b, 10.3, -40.6, 11.4, -39.4, 1.0); Alat.peti(b, 12.0, -30.2, 13.0, -29.0, 1.0); Alat.gerobak(b, 2.55, -20.2); Alat.gerobak(b, -2.6, -38.0)
	Alat.jemuran(b, -12.8, -14.6, -10.3, -14.9); Alat.jemuran(b, 10.4, -45.6, 13.0, -45.4)
	for q in [[2.2, -36.0], [-2.3, -16.0], [2.3, 2.4]]: b.silinder(Vector3(q[0], 0, q[1]), Vector3(q[0], .55, q[1]), .24, .30, "8a4f34", "polos", 12); b.solid(AABB(Vector3(q[0] - .28, 0, q[1] - .28), Vector3(.56, .6, .56)))
	b.papan("dicari.jpg", Vector3(-3.13, 1.55, -19.0), Vector2(.55, .77), PI / 2); b.papan("bapak.jpg", Vector3(3.13, 1.7, -33.6), Vector2(.7, .9), -PI / 2); b.papan("dicari.jpg", Vector3(3.13, 1.55, -2.7), Vector2(.55, .77), -PI / 2)
	return r

## pagar jebol: bambu patah di tepi, bambu rebah di tanah, kain merah, dan lentera kuning
static func _bolong(b: Bangun, x: float, z: float, l: float) -> void:
	var s := signf(x); var c := Color("8a7448")
	for d in [-1.0, 1.0]:
		for i in 4:
			var zz: float = z + d * (l - .06 - i * .13); var h := .95 - i * .22 + .1 * b.acak()
			b.silinder(Vector3(x, 0, zz), Vector3(x + s * (.05 + .12 * i), h, zz - d * .05 * i), .04, .035, c.darkened(.25 * b.acak()), "kayu", 6)
		b.silinder(Vector3(x, 0, z + d * (l + .04)), Vector3(x, 2.35, z + d * (l + .04)), .06, .05, "5e4a2c", "kayu", 7)
	for i in 5: b.silinder(Vector3(x + s * (.25 + .28 * i), .04, z - l * .7 + .2 * b.acak()), Vector3(x + s * (.45 + .25 * i), .06, z + l * .7 - .3 * b.acak()), .035, .035, c.darkened(.35 * b.acak()), "kayu", 6)
	b.silinder(Vector3(x, 2.25, z + l), Vector3(x - s * .35, 2.25, z + l), .02, .02, "3a2a1c", "kayu", 5)
	b.kotak(Vector3(x - s * .33 - .07, 1.90, z + l - .07), Vector3(x - s * .33 + .07, 2.12, z + l + .07), "ffcf5a", "nyala"); b.kotak(Vector3(x - s * .33 - .09, 2.12, z + l - .09), Vector3(x - s * .33 + .09, 2.16, z + l + .09), "3a3a3a", "baja")
	b.kotak(Vector3(x - .02, 1.25, z - l - .16), Vector3(x + .02, 1.95, z - l - .02), "a8281e", "kayu")

static func _kayu(b: Bangun, x: float, z: float) -> void:
	for j in 4: for i in 5 - j: b.silinder(Vector3(x - .40 + i * .2 + j * .1, .10 + j * .17, z - .65), Vector3(x - .40 + i * .2 + j * .1, .10 + j * .17, z + .65), .10, .095, Color("8a6a48").darkened(.3 * b.acak()), "kayu", 7)
	b.solid(AABB(Vector3(x - .5, 0, z - .65), Vector3(1.0, .95, 1.3)))

static func _atap(b: Bangun, x0: float, z0: float, x1: float, z1: float, h: float) -> void:
	var xm := (x0 + x1) / 2; var lb := (x1 - x0) / 2 + .55; var t := 1.15; var sud := atan2(t, lb); var pj := sqrt(t * t + lb * lb) + .1
	for s in [-1.0, 1.0]: b.putar(Vector3(xm + s * lb / 2, h + t / 2, (z0 + z1) / 2), Vector3(pj, .05, z1 - z0 + .9), "8a6a5a", "seng", Basis(Vector3.BACK, -s * sud))
	for z in [z0, z1]: for i in 5: var y := h + t * i / 5.0; var w := lb * (1 - (i + .5) / 5.0) - .28; if w > 0: b.kotak(Vector3(xm - w, y, z - .04), Vector3(xm + w, y + t / 5.0, z + .04), "a89a78", "kayu")

## rumah yang bisa dimasuki: satu ruangan, pintu di tengah sisi jalan
static func dalam(b: Bangun, x0: float, z0: float, x1: float, z1: float, cat: String, sisi: String) -> void:
	var W := Color(cat); var h := 2.7; var kx := x1 if sisi == "+x" else x0; var lx := x0 if sisi == "+x" else x1; var s := 1.0 if sisi == "+x" else -1.0; var zm := (z0 + z1) / 2
	b.kotak(Vector3(x0, 0, z0), Vector3(x1, .03, z1), "a88a70", "ubin"); b.kotak(Vector3(x0, h, z0), Vector3(x1, h + .08, z1), "6a563e", "kayu")
	var D := func(a: Vector3, c: Vector3, pd := true):
		b.kotak(Vector3(a.x, a.y, a.z), Vector3(c.x, minf(c.y, 1.0), c.z), W.darkened(.35), "plester") if a.y < 1.0 else null
		if c.y > 1.0: b.kotak(Vector3(a.x, maxf(a.y, 1.0), a.z), c, W, "plester")
		if pd: b.solid(AABB(Vector3(minf(a.x, c.x), a.y, a.z), Vector3(absf(c.x - a.x), c.y - a.y, c.z - a.z)))
	D.call(Vector3(x0, 0, z0), Vector3(x1, h, z0 + .12)); D.call(Vector3(x0, 0, z1 - .12), Vector3(x1, h, z1)); D.call(Vector3(lx, 0, z0), Vector3(lx + s * .12, h, z1))
	D.call(Vector3(kx - s * .12, 0, z0), Vector3(kx, h, zm - .55)); D.call(Vector3(kx - s * .12, 0, zm + .55), Vector3(kx, h, z1)); D.call(Vector3(kx - s * .12, 2.1, zm - .55), Vector3(kx, h, zm + .55), false)
	for z in [zm - .6, zm + .55]: b.kotak(Vector3(kx - .09, 0, z), Vector3(kx + .09, 2.15, z + .05), "4a3020", "kayu")
	b.kotak(Vector3(kx - .09, 2.1, zm - .6), Vector3(kx + .09, 2.16, zm + .6), "4a3020", "kayu")
	for z in [z0 + 1.2, z1 - 1.2]: b.kotak(Vector3(kx + s * .01, 1.05, z - .5), Vector3(kx + s * .05, 1.95, z + .5), "4a3020", "kayu"); b.kotak(Vector3(kx + s * .04, 1.11, z - .44), Vector3(kx + s * .07, 1.89, z + .44), "e06a50", "nyala"); b.kotak(Vector3(kx + s * .05, 1.05, z - .025), Vector3(kx + s * .09, 1.95, z + .025), "4a3020", "kayu")
	_atap(b, x0, z0, x1, z1, h)
