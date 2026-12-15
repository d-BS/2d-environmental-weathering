class_name SlicedImgLayer extends MultiMeshInstance2D

@export var display_mesh:ArrayMesh

## slot 5 is playerlayer, 0-3 is fg, 5+ is bg
@export var slot_number:int = 5

var zlayer_start:float
var layer_start:float


var slice_count:int = 32


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	multimesh = MultiMesh.new()
	multimesh.use_custom_data = true
	multimesh.mesh = display_mesh
	
	material = Global.parallax_mat
	multimesh.instance_count = slice_count
	
	var expected_slot_size = .1
	zlayer_start = expected_slot_size * slot_number + expected_slot_size/2
	layer_start = 1 / zlayer_start
	
	
	set_instance_shader_parameter("layer", layer_start)
	set_instance_shader_parameter("scale", scale)
	
	for i in range(slice_count):
		multimesh.set_instance_transform_2d(i, global_transform)
		multimesh.set_instance_custom_data(i, Color(i, slice_count, expected_slot_size, 0))
		
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
