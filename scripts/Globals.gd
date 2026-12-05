extends Node2D

# CHANGEABLE VARIABLES 

var version := 1.0
var initclones := 7
var initcooldownspeed = 0.7
var initroundlength := 10.0
var taxincrement := 0.1
var quota := 3.0
var quotamultiply := 1.5
var initrainbowchance := 60

# Name: {cost, rarity}
# Lower weight makes it rarer
var upgradesinit := {
	# BORING ORIGINALS
	'Shorter shooting cooldown (-10%)': { 'cost': 2, 'weight': 35 },
	'Longer round length (+0.66s)': { 'cost': 3, 'weight': 32 },
	'+1 Target': { 'cost': 3, 'weight': 47 },

	# TIME BASED THINGS
	'Rush (-0.66s round)': { 'cost': -5, 'weight': 6 },
	
	'Overtime (+2.0s round, +10% cooldown)': { 'cost': 5, 'weight': 7.5 },
	
	'Trigger Finger (-25% cooldown, -2 Targets)': { 'cost': 5, 'weight': 8 }, 
	'Heavy (x2.5 Score, +25% cooldown)': { 'cost': 5, 'weight': 6 },
	
	# TARGETS
	'+2 Targets': { 'cost': 5, 'weight': 15 },
	'+3 Targets': { 'cost': 4, 'weight': 2 },
	'-1 Target': { 'cost': -4, 'weight': 9 },
	
	'Mitosis (Current Targets *= 1.5, +30% cooldown)': { 'cost': 5, 'weight': 2.5 },
	
	'Deliberate (+62% cooldown, +4 Targets)': { 'cost': 3, 'weight': 3 },
	
	'Overstock (+2 Targets, -1.2s round length)': { 'cost': 2, 'weight': 3.7 },
	'Traffic (+3 Targets, +20% shooting cooldown)': { 'cost': 4, 'weight': 5 }, 
	
	# MULTIPLIERS
	'x2 Score Per Target': { 'cost': 5, 'weight': 4.6},
	'x4 Score Per Target': { 'cost': 6, 'weight': 2.3},
	
	'+5 Score Per Target': { 'cost': 6, 'weight': 3},
	'+2 Score Per Target': { 'cost': 3, 'weight': 6},
	
	'777 (x7 Score if Targets == 7)': { 'cost': 4, 'weight': 4},
	
	# yay gambling
	'Coin Flip (x4 or ÷2 Score Per Target)': { 'cost': 4, 'weight': 6.4 },
	'Mega Flip (x8 or ÷2 Score Per Target)': { 'cost': 5, 'weight': 1.5 },
	'Lets Go Gambling! (+3 or -2 Targets)': { 'cost': 3, 'weight': 5 },

	# OP everyone going for these
	'Greed (+1x SPT for each $8 held)': { 'cost': 5, 'weight': 3.2 },
	'Big Spender (x1.12 SPT for every 2 upgrades)': { 'cost': 5, 'weight': 3.2 },
	'Snowball (x1.13 SPT for each round beaten)': { 'cost': 5, 'weight': 3.2 },
	
	'Increase Rainbow Chance by 3%': { 'cost': 4, 'weight': 4.65 },
	
	# rare fellas
	'Frenzy (x3 Score, -25% cooldown, -1.5s round length)': { 'cost': 4, 'weight': 1.5 },
	'Increase Rainbow Chance by 8%': { 'cost': 6, 'weight': 1 },
	
	# BUILD PAYOFFS
	'Overheat (x5 Score if cooldown <= 0.4s)': { 'cost': 4, 'weight': 6 },
	'Lonely (x5 Score if Targets <= 4)': { 'cost': 5, 'weight': 6 },
	'Swarm (+1x SPT for each target)': { 'cost': 4, 'weight': 6 },
	
	'Sniper (x4.5 Score if cooldown >= 1.3s)': { 'cost': 5, 'weight': 6 },
	'Long Game (x5 Score if round length >= 15.0s)': { 'cost': 4, 'weight': 6} ,
	'Speedrunner (x5 Score if round length <= 5.0s)' : { 'cost': 4, 'weight': 6 },

	'Hourglass (x7 Score, -50% round length)': { 'cost': 6, 'weight': 5},

	# FREE MONEY
	'Free Money! (+$15)': { 'cost': 0, 'weight': 3 },
	'Jackpot! (+$45)': { 'cost': 0, 'weight': 1 },
	
	'Interest (Gain 12.5% of held money each round)': { 'cost': 5, 'weight': 4 },
	'Cheapskate (Freeze shop tax)': { 'cost': 3, 'weight': 3.6 }
}

