class_name Interaksi
extends Node3D
## Titik yang bisa diperiksa (E) atau difoto (F).

signal dipakai
var label := "Periksa"
var tombol := "E"
var jauh := 1.7
var wajib := false
var nyala := true
var sekali := true
var no_bukti := 0
var aksi: Callable
var _titik: Sprite3D
static var _gbr: Texture2D

func _ready() -> void:
	_titik = Sprite3D.new(); _titik.texture = load("res://tekstur/cahaya.png"); _titik.billboard = BaseMaterial3D.BILLBOARD_ENABLED; _titik.pixel_size = .0011; _titik.modulate = Color(1, .82, .35, .9) if wajib else Color(1, 1, 1, .55); _titik.no_depth_test = false; _titik.shaded = false
	add_child(_titik)

func _process(_dt: float) -> void:
	var b := get_parent()
	while b and not b is BabDasar: b = b.get_parent()
	_titik.visible = nyala and b != null and b.pemain != null and b.pemain.kendali and b.pemain.global_position.distance_to(global_position) < (14.0 if wajib else 6.0)
	if _titik.visible: _titik.scale = Vector3.ONE * (1.0 + .35 * sin(Time.get_ticks_msec() * .005))
