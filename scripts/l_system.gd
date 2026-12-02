extends Node2D

var pen_pos:Vector2
var pen_dir:Vector2
var pen_scale:float = 1.0
#add later
#var pen_color

var color_base:Color
var color_top:Color

var base_size:float

var pos_stack:Array[Vector2] = []
var dir_stack:Array[Vector2] = []
var scale_stack:Array[float] = []

## C for Clockwise W,  for counterclockwise, - for rotate left, + for rotate right,
## / for reduce scale, [ for push, ] for return, B for branch, A for again
#var axiom:String = "B"




var seedlings:Array[String] = ["[CWBCWA]", "[WCBWCA]"]
var b_rep:Array[String] = ["[+/CWBCWA]", "[-/CWBCWA]", "[+/WCBWCA]", "[-/WCBWCA]"]
var a_rep:Array[String] = ["/CWBCWA", "/CWBCWA", "/WCBWCA", "/WCBWCA"]
var other_rep_what:String
var other_rep_end:Array[String]


#var seedlings:Array[String] = ["[AF]"]
#var b_rep:Array[String] = ["B"]
#var a_rep:Array[String] = ["BF[-/AF][+/AF]"]
#var other_rep_what:String
#var other_rep_end:Array[String]




var sys:String = seedlings[randi_range(0, seedlings.size() - 1)]



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	#seed(0)
	
	
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _draw() -> void:
	
	pen_setup()
	scan_sys()
	draw_sys()
	
	
	pass

func pen_setup():
	
	pen_pos = Vector2(320, 300)
	pen_dir = Vector2.UP
	base_size = 30
	
	color_base = Color.SADDLE_BROWN
	color_top = Color.GREEN
	
	

func scan_sys():
	
	
	
	var new_sys:String = ""
	for l in sys:
		
		var find:int = other_rep_what.find(l)
		if l == 'A':
			new_sys += a_rep[randi_range(0, a_rep.size() - 1)]
		elif l == 'B':
			new_sys += b_rep[randi_range(0, b_rep.size() - 1)]
		
		elif find != -1:
			
			new_sys += other_rep_end[find]
			
		else:
			new_sys += l
	
	sys = new_sys
	
	
	
	pass


func draw_sys():
	
	
	for i in sys:
		
		var rot:float = randf_range(.5, 2)
		
		
		match i:
			
			"F":
				fwd(base_size * pen_scale)
			"C":
				cw(rot, base_size * pen_scale)
			"W":
				ccw(rot, base_size * pen_scale)
			"-":
				pen_dir = pen_dir.rotated(-PI/4)
			"+":
				pen_dir = pen_dir.rotated(PI/4)
			"/":
				pen_scale *= .8
			"[":
				push_all()
			"]":
				pop_all()
			_:
				pass
	
	
	
	
	
	
	pass



## Draws clockwise arc, updates stuff. amt is in radians, detail is # of line segments
func cw(amt:float, radius:float, detail:int = 10):
	
	
	var rad_dir:Vector2 = Vector2(-pen_dir.y, pen_dir.x)
	var center:Vector2 = pen_pos + rad_dir * radius
	
	var start_angle:float = (-rad_dir).angle()
	var end_angle:float = start_angle + amt
	
	draw_arc(center, radius, start_angle, end_angle, detail, get_color())
	
	pen_pos = center + Vector2.from_angle(end_angle) * radius#-rad_dir.rotated(amt) * radius
	
	pen_dir = Vector2.from_angle(end_angle)
	pen_dir = Vector2(-pen_dir.y, pen_dir.x)
	
	pass

## Draws counterclockwise arc, updates stuff. amt is in radians, detail is # of line segments
func ccw(amt:float, radius:float, detail:int = 10):
	
	var rad_dir:Vector2 = Vector2(pen_dir.y, -pen_dir.x)
	var center:Vector2 = pen_pos + rad_dir * radius
	
	var start_angle:float = (-rad_dir).angle()
	var end_angle:float = start_angle - amt
	
	draw_arc(center, radius, start_angle, end_angle, detail, get_color())
	
	pen_pos = center + Vector2.from_angle(end_angle) * radius#-rad_dir.rotated(amt) * radius
	
	pen_dir = Vector2.from_angle(end_angle)
	pen_dir = Vector2(pen_dir.y, -pen_dir.x)
	
	pass

## draws line
func fwd(amt:float):
	
	var line_end:Vector2 = pen_pos + pen_dir * amt
	
	draw_line(pen_pos, line_end, get_color())
	
	pen_pos = line_end


## pushes pen state to mem
func push_all():
	
	pos_stack.push_back(pen_pos)
	dir_stack.push_back(pen_dir)
	scale_stack.push_back(pen_scale)

## restores pen state
func pop_all():
	
	pen_pos = pos_stack.pop_back()
	pen_dir = dir_stack.pop_back()
	pen_scale = scale_stack.pop_back()
	


func get_color() -> Color:
	
	return lerp(color_top, color_base, pen_scale)
	

func _unhandled_input(event: InputEvent) -> void:
	
	if event.is_action_pressed("ui_accept"):
		
		#step l sys
		
		queue_redraw()
		
	
	if event.is_action_pressed("A"):
		
		sys = seedlings[randi_range(0, seedlings.size() - 1)]
		queue_redraw()
	
	