# END CHANGEABLE VARIABLES

var roundlength := 10.0
var targets := 15
var score := 0.0
var money := 0.0
var canshoot := false
var cooldownspeed := 0.5
var ownedUpgrades := []
var statsLabel : Label
var musicManager : Node2D
var tax := 1.0 # in percent
var upgrades := {}
var scorePerTarget := 1.0
var psicons := []
var round := 1
var baseSPT := 1.0
var ui : CanvasLayer
var seed := 1
var rng = RandomNumberGenerator.new()
var lastseed := 999999999999
var amUpgrades := 0
var lowkeyjustrestartedMONEY := true
var rchance := 130
var LEAVINGGAME := false
var readyformoney := false
var ballcolour := Color.WHITE

var onController := false #:
#	set(value):
#		if onController != value:
#			onController = value
#			ps4Icons()

func ps4Icons() -> void:
	print('switching controller mode')
	for i in psicons:
		i.visible = onController
	
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if onController: Input.mouse_mode = Input.MOUSE_MODE_HIDDEN

func updateStats():
	targets = initclones
	cooldownspeed = initcooldownspeed
	roundlength = initroundlength
	scorePerTarget = 1.0

	for up in ownedUpgrades: # addT ones
		if up.begins_with('addT'):
			targets += float(up.replace('addT', ''))

	for up in ownedUpgrades:
		if up == '+1 Target':
			targets += 1
		elif up == '-1 Target':
			targets -= 1
		elif up == '+2 Targets':
			targets += 2
		elif up == '+3 Targets':
			targets += 3
		
		elif up == '+5 Score Per Target':
			scorePerTarget += 5
		elif up == '+2 Score Per Target':
			scorePerTarget += 2
		
		elif up.begins_with('Greed'):
			scorePerTarget += 1 * floor(money / 8)
		
		elif up.begins_with('Traffic'):
			targets += 3
			cooldownspeed *= 1.2
			
		elif up == 'Shorter shooting cooldown (-10%)':
			cooldownspeed *= 0.9
			
		elif up.begins_with('Deliberate'):
			cooldownspeed *= 1.62
			targets += 4
			
		elif up == 'Longer round length (+0.66s)':
			roundlength += 0.66
		elif up == 'Rush (-0.66s round)':
			roundlength -= 0.66
			
		elif up.begins_with('Overtime'):
			roundlength += 2
			cooldownspeed *= 1.10
			
		elif up.begins_with('Trigger Finger'):
			cooldownspeed *= 0.8
			targets -= 2
			
		elif up.begins_with('Overstock'):
			targets += 2
			roundlength -= 1.2
			
		elif up.begins_with('Free Money! (+$') or up.begins_with('Jackpot! (+$'):
			money += up.to_int()
			
			playsound('res://sounds/coin.wav', rng.randf_range(0.95, 1.1), rng.randf_range(-0.5, 0.5))
			ownedUpgrades.erase(up)
		
	if targets < 0:
		targets = 0
	
	if roundlength < 0.5:
		roundlength = 0.5
	
	# OTHER ONES (Multiply)
	for up in ownedUpgrades:
		if up.begins_with('Frenzy'):
			scorePerTarget *= 3
			cooldownspeed *= 0.25
			roundlength -= 1.5
	
		elif up == 'Heavy (x2.5 Score, +25% cooldown)':
			scorePerTarget *= 2.5
			cooldownspeed *= 1.25
		
		elif up == 'x2 Score Per Target':
			scorePerTarget *= 2
		elif up == 'x4 Score Per Target':
			scorePerTarget *= 4
			
		elif up.begins_with('Big Spender'):
			scorePerTarget *= 1.12 * (len(ownedUpgrades) / 2)
	
		elif up.begins_with('Mitosis'):
			targets *= 1.5
			cooldownspeed *= 1.3
	
		elif up.begins_with('Snowball'):
			scorePerTarget *= pow(1.13, round - 1)
			
		elif up.begins_with('Hourglass'):
			scorePerTarget *= 7
			roundlength *= 0.5
			
		elif up == 'Increase Rainbow Chance by 3%':
			rchance *= 0.97 # 3%
			
		elif up == 'Increase Rainbow Chance by 8%':
			rchance *= 0.92
			
	# ONES DEPENDANT ON OTHER ONES
	for up in ownedUpgrades: 
		if up.begins_with('Swarm'):
			scorePerTarget += (1.0 * (targets + 1))
	
		elif up.begins_with('777 (x7 Score if Targets == 7)'):
			if targets == 7:
				scorePerTarget *= 7
	
		elif up == 'Overheat (x5 Score if cooldown <= 0.4s)':
			if cooldownspeed <= 0.4:
				scorePerTarget *= 5
				
		elif up.begins_with('Sniper'):
			if cooldownspeed >= 1.3:
				scorePerTarget *= 4.5
	
		elif up.begins_with('Long Game'):
			if roundlength >= 15.0:
				scorePerTarget *= 5
				
		elif up.begins_with('Speedrunner'):
			if roundlength <= 5.0:
				scorePerTarget *= 5
				
		elif up.begins_with('Lonely'):
			if targets <= 4:
				scorePerTarget *= 5
	
	for up in ownedUpgrades: # once off
		if up.begins_with("Coin Flip"):
			var mult := 4.0 if rng.randf() <= 0.5 else 0.5
			
			ownedUpgrades.append('mumu' + str(mult))
			
			if mult < 1: # under 1
				playsound('res://sounds/bad.wav', rng.randf_range(0.9, 1.1), rng.randf_range(3.0, 5.0))
			
			scorePerTarget *= mult
			
			ownedUpgrades.erase(up)
			
		elif up.begins_with('Mega Flip'):
			var mult := 8.0 if rng.randf() <= 0.5 else 0.5
			
			ownedUpgrades.append('mumu' + str(mult))
			
			if mult < 1: # under 1
				playsound('res://sounds/bad.wav', rng.randf_range(0.9, 1.1), rng.randf_range(3.0, 5.0))
			
			scorePerTarget *= mult
			
			ownedUpgrades.erase(up)
			 
		elif up.begins_with('Target Gamble (+3 or -2 Targets)'):
			var addT := 3 if rng.randf() < 0.5 else -2
			
			ownedUpgrades.append('addT' + str(addT))
			
			if addT < 0: # under 1
				playsound('res://sounds/bad.wav', rng.randf_range(0.9, 1.1), rng.randf_range(3.0, 5.0))
						
			ownedUpgrades.erase(up)
			
			targets += addT
			 
			
	for up in ownedUpgrades: # m ones
		if up.begins_with('mumu'):
			scorePerTarget *= float(up.replace('mumu', ''))

	
	cooldownspeed = snappedf(cooldownspeed, 0.01)
	money = snappedf(money, 0.01)
	targets = floor(targets)

	statsLabel.text = "Round length: {roundlength} secs\nTargets: {targets}\nShooting Cooldown: {cooldownspeed} secs\nScore Per Target: {spt}\nShop Tax: {t}% {tfrozen}\nUpgrades: {u}\nRainbow Chance: 1/{rc}\nPress 'E' to exit shop.".format({
		"roundlength": formatcommas(roundlength),
		"targets": formatcommas(targets+1),
		"cooldownspeed": cooldownspeed,
		'spt': formatcommas(scorePerTarget),
		't': str(snappedf((tax * 100.0) - 100.0, 0.01)),
		'tfrozen': (' (Frozen!)' if 'Cheapskate (Freeze shop tax)' in ownedUpgrades else ''),
		'u': amUpgrades,
		'rc': round(rchance)
	})

