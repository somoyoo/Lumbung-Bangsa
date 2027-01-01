class_name Penjaga
extends Node3D
## Musuh yang berpatroli: melihat (kerucut + halangan), mendengar lari, mencari, mengejar, dan silau oleh kilat.

enum {PATROLI, CURIGA, CARI, KEJAR, SILAU, DIAM, MENOLEH}
var bab
var orang: Orang
var keadaan := PATROLI
var curiga := 0.0
var jalur: Array = []         ## titik patroli; w-nya lama berhenti (Vector4) atau Vector3
var _i := 0
var _diam := 0.0
var v_jalan := 1.15
var v_kejar := 3.95
var jarak_lihat := 11.0
var kerucut := 0.62           ## setengah sudut (radian)
var buta := false
var tuli := false
var kebal_kilat := false
var gaya_jalan := "jaga"
var gaya_kejar := "jaga"
var gaya_silau := "silau"
var warga := false            ## warga kampung: tidak bersenjata
var sudut_awal := 0.0
var rumah := Vector3.ZERO
var suara_kejar := "ep04_09_garuda"
var lampu: SpotLight3D
var kerucut_cahaya: MeshInstance3D
var jarak_tangkap := 1.0
var lama_silau := 3.2
var _tuju := Vector3.ZERO
var _rute: PackedVector3Array
var _ulang := 0.0
var _hilang := 0.0
var _jam := 0.0
var _sapu := 0.0
var _tl := 0.0
var _tampak := false
static var _mk: Material

static func buat(b: Node, model: String, pos: Vector3, titik: Array = [], sk := 1.04) -> Penjaga:
	var p := Penjaga.new(); p.bab = b; p.orang = Orang.buat(model, sk); p.orang.rinci = false; p.add_child(p.orang)
	b.add_child(p); p.global_position = pos; p.rumah = pos; p.jalur = titik; p._sapu = randf() * 6
	p.orang.gaya = p.gaya_jalan
	if model in ["garuda", "sangkala"]:
		p.orang.langkah_bunyi = "bot"; p.orang.langkah_db = -6
		if model == "garuda": p.orang.pegang(Bangun.benda("bedil"), "chest", Vector3(-.02, -.02, .235), Vector3(.10, -.10, 0))
		p._pasang_lampu()
	b.penjaga.append(p)
	return p

func _pasang_lampu() -> void:
	lampu = SpotLight3D.new(); lampu.light_color = Color(.86, .93, 1.0); lampu.light_energy = 5.0; lampu.spot_range = 13; lampu.spot_angle = 26; lampu.spot_attenuation = .9; lampu.light_specular = .2
	add_child(lampu); lampu.position = Vector3(.06, 1.38, .46); lampu.rotation = Vector3(-.13, PI, 0)
	kerucut_cahaya = MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = .05; c.bottom_radius = 1.5; c.height = 4.2; c.radial_segments = 16; c.rings = 3; c.cap_top = false; c.cap_bottom = false
	kerucut_cahaya.mesh = c; kerucut_cahaya.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if _mk == null:
		var s := Shader.new(); s.code = "shader_type spatial;render_mode unshaded,blend_add,cull_disabled,depth_draw_never,shadows_disabled,fog_disabled;varying float h;void vertex(){h=UV.y*2.0;}void fragment(){float f=abs(dot(NORMAL,VIEW));ALBEDO=vec3(.62,.74,.95);ALPHA=clamp((1.0-h)*(1.0-h)*f*f*.34,0.0,1.0);}"
		_mk = ShaderMaterial.new(); _mk.shader = s
	kerucut_cahaya.material_override = _mk
	lampu.add_child(kerucut_cahaya); kerucut_cahaya.position = Vector3(0, 0, -2.1); kerucut_cahaya.rotation.x = PI / 2
	var q := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2(.55, .55); q.mesh = qm; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; m.albedo_texture = load("res://tekstur/cahaya.png"); m.albedo_color = Color(.8, .9, 1, .8)
	q.material_override = m; lampu.add_child(q); q.position.z = -.05

func depan() -> Vector3:
	return Vector3(sin(rotation.y), 0, cos(rotation.y))

func aktif() -> bool:
	return is_inside_tree() and visible and keadaan != DIAM

