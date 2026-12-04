extends CanvasLayer

@export var bginthisscene : CanvasLayer
@export var playmenu : CanvasLayer
@export var creditpanel : Panel
@export var credittext : Label
@export var lastseed : Label
@export var music : Node2D

var credittween: Tween

var beginning := false

func _ready() -> void:
	credittext.text = 'v' + str(Globals.version) + ' | Hover here for credits...'
		
	for child in get_parent().get_children():
		var targets = child.get_children() if child is not CanvasItem else [child]
		for c in targets:
			if c is CanvasItem and 'playmenu' not in c.name:
				c.modulate = Color('ffffff00')
				var tween = create_tween()
				tween.tween_property(c, "modulate", Color('ffffff'), 1.55)

	
	$play.focus_mode = Control.FOCUS_ALL
	$exit.focus_mode = Control.FOCUS_ALL
	
	$play.focus_neighbor_bottom = $exit.get_path()
	$exit.focus_neighbor_top = $play.get_path()
	
	$play.focus_neighbor_top = $play.get_path()
	$exit.focus_neighbor_bottom = $exit.get_path()
	
	for btn in [$play, $exit]:
		btn.get_node("ps4iconX").hide()
		btn.focus_entered.connect(_update_icons)
		btn.focus_exited.connect(_update_icons)
	
	$play.grab_focus()
	
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	await get_tree().create_timer(1.6).timeout
	
	creditpanel.modulate = Color('ffffff00')
	creditpanel.visible = true

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("x"):
		var focused = get_viewport().gui_get_focus_owner()
		if focused is BaseButton:
			focused.pressed.emit()
			get_viewport().set_input_as_handled()

	# switch to mouse mode
	if event is InputEventMouseMotion and not event.relative.is_zero_approx():
		if Globals.onController:
			Globals.onController = false
			_update_icons()
	
	# switch back to controller
	elif event is InputEventJoypadButton or (event is InputEventJoypadMotion and abs(event.axis_value) > 0.2):
		if not Globals.onController:
			Globals.onController = true
			_update_icons()

func _update_icons() -> void:
	var focused = get_viewport().gui_get_focus_owner()
	#for btn in [$play, $exit]:
	#	btn.get_node("ps4iconX").visible = (Globals.onController and btn == focused)

func fadeouteverything(node: Node, reallyeverything=false, time=0.5) -> void:
	if 'bg' in node.name:
		return
	
	if not reallyeverything:
		if 'title' in node.name or 'credit' in node.name:
			print('skipping ' + node.name)
			return
	
	if node is CanvasItem:
		var t = create_tween()
		t.tween_property(node, "self_modulate", Color("ffffff00"), time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	
	for child in node.get_children():
		fadeouteverything(child, reallyeverything, time)

func begin():
	var mainSCENE = load("res://scenes/main.tscn")
	var mainINSTANCE = mainSCENE.instantiate()

	# cool bg no jump
	var bg = mainINSTANCE.get_node("bg")
	bg.initcol2 = Color.from_hsv(bginthisscene.hue, 0.87, 0.4, 0.5)

	Globals.lastseed = Globals.seed
	
	# swap
	var tree = get_tree()
	var curscene = tree.current_scene
	tree.root.add_child(mainINSTANCE)
	tree.current_scene = mainINSTANCE
	curscene.queue_free()

func _on_button_pressed() -> void: # play
	print('clicked')
	fadeouteverything(get_tree().current_scene)
	await get_tree().create_timer(0.7).timeout
	
	self.visible = false
	playmenu.visible = true
	
	playmenu.get_node('medium').grab_focus()
	
	for m in playmenu.get_children():
		m.modulate = Color('ffffff00')
		var mt = create_tween()
		
		if 'ball' in m.name.to_lower():
			m.upd() 
			m.modulate = Color.WHITE 
			for aa in m.get_children():
				aa.self_modulate = Color.WHITE
				aa.modulate = Color('ffffff00')
				create_tween().tween_property(aa, 'modulate', Color('ffffff43'), 0.5)
				
		elif m.name != 'lastseed':
			m.self_modulate = Color.WHITE
			mt.tween_property(m, 'modulate', Color('ffffff'), 0.5)
		else:
			m.self_modulate = Color.WHITE
			mt.tween_property(m, 'modulate', Color('ffffff98'), 0.5)


	await get_tree().create_timer(0.5).timeout
	
	print('done loading playmenu')

func _on_exit_pressed() -> void:
	get_tree().quit()

func credshow() -> void:
	if credittween:
		credittween.kill()
	credittween = create_tween()
	credittween.tween_property(creditpanel, 'modulate', Color('ffffff'), 0.5)

func credhide() -> void:
	if credittween:
		credittween.kill()
	credittween = create_tween()
	credittween.tween_property(creditpanel, 'modulate', Color('ffffff00'), 0.5)

func _on_begin_pressed() -> void:
	if not beginning:
		beginning = true
		Globals.playsound('res://sounds/shoot.wav', randf_range(1.95, 2.0))
		Globals.playsound('res://sounds/upgrade.wav', 1.24, -3.0)
		
		fadeouteverything(get_tree().current_scene, true)
		music.tapestop()
		
		await get_tree().create_timer(0.8).timeout

		begin()
	else:
		print('you sneaky bugger, you cant start again!!!!')
	