func entershop(): # called upon enter shop
	musicManager.shop()
	
	for up in ownedUpgrades:
		if up.to_lower().begins_with('interest'):
			print('interest: adding $', money * 0.125)
			money += snappedf((money * 0.125), 0.5)
			
			playsound('res://sounds/coin.wav', randf_range(0.9, 1.2), randf_range(-1.0, -0.25))

	updateStats()

	print(ownedUpgrades)

func calcTax():
	if not 'Cheapskate (Freeze shop tax)' in ownedUpgrades:
		tax += taxincrement
		upgrades = {}

		for upgradename in upgradesinit.keys():
			var basedata = upgradesinit[upgradename]
			upgrades[upgradename] = {
				'cost': snappedf(basedata['cost'] * tax, 0.1),
				'weight': basedata['weight']
			}

		updateStats()
		ui.updateLabels(true)
	else:
		print('not incrementing tax!!!')

func restartr():
	musicManager.restartround()

func formatcommas(number: float, decimals: int = 2) -> String:
	var snapped: float = snappedf(number, pow(10, -decimals))
	var formatted: String = ("%.*f" % [decimals, snapped])
	
	if decimals > 0:
		formatted = formatted.rstrip("0").rstrip(".")
		
	var parts: PackedStringArray = formatted.split(".")
	var whole_str: String = parts[0]
	var result: String = ""
	var count: int = 0
	
	for i in range(whole_str.length() - 1, -1, -1):
		if count > 0 and count % 3 == 0 and whole_str[i] != "-":
			result = "," + result
		result = whole_str[i] + result
		count += 1
	
	if parts.size() > 1:
		return result + "." + parts[1]
		
	return result
	
