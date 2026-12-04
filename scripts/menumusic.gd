extends Node2D

@export var defaultvolume := -4.5

var audiotween : Tween
@onready var music : AudioStreamPlayer = $music

# 0 - bass
# 1 - kick + ride
# 2 - snare
# 3 - hat
# 4 - chords

func _ready() -> void:
	music.volume_db = -100.0

	music.play()
	tapestop(0.03)
	
	await get_tree().create_timer(0.04).timeout
	
	restart(2.0)
	
	await get_tree().create_timer(1.0).timeout
	
	setTrackVolume(4, -80.0)
	music.volume_db = defaultvolume
	
	await get_tree().create_timer(3.0 + (28) + 0.04).timeout

	setTrackVolume(5, -80.0)

var cy = 1

func _process(_delta) -> void:
	if Input.is_action_just_pressed('mute'):
		togglemute()

func _on_bars_timeout() -> void: # 4 bars passed
	print('8 bars passed music')
	cy += 1
	
	print(cy)
	
	setTrackVolume(1, 0.0)
	setTrackVolume(2, 0.0)
	
	if cy % 3 == 0: # if cy divisible by 3
		setTrackVolume(0, 0.0) # bass
		setTrackVolume(4, 0.0) # hat
	elif cy  % 5 == 0:
		setTrackVolume(1, -80.0) # bass
		setTrackVolume(2, -80.0) # kick + ride
	elif cy % 2 == 0: # if cy is odd
		setTrackVolume(0, 0.0) # bass
		setTrackVolume(4, -80.0) # hat
	else:
		setTrackVolume(0, -80.0) # bass
		setTrackVolume(4, 0.0) # hat


func togglemute():
	if audiotween and audiotween.is_valid():
		audiotween.kill()
		
	music.pitch_scale = 1.0
	music.stream_paused = not music.stream_paused
	
func setTrackVolume(INDEX: int, VOLUME: float) -> void:
	var syncstream = music.stream as AudioStreamSynchronized
	if syncstream:
		syncstream.set_sync_stream_volume(INDEX, VOLUME)
		
func setall(VOLUME: float, dont := [], duration := 0.5) -> void:
	var syncstream = music.stream as AudioStreamSynchronized
	if syncstream:
		for i in range(syncstream.get_stream_count()):
			if i in dont:
				continue

			var tween = create_tween()
			tween.tween_method(
				func(value: float): syncstream.set_sync_stream_volume(i, value),
				syncstream.get_sync_stream_volume(i),
				VOLUME,
				duration
			).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			
func tapestop(duration: float = .75) -> void:
	if audiotween and audiotween.is_valid():
		audiotween.kill()
		
	audiotween = create_tween().set_parallel(true)
	
	audiotween.tween_property(music, "pitch_scale", 0.001, duration)\
		.set_trans(Tween.TRANS_QUAD)\
		.set_ease(Tween.EASE_IN)
		
	audiotween.tween_property(music, "volume_db", -80.0, duration * 3)\
		.set_trans(Tween.TRANS_QUAD)\
		.set_ease(Tween.EASE_IN)
	
	audiotween.chain().tween_callback(func(): music.stream_paused = true)

func restart(duration: float = 0.5) -> void:
	if audiotween and audiotween.is_valid():
		audiotween.kill()
		
	music.stream_paused = false
	audiotween = create_tween().set_parallel(true)
	audiotween.tween_property(music, "pitch_scale", 1.0, duration)\
		.set_trans(Tween.TRANS_QUAD)\
		.set_ease(Tween.EASE_OUT)
		
	audiotween.tween_property(music, "volume_db", defaultvolume, duration)\
		.set_trans(Tween.TRANS_QUAD)\
		.set_ease(Tween.EASE_OUT)

func _on_loop_timeout() -> void:
	if not music.stream_paused:
		$music.stop()
		$music.play()
		
		$"8bars".stop() 
		$"8bars".start()
