class_name Pemain
extends CharacterBody3D
## Bara: gerak, kamera orang ketiga, senter, kilat kamera, jongkok otomatis.

const JALAN := 1.75
const LARI := 4.3
var bab
var orang: Orang
var kam: Camera3D
var senter: SpotLight3D
var kendali := false
var boleh_lari := true
var laju_kali := 1.0
var yaw := 0.0
var pitch := -0.06
var jongkok := false
var terlihat_boleh := true
var berlari := false
var senter_nyala := true
var jarak_kam := 1.9
var tinggi_kam := 1.58
var goyang := 0.0
var licin := false
var mati := false             ## adegan khusus: tubuh digerakkan sepenuhnya oleh bab
var bahan_langkah := "langkah_beton"
var _t := 0.0
var _lis := 0.0
var _jk := 1.9
var _tk := 1.58
var _bunyi := 0.0
var _benda_senter: Node3D

func _ready() -> void:
	collision_layer = 2; collision_mask = 1
	var c := CollisionShape3D.new(); var s := CapsuleShape3D.new(); s.radius = .27; s.height = 1.5; c.shape = s; c.position.y = .78; add_child(c)
	motion_mode = MOTION_MODE_FLOATING
	orang = Orang.buat("bara"); add_child(orang); orang.gaya = "senter"
	var b := Bangun.benda("senter"); orang.pegang(b, "aR_h", Vector3(0, -.10, .03), Vector3(PI / 2 + .2, 0, 0)); b.name = "BendaSenter"; _benda_senter = b
	senter = SpotLight3D.new(); senter.light_color = Color(1, .89, .70); senter.light_energy = 7.0; senter.spot_range = 17; senter.spot_angle = 27; senter.spot_angle_attenuation = .7; senter.spot_attenuation = .85; senter.shadow_enabled = true; senter.shadow_bias = .06; senter.light_specular = .4
	senter.top_level = true
	add_child(senter)
	Permainan.setelan_berubah.connect(_atur); _atur()

func _atur() -> void:
	senter.shadow_enabled = not Permainan.rendah()

func taruh(p: Vector3, y: float) -> void:
	global_position = p; yaw = y; orang.global_position = p; orang.rotation.y = y; velocity = Vector3.ZERO; orang._lama = p
	_ikut(1.0)

func depan() -> Vector3:
	return Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch))

func _unhandled_input(e: InputEvent) -> void:
	if not kendali: return
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		putar_kamera(e.relative * .0026)

func putar_kamera(d: Vector2) -> void:
	var s: float = Permainan.setelan.tetikus
	yaw = wrapf(yaw - d.x * s, -PI, PI); pitch = clampf(pitch - d.y * s, -.95, .75)

