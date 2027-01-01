class_name Orang
extends Node3D
## Manusia berangka. Semua gerak dihitung dari jarak tempuh (kaki tidak meluncur) dan IK dua ruas.
## Wajah menghadap +Z. Pose dicampur halus antar gaya.

const PAHA := 0.43
const BETIS := 0.43
## gaya: [lengan kanan, lengan kiri, pinggul, condong, kaki kanan, kaki kiri, genggam]
## lengan = [ayun x, buka z, siku, putar y, pergelangan x]
const GAYA := {
	"santai": [[.05, .12, .25, 0, 0], [.05, .12, .25, 0, 0], .925, .02, .04, -.04, .25],
	"senter": [[-.42, .10, 1.28, 0, 0], [.05, .14, .45, 0, 0], .92, .05, .05, -.05, .6],
	"jongkok": [[-.55, .20, 1.55, .3, 0], [-.85, .10, 1.0, -.3, 0], .50, .52, .26, -.24, .5],
	"berlutut": [[-.75, .10, 1.0, 0, 0], [-.75, .05, .35, 0, 0], .50, .55, .28, -.22, .3],
	"jaga": [[-.62, .16, 1.62, .35, 0], [-.98, -.16, .86, -.35, 0], .93, .05, .08, -.08, .7],
	"sorot": [[-1.15, .05, .55, 0, 0], [-.98, -.16, .86, -.35, 0], .93, .08, .10, -.10, .7],
	"foto": [[-1.22, -.10, 1.55, .45, 0], [-1.22, -.10, 1.55, -.45, 0], .91, .06, -.10, .16, .5],
	"hp": [[-.92, -.05, 1.50, .45, 0], [.03, .12, .35, 0, 0], .93, .03, .04, -.04, .6],
	"bawa": [[-.62, .02, 1.05, .30, 0], [-.62, .02, 1.05, -.30, 0], .93, .05, .04, -.04, .4],
	"takut": [[-.95, 0, 1.75, .6, 0], [-.95, 0, 1.75, -.6, 0], .90, .14, .04, -.04, .6],
	"tutup": [[-1.55, .0, 2.2, .7, 0], [-1.55, 0, 2.2, -.7, 0], .88, .22, .04, -.04, .5],
	"silau": [[-1.95, .25, 1.9, .5, 0], [-.48, .44, .86, 0, 0], .88, -.24, -.18, .14, .5],
	"hormat": [[-1.75, .50, 2.05, .75, 0], [.03, .08, .12, 0, 0], .935, -.03, .0, .0, .05],
	"kerja": [[-.72, .06, 1.15, .25, 0], [-.68, .06, 1.10, -.25, 0], .92, .22, .05, -.05, .8],
	"aduk": [[-.95, .10, .95, .25, 0], [-.80, .06, 1.10, -.25, 0], .92, .16, .05, -.05, .8],
	"tunjuk": [[-1.45, .05, .12, 0, 0], [.05, .12, .3, 0, 0], .925, .05, .06, -.06, .45],
	"gigit": [[-1.30, -.05, 2.05, .55, 0], [-.70, .1, 1.0, -.3, 0], .50, .30, .26, -.24, .7],
	"ukir": [[-.95, .05, 1.35, .5, 0], [-.85, .05, 1.15, -.4, 0], .50, .50, .28, -.22, .8],
	"raih": [[-1.35, .05, .25, 0, 0], [-1.30, .05, .35, 0, 0], .90, .28, .18, -.14, .2],
	"duduk": [[-.72, .10, 1.05, .25, 0], [-.66, .10, 1.10, -.25, 0], .56, .06, 0, 0, .3],
	"dudukbumi": [[-.55, .12, .75, .2, 0], [-.55, .12, .75, -.2, 0], .20, .30, 0, 0, .3],
	"seret": [[-2.1, .42, .22, 0, -.25], [-2.1, .42, .22, 0, -.25], .17, 0, 0, 0, .3],
	"tiarap": [[-2.6, .5, .7, 0, 0], [-1.2, .5, 1.2, 0, 0], .14, 0, 0, 0, .25],
	"rebah": [[.1, .5, .3, 0, 0], [-.2, .6, .5, 0, 0], .14, 0, 0, 0, .15],
	"gantung": [[-2.5, .1, .6, 0, 0], [-2.5, .1, .6, 0, 0], .30, 0, 0, 0, .9],
	"ikat": [[.45, -.05, 1.0, -.9, 0], [.45, -.05, 1.0, .9, 0], .50, .5, .2, -.2, .7],
	"rangkak": [[-1.25, .1, .25, 0, 0], [-1.25, .1, .25, 0, 0], .44, 0, 0, 0, .1],
}

