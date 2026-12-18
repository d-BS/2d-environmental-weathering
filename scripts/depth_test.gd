extends Node2D

@export var main_cam:Camera2D
@export var sample_cube:SlicedImgLayer

class byte_img:
	
	var size:Vector2i
	var data:PackedByteArray
	
	var num_channels:int = 4
	
	
	
	#this will have abysmal performance
	func set_rect_alpha(value:int, loc:Vector2i, r_size:Vector2i):
		
		var data_temp:PackedInt32Array = data.to_int32_array()
		
		for i in range(loc.x, r_size.x):
			for j in range(loc.y, r_size.y):
				
				data_temp[i * num_channels + j * num_channels * size.x + 3] = value
				
				
		
		data = data_temp.to_byte_array()
		
		pass
	
	func fill_rect(value:Color, loc:Vector2i, r_size:Vector2i):
		
		
		var data_temp:PackedFloat32Array = data.to_float32_array()
		
		for i in range(loc.x, loc.x + r_size.x):
			for j in range(loc.y, loc.x + r_size.y):
				
				data_temp[i * num_channels + j * num_channels * size.x] = value.r
				data_temp[i * num_channels + j * num_channels * size.x + 1] = value.g
				data_temp[i * num_channels + j * num_channels * size.x + 2] = value.b
				data_temp[i * num_channels + j * num_channels * size.x + 3] = value.a
				
				
		
		data = data_temp.to_byte_array()
		
		
		pass
	
	

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	var data_container:byte_img = byte_img.new()
	data_container.size = Vector2i(100, 100)
	
	
	data_container.data = []
	data_container.data.resize(4 * 4 * 100 * 100)
	
	data_container.fill_rect(Color.WEB_GREEN, Vector2i.ZERO, Vector2i(100, 100))
	data_container.set_rect_alpha(0b1111_1111_1111_1111_1111_1111_1111_1111, Vector2i(0, 0), Vector2i(100, 100))
	
	#works:
	#0b1111_1111_1111_1101_1111_1111_1111_1111
	
	var img:Image = Image.create_from_data(100, 100, false, Image.FORMAT_RGBAF, data_container.data)
	#print(img.get_pixel(30, 30).a)
	
	#var col:Color = Color.WEB_GREEN
	
	#img.fill(Color(col.r, col.g, col.b, binary_to_float(0b1111_1101_1111_1111_1111_1111_1111_1111)))
	#img.fill_rect(Rect2i(10, 10, 80, 80), Color(1.0, 1.0, 1.0, binary_to_float(0b0000_0000_1111_1111_1111_1111_1111_1111)))
	
	#var img:Image = Image.create_empty(100, 100, false, Image.FORMAT_RGBAF)
	
	
	var tex:ImageTexture = ImageTexture.create_from_image(img)
	

	
	print(String.num_uint64(PackedFloat32Array([tex.get_image().get_pixel(30, 30).a]).to_byte_array().decode_u32(0), 2))
	
	sample_cube.texture = tex
	
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	
	main_cam.position = get_viewport().get_mouse_position() - Vector2(630,360)/2
	#RenderingServer.global_shader_parameter_set("light_pos", -main_cam.position)
	
	pass


func binary_to_float(value:int) -> float:
	return PackedInt32Array([value]).to_byte_array().to_float32_array()[0]
