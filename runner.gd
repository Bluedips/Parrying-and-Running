extends Node2D

const PLAYER_X := 105.0
const STRIKE_X := 118.0
const GROUND_Y := 215.0
const JUMP_SPEED := 285.0
const GRAVITY := 760.0
const SLIDE_TIME := 0.62
enum Threat { ENEMY, CRATE, OVERHANG }
const CRUISE := 112.0
const MAX_SPEED := 180.0
const START_GAP := 92.0
const MAX_SMOKE_GAP := 132.0
const PARRY_GAP_BONUS := 28.0
const SMOKE_BASE_SPEED := 113.0
const SMOKE_SPEED_RAMP := 0.055
const SMOKE_MAX_SPEED_BONUS := 12.0
const PARRY_TIME := 0.35
const PARRY_CUE_BURST_TIME := 0.18
const ATTACK_MARK_TIME := 1.45
const JUMP_CUE_TIME := 0.30
const PARRY_IMPACT_TIME := 0.27
const COMBO_BEAT := 1.0
const POST_COMBO_GAP := 1.5
const STANDARD_ENEMY_GAP := 1.0
const POST_DODGE_GAP := 0.40
const ENEMY_BODY_GAP := 40.0
const LAUNCH_TIME := 0.58
const STAR_TIME := 0.36
const SAVE_PATH := "user://runner.cfg"
const SKY_CYCLE_DISTANCE := 240.0
const LANDSCAPE_DISTANCE := 95.0
const LANDSCAPE_TILE := 76.0
const BOSS_INTERVAL := 1000.0
const BOSS_HP := 3
const BOSS_X := 437.0
const BOSS_REFLECT_TIME := 0.46
const BOSS_ATTACK_PAUSE := 0.62
const BOSS_MISS_LIMIT := 3
const BOSS_SMOKE_STEP_SPEED := 220.0
const BOSS_CLEAR_TIME := 0.44
const BOSS_CLEAR_SMOKE_GAP := 105.0
enum BossAttack { NONE, ORB, QUAKE }

const HERO := [
	"........c.c.c.....", "........cyyyc.....", ".......occgco.....",
	"......offfffo.....", ".....offfsssso....", ".....offsseeso....",
	"....offfsssnso....", "...offffosssso....", "...offfooppoo.....",
	"..offfookppako....", "..ofoooppkkapoo...", "...oo..opcykoao...",
	"......oippkko.....", ".....oiipppkko....", "....oiiipppkkko...",
	"...oiiippakkko....", "...ooaappaooo.....", ".....ol..lo.......",
	"....ol...olo......", "...oco....oco.....",
]
const RAIDER := [
	"......oooooo......", ".....orrrhhoo.....", "....orrrhhhho.....",
	"....orrrohyyo.....", "....orrrohhyo.....", ".....ooohooo......",
	"..hh..orrrro......", "hhoo.oohrrroo.....", "..hhoorrhohhho....",
	"....orrrhooooo....", "....ohrrho........", ".....orrrho.......",
	".....oooooo.......", "....orrorro.......", "....oh...oho......",
	"...oho...orho.....", "..oqo.....ooo.....",
]
const SLIDING_HERO := [
	"..............c.c.c..", "..............cyyyc..", ".............occco...",
	"..........oooffffso..", "....ooffofffffseso...", "..ooffffoffofossso...",
	"ooooiikpppkoakoo.....", "..oiipppppkkoo.......", "...oooccoooo.........",
]
const PALETTE := {
	"o": Color("#23172c"), "s": Color("#ffdbbc"), "a": Color("#fffdf6"),
	"r": Color("#b45265"), "y": Color("#ffd17c"), "q": Color("#23445f"),
	"h": Color("#713d56"), "c": Color("#ffc75b"), "g": Color("#81e5e9"),
	"f": Color("#edb854"), "e": Color("#2879d4"), "n": Color("#e79a92"),
	"p": Color("#f5f6ff"), "k": Color("#bdc7de"), "i": Color("#8795b7"),
	"l": Color("#f4b9b5"),
}

enum Phase { READY, RUNNING, CAUGHT }
enum Encounter { REST, DODGE, SINGLE, DOUBLE, TRIPLE }

var phase := Phase.READY
var threats: Array[Dictionary] = []
var next_enemy_delay := 0.0
var launched_enemies: Array[Dictionary] = []
var player_y := GROUND_Y
var vertical_speed := 0.0
var slide_left := 0.0
var speed := CRUISE
var distance := 0.0
var scroll := 0.0
var smoke_gap := START_GAP
var clock := 0.0
var spawn_in := 0.0
var encounter_bag: Array[int] = []
var boss_at := BOSS_INTERVAL
var boss_hp := 0
var boss_misses := 0
var boss_attack_in := 0.0
var boss_attack_count := 0
var boss_reflect_left := 0.0
var boss_hit_left := 0.0
var boss_clear_left := 0.0
var parry_left := 0.0
var parry_target: Dictionary = {}
var flash_left := 0.0
var parry_impact_at := Vector2.ZERO
var feedback_left := 0.0
var feedback := ""
var feedback_color := Color.WHITE
var best := 0
var parries := 0
var cue_audio := AudioStreamPlayer.new()
var impact_audio := AudioStreamPlayer.new()
var music_audio := AudioStreamPlayer.new()
var standing_hero := HERO.slice(0, HERO.size() - 3) + [
	".....ol..ol.......", ".....ol..ol.......", ".....occ.occ......",
]


func _ready() -> void:
	music_audio.stream = _make_background_music()
	music_audio.volume_db = -19.0
	add_child(music_audio)
	cue_audio.stream = _make_combat_sound(false)
	cue_audio.volume_db = -9.0
	add_child(cue_audio)
	impact_audio.stream = _make_combat_sound(true)
	impact_audio.volume_db = -6.0
	add_child(impact_audio)
	var save := ConfigFile.new()
	if save.load(SAVE_PATH) == OK:
		best = int(save.get_value("records", "distance", 0))


