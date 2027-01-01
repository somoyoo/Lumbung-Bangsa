extends MeshInstance3D
## Layar TV: mulut Jenderal bergerak. mode: 0 bicara sesekali, 1 bicara terus, 2 menoleh, 3 mati
var mode := 0
var _t := randf() * 3.0
var _g := [preload("res://tekstur/tv_a.jpg"), preload("res://tekstur/tv_b.jpg"), preload("res://tekstur/tv_c.jpg")]
func _ready() -> void: _t = randf() * 3.0
func _process(dt: float) -> void:
	_t += dt
	visible = mode != 3
	var k := 0
	if mode == 2: k = 2
	elif (mode == 1 or sin(_t * .7) > -.2) and sin(_t * 13.0) * sin(_t * 5.3) > .15: k = 1
	var m: StandardMaterial3D = mesh.material
	if m.albedo_texture != _g[k]: m.albedo_texture = _g[k]; m.emission_texture = _g[k]
