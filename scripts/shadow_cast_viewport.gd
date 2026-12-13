@tool
extends SubViewport

@export var main_cam:Camera2D
var cam_offset:Vector2
@export var light_direction:Vector3 = Vector3(-1, -1, -1):
	set(value):
		RenderingServer.global_shader_parameter_set("light_pos", value)
		light_direction = value

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	world_2d = main_cam.get_viewport().find_world_2d()
	
	#shadow setup
	$Camera2D.zoom = Vector2(1.000001, 1.000001)
	Global.parallax_mat.set_shader_parameter("shadowtex", get_texture())
	
	light_direction = Vector3(-1, -1, -1)
	
	
	
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	
	
	#maintain shadows
	#main_cam.get_screen_center_position()
	var cam_pos:Vector2 = Vector2.ZERO
	if is_instance_valid(main_cam):
		#main_cam.position = round(main_cam.position)
		cam_pos = round(main_cam.get_screen_center_position())
	
	
	if Engine.is_editor_hint():
		var vp:Viewport = EditorInterface.get_editor_viewport_2d()
		cam_pos = vp.global_canvas_transform.affine_inverse() * (Vector2.ZERO + cam_offset)
		
		
	
	
	RenderingServer.global_shader_parameter_set("camera_position", Vector3(cam_pos.x, cam_pos.y, 0))
	
	$Camera2D.position = cam_pos
	
	
	
	pass