static var _mat: StandardMaterial3D
var skala := 1.0
var rinci := true          ## wajah berkedip, rambut bergerak
var gaya := "santai"
var toleh := 0.0           ## putaran kepala kiri/kanan
var angguk := 0.0
var miring := 0.0
var putar_badan := 0.0
var bicara := 0.0          ## detik sisa mulut bergerak
var takut := 0.0
var senyum := 0.0
var menganga := 0.0        ## mulut terbuka tidak wajar (makhluk)
var lari := false
var langkah_bunyi := ""    ## nama efek langkah, kosong = diam
var langkah_db := -14.0
var tendang := 0.0         ## 0..1 kaki kanan menendang
var beku := false
var laju := 0.0
var ayun := 1.0
var rok := false
var _sk: Skeleton3D
var _t := {}
var _aR := [0.05, .12, .25, 0.0, 0.0]
var _aL := [0.05, .12, .25, 0.0, 0.0]
var _hip := 0.925
var _lean := 0.02
var _fR := 0.0
var _fL := 0.0
var _g := 0.25
var _gt := -1.0
var _rebah := 0.0
var _s := 0.0
var _fase := 0.0            ## fase langkah 0..1 dst; dijumlah per bingkai supaya kaki tidak meloncat saat laju berubah
var _w := 0.0
var _lama := Vector3.INF
var _waktu := 0.0
var _hy := 0.0
var _hp := 0.0
var _hz := 0.0
var _jejak := 0
var _bingkai := 0
var _sisa := 0.0
var _hantu: Material
var badan: MeshInstance3D

static func buat(model: String, sk := 1.0) -> Orang:
	var o := Orang.new(); o.skala = sk; o.name = model.capitalize()
	var n: Node3D = load("res://model/%s.glb" % model).instantiate()
	o.add_child(n); n.scale = Vector3.ONE * sk
	o._sk = n.find_children("*", "Skeleton3D")[0]
	o.badan = n.find_children("*", "MeshInstance3D")[0]
	o.badan.material_override = bahan(); o.badan.extra_cull_margin = 0.6
	for i in o._sk.get_bone_count(): o._t[String(o._sk.get_bone_name(i))] = i
	o._waktu = randf() * 10.0
	o.rok = model in ["lintang", "lintang_polos", "warga2", "warga3", "busari", "purbasari", "ratri"]
	if not model in ["garuda", "sangkala"]: o.wajah(0, 0, 0)
	# bayangan kaki murah
	var q := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2(1.0, 1.0) * sk; qm.orientation = PlaneMesh.FACE_Y
	q.mesh = qm; q.material_override = _bayang(); q.position.y = 0.012; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.add_child(q)
	return o

static var _mb: StandardMaterial3D
static func _bayang() -> Material:
	if _mb == null:
		_mb = StandardMaterial3D.new(); _mb.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; _mb.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_mb.albedo_texture = load("res://tekstur/cahaya.png"); _mb.albedo_color = Color(0, 0, 0, 0.55)
	return _mb

static func bahan() -> StandardMaterial3D:
	if _mat == null:
		_mat = StandardMaterial3D.new(); _mat.vertex_color_use_as_albedo = true; _mat.vertex_color_is_srgb = true
		_mat.roughness = 0.8; _mat.metallic_specular = 0.3; _mat.rim_enabled = true; _mat.rim = 0.35; _mat.rim_tint = 0.5
		_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	return _mat

func jadi_hantu() -> void:
	# tidak tembus pandang penuh: di renderer Compatibility urutan wajah/rambut akan kacau
	var m: StandardMaterial3D = bahan().duplicate(); m.albedo_color = Color(.72, .86, 1.0); m.emission_enabled = true; m.emission = Color(.16, .26, .38); m.emission_energy_multiplier = 0.7; m.rim = 1.0; m.rim_tint = .1
	badan.material_override = m; badan.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

## tempelkan benda pada tulang
func pegang(benda: Node3D, tulang := "aR_h", pos := Vector3(0, -.085, .03), rot := Vector3.ZERO) -> Node3D:
	var b := BoneAttachment3D.new(); _sk.add_child(b); b.bone_name = tulang
	if benda.get_parent(): benda.get_parent().remove_child(benda)
	b.add_child(benda); benda.position = pos; benda.rotation = rot
	return benda

