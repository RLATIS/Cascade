extends Label

func _ready() -> void:
	if Globals.lastseed != 999999999999:
		if 'last' in name:
			self.text = 'Last Seed: ' + str(Globals.lastseed)
	
	if str(Globals.seed) in self.text or name == 'seed':
		print('clickable seed on node: ', self.name)
		
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND 
		
func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if '_' not in self.text:
			if 'last' in self.name:
				DisplayServer.clipboard_set(str(Globals.lastseed))
			else:
				DisplayServer.clipboard_set(str(Globals.seed))

			Globals.playsound('res://sounds/rainbow.wav', randf_range(0.9, 1.1))
			
			var copiedtext = self.duplicate()
			
			copiedtext.position.x += 100
			copiedtext.position.y -= 20
			copiedtext.text = 'Copied!'
			
			copiedtext.set_script(null) # or else duplicate forever lol
			copiedtext.mouse_default_cursor_shape = Control.CURSOR_ARROW # not clickable >:(

			get_parent().add_child(copiedtext)
			
			var ctween = create_tween()
			ctween.tween_property(copiedtext, 'position:x', copiedtext.position.x - 100, 0.66).set_trans(Tween.TRANS_CUBIC)
			
			await ctween.finished
			await get_tree().create_timer(0.7).timeout
			
			var ctween2 = create_tween()
			ctween2.tween_property(copiedtext, 'position:x', copiedtext.position.x + 100, 0.66).set_trans(Tween.TRANS_CUBIC)
			
			await ctween2.finished
			
			copiedtext.queue_free()
