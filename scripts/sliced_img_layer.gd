extends Node2D

@export var display_texture:ImageTexture
@export var display_mesh:ArrayMesh
@export var mMesh:MultiMeshInstance2D

@export var layer:float = 1.0

var slice_count:int = 32


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	#mMesh.texture = display_texture.base_texture
	#mMesh.multimesh.mesh = display_texture.mesh
	mMesh.multimesh.instance_count = slice_count
	
	mMesh.set_instance_shader_parameter("layer", layer)
	mMesh.set_instance_shader_parameter("scale", scale)
	
	for i in range(slice_count):
		mMesh.multimesh.set_instance_transform_2d(i, global_transform)
		mMesh.multimesh.set_instance_custom_data(i, \
								Color(i, slice_count, \
								(i - slice_count / 2.0) / (slice_count * 10) ))
	
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