func tulang_dunia(n: String, geser := Vector3.ZERO) -> Vector3:
	return _sk.global_transform * (_sk.get_bone_global_pose(_t[n]) * geser)

func _r(n: String, x: float, y := 0.0, z := 0.0, u := EULER_ORDER_XYZ) -> void:
	_sk.set_bone_pose_rotation(_t[n], Basis.from_euler(Vector3(x, y, z), u).get_rotation_quaternion())

func hadap(p: Vector3) -> void:
	rotation.y = atan2(p.x - global_position.x, p.z - global_position.z)

func wajah(buka: float, sedih: float, kaget: float, kelopak := 0.0, mata := Vector2.ZERO) -> void:
	if not _t.has("mulut"): return
	for k in ["R", "L"]:
		var s := -1.0 if k == "R" else 1.0
		_r("mata" + k, -mata.y, mata.x); _r("kelopakA" + k, -.40 - .26 * kaget + .72 * kelopak - mata.y * .3); _r("kelopakB" + k, PI + .34 + .10 * kaget - .22 * kelopak)
		_r("alis" + k, 0, 0, -s * .30 * sedih)
	var p := _sk.get_bone_rest(_t.mulut).origin
	var lb := 1.0 + .45 * senyum
	_sk.set_bone_pose_scale(_t.mulut, Vector3((1 - .15 * buka) * lb, .25 + 2.1 * buka + 5.0 * menganga + .5 * maxf(0, senyum - .6), 1)); _sk.set_bone_pose_scale(_t.bibirA, Vector3(lb, 1, 1)); _sk.set_bone_pose_scale(_t.bibirB, Vector3(lb, 1, 1))
	_sk.set_bone_pose_position(_t.mulut, p + Vector3(0, -.022 * menganga, -0.004 if buka < 0.04 and menganga < .1 else 0.0))
	_sk.set_bone_pose_position(_t.bibirA, p + Vector3(0, .0016 + .005 * buka, 0)); _sk.set_bone_pose_position(_t.bibirB, p + Vector3(0, -.0022 - .0105 * buka - .046 * menganga, -.002 * buka))

func _tangan(k: float) -> void:
	for a in ["aR", "aL"]:
		var d := 1.0 if a == "aR" else -1.0
		for i in 4: _r("%s_f%d" % [a, i], 0, 0, d * (k * 1.45 + i * .04)); _r("%s_g%d" % [a, i], 0, 0, d * k * 1.55)
		_r(a + "_t", -.75 + .35 * k, 0, d * (.25 + .9 * k))

## satu kaki: x = maju/mundur, y = angkat, z = ujung kaki turun (+) atau naik (-)
static func _langkah(fase: float, lc: float, dt: float, up: float) -> Vector3:
	var hf := lc * dt / 2.0; var u := fposmod(fase, 1.0); const TUMIT := .055
	if u < dt:
		var p := u / dt; var naik := smoothstep(.62, 1.0, p); var tapak := 1.0 - smoothstep(0.0, .16, p)
		return Vector3(hf - u * lc, TUMIT * naik, .48 * naik - .24 * tapak)
	var q := (u - dt) / (1.0 - dt); var m := -lc * (1.0 - dt) * .55; var q2 := q * q; var q3 := q2 * q
	var x := -hf * (2 * q3 - 3 * q2 + 1) + m * (q3 - 2 * q2 + q) + hf * (3 * q2 - 2 * q3) + m * (q3 - q2)
	return Vector3(x, TUMIT * (1 - q) * (1 - q) + up * sin(PI * q), lerpf(.48, -.24, smoothstep(0.0, .9, q)) + .30 * sin(PI * minf(1.0, q * 1.6)) * (1 - q))

func _kaki(l: String, dz: float, hy: float, lift: float, jar: float, ujung := 0.0) -> void:
	var dy := hy - .045 - (.075 + lift); var d := minf(Vector2(dz, dy).length(), PAHA + BETIS - .004)
	var ph := PI - 2 * asin(clampf(d / 2 / PAHA, -1, 1)); var be := atan2(dz, dy)
	_r(l + "_u", -(be + ph / 2), 0, jar, EULER_ORDER_ZXY); _r(l + "_e", ph)
	_r(l + "_h", -(ph / 2 - be) + ujung)

func langsung() -> void:
	_campur(1.0); _lama = global_position

