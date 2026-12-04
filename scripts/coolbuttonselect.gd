extends Button

@export var fnone := true

func _ready() -> void:
	if fnone:
		focus_mode = Control.FOCUS_NONE

func _process(_delta: float) -> void:
	for child in get_children():
		if 'icon' in child.name.to_lower():
			if Globals.onController:
				child.visible = has_focus() 
				
				child.modulate = self.modulate
				child.self_modulate = self.self_modulate
