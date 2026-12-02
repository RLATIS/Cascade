extends CanvasLayer

@onready var bg: ColorRect = $bg

@export var initcol1 := Color('0d052680')
@export var initcol2 := Color('330d6680')
@export var rainbowSPEED := 0.01

var hue

func _ready() -> void:
	hue = initcol2.h
	updatebg() # no black frame
	
	Globals.recalcpsicons() # just put this here for the fun of it ig
 
func _process(delta: float) -> void:
	hue = fmod(hue + delta * rainbowSPEED, 1.0)
	updatebg()

func updatebg() -> void:
	var chosen := Color.from_hsv(hue, 0.87, 0.4, 0.5)

	var col1 := chosen.darkened(0.625)
	col1.a = 0.5

	var shaderMat := bg.material as ShaderMaterial

	shaderMat.set_shader_parameter('col1', col1)
	shaderMat.set_shader_parameter('col2', chosen)