func _campur(k: float) -> void:
	var g: Array = GAYA[gaya]
	for i in 5: _aR[i] = lerpf(_aR[i], g[0][i], k); _aL[i] = lerpf(_aL[i], g[1][i], k)
	_hip = lerpf(_hip, g[2], k); _lean = lerpf(_lean, g[3], k); _fR = lerpf(_fR, g[4] * (.25 if rok else 1.0), k); _fL = lerpf(_fL, g[5] * (.25 if rok else 1.0), k); _g = lerpf(_g, g[6], k)
	_rebah = lerpf(_rebah, {"seret": 1.5, "tiarap": 1.5, "rebah": -1.5, "gantung": -1.42, "rangkak": 1.25}.get(gaya, 0.0), k)

func _process(dt: float) -> void:
	if beku or not is_visible_in_tree(): return
	# tokoh yang jauh cukup dihitung tiap 2-3 bingkai (meringankan HP)
	_bingkai += 1; _sisa += dt
	var kam := get_viewport().get_camera_3d()
	if kam:
		var j := kam.global_position.distance_squared_to(global_position); var tiap := 1 if j < 36.0 else (2 if j < 220.0 else 4)
		if tiap > 1 and (_bingkai + get_instance_id() / 64) % tiap != 0 and _sisa < .12: return
	dt = _sisa; _sisa = 0.0
	_waktu += dt
	_campur(1.0 - exp(-dt * 9.0))
	var p := global_position
	if _lama == Vector3.INF or p.distance_to(_lama) > 1.5: _lama = p
	var geser := Vector2(p.x - _lama.x, p.z - _lama.z).length(); _lama = p
	if dt > 0: laju = lerpf(laju, geser / dt, 1.0 - exp(-dt * 12.0))
	var v := laju / skala
	var bisa := not gaya in ["duduk", "dudukbumi", "seret", "tiarap", "rebah", "gantung"]
	_w = lerpf(_w, 1.0 if v > 0.12 and bisa else 0.0, 1.0 - exp(-dt * 9.0))
	_s += geser / skala
	var r := smoothstep(2.3, 3.5, v)
	var lc := lerpf(lerpf(.80, 1.43, clampf(v / 1.75, 0, 1)), 2.45, r) * (.72 if rok else 1.0)
	var DT := lerpf(lerpf(.64, .55, clampf(v / 1.75, 0, 1)), .38, r); var up := lerpf(.055, .20, r)
	if gaya == "jongkok" or gaya == "berlutut": lc = .95; up = .09
	_fase += geser / skala / lc
	var a := _langkah(_fase, lc, DT, up) * _w; var b := _langkah(_fase + .5, lc, DT, up) * _w
	# bunyi langkah
	if langkah_bunyi != "" and _w > .5:
		var n := floori(_fase * 2.0)
		if n != _jejak:
			_jejak = n
			Suara.efek3d(langkah_bunyi + str(randi() % 4), p, langkah_db + (9.0 if r > .5 else 0.0), 22.0 if r > .5 else 12.0, randf_range(.93, 1.07))
	var hip := _hip - (.006 + .045 * r) * _w
	if (gaya == "jongkok" or gaya == "berlutut") and _w > 0: hip = lerpf(hip, .60, _w)
	# jalan: panggul tertinggi saat kaki tepat di bawah badan; lari: sebaliknya
	hip += lerpf(.024, -.038, r) * cos((_fase - DT * .5) * 4 * PI) * _w
	var ay := (b.x - a.x) / (lc * DT)
	var le := _lean + .22 * r * _w + .012 * sin(_waktu * 2.1)
	var hpos := _sk.get_bone_rest(_t.hips).origin
	if gaya == "duduk": hip = .56
	_sk.set_bone_pose_position(_t.hips, Vector3(hpos.x, hip, hpos.z))
	_r("hips", _rebah, .10 * ay, 0)
	if gaya == "duduk" or gaya == "dudukbumi":
		for l in [["lR", -1.0], ["lL", 1.0]]:
			_r(l[0] + "_u", -1.50, 0, l[1] * (.05 if gaya == "duduk" else .12), EULER_ORDER_ZXY); _r(l[0] + "_e", 1.50 if gaya == "duduk" else .25); _r(l[0] + "_h", 0)
	elif gaya == "rangkak":
		for l in [["lR", -1.0], ["lL", 1.0]]:
			_r(l[0] + "_u", -1.25 + .35 * l[1] * sin(_s * 6.0), 0, 0, EULER_ORDER_ZXY); _r(l[0] + "_e", 1.5); _r(l[0] + "_h", .6)
	elif absf(_rebah) > .8:
		for l in [["lR", -1.0], ["lL", 1.0]]:
			_r(l[0] + "_u", .02 if _rebah > 0 else (-1.0 if gaya == "gantung" else -.15 + .1 * l[1]), 0, l[1] * .08, EULER_ORDER_ZXY); _r(l[0] + "_e", .18 if gaya != "gantung" else .9); _r(l[0] + "_h", .5)
	else:
		_kaki("lR", lerpf(_fR, 0, _w) + a.x + .55 * tendang, hip, a.y + .22 * tendang, -.03, a.z + .5 * tendang); _kaki("lL", lerpf(_fL, 0, _w) + b.x, hip, b.y, .03, b.z)
	var kebelakang := -.3 if gaya in ["seret", "tiarap", "rangkak"] else 0.0
	_r("sp", le * .45 + kebelakang * .5, -.14 * ay); _r("chest", le * .55 + kebelakang, putar_badan)
	_r("neck", -le * .25 + kebelakang * 1.5)
	var k := 1.0 - exp(-dt * 7.0)
	_hy = lerpf(_hy, clampf(toleh, -1.25, 1.25), k); _hp = lerpf(_hp, angguk, k); _hz = lerpf(_hz, miring, k)
	_r("head", _hp - le * .55 + (kebelakang * 2.0), _hy, _hz, EULER_ORDER_YXZ)
	# lengan: gaya + ayunan jalan
	var ar := _aR.duplicate(); var al := _aL.duplicate()
	var am := _w * ayun * lerpf(.34, .85, r)
	if gaya in ["santai", "senter", "hp"]:
		al[0] -= am * ay; al[2] += 1.0 * r * _w
		if gaya == "santai": ar[0] += am * ay; ar[2] += 1.0 * r * _w
		elif r > .3: ar[0] += am * ay * .6
	elif gaya == "kerja" or gaya == "ukir": ar[0] += .22 * maxf(0, sin(_waktu * 5.0)); ar[2] += .35 * maxf(0, sin(_waktu * 5.0))
	elif gaya == "aduk": ar[0] += .16 * sin(_waktu * 2.0); ar[3] += .30 * cos(_waktu * 2.0)
	elif gaya == "seret":
		ar[0] += -.22 + .28 * absf(sin(_waktu * 3.2)); al[0] += -.22 + .28 * absf(cos(_waktu * 3.2))
	elif gaya == "rangkak": ar[0] += .35 * sin(_s * 6.0); al[0] -= .35 * sin(_s * 6.0)
	if takut > 0.3 and gaya == "foto": ar[0] += .03 * sin(_waktu * 31.0)
	_lengan("aR", ar, -1.0); _lengan("aL", al, 1.0)
	if absf(_g - _gt) > .02: _gt = _g; _tangan(_g)
	if rinci and _t.has("mulut"):
		bicara = maxf(0, bicara - dt)
		var m := 0.0
		if bicara > 0: m = clampf(absf(sin(_waktu * 11.0) * sin(_waktu * 4.7 + 1.0)) * .95, 0, 1)
		var kd := fposmod(_waktu, 3.3); var lid := 1.0 - absf(kd - .07) / .07 if kd < .14 else 0.0
		wajah(maxf(m, takut * .18), takut * .7, takut, lid)
	if _t.has("kepang0") and rinci:
		for i in 7: _r("kepang%d" % i, .04 * sin(_waktu * 2 - i * .5) + .05 * _w * sin(_s * 7 - i * .5), 0, .05 * sin(_waktu * 1.6 - i * .4))

func _lengan(a: String, q: Array, s: float) -> void:
	_r(a + "_u", q[0], q[3], s * q[1], EULER_ORDER_ZXY); _r(a + "_e", -q[2]); _r(a + "_h", q[4])

## jalan lurus ke titik (untuk adegan). Kembali setelah sampai.
func jalan_ke(p: Vector3, v := 1.3) -> void:
	var d := Vector2(p.x - global_position.x, p.z - global_position.z)
	if d.length() < .05: return
	var tw := create_tween(); tw.set_parallel()
	tw.tween_property(self, "global_position", p, d.length() / v)
	putar_ke(atan2(d.x, d.y), .35)
	await tw.finished

func putar_ke(y: float, dur := .4) -> void:
	create_tween().tween_property(self, "rotation:y", rotation.y + wrapf(y - rotation.y, -PI, PI), dur)