func _process(dt: float) -> void:
	dt = minf(dt, .1)
	if not visible or keadaan == DIAM or bab.film: return
	_jam += dt
	var pm: Pemain = bab.pemain
	var ke := pm.global_position - global_position; ke.y = 0; var d := ke.length()
	var tampak := false
	_tl -= dt
	if not buta and keadaan != SILAU and pm.terlihat_boleh:
		if _tl <= 0: _tl = .05; _tampak = _lihat(pm, ke, d)
		tampak = _tampak
	match keadaan:
		PATROLI, CURIGA, CARI, MENOLEH:
			if tampak:
				var laju := lerpf(2.6, .55, clampf(d / jarak_lihat, 0, 1)) * (.40 if pm.jongkok else 1.0)
				if keadaan == CURIGA or keadaan == CARI: laju *= 1.5
				curiga = minf(1.0, curiga + laju * dt)
				if curiga >= 1.0: kejar()
				elif curiga > .45 and keadaan == PATROLI: selidiki(pm.global_position)
			else: curiga = maxf(0, curiga - .22 * dt)
	match keadaan:
		PATROLI: _patroli(dt)
		CURIGA:
			if _jalan(dt, v_jalan * 1.35): keadaan = CARI; _jam = 0
		CARI:
			_sapu += dt; rotation.y += sin(_sapu * 1.6) * 1.3 * dt
			if _jam > 3.8: keadaan = PATROLI; orang.gaya = gaya_jalan
		MENOLEH:
			_putar(atan2(ke.x, ke.z), dt, 5.0)
			if _jam > 2.6: keadaan = PATROLI
		KEJAR:
			_ulang -= dt
			if tampak or d < 2.5: _hilang = 0; _tuju = pm.global_position
			else: _hilang += dt
			if _hilang < 1.0: _tuju = pm.global_position
			if _ulang <= 0: _ulang = .35; _cari_rute(_tuju)
			_jalan(dt, v_kejar)
			if d < jarak_tangkap and not pm.orang.beku: bab.tertangkap(self)
			elif _hilang > 4.5 and not bab.kejar_terus:
				curiga = .5; keadaan = CARI; _jam = 0; orang.gaya = gaya_jalan
		SILAU:
			if _jam > lama_silau:
				if bab.kejar_terus: kejar(false)
				else: keadaan = CARI; _jam = 0; orang.gaya = gaya_jalan; curiga = .5
	if lampu:
		_sapu += dt * .5
		lampu.rotation.y = PI + (sin(_sapu * 1.9) * .32 if keadaan == PATROLI else 0.0)

func _lihat(pm: Pemain, ke: Vector3, d: float) -> bool:
	if d > jarak_lihat: return false
	if d > 1.3:
		var s := absf(wrapf(atan2(ke.x, ke.z) - rotation.y, -PI, PI))
		if s > (kerucut if d > 3.0 else kerucut * 1.5): return false
	elif pm.jongkok and absf(wrapf(atan2(ke.x, ke.z) - rotation.y, -PI, PI)) > 1.3: return false
	var mata := global_position + Vector3(0, 1.62, 0)
	return bab.garis_bebas(mata, pm.global_position + Vector3(0, .78 if pm.jongkok else 1.45, 0))

func _putar(y: float, dt: float, k := 6.0) -> void:
	rotation.y = lerp_angle(rotation.y, y, 1.0 - exp(-dt * k))

func _patroli(dt: float) -> void:
	if jalur.is_empty():
		if global_position.distance_to(rumah) > .5:
			if _rute.is_empty() or _ulang <= 0: _ulang = 2.0; _cari_rute(rumah)
			_ulang -= dt
			_jalan(dt, v_jalan)
		else: _putar(sudut_awal, dt, 2.0)
		return
	if _diam > 0:
		_diam -= dt; return
	var t = jalur[_i % jalur.size()]; var p := Vector3(t.x, 0, t.z)
	if _tuju.distance_to(p) > .1 or _rute.is_empty(): _tuju = p; _cari_rute(p)
	if _jalan(dt, v_jalan):
		_diam = t.w if t is Vector4 else .6; _i += 1

func selidiki(p: Vector3) -> void:
	if keadaan == KEJAR or keadaan == SILAU or keadaan == DIAM: return
	if keadaan != CURIGA and Permainan.bab >= 2 and not warga: Suara.efek("curiga", -8)
	keadaan = CURIGA; _tuju = p; _cari_rute(p)

func dengar(p: Vector3, jauh: float) -> void:
	if tuli or not aktif() or keadaan == KEJAR or keadaan == SILAU: return
	if global_position.distance_to(p) < jauh:
		curiga = maxf(curiga, .5); selidiki(p)

func kejar(bunyi := true) -> void:
	if keadaan == DIAM: return
	if keadaan != KEJAR and bunyi: bab.ketahuan(self)
	keadaan = KEJAR; curiga = 1.0; _hilang = 0; _ulang = 0; orang.gaya = gaya_kejar

func silau() -> bool:
	if kebal_kilat or not aktif(): return false
	keadaan = SILAU; _jam = 0; orang.gaya = gaya_silau
	return true

func _cari_rute(p: Vector3) -> void:
	_rute = bab.rute(global_position, p)

func _jalan(dt: float, v: float) -> bool:
	while _rute.size() and Vector2(_rute[0].x - global_position.x, _rute[0].z - global_position.z).length() < .28: _rute.remove_at(0)
	if _rute.is_empty(): return true
	var a := _rute[0] - global_position; a.y = 0
	_putar(atan2(a.x, a.z), dt, 7.0)
	global_position += a.normalized() * minf(v * dt, a.length())
	return false