func _make_background_music() -> AudioStreamWAV:
	const SAMPLE_RATE := 22050
	const STEP_FRAMES := 5512
	const MELODY := [
		69, 72, 76, 74, 0, 72, 71, 67, 69, 0, 72, 77, 76, 72, 69, 0,
		65, 69, 74, 72, 69, 0, 67, 70, 71, 74, 0, 77, 74, 71, 67, 0,
		72, 76, 81, 0, 79, 76, 74, 72, 69, 72, 0, 76, 74, 72, 69, 0,
		67, 71, 76, 74, 0, 71, 68, 71, 72, 76, 74, 71, 69, 0, 64, 0,
	]
	const CHORDS := [
		[45, 57, 60, 64], [41, 57, 60, 65], [38, 53, 57, 62], [43, 55, 59, 62],
		[48, 55, 60, 64], [41, 53, 57, 60], [40, 56, 59, 64], [45, 57, 60, 64],
	]
	const ARPEGGIO := [1, 2, 3, 2, 1, 3, 2, 3]
	var samples := PackedByteArray()
	var frame_count := STEP_FRAMES * MELODY.size()
	samples.resize(frame_count * 2)
	for step in range(MELODY.size()):
		var beat := step % 8
		var chord: Array = CHORDS[floori(step / 8.0)]
		var melody_hz := 440.0 * pow(2.0, (MELODY[step] - 69) / 12.0)
		var chord_hz := 440.0 * pow(2.0, (chord[ARPEGGIO[beat]] - 69) / 12.0)
		var bass_hz := 440.0 * pow(2.0, (chord[0] - 69) / 12.0)
		for frame in range(STEP_FRAMES):
			var time := float(frame) / SAMPLE_RATE
			var envelope := smoothstep(0.0, 0.012, time) * (1.0 - smoothstep(0.16, 0.249, time))
			var melody := 0.0
			if MELODY[step] != 0:
				var angle := TAU * melody_hz * time
				melody = (sin(angle) + sin(angle * 3.0) * 0.16) * 0.31 * exp(-7.0 * time)
			var backing := sin(TAU * chord_hz * time) * 0.24 * exp(-12.0 * time)
			var bass := sin(TAU * bass_hz * time) * (0.36 if beat % 4 == 0 else 0.11)
			samples.encode_s16((step * STEP_FRAMES + frame) * 2,
				roundi((melody + backing + bass) * envelope * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.data = samples
	stream.loop_end = frame_count
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	return stream


func _make_combat_sound(impact: bool) -> AudioStreamWAV:
	const SAMPLE_RATE := 24000
	var duration := 0.34 if impact else 0.17
	var attack_time := 0.0012 if impact else 0.003
	var frames := roundi(duration * SAMPLE_RATE)
	var samples := PackedByteArray()
	samples.resize(frames * 2)
	var noise := RandomNumberGenerator.new()
	noise.seed = 42
	for frame in range(frames):
		var time := float(frame) / SAMPLE_RATE
		var envelope := minf(time / attack_time, 1.0) * (1.0 - smoothstep(duration * 0.7, duration, time))
		var signal_value: float
		if impact:
			var thump := sin(TAU * (94.0 * time + 2.5 * (1.0 - exp(-31.0 * time)))) * exp(-23.0 * time)
			var body := sin(TAU * 218.0 * time) * exp(-38.0 * time)
			var ring := sin(TAU * 2260.0 * time) * exp(-17.0 * time)
			var overtones := sin(TAU * 3890.0 * time) * exp(-25.0 * time) + sin(TAU * 5880.0 * time) * exp(-52.0 * time)
			var crack := noise.randf_range(-1.0, 1.0) * exp(-165.0 * time)
			signal_value = thump * 0.64 + body * 0.27 + ring * 0.30 + overtones * 0.08 + crack * 0.28
			signal_value = tanh(signal_value * 1.25)
		else:
			var bell := sin(TAU * 1710.0 * time)
			var overtone := sin(TAU * 3421.0 * time) * exp(-21.0 * time)
			signal_value = (bell * 0.65 + overtone * 0.24) * exp(-16.0 * time)
		samples.encode_s16(frame * 2, roundi(clampf(signal_value * envelope, -1.0, 1.0) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.data = samples
	return stream


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	match key.keycode:
		KEY_ENTER:
			if phase != Phase.RUNNING:
				_start()
		KEY_UP:
			if phase == Phase.RUNNING and player_y == GROUND_Y and slide_left <= 0.0:
				vertical_speed = -JUMP_SPEED
		KEY_DOWN:
			if phase == Phase.RUNNING and player_y == GROUND_Y and vertical_speed == 0.0 and slide_left <= 0.0:
				slide_left = SLIDE_TIME
		KEY_SPACE:
			if phase == Phase.RUNNING:
				_try_parry()


func _try_parry() -> void:
	for threat in threats:
		if threat.kind != Threat.ENEMY or threat.get("passed", false):
			continue
		if threat.get("red", false):
			return
		if threat.get("parry_attempted", false):
			parry_left = 0.0
			parry_target = {}
			_signal_action("MISTIMED!", Color("#ffac8b"))
			return
		threat.parry_attempted = true
		var arrival := _enemy_arrival(threat)
		if arrival > 0.0 and arrival <= PARRY_TIME:
			parry_target = threat
			parry_left = PARRY_TIME
		else:
			_signal_action("TOO EARLY!", Color("#ffac8b"))
		return


func _start() -> void:
	phase = Phase.RUNNING
	music_audio.play()
	cue_audio.stop()
	impact_audio.stop()
	threats.clear()
	next_enemy_delay = 0.0
	launched_enemies.clear()
	player_y = GROUND_Y
	vertical_speed = 0.0
	slide_left = 0.0
	speed = CRUISE
	distance = 0.0
	scroll = 0.0
	smoke_gap = START_GAP
	spawn_in = 0.25
	encounter_bag.clear()
	boss_at = BOSS_INTERVAL
	boss_hp = 0
	boss_misses = 0
	boss_attack_in = 0.0
	boss_attack_count = 0
	boss_reflect_left = 0.0
	boss_hit_left = 0.0
	boss_clear_left = 0.0
	parry_left = 0.0
	parry_target = {}
	flash_left = 0.0
	feedback_left = 0.0
	parries = 0


func _physics_process(delta: float) -> void:
	clock += delta
	for index in range(launched_enemies.size() - 1, -1, -1):
		launched_enemies[index].age += delta
		if launched_enemies[index].age >= LAUNCH_TIME + STAR_TIME:
			launched_enemies.remove_at(index)
	if phase == Phase.RUNNING:
		_advance(delta)
	queue_redraw()


func _advance(delta: float) -> void:
	var previous_y := player_y
	var previous_velocity := vertical_speed
	if player_y < GROUND_Y or vertical_speed < 0.0:
		player_y = minf(GROUND_Y, player_y + vertical_speed * delta + 0.5 * GRAVITY * delta * delta)
		vertical_speed = vertical_speed + GRAVITY * delta if player_y < GROUND_Y else 0.0
	slide_left = maxf(0.0, slide_left - delta)
	flash_left = maxf(0.0, flash_left - delta)
	feedback_left = maxf(0.0, feedback_left - delta)
	speed = move_toward(speed, CRUISE, (22.0 if speed > CRUISE else 30.0) * delta)
	if boss_clear_left > 0.0:
		smoke_gap = minf(maxf(smoke_gap, BOSS_CLEAR_SMOKE_GAP), smoke_gap + BOSS_SMOKE_STEP_SPEED * delta)
	elif boss_hp == 0:
		scroll = minf(boss_at * 10.0, scroll + speed * delta)
		distance = scroll / 10.0
		# The smoke gradually gains on cruising speed. Parries buy breathing room.
		var smoke_speed := SMOKE_BASE_SPEED + minf(distance * SMOKE_SPEED_RAMP, SMOKE_MAX_SPEED_BONUS)
		smoke_gap = minf(MAX_SMOKE_GAP, smoke_gap + (speed - smoke_speed) * delta)
	else:
		var target_gap := MAX_SMOKE_GAP * (1.0 - float(boss_misses) / BOSS_MISS_LIMIT)
		smoke_gap = move_toward(smoke_gap, target_gap, BOSS_SMOKE_STEP_SPEED * delta)

	_advance_encounter(delta)

	var leading_enemy_x := -INF
	var expired: Array[Dictionary] = []
	var approach := speed + 58.0
	for threat in threats:
		var previous_x: float = threat.x
		var enemy: bool = threat.kind == Threat.ENEMY
		var relative_speed := approach if enemy else approach - 58.0
		if enemy and not threat.get("red", false) and not threat.has("approach_speed"):
			if previous_x - STRIKE_X <= relative_speed * (ATTACK_MARK_TIME + delta):
				threat.approach_speed = relative_speed
		relative_speed = float(threat.get("approach_speed", relative_speed))
		var follow_up: bool = threat.has("next_hit")
		var impact_time := INF
		if follow_up:
			impact_time = float(threat.next_hit)
			threat.next_hit = impact_time - delta
		else:
			threat.x -= relative_speed * delta
			if enemy:
				threat.x = maxf(float(threat.x), leading_enemy_x + ENEMY_BODY_GAP)
				if not threat.get("passed", false):
					var hold_distance := maxf(0.0, next_enemy_delay - delta) * relative_speed
					var pacing_limit := STRIKE_X + hold_distance
					threat.x = maxf(float(threat.x), minf(previous_x, pacing_limit))
					if threat.x <= STRIKE_X:
						impact_time = maxf((previous_x - STRIKE_X) / relative_speed, next_enemy_delay)
		if impact_time <= delta:
			var impact_y := previous_y + previous_velocity * impact_time + 0.5 * GRAVITY * impact_time * impact_time
			var red: bool = threat.get("red", false)
			if impact_y > GROUND_Y - 28.0:
				if not red and is_same(parry_target, threat) and parry_left + 0.000001 >= impact_time:
					parries += 1
					speed = minf(MAX_SPEED, speed + 48.0)
					if boss_hp == 0:
						smoke_gap = minf(MAX_SMOKE_GAP, smoke_gap + PARRY_GAP_BONUS)
					parry_left = 0.0
					parry_target = {}
					flash_left = PARRY_IMPACT_TIME
					parry_impact_at = Vector2(STRIKE_X + 5.0, impact_y - (9.0 if slide_left > 0.0 else 20.0)).round()
					var remaining_hits := int(threat.get("hits_left", 1)) - 1
					var reflects_orb: bool = threat.get("boss_attack", BossAttack.NONE) == BossAttack.ORB
					impact_audio.pitch_scale = 1.0 if remaining_hits == 0 and not reflects_orb else 0.84
					impact_audio.play()
					if remaining_hits > 0:
						threat.hits_left = remaining_hits
						threat.next_hit = COMBO_BEAT - (delta - impact_time)
						threat.x = STRIKE_X
						threat.erase("cue_shown")
						threat.erase("parry_attempted")
						leading_enemy_x = STRIKE_X
						_signal_action("PARRY!", Color("#90fae1"))
						continue
					if reflects_orb:
						boss_reflect_left = BOSS_REFLECT_TIME
						_signal_action("REFLECT!", Color("#90fae1"))
					else:
						launched_enemies.append({"age": 0.0, "y": impact_y})
						_signal_action("PARRY!", Color("#90fae1"))
				else:
					if boss_hp > 0:
						boss_misses = mini(BOSS_MISS_LIMIT, boss_misses + 1)
						_signal_action("HIT!", Color("#ffac8b"))
					else:
						_stumble(true)
				if threat.get("total_hits", 1) > 1:
					next_enemy_delay = impact_time + POST_COMBO_GAP
				expired.append(threat)
				continue
			if red:
				_signal_action("DODGED!", Color("#ffbfd2"))
			if threat.get("boss_attack", BossAttack.NONE) != BossAttack.NONE:
				expired.append(threat)
				continue
			if red:
				# Use the actual jump trajectory, including jumps made before the cue.
				var landing_time := (-previous_velocity + sqrt(previous_velocity * previous_velocity
					+ 2.0 * GRAVITY * (GROUND_Y - previous_y))) / GRAVITY
				next_enemy_delay = maxf(next_enemy_delay, landing_time + POST_DODGE_GAP)
			if threat.get("total_hits", 1) > 1:
				next_enemy_delay = impact_time + POST_COMBO_GAP
			threat.erase("next_hit")
			threat.passed = true
		elif not enemy and threat.x < PLAYER_X + 20.0 and previous_x > PLAYER_X - 20.0:
			var crate: bool = threat.kind == Threat.CRATE
			var bottom := GROUND_Y if crate else GROUND_Y - 16.0
			var top := GROUND_Y - (18.0 if crate else 44.0)
			var height := 12.0 if slide_left > 0.0 else 32.0
			if player_y > top and player_y - height < bottom:
				_stumble(false)
				expired.append(threat)
				continue
		if threat.x < -32.0:
			expired.append(threat)
		elif enemy:
			leading_enemy_x = float(threat.x)

	for threat in expired:
		threats.erase(threat)
		if threat.get("boss_attack", BossAttack.NONE) != BossAttack.NONE:
			boss_attack_in = BOSS_ATTACK_PAUSE
	next_enemy_delay = maxf(0.0, next_enemy_delay - delta)
	_update_attack_cue(delta)

	parry_left = maxf(0.0, parry_left - delta)
	if parry_left <= 0.0:
		parry_target = {}
	if smoke_gap <= 0.0 and (boss_hp == 0 or boss_misses >= BOSS_MISS_LIMIT):
		phase = Phase.CAUGHT
		music_audio.stop()
		if int(distance) > best:
			best = int(distance)
			var save := ConfigFile.new()
			save.set_value("records", "distance", best)
			save.save(SAVE_PATH)


func _advance_encounter(delta: float) -> void:
	boss_hit_left = maxf(0.0, boss_hit_left - delta)
	if boss_clear_left > 0.0:
		boss_clear_left = maxf(0.0, boss_clear_left - delta)
		return
	if boss_hp > 0:
		if boss_reflect_left > 0.0:
			boss_reflect_left = maxf(0.0, boss_reflect_left - delta)
			if boss_reflect_left == 0.0:
				boss_hp -= 1
				boss_hit_left = 0.22
				if boss_hp == 0:
					spawn_in = 1.0
					boss_clear_left = BOSS_CLEAR_TIME
					_signal_action("BOSS DEFEATED!", Color("#ffe16d"))
			return
		if threats.is_empty():
			boss_attack_in -= delta
			if boss_attack_in <= 0.0:
				var quake := boss_attack_count % 2 == 1
				var kind := BossAttack.QUAKE if quake else BossAttack.ORB
				threats.append({"x": BOSS_X - 26.0, "kind": Threat.ENEMY, "boss_attack": kind,
					"red": quake, "approach_speed": 205.0 if quake else 190.0})
				boss_attack_count += 1
		return
	if distance >= boss_at:
		# Finish enemies already on screen before the boss takes over.
		for index in range(threats.size() - 1, -1, -1):
			if threats[index].get("passed", false) or float(threats[index].x) > 480.0:
				threats.remove_at(index)
		if threats.is_empty():
			boss_at += BOSS_INTERVAL
			boss_hp = BOSS_HP
			boss_misses = 0
			boss_attack_count = 0
			boss_attack_in = 0.75
		return
	spawn_in -= delta
	if spawn_in <= 0.0:
		_spawn_wave()
		spawn_in = maxf(1.10, 1.95 - distance * 0.003)


func _spawn_wave() -> void:
	if encounter_bag.is_empty():
		encounter_bag.assign([
			Encounter.REST, Encounter.REST, Encounter.DODGE, Encounter.DODGE,
			Encounter.SINGLE, Encounter.SINGLE, Encounter.DOUBLE, Encounter.TRIPLE,
		])
		encounter_bag.shuffle()
	var encounter: int = encounter_bag.pop_back()
	if encounter == Encounter.REST:
		return
	var spawn_x := 507.0
	var approach := speed + 58.0
	var earliest_arrival := next_enemy_delay
	for threat in threats:
		spawn_x = maxf(spawn_x, float(threat.x) + ENEMY_BODY_GAP)
		if threat.get("passed", false):
			continue
		var threat_speed := float(threat.get("approach_speed", approach))
		var remaining := float(threat.get("next_hit", (float(threat.x) - STRIKE_X) / threat_speed))
		var hits := int(threat.get("hits_left", 1))
		var gap := POST_COMBO_GAP if threat.get("total_hits", 1) > 1 else STANDARD_ENEMY_GAP
		if threat.get("red", false):
			gap = 2.0 * JUMP_SPEED / GRAVITY - JUMP_CUE_TIME + POST_DODGE_GAP
		earliest_arrival = maxf(earliest_arrival, remaining) + (hits - 1) * COMBO_BEAT + gap
	spawn_x = maxf(spawn_x, STRIKE_X + earliest_arrival * approach)
	var red := encounter == Encounter.DODGE
	var hits := 1
	if encounter == Encounter.DOUBLE:
		hits = 2
	elif encounter == Encounter.TRIPLE:
		hits = 3
	threats.append({"x": spawn_x, "kind": Threat.ENEMY, "red": red, "hits_left": hits, "total_hits": hits})


func _stumble(enemy: bool) -> void:
	speed = maxf(43.0, speed - (67.0 if enemy else 58.0))
	smoke_gap -= 15.0
	_signal_action("HIT!" if enemy else "STUMBLE!", Color("#ffac8b"))


func _signal_action(message: String, color: Color) -> void:
	feedback = message
	feedback_color = color
	feedback_left = 0.66


func _draw() -> void:
	_draw_world()
	_draw_launched_enemies()
	if boss_hp > 0:
		_draw_boss()
	var next_attack := true
	for threat in threats:
		var active: bool = next_attack and threat.kind == Threat.ENEMY and not threat.get("passed", false)
		_draw_threat(threat, active)
		if active:
			next_attack = false
	_draw_smoke()
	var feet := Vector2(PLAYER_X, roundf(player_y))
	draw_rect(Rect2(PLAYER_X - 13, GROUND_Y + 2, 26, 3), Color("#1c2232"))
	var sliding := slide_left > 0.0
	var running := boss_hp == 0 and boss_clear_left <= 0.0
	var hero_pose := HERO if running else standing_hero
	_sprite(SLIDING_HERO if sliding else hero_pose, feet, false,
		running and player_y == GROUND_Y and not sliding)
	if sliding:
		feet.y += 13.0
	if parry_left > 0.0 or flash_left > 0.0:
		var spark := Color("#bbfff1") if flash_left > 0.0 else Color("#62d9cc")
		draw_polyline(PackedVector2Array([
			feet + Vector2(12, -26), feet + Vector2(21, -20),
			feet + Vector2(24, -12), feet + Vector2(19, -4),
		]), spark, 3.0)
	if flash_left > 0.0:
		_draw_parry_impact()
	if feedback_left > 0.0 and phase == Phase.RUNNING:
		_label(feedback, Vector2(PLAYER_X + 27, player_y - 31), 12, feedback_color)
	_draw_hud()
	if phase != Phase.RUNNING:
		_draw_menu()


func _draw_world() -> void:
	var phase_in_cycle := fposmod(distance / SKY_CYCLE_DISTANCE + 0.08, 1.0)
	var sun_height := sin(phase_in_cycle * TAU)
	var daylight := smoothstep(-0.27, 0.56, sun_height)
	var twilight := 1.0 - smoothstep(0.0, 0.65, absf(sun_height))
	var sky_top := Color("#14192f").lerp(Color("#487da2"), daylight)
	var horizon := Color("#373550").lerp(Color("#a0cfca"), daylight).lerp(Color("#bc7182"), twilight * 0.72)
	for band in range(11):
		draw_rect(Rect2(0, band * 20, 480, 20), sky_top.lerp(horizon, band / 10.0))
	_draw_sky_details(phase_in_cycle, daylight)
	_draw_landscape(daylight)
	var earth := Color("#363348").lerp(Color("#655358"), daylight)
	draw_rect(Rect2(0, GROUND_Y, 480, 27), earth)
	draw_rect(Rect2(0, GROUND_Y, 480, 3), Color("#797086").lerp(Color("#a18a72"), daylight))
	for tile in range(15):
		var x := roundf(tile * 36.0 - fposmod(scroll, 36.0))
		draw_rect(Rect2(x, GROUND_Y + 8, 27, 2), earth.lightened(0.12))
		draw_rect(Rect2(x + 14, GROUND_Y + 17, 16, 2), earth.lightened(0.08))
	draw_rect(Rect2(0, 0, 480, 46), Color(0.07, 0.08, 0.15, 0.82))
	draw_rect(Rect2(0, 242, 480, 28), Color("#1d2031"))
	draw_rect(Rect2(0, 241, 480, 2), Color("#5a4b62"))


func _draw_sky_details(phase_in_cycle: float, daylight: float) -> void:
	for index in range(24):
		var x := (index * 139 + 17) % 480
		var y := 49 + (index * 67) % 94
		var size := 2 if index % 5 == 0 else 1
		var twinkle := 0.58 + 0.32 * sin(clock * 2.0 + index)
		draw_rect(Rect2(x, y, size, size), Color(0.84, 0.90, 1.0, (1.0 - daylight) * twinkle))
	var moon := phase_in_cycle >= 0.5
	var arc := fposmod(phase_in_cycle, 0.5) * 2.0
	var body := Vector2(roundf(76.0 + arc * 328.0), roundf(174.0 - 105.0 * sin(arc * PI)))
	var visibility := smoothstep(0.0, 0.11, minf(arc, 1.0 - arc))
	var light := Color(Color("#c3d8f4") if moon else Color("#ffdb94"), visibility)
	draw_rect(Rect2(body - Vector2(9, 13), Vector2(18, 26)), light)
	draw_rect(Rect2(body - Vector2(13, 9), Vector2(26, 18)), light)
	if moon:
		var crater := Color(Color("#9aacd3"), visibility)
		draw_rect(Rect2(body + Vector2(-6, -4), Vector2(4, 4)), crater)
		draw_rect(Rect2(body + Vector2(3, 4), Vector2(3, 3)), crater)
	for index in range(5):
		var x := roundf(fposmod(index * 113.0 - scroll * 0.06, 560.0)) - 60.0
		var y := 84 + (index * 23) % 52
		var cloud := Color(0.92, 0.91, 0.86, lerpf(0.08, 0.35, daylight))
		draw_rect(Rect2(x, y, 54, 4), cloud)
		draw_rect(Rect2(x + 11, y - 4, 29, 4), cloud)


func _draw_landscape(daylight: float) -> void:
	var drift := scroll * 0.33
	var first_tile := floori(drift / LANDSCAPE_TILE)
	var offset := fposmod(drift, LANDSCAPE_TILE)
	for column in range(-1, 8):
		var tile := first_tile + column
		var x := roundf(column * LANDSCAPE_TILE - offset)
		var variation := posmod(tile * 29, 33)
		var biome := posmod(floori(tile * LANDSCAPE_TILE / (LANDSCAPE_DISTANCE * 10.0 * 0.33)), 3)
		match biome:
			0:
				var hill := Color("#29394d").lerp(Color("#719882"), daylight)
				for step in range(4):
					draw_rect(Rect2(x + step * 8, 145 + step * 6 - variation, 76 - step * 8, 71 + variation - step * 6), hill)
				var leaves := Color("#202d40").lerp(Color("#427661"), daylight)
				draw_rect(Rect2(x + 42, 156, 5, 60), leaves.darkened(0.23))
				for branch in range(4):
					draw_rect(Rect2(x + 40 - branch * 5, 146 - variation + branch * 10, 9 + branch * 10, 13), leaves)
			1:
				var stone := Color("#34314c").lerp(Color("#827584"), daylight)
				var top := 132 - variation
				draw_rect(Rect2(x + 9, top, 53, 216 - top), stone)
				for crenel in range(4):
					draw_rect(Rect2(x + 9 + crenel * 14, top - 7, 9, 7), stone)
				draw_rect(Rect2(x + 24, top + 17, 21, 199 - top), stone.darkened(0.25))
				draw_rect(Rect2(x + 29, top + 12, 11, 7), stone.darkened(0.25))
			2:
				var rock := Color("#30344e").lerp(Color("#747f9e"), daylight)
				for ledge in range(7):
					var y := 105 - variation + ledge * 12
					var inset := 21 - ledge * 3
					draw_rect(Rect2(x + inset, y, LANDSCAPE_TILE - inset * 2, 12 if ledge < 6 else 216 - y), rock)
				if variation > 12:
					draw_rect(Rect2(x + 21, 105 - variation, 34, 8), rock.lightened(0.36))


func _draw_smoke() -> void:
	var edge := roundf(PLAYER_X - maxf(smoke_gap, 0.0))
	if edge <= -6.0:
		return
	draw_rect(Rect2(0, 105, maxf(edge, 0.0), 135), Color("#10101b"))
	for index in range(23):
		var y := 106 + index * 6
		var ripple := roundf(sin(clock * 5.0 + index * 1.23) * 7.0)
		draw_rect(Rect2(edge - 12, y, 17 + ripple, 6), Color("#141321"))
		draw_rect(Rect2(edge - 11 + ripple, y + 2, 10, 3), Color("#292239"))
	for index in range(12):
		var x := edge - fposmod(index * 23.0 + clock * 30.0, maxf(edge + 1.0, 17.0))
		draw_rect(Rect2(roundf(x), 114 + (index * 31) % 119, 3, 2), Color("#62425c"))


func _enemy_arrival(threat: Dictionary) -> float:
	if threat.has("next_hit"):
		return float(threat.next_hit)
	var approach := float(threat.get("approach_speed", speed + 58.0))
	return maxf(next_enemy_delay, (float(threat.x) - STRIKE_X) / approach)


func _update_attack_cue(delta: float) -> void:
	for threat in threats:
		if threat.kind != Threat.ENEMY or threat.get("passed", false):
			continue
		var lead := JUMP_CUE_TIME if threat.get("red", false) else PARRY_TIME
		if not threat.get("cue_shown", false) and _enemy_arrival(threat) <= lead:
			threat.cue_shown = true
			threat.cue_flash_left = PARRY_CUE_BURST_TIME
			cue_audio.pitch_scale = 0.76 if threat.get("red", false) else 1.0
			cue_audio.play()
		else:
			threat.cue_flash_left = maxf(0.0, float(threat.get("cue_flash_left", 0.0)) - delta)
		break


func _draw_threat(threat: Dictionary, active: bool) -> void:
	var feet := Vector2(roundf(threat.x), GROUND_Y)
	if threat.kind == Threat.ENEMY:
		match threat.get("boss_attack", BossAttack.NONE):
			BossAttack.ORB:
				_draw_boss_orb(feet + Vector2(0, -20), false)
			BossAttack.QUAKE:
				_draw_quake(feet.x)
			_:
				_sprite(RAIDER, feet, true, not threat.has("next_hit"))
		if threat.get("passed", false) or feet.x > 489.0:
			return
		var center := Vector2(clampf(feet.x, 20.0, 460.0), feet.y - 55.0)
		var red: bool = threat.get("red", false)
		var arrival := _enemy_arrival(threat)
		var lead := JUMP_CUE_TIME if red else PARRY_TIME
		var ready: bool = active and arrival <= lead
		var flash := float(threat.get("cue_flash_left", 0.0)) / PARRY_CUE_BURST_TIME if ready else 0.0
		if flash > 0.0:
			_draw_parry_cue_burst(center, 1.0 - flash, red)
		_draw_attack_marks(center, int(threat.get("hits_left", 1)), red, ready, flash)
	elif threat.kind == Threat.CRATE:
		draw_rect(Rect2(feet + Vector2(-15, -18), Vector2(30, 20)), Color("#191a2a"))
		draw_rect(Rect2(feet + Vector2(-13, -19), Vector2(26, 6)), Color("#edb371"))
		draw_rect(Rect2(feet + Vector2(-11, -12), Vector2(22, 10)), Color("#675066"))
		for slat in range(3):
			draw_rect(Rect2(feet + Vector2(-11 + slat * 9, -11), Vector2(4, 8)), Color("#a66c65"))

	else:
		draw_rect(Rect2(feet + Vector2(-3, -106), Vector2(6, 64)), Color("#353047"))
		for link in range(8):
			draw_rect(Rect2(feet + Vector2(-2, -103 + link * 7), Vector2(4, 3)), Color("#756479"))
		draw_rect(Rect2(feet + Vector2(-16, -44), Vector2(32, 28)), Color("#191a2a"))
		draw_rect(Rect2(feet + Vector2(-14, -42), Vector2(28, 22)), Color("#60506d"))
		for stripe in range(4):
			draw_rect(Rect2(feet + Vector2(-13 + stripe * 7, -24), Vector2(4, 5)), Color("#edb371"))


func _draw_boss() -> void:
	var feet := Vector2(BOSS_X, GROUND_Y)
	draw_rect(Rect2(feet + Vector2(-27, 2), Vector2(54, 4)), Color("#211629"))
	draw_set_transform(feet, 0.0, Vector2(2, 2))
	_sprite(RAIDER, Vector2.ZERO, true, false)
	draw_set_transform(Vector2.ZERO)
	var crown := Color("#fff2b2") if boss_hit_left > 0.0 else Color("#d3955b")
	draw_colored_polygon(PackedVector2Array([
		feet + Vector2(-15, -65), feet + Vector2(-19, -81), feet + Vector2(-7, -73),
		feet + Vector2(0, -85), feet + Vector2(8, -73), feet + Vector2(17, -81),
		feet + Vector2(13, -65),
	]), crown)
	if boss_hit_left > 0.0:
		_draw_star(feet + Vector2(-18, -43), 0.9, Color("#ffd448"), Color("#fffde3"))
	if boss_reflect_left > 0.0:
		var progress := 1.0 - boss_reflect_left / BOSS_REFLECT_TIME
		var start := Vector2(STRIKE_X, GROUND_Y - 20.0)
		var target := feet + Vector2(-13, -45)
		_draw_boss_orb(start.lerp(target, progress).round(), true)
	_label("BOSS", Vector2(365, 59), 11, Color("#ffe0a0"))
	for pip in range(BOSS_HP):
		var color := Color("#ffb27b") if pip < boss_hp else Color("#483146")
		draw_rect(Rect2(401 + pip * 21, 51, 16, 7), Color("#201526"))
		draw_rect(Rect2(402 + pip * 21, 52, 14, 5), color)


func _draw_boss_orb(at: Vector2, reflected: bool) -> void:
	var light := Color("#83fbe0") if reflected else Color("#ffb865")
	var trail := Vector2.LEFT if reflected else Vector2.RIGHT
	draw_line(at, at + trail * 20.0, Color(light, 0.45), 3.0)
	draw_colored_polygon(PackedVector2Array([
		at + Vector2(0, -9), at + Vector2(9, 0), at + Vector2(0, 9), at + Vector2(-9, 0),
	]), light)
	draw_rect(Rect2(at - Vector2(3, 3), Vector2(6, 6)), Color("#fff9e2"))


func _draw_quake(x: float) -> void:
	var y := GROUND_Y + 3.0
	var crack := PackedVector2Array([Vector2(x, y)])
	for step in range(1, 9):
		var right := lerpf(x, BOSS_X - 12.0, step / 8.0)
		crack.append(Vector2(roundf(right), y + (5.0 if step % 2 == 0 else -3.0)))
	draw_polyline(crack, Color("#431e34"), 5.0)
	draw_polyline(crack, Color("#dc5668"), 2.0)
	for spike in range(4):
		var at := Vector2(x + spike * 9.0, y)
		draw_colored_polygon(PackedVector2Array([
			at - Vector2(5, 0), at + Vector2(2, -14 + spike % 2 * 6), at + Vector2(8, 0),
		]), Color("#a64158"))


func _draw_launched_enemies() -> void:
	for enemy in launched_enemies:
		var age: float = enemy.age
		var progress := clampf(age / LAUNCH_TIME, 0.0, 1.0)
		var start := Vector2(STRIKE_X, float(enemy.y))
		var end := Vector2(318, 75)
		var at := start.lerp(end, progress) + Vector2(0, -42.0 * sin(progress * PI))
		if age < LAUNCH_TIME:
			var trail := at - Vector2(22, -10)
			draw_line(trail, at, Color("#e5bd88"), 2.0)
			draw_set_transform(at.round(), progress * TAU, Vector2.ONE * lerpf(1.0, 0.08, progress))
			_sprite(RAIDER, Vector2.ZERO, true, false)
			draw_set_transform(Vector2.ZERO)
		else:
			var fade := clampf((age - LAUNCH_TIME) / STAR_TIME, 0.0, 1.0)
			_draw_star(end, lerpf(0.75, 0.26, fade), Color(Color("#ffd448"), 1.0 - fade), Color(Color("#fffde3"), 1.0 - fade))


func _draw_attack_marks(center: Vector2, hits: int, red: bool, ready: bool, flash: float) -> void:
	var outline := Color("#171524")
	var accent := Color("#ff899d") if red else Color("#ffe16d")
	var ink := accent if ready else accent.lerp(Color("#382b46"), 0.48)
	ink = ink.lerp(Color("#fff9df"), flash * flash * 0.82)
	_draw_slash(center, -0.43, false, outline, ink)
	if hits >= 2:
		_draw_slash(center, 0.43, true, outline, ink)
	if hits >= 3:
		_draw_slash(center, -1.37, false, outline, ink)
	if red:
		var at := center + Vector2(14, -6)
		draw_colored_polygon(PackedVector2Array([
			at + Vector2(0, -5), at + Vector2(4, 0), at + Vector2(1, 0),
			at + Vector2(1, 4), at + Vector2(-1, 4), at + Vector2(-1, 0), at + Vector2(-4, 0),
		]), ink)


func _draw_slash(center: Vector2, angle: float, mirror: bool, outline: Color, ink: Color) -> void:
	var shape := PackedVector2Array([
		Vector2(-14, -9), Vector2(-10, -3), Vector2(-5, 0), Vector2(4, 2),
		Vector2(14, 1), Vector2(8, 5), Vector2(-1, 5), Vector2(-8, 2), Vector2(-12, -3),
	])
	for index in range(shape.size()):
		var point := shape[index]
		if mirror:
			point.x = -point.x
		shape[index] = center + point.rotated(angle)
	draw_colored_polygon(shape, ink)
	shape.append(shape[0])
	draw_polyline(shape, outline, 1.0)


func _draw_parry_cue_burst(center: Vector2, progress: float, red: bool) -> void:
	var opacity := 1.0 - progress
	var radius := lerpf(23.0, 36.0, progress)
	var light := Color("#ff718f") if red else Color("#ffdc61")
	draw_arc(center, radius, 0.0, TAU, 24, Color(light, opacity * 0.85), 2.0)
	for index in range(8):
		var direction := Vector2.from_angle(index * TAU / 8.0)
		var tip := (center + direction * (radius + 5.0)).round()
		var ray_length := 3.0 + (9.0 if index % 2 == 0 else 5.0) * opacity
		var tail := (tip - direction * ray_length).round()
		draw_line(tail, tip, Color(light.lightened(0.48), opacity), 2.0)


func _draw_parry_impact() -> void:
	var progress := 1.0 - flash_left / PARRY_IMPACT_TIME
	var fade := 1.0 - progress
	var radius := lerpf(12.0, 50.0, progress)
	var mint := Color(0.46, 1.0, 0.89, fade)
	var gold := Color(1.0, 0.79, 0.34, fade)
	draw_arc(parry_impact_at, radius, -0.9, 1.2, 16, mint, 2.0)
	draw_arc(parry_impact_at, radius * 0.76, 2.0, 3.8, 14, mint, 1.0)
	for index in range(12):
		var direction := Vector2.from_angle(index * TAU / 12.0 + 0.17)
		var travel := radius * (0.60 + (index % 4) * 0.18)
		var tip := (parry_impact_at + direction * travel).round()
		draw_line((tip - direction * (3.0 + 9.0 * fade)).round(), tip, gold if index % 3 == 0 else mint, 2.0)
	if progress < 0.36:
		var white := Color(1.0, 1.0, 0.89, 1.0 - progress / 0.36)
		draw_line(parry_impact_at + Vector2(-16, 13), parry_impact_at + Vector2(24, -19), white, 3.0)
		draw_rect(Rect2(parry_impact_at - Vector2(3, 3), Vector2(6, 6)), white)


func _draw_star(center: Vector2, size: float, edge: Color, core: Color) -> void:
	var outline := PackedVector2Array([
		Vector2(-5, -20), Vector2(3, -6), Vector2(7, -4), Vector2(23, -5),
		Vector2(8, 1), Vector2(5, 5), Vector2(7, 20), Vector2(-1, 7),
		Vector2(-5, 4), Vector2(-23, 8), Vector2(-8, 1), Vector2(-5, -4),
	])
	for index in range(outline.size()):
		outline[index] = (center + outline[index] * size).round()
	draw_colored_polygon(outline, edge)
	draw_line(outline[0], outline[6], core, 1.0)
	draw_line(outline[3], outline[9], core, 1.0)
	draw_rect(Rect2(center.round() - Vector2.ONE, Vector2(3, 3)), core)


func _sprite(pattern: Array, feet: Vector2, flipped: bool, running: bool) -> void:
	var animated := running and phase == Phase.RUNNING
	var stride := 1 if int(clock * 12.0) % 2 == 0 else -1
	var bob := stride + 1 if animated else 0
	for row in range(pattern.size()):
		var pixels: String = pattern[row]
		for column in range(pixels.length()):
			var ink := pixels[column]
			if ink == ".":
				continue
			var offset := 0
			if row >= pattern.size() - 4 and animated:
				offset = stride * (-2 if column < 8 else 2)
			var x := column * 2 - pixels.length() + offset
			if flipped:
				x = -x - 2
			draw_rect(Rect2(feet + Vector2(x, (row - pattern.size()) * 2 - bob), Vector2(2, 2)), PALETTE[ink])

func _draw_hud() -> void:
	_label("%04d m" % int(distance), Vector2(15, 24), 20, Color("#fff0d8"))
	_label("BEST %04d m" % best, Vector2(15, 42), 11, Color("#b6adc8"))
	_label("PARRIES %02d" % parries, Vector2(136, 25), 12, Color("#bce3db"))
	_draw_position_line()
	_label("UP  JUMP   /   DOWN  SLIDE", Vector2(15, 259), 11, Color("#d8cfe3"))
	_label("SPACE   PARRY", Vector2(187, 259), 11, Color("#95f1dd"))
	var display_speed := roundi(speed) if boss_hp == 0 and boss_clear_left <= 0.0 else 0
	_label("SPEED %3d" % display_speed, Vector2(393, 259), 11, Color("#e5c89d"))


func _draw_position_line() -> void:
	const LEFT := 237.0
	const RIGHT := 465.0
	const Y := 33.0
	const LOOK_AHEAD := 405.0
	var scale_x := (RIGHT - LEFT) / (MAX_SMOKE_GAP + LOOK_AHEAD)
	var player_x := roundf(LEFT + MAX_SMOKE_GAP * scale_x)
	var smoke_x := roundf(LEFT + (MAX_SMOKE_GAP - clampf(smoke_gap, 0.0, MAX_SMOKE_GAP)) * scale_x)
	var smoke_color := Color("#c3a2cc")
	var player_color := Color("#96f4e2")
	var enemy_color := Color("#ff967f")
	_label("SMOKE", Vector2(LEFT, 19), 10, smoke_color)
	_label("PLAYER", Vector2(LEFT + 55, 19), 10, player_color)
	_label("ENEMY", Vector2(LEFT + 113, 19), 10, enemy_color)
	draw_rect(Rect2(LEFT, Y, RIGHT - LEFT + 1.0, 2), Color("#69617d"))
	draw_rect(Rect2(LEFT, Y - 2, smoke_x - LEFT + 1.0, 6), Color("#42344f"))
	for threat in threats:
		var offset := float(threat.x) - PLAYER_X
		if threat.kind == Threat.ENEMY and offset >= -MAX_SMOKE_GAP and offset <= LOOK_AHEAD:
			var enemy_x := roundf(LEFT + (MAX_SMOKE_GAP + offset) * scale_x)
			draw_rect(Rect2(enemy_x - 2, Y - 2, 5, 6), enemy_color)
	draw_rect(Rect2(smoke_x - 2, Y - 5, 5, 7), smoke_color)
	draw_rect(Rect2(player_x - 2, Y + 1, 5, 7), player_color)


func _draw_menu() -> void:
	draw_rect(Rect2(0, 0, 480, 270), Color(0.06, 0.05, 0.11, 0.64))
	draw_rect(Rect2(62, 67, 356, 136), Color("#17192b"))
	draw_rect(Rect2(62, 67, 356, 3), Color("#6ad9c8"))
	if phase == Phase.READY:
		_center("PARRYING & RUNNING", 103, 23, Color("#fff1d9"))
		_center("Gold flash: Space   /   Red flash: Jump", 128, 12, Color("#c8bdd7"))
		_center("Up  Jump      Down  Slide      Space  Parry", 149, 12, Color("#c8bdd7"))
		_center("ENTER TO RUN", 181, 14, Color("#87e8d5"))
	else:
		_center("THE SMOKE CAUGHT YOU", 103, 21, Color("#ffd6d0"))
		_center("%d m traveled      %d parries" % [int(distance), parries], 133, 14, Color("#e6d8e7"))
		_center("BEST %d m" % best, 153, 11, Color("#c8bdd7"))
		_center("ENTER TO RETRY", 181, 14, Color("#87e8d5"))


func _label(value: String, at: Vector2, font_size: int, color: Color) -> void:
	draw_string(ThemeDB.fallback_font, at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)


func _center(value: String, y: float, font_size: int, color: Color) -> void:
	var width := ThemeDB.fallback_font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	_label(value, Vector2(roundf((480.0 - width) / 2.0), y), font_size, color)
