extends Sprite2D

@onready var rightArrow: Sprite2D = $rightArrow
@onready var leftArrow: Sprite2D = $leftArrow

var colours := [
	Color.WHITE,
	Color(0.471, 1.0, 1.0, 1.0),
	Color(1.0, 1.0, 0.353, 1.0),
	Color(1.0, 0.561, 1.0, 1.0),
	Color(0.461, 1.0, 0.43, 1.0),
	Color(1.0, 0.624, 0.0, 1.0)
]

var selected = 0

func _ready() -> void:
	# consistent colour so not just like change randomly
	selected = 0
	for i in range(colours.size()):
		if colours[i].is_equal_approx(Globals.ballcolour):
			selected = i
			break
			
	upd()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if rightArrow.get_rect().has_point(rightArrow.to_local(event.position)):
			selected += 1
			upd()
			Globals.playsound('res://sounds/upgrade.wav', 1.1)
		elif leftArrow.get_rect().has_point(leftArrow.to_local(event.position)):
			selected -= 1
			upd()
			Globals.playsound('res://sounds/upgrade.wav', 0.96)

	if Input.is_action_just_pressed('square'):
		selected -= 1
		upd()
		Globals.playsound('res://sounds/upgrade.wav', 0.96)
	elif Input.is_action_just_pressed('tri'):
		selected += 1
		upd()
		Globals.playsound('res://sounds/upgrade.wav', 1.1)

func upd():
	if selected > len(colours) - 1: # loop
		selected = 0
	elif selected < 0:
		selected = len(colours) - 1
		
	self_modulate = colours[selected]
	Globals.ballcolour = colours[selected]
