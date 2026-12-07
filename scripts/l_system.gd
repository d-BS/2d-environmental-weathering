extends Node2D


#parameters that change during l-system process
var pen_pos:Vector2
var pen_dir:Vector2
var pen_scale:float
var pen_size:float = -1:
	set(value):
		if value < 1:
			value = -1
		pen_size = value


var pos_stack:Array[Vector2] = []
var dir_stack:Array[Vector2] = []
var scale_stack:Array[float] = []
var size_stack:Array[float] = []


#parameters that stay the same
@export var color_base:Color = Color.WHITE
@export var color_top:Color = Color.GREEN

## overall scale
@export var base_size:float = 30

## how much each turn goes, in radians
@export var pen_turn:float = PI / 3

## how much it shrinks / grows by, as a proportion
@export var delta_scale:float = .75

## how much turns can vary by, as a proportion
@export var turn_variance: float = 0.15

@export var start_pen_size: int = 10


## C for Clockwise W,  for counterclockwise, - for turn left, + for turn right,
## F for forward
## > for reduce step/turn scale, < for increase scale,
## ^ for increase pen size, v for reduce pen size
## [ for push, ] for return,
## 

## adding later: * for fruit, L for leaf, using @ export texutres


## starting values / axiom
var seedlings:Array[String] = ["CWBCWA", "WCBWCA"]

## each key is replaced with a random one of it's corrosponding values
var rules:Dictionary = {"A": [">vCWBCWA", ">vWCBWCA"],\
						"B": ["[+>vCWBCWA]", "[->vCWBCWA]", "[+>vWCBWCA]", "[->vWCBWCA]"]}

## note, only letters w/o a hardcoded instruction will get an image
@export var imgs:Dictionary[String, Texture2D]

#fractal binary tree

## potential starting states / axioms
#@export var seedlings:Array[String] = ["FA"]
## each key gets replaced by one of its values every step
#@export var rules:Dictionary = {"A":["F[->vFA]+>vFA"]}
#@export var rules:Dictionary = {"A":["F[->vFA][-->vFA][++>vFA]+>vFA"]}

#thistle / shrub
#pen_angle = PI / 8
#var seedlings:Array[String] = ["X"]
#var rules:Dictionary = {"X": ["F-[>v[X]+X]+F[+FX]-X"]}


#Dragon curve
#angle = PI / 2
#var seedlings:Array[String] = ["FX"]
#var rules:Dictionary = {"X": ["X+>vYF+"],\
#						"Y": ["-FX-Y"]}


#spiky thistle
#angle = PI / 4
#var seedlings:Array[String] = ["A"]
#var rules:Dictionary = {"X": ["A"],\
#						"Y": ["B"],\
#						"F": [">^Fv<"],
#						"A": ["F[+X]FB"],\
#						"B": ["F[-Y]FA"]}

#brush
#var seedlings:Array[String] = ["F"]
#var rules:Dictionary = {"F": ["F[+F]F[-F]F"]}


var sys:String = seedlings.pick_random()



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	#seed(0)
	
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.

func _process(_delta: float) -> void:
	
	
	pass


func _draw() -> void:
	
	pen_setup()
	draw_sys()
	
	pass

func pen_setup():
	
	#set start pos
	pen_pos = Vector2(320, 350)
	#pen_pos = Vector2(640, 360) / 2
	pen_dir = Vector2.UP
	
	#reset
	pen_scale = 1.0
	
	#different depeinding on growth
	pen_size = start_pen_size
	


## updates sys according to rules
func scan_sys():
	
	#one-liner that:
	#	splits sys into an array of single-char strings
	#	replaces each element with appropriate value from rules, if possible
	#	then merges back into single string
	sys = "".join(PackedStringArray(\
		Array(sys.split()).map(func(l:String): \
							return rules[l].pick_random()\
								if rules.has(l) else l)\
							)\
						)
	
	
	pass


func draw_sys():
	
	
	
	for i in sys:
		
		
		
		var rot:float = randf_range(1.5, 2.5)#pen_turn
		
		var turn_delta = turn_variance * randf() + 1
		
		
		match i:
			
			"F":
				fwd(base_size * pen_scale)
			"C":
				cw(rot, base_size * pen_scale, 5)
			"W":
				ccw(rot, base_size * pen_scale, 5)
			"-":
				pen_dir = pen_dir.rotated(-pen_turn * turn_delta)
			"+":
				pen_dir = pen_dir.rotated(pen_turn * turn_delta)
			">":
				pen_scale *= delta_scale
			"<":
				pen_scale /= delta_scale
			"v":
				pen_size *= delta_scale
			"^":
				pen_size /= delta_scale
			"[":
				push_all()
			"]":
				pop_all()
			_:
				tex(i)
				pass
	
	
	
	
	
	pass



## Draws clockwise arc, updates stuff. amt is in radians, detail is # of line segments
func cw(amt:float, radius:float, detail:int = 10):
	
	
	var rad_dir:Vector2 = Vector2(-pen_dir.y, pen_dir.x)
	var center:Vector2 = pen_pos + rad_dir * radius
	
	var start_angle:float = (-rad_dir).angle()
	var end_angle:float = start_angle + amt
	
	draw_arc(center, radius, start_angle, end_angle, detail, get_color(), pen_size)
	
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
	
	draw_arc(center, radius, start_angle, end_angle, detail, get_color(), pen_size)
	
	pen_pos = center + Vector2.from_angle(end_angle) * radius#-rad_dir.rotated(amt) * radius
	
	pen_dir = Vector2.from_angle(end_angle)
	pen_dir = Vector2(pen_dir.y, -pen_dir.x)
	
	pass

## draws line
func fwd(amt:float):
	
	var line_end:Vector2 = pen_pos + pen_dir * amt
	
	draw_line(pen_pos, line_end, get_color(), pen_size)
	
	pen_pos = line_end


## pushes pen state to mem
func push_all():
	
	pos_stack.push_back(pen_pos)
	dir_stack.push_back(pen_dir)
	scale_stack.push_back(pen_scale)
	size_stack.push_back(pen_size)

## restores pen state
func pop_all():
	
	pen_pos = pos_stack.pop_back()
	pen_dir = dir_stack.pop_back()
	pen_scale = scale_stack.pop_back()
	pen_size = size_stack.pop_back()
	

func tex(texture:String):
	
	if !imgs.has(texture):
		return
	draw_texture_rect(imgs[texture], Rect2(pen_pos, Vector2(base_size * pen_scale, base_size * pen_scale)), false, get_color())
	

func get_color() -> Color:
	
	return lerp(color_top, color_base, pen_scale)
	

func _unhandled_input(event: InputEvent) -> void:
	
	if event.is_action_pressed("ui_accept"):
		
		#step l sys
		scan_sys()
		queue_redraw()
	
	#reset
	if event.is_action_pressed("A"):
		
		sys = seedlings.pick_random()
		queue_redraw()
	
	#get instructions
	if event.is_action_pressed("S"):
		print(sys)
	