## gerak dihitung tiap bingkai layar (bukan 30x per detik) supaya tidak tersendat di layar 60/90/120 Hz
func _gerak(dt: float) -> void:
	var m := Vector2.ZERO
	berlari = false
	if kendali:
		m = Input.get_vector("kiri", "kanan", "mundur", "maju") + Hud.gerak_sentuh
		m = m.limit_length(1.0)
		berlari = boleh_lari and m.length() > .2 and (Input.is_action_pressed("lari") or Hud.lari_sentuh)
	jongkok = kendali and not berlari and bab.dekat_sembunyi(global_position)
	var f := Vector3(sin(yaw), 0, cos(yaw)); var r := Vector3(-f.z, 0, f.x)
	var arah := f * m.y + r * m.x
	var v := (LARI if berlari else (1.25 if jongkok else JALAN)) * laju_kali
	velocity = velocity.lerp(arah * v, 1.0 - exp(-dt * (2.6 if licin else 11.0)))
	if velocity.length() < .03: velocity = Vector3.ZERO
	if velocity != Vector3.ZERO:
		var y0 := global_position.y
		move_and_slide()
		global_position.y = y0
		if kendali and bab.batas.has_area():
			var q := Vector3(clampf(global_position.x, bab.batas.position.x, bab.batas.end.x), y0, clampf(global_position.z, bab.batas.position.y, bab.batas.end.y))
			if q.distance_to(global_position) > .001: global_position = q; bab.mentok()
	if arah.length() > .1:
		orang.rotation.y = lerp_angle(orang.rotation.y, atan2(arah.x, arah.z), 1.0 - exp(-dt * 12.0))
	elif kendali and absf(angle_difference(orang.rotation.y, yaw)) > 1.0:
		orang.rotation.y = lerp_angle(orang.rotation.y, yaw, 1.0 - exp(-dt * 3.0))
	if kendali and orang.gaya in ["senter", "jongkok", "santai"]:
		orang.gaya = "jongkok" if jongkok else ("senter" if senter_nyala else "santai")
		orang.toleh = clampf(angle_difference(orang.rotation.y, yaw), -1.0, 1.0) * .7; orang.angguk = -pitch * .5
	orang.langkah_bunyi = bahan_langkah if not jongkok else ""
	_bunyi -= dt
	if berlari and velocity.length() > 2.0 and _bunyi <= 0:
		_bunyi = .35; bab.dengar(global_position, 12.0)

func _process(dt: float) -> void:
	dt = minf(dt, .1); _t += dt
	if not mati: _gerak(dt)
	if kendali: _ikut(1.0 - exp(-dt * 16.0))
	var nyala: bool = senter_nyala and not (jongkok and bab.ada_penjaga_aktif())
	_lis = lerpf(_lis, 1.0 if nyala and orang.visible else 0.0, 1.0 - exp(-dt * 10.0))
	_benda_senter.visible = senter_nyala
	senter.visible = _lis > .03; senter.light_energy = 7.0 * _lis
	if senter.visible:
		var d := depan()
		var beda := clampf(angle_difference(orang.rotation.y, yaw), -1.2, 1.2)
		if kendali: d = Vector3(sin(orang.rotation.y + beda) * cos(pitch - .05), sin(pitch - .05), cos(orang.rotation.y + beda) * cos(pitch - .05))
		else: d = Vector3(sin(orang.rotation.y), -.10 - orang.angguk, cos(orang.rotation.y)).normalized()
		senter.global_position = global_position + Vector3(0, 1.22 if not jongkok else .8, 0) + d * .36 + Vector3(-d.z, 0, d.x).normalized() * .20
		senter.look_at(senter.global_position + d)

func _ikut(k: float) -> void:
	if kam == null: return
	_tk = lerpf(_tk, tinggi_kam - (.42 if jongkok else 0.0), minf(1, k * .5))
	var d := depan(); var r := Vector3(-cos(yaw), 0, sin(yaw))
	var poros := global_position + Vector3(0, _tk, 0)
	var ruang := get_world_3d().direct_space_state
	var samping := .46
	var h := ruang.intersect_ray(PhysicsRayQueryParameters3D.create(poros, poros + r * (samping + .2), 1))
	if h: samping = maxf(0, poros.distance_to(h.position) - .2)
	var bahu := poros + r * samping
	var mau := jarak_kam
	h = ruang.intersect_ray(PhysicsRayQueryParameters3D.create(bahu, bahu - d * (jarak_kam + .25), 1))
	if h: mau = maxf(.35, bahu.distance_to(h.position) - .25)
	_jk = lerpf(_jk, mau, minf(1, k * (1.9 if mau < _jk else .35)))
	goyang = lerpf(goyang, 0, k * .2)
	var g := Vector3(sin(_t * 31) * .03, cos(_t * 37) * .03, 0) * goyang
	kam.global_position = bahu - d * _jk + g
	kam.look_at(bahu + d * 6.0)
	kam.fov = lerpf(kam.fov, 64.0 if berlari else 58.0, k * .2)
	orang.badan.transparency = 0.0 if _jk > .8 else .6
