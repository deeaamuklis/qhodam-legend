class_name NpcSage
extends StaticBody3D
## Interactive Majapahit Village Elder (Resi) NPC offering wisdom and healing guidance.

var _indicator: MeshInstance3D = null
var _dialogue_lines: Array[String] = [
	"Resi: \"Arya, ancient spirits stir near the Dungeon Gate. Summon your Khodam!\"",
	"Resi: \"Tap monsters to engage with your keris, and unleash your 6 sacred skills.\"",
	"Resi: \"Your spirit grows stronger with every foe defeated. Protect Majapahit!\"",
]
var _line_index: int = 0


func _ready() -> void:
	collision_layer = GameManager.COLLISION_NPC
	collision_mask = GameManager.COLLISION_PLAYER
	add_to_group("npcs")
	_build_visual()


func _build_visual() -> void:
	var shape := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.55
	cap.height = 1.8
	shape.shape = cap
	shape.position = Vector3(0.0, 0.9, 0.0)
	add_child(shape)

	var robe_mat := MeshBuilder.make_material(Color(0.92, 0.88, 0.78), 0.85, 0.0)
	var sash_mat := MeshBuilder.make_material(Color(0.75, 0.25, 0.16), 0.78, 0.05)
	var gold_mat := MeshBuilder.make_material(Color(0.94, 0.74, 0.25), 0.45, 0.4)
	var skin_mat := MeshBuilder.make_material(Color(0.78, 0.58, 0.42), 0.75, 0.0)
	var beard_mat := MeshBuilder.make_material(Color(0.94, 0.94, 0.92), 0.9, 0.0)
	var wood_mat := MeshBuilder.make_material(Color(0.42, 0.26, 0.12), 0.88, 0.0)

	# Robe body
	MeshBuilder.add_cylinder(self, 0.36, 0.48, 1.15, Vector3(0.0, 0.62, 0.0), robe_mat)
	MeshBuilder.add_box(self, Vector3(0.72, 0.18, 0.52), Vector3(0.0, 0.78, 0.0), sash_mat)
	# Head & white beard
	MeshBuilder.add_sphere(self, 0.36, 0.66, Vector3(0.0, 1.5, 0.0), skin_mat, 12, 8)
	MeshBuilder.add_cylinder(self, 0.18, 0.04, 0.38, Vector3(0.0, 1.24, 0.26), beard_mat, 8)
	# Udeng / sage headband
	MeshBuilder.add_cylinder(self, 0.38, 0.4, 0.16, Vector3(0.0, 1.72, 0.0), gold_mat, 12)
	# Wooden staff
	MeshBuilder.add_cylinder(self, 0.05, 0.05, 2.0, Vector3(0.56, 1.0, 0.1), wood_mat)
	MeshBuilder.add_sphere(self, 0.12, 0.24, Vector3(0.56, 2.08, 0.1), gold_mat, 8, 6)

	# Floating golden quest diamond indicator
	var ind_mat := MeshBuilder.make_material(Color(1.0, 0.88, 0.28), 0.2, 0.0, Color(1.0, 0.78, 0.15), 2.2, true)
	_indicator = MeshBuilder.add_box(self, Vector3(0.28, 0.28, 0.28), Vector3(0.0, 2.55, 0.0), ind_mat, Vector3(45, 45, 0), "QuestIndicator")


func _process(delta: float) -> void:
	if _indicator != null:
		_indicator.rotation.y += delta * 2.0
		_indicator.position.y = 2.55 + sin(Time.get_ticks_msec() * 0.004) * 0.14


func interact() -> void:
	var line: String = _dialogue_lines[_line_index % _dialogue_lines.size()]
	_line_index += 1
	GameManager.post_message(line)
	GameManager.heal_player(GameManager.max_hp * 0.2)
	GameManager.request_floating_text(global_position + Vector3(0.0, 2.8, 0.0), "Blessing +HP!", Color(0.45, 1.0, 0.65), 1.0)