func playsound(path: String, pitch: float = 1.0, volume: float = 0.0):
	var parent = get_parent()
	if not parent:
		print('NO PARENT FOR SOUND !!')
		return

	var player = AudioStreamPlayer.new()
	var stream = load(path)
	
	if not stream:
		print('Could not load sound at ', path)
		return
		
	player.stream = stream
	player.pitch_scale = pitch
	player.volume_db = volume
	
	parent.add_child(player) # add child
	player.play()

	await player.finished
	player.queue_free() # delete

func recalcpsicons():
	psicons = get_tree().root.find_children("*ps4icon*", "", true, false)
	print(psicons)

func newgame() -> void:
	LEAVINGGAME = false
	rchance = initrainbowchance
	lowkeyjustrestartedMONEY = true
	
	rng.seed = seed
	print('STARTED NEW GAME ON ', seed)

	upgrades = upgradesinit

	quota = 3.0
	round = 1
	money = 0.0
	scorePerTarget = 0
	baseSPT = 0
	tax = 1.0

	ownedUpgrades.clear()

	await get_tree().process_frame # so can find child
	
	Globals.money = 0.0 # worth a shot tbh idk why it isnt resetting
	
	recalcpsicons()
			
	statsLabel = get_tree().current_scene.find_child("statsLabel", true, false)
	musicManager = get_tree().current_scene.find_child("musicmanager", true, false)

	ui = get_tree().current_scene.find_child("ui", true, false)
	ui.updateLabels()

	if statsLabel == null:
		statsLabel = ui.statsLabel # good because it is referenced inside ui

	statsLabel.visible = false
	updateStats()

	readyformoney = true
