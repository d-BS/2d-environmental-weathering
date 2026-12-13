@tool
extends Node2D

@export var shadowcast:SubViewport
var editor_viewport: Control

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if not Engine.is_editor_hint():
		
		return
	
	editor_viewport = EditorInterface.get_base_control().find_child("@CanvasItemEditorViewport*", true, false)
	
	
	editor_viewport.get_parent().connect("resized", setup_aspect_ratio)
	setup_aspect_ratio()
	
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	
	pass


# found this on a godot forum
# very ugly, but its the only thing ive found that works
func _center_editor_view_to_point(pos: Vector2, chance_pos:bool = true, zoom: float = 100.0) -> void:
	if not Engine.is_editor_hint():
		
		return
	
	
	@warning_ignore("untyped_declaration")
	var zoomer = editor_viewport.find_child("@EditorZoomWidget*", true, false)
	
	@warning_ignore("unsafe_method_access")
	zoomer.set_zoom(zoom)
	
	@warning_ignore("unsafe_property_access")
	@warning_ignore("unsafe_method_access")
	zoomer.zoom_changed.emit(zoom)
	
	if !chance_pos:return
	
	# add offset to center
	pos -= (editor_viewport.size / zoom) / 2.0
	
	var hscroll: HScrollBar = editor_viewport.find_child("@HScrollBar*", true, false)
	hscroll.value = pos.x
	var vscroll: VScrollBar = editor_viewport.find_child("@VScrollBar*", true, false)
	vscroll.value = pos.y


func setup_aspect_ratio():
	
	editor_viewport.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	editor_viewport.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	
	var parent_size:Vector2 = editor_viewport.get_parent().size
	var desired_size:Vector2 = Vector2(16, 9)
	
	var x_rat:float = parent_size.x / desired_size.x
	var y_rat:float = parent_size.y / desired_size.y
	var smallest:float = x_rat if x_rat <= y_rat else y_rat
	
	var new_size:Vector2 = desired_size * smallest
	
	editor_viewport.custom_minimum_size = new_size
	editor_viewport.custom_maximum_size = new_size
	
	shadowcast.cam_offset = new_size / 2
	_center_editor_view_to_point(Vector2(640, 360)/2, true, new_size.x / 640)
	
	
