extends Node2D

@onready var music : AudioStreamPlayer = $music

var audiotween : Tween

@export var defaultvolume := -4.5

var inshop := false

var shopCycle := 0
var shopRunning := false

@export var fourbars := 8.13 # 8.13s = 4 bars

@onready var looptimer : Timer = $loop

# 0 - bass
# 1 - chords
# 2 - kick+ride
# 3 - snare
# 4 - lead
# 5 - arp
# 6 - hat

func _ready() -> void:
	music.volume_db = -100.0

	music.play()
	tapestop(0.01)
	
	await get_tree().create_timer(3.63).timeout
	
	music.volume_db = defaultvolume
	if not Globals.LEAVINGGAME:
		restart(1.33)
		
	$loop.start() # timer
	
	if randf() <= 0.5:
		setTrackVolume(4, 0.0)
	else:
		setTrackVolume(4, -80.0)
	
	await get_tree().create_timer(fourbars*2).timeout
	setTrackVolume(4, -80.0) # lead

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed('mute'):
		togglemute()

func shop():
	if shopRunning:
		return

	shopRunning = true
	inshop = true
	
	if shopCycle % 2 != 0:
		# odd
		setall(-80.0, [1, 5])
	else:
		# even
		setall(-80.0, [1, 5])

	var sc2 = shopCycle
	shopCycle += 1

	while inshop:
		var patterns = [
			[1, 2, 5],
			[1, 2, 4],
			[1, 5],
			[0, 2, 3, 4]
		]

		var active = patterns[sc2 % patterns.size()]
		sc2 += 1

		var position = fmod(music.get_playback_position(), fourbars)
		var waittime = fourbars - position

		if waittime < 0.05:
			waittime = fourbars

		await get_tree().create_timer(waittime).timeout

		if not inshop:
			break

		setall(-80.0, active)

		for track in active:
			setTrackVolume(track, 0.0)

		await get_tree().create_timer(fourbars).timeout

	shopRunning = false
	
func restartround():
	if shopCycle == 0:
		return
		
	inshop = false
	setall(0.0, [4, 5])
	setTrackVolume(5, -80.0)
	setTrackVolume(6, 0.0) # hats
	
	print('Shop Cycle: ', str(shopCycle))
		
	if shopCycle % 2 != 0:
		# shopCycle is odd
		var syncstream := music.stream as AudioStreamSynchronized
		if not syncstream and syncstream.get_sync_stream_volume(4) > -75.0: # if melody not playing
			if randf() <= 0.2:
				setTrackVolume(4, -80.0) # start silent
		
				var herecomesmelody := create_tween()
				herecomesmelody.tween_method(func(vol: float): setTrackVolume(4, vol), -80.0, 0.0, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT) # i love tweens they are the goatttt
				
		if randf() <= 0.5:
			setTrackVolume(6, -80.0) # hats
	else:
		# shopCycle is even
		if randf() <= 0.66: # bit of chance not to play so not boooring
			var syncstream := music.stream as AudioStreamSynchronized
			if not syncstream and syncstream.get_sync_stream_volume(4) > -75.0: # if melody not playing
				setTrackVolume(4, -80.0) # melody

	if shopCycle % 3 == 0:
		# divisible by 3
		setTrackVolume(5, 0.0) # arp
		
	if shopCycle % 4 == 0:
		setTrackVolume(0, -80.0) # bass

	await get_tree().create_timer(fourbars).timeout


# boring helper functions

func togglemute():
	if audiotween and audiotween.is_valid():
		audiotween.kill()
		
	music.pitch_scale = 1.0
	music.stream_paused = not music.stream_paused
	
func setTrackVolume(INDEX: int, VOLUME: float) -> void:
	var syncstream = music.stream as AudioStreamSynchronized
	if syncstream:
		syncstream.set_sync_stream_volume(INDEX, VOLUME)
		
func setall(VOLUME: float, dont := [], duration := 0.75) -> void:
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
	audiotween.tween_property(music, "pitch_scale", 1.0, duration)#\
		#.set_trans(Tween.TRANS_QUAD)\
		#.set_ease(Tween.EASE_OUT)
		
	audiotween.tween_property(music, "volume_db", defaultvolume, duration)#\
		#.set_trans(Tween.TRANS_QUAD)\
		#.set_ease(Tween.EASE_OUT)

func _on_loop_timeout() -> void:
	if not music.stream_paused:
		$music.stop()
		$music.play()
