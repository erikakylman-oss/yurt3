class_name Sheep
extends Node3D

## AAA Grazing Sheep with volumetric curly wool shader, quadruped gait, grazing/resting/player-reaction AI, wool regrowth, and 3D spatial bleat audio.

enum State {
	WANDER = 0,
	GRAZE = 1,
	REST = 2,
	REACT_PLAYER = 3,
}

@export var walk_speed: float = 0.62
@export var wander_radius: float = 4.2
@export var turn_speed: float = 1.6

var _home: Vector3 = Vector3.ZERO
var _heading: float = 0.0
var _target: Vector3 = Vector3.ZERO
var _state: int = State.WANDER
var _state_t: float = 0.0
var _walk_phase: float = 0.0
var _anim_t: float = 0.0
var _legs: Array[Node3D] = []
var _leg_base_y: Array[float] = []
var _head_parts: Array[Node3D] = []
var _head_base_pos: Array[Vector3] = []
var _ear_l: Node3D
var _ear_r: Node3D
var _tail_node: Node3D
var _body_node: Node3D
var _wool_nodes: Array[MeshInstance3D] = []
var _bleat_player: AudioStreamPlayer3D
var _bleat_cooldown: float = 8.0
var _sheared_regrow_timer: float = 0.0
var _personality_speed_mult: float = 1.0
var _cur_head_pitch: float = 0.0
var _cur_head_yaw: float = 0.0

static var _shared_wool_shader_mat: ShaderMaterial = null
static var _shared_bleat_stream: AudioStreamWAV = null

func setup(home: Vector3, start_heading: float) -> void:
	_home = home
	_heading = start_heading
	rotation.y = _heading
	_anim_t = randf() * 20.0
	_personality_speed_mult = randf_range(0.86, 1.18)
	
	_body_node = get_node_or_null("Body") as Node3D
	_tail_node = get_node_or_null("Tail") as Node3D
	_ear_l = get_node_or_null("EarL") as Node3D
	_ear_r = get_node_or_null("EarR") as Node3D
	
	for leg_name: String in ["LegFL", "LegFR", "LegBL", "LegBR"]:
		var leg: Node3D = get_node_or_null(leg_name) as Node3D
		if leg != null:
			_legs.append(leg)
			_leg_base_y.append(leg.position.y)
	
	for part_name: String in ["Head", "Snout", "HeadWool", "Nose", "EyeL", "EarL", "EyeR", "EarR"]:
		var part: Node3D = get_node_or_null(part_name) as Node3D
		if part != null:
			_head_parts.append(part)
			_head_base_pos.append(part.position)
	
	_enhance_curly_wool_fleece()
	_setup_3d_bleat_audio()
	
	_state = State.GRAZE if randf() < 0.45 else State.WANDER
	_state_t = randf_range(2.0, 5.5)
	_pick_target()

func _enhance_curly_wool_fleece() -> void:
	if _shared_wool_shader_mat == null:
		var sh := Shader.new()
		sh.code = """
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

varying vec3 v_local_pos;

float hash31(vec3 p) {
	p = fract(p * vec3(443.897, 441.423, 437.195));
	p += dot(p, p.yzx + 19.19);
	return fract((p.x + p.y) * p.z);
}

float noise3d(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(mix(hash31(i), hash31(i + vec3(1,0,0)), f.x),
			mix(hash31(i + vec3(0,1,0)), hash31(i + vec3(1,1,0)), f.x), f.y),
		mix(mix(hash31(i + vec3(0,0,1)), hash31(i + vec3(1,0,1)), f.x),
			mix(hash31(i + vec3(0,1,1)), hash31(i + vec3(1,1,1)), f.x), f.y), f.z);
}

void vertex() {
	v_local_pos = VERTEX;
	float curl1 = noise3d(VERTEX * 14.0);
	float curl2 = noise3d(VERTEX * 28.0 + vec3(2.3));
	float disp = (curl1 * 0.65 + curl2 * 0.35 - 0.45) * 0.042;
	VERTEX += NORMAL * disp;
}

void fragment() {
	float c1 = noise3d(v_local_pos * 18.0);
	float c2 = noise3d(v_local_pos * 38.0);
	float curls = clamp(c1 * 0.6 + c2 * 0.4, 0.0, 1.0);
	vec3 deep_wool = vec3(0.84, 0.81, 0.74);
	vec3 tip_wool = vec3(0.99, 0.98, 0.95);
	ALBEDO = mix(deep_wool, tip_wool, smoothstep(0.22, 0.82, curls));
	ROUGHNESS = mix(0.95, 0.82, curls);
	SPECULAR = 0.15;
	BACKLIGHT = vec3(0.32, 0.30, 0.25);
}
"""
		_shared_wool_shader_mat = ShaderMaterial.new()
		_shared_wool_shader_mat.shader = sh
	
	# Add extra dense wool lock puffs around neck, chest, and flanks for AAA fluffy silhouette
	var extra_offsets: Array[Vector3] = [
		Vector3(0.0, 0.72, -0.40),
		Vector3(-0.28, 0.68, -0.22),
		Vector3(0.28, 0.68, -0.22),
		Vector3(-0.32, 0.62, 0.18),
		Vector3(0.32, 0.62, 0.18),
		Vector3(0.0, 0.78, 0.04),
	]
	for idx: int in range(extra_offsets.size()):
		var puff := MeshInstance3D.new()
		puff.name = "WoolExtra_" + str(idx)
		var sph := SphereMesh.new()
		sph.radius = 0.25
		sph.height = 0.44
		sph.radial_segments = 16
		sph.rings = 10
		puff.mesh = sph
		puff.position = extra_offsets[idx]
		add_child(puff)
	
	for ch: Node in get_children():
		if ch is MeshInstance3D:
			var mi: MeshInstance3D = ch as MeshInstance3D
			if mi.name.begins_with("Wool") or mi.name == "HeadWool":
				_wool_nodes.append(mi)
				mi.material_override = _shared_wool_shader_mat

func _setup_3d_bleat_audio() -> void:
	if _shared_bleat_stream == null:
		_shared_bleat_stream = _generate_realistic_bleat_wav()
	_bleat_player = AudioStreamPlayer3D.new()
	_bleat_player.name = "SheepBleatAudio"
	_bleat_player.stream = _shared_bleat_stream
	_bleat_player.unit_size = 5.5
	_bleat_player.max_distance = 28.0
	_bleat_player.volume_db = -4.0
	_bleat_player.pitch_scale = randf_range(0.88, 1.16)
	add_child(_bleat_player)
	_bleat_cooldown = randf_range(5.0, 14.0)

static func _generate_realistic_bleat_wav() -> AudioStreamWAV:
	var mix_rate: int = 22050
	var duration: float = 0.68
	var total_samples: int = int(mix_rate * duration)
	var data := PackedByteArray()
	data.resize(total_samples * 2)
	
	for i: int in range(total_samples):
		var t: float = float(i) / float(mix_rate)
		var env: float = clampf(t / 0.06, 0.0, 1.0) * clampf((duration - t) / 0.16, 0.0, 1.0)
		var tremolo: float = 0.72 + 0.28 * sin(t * TAU * 22.0)
		var f0: float = 215.0 + sin(t * TAU * 6.8) * 14.0 - t * 24.0
		var sig: float = (
			sin(t * TAU * f0) * 0.42
			+ sin(t * TAU * f0 * 2.0) * 0.30
			+ sin(t * TAU * f0 * 3.0) * 0.22
			+ sin(t * TAU * f0 * 6.0) * 0.14
			+ sin(t * TAU * f0 * 10.0) * 0.06
		)
		var sample_val: int = clampi(int(sig * env * tremolo * 16500.0), -32767, 32767)
		data[i * 2] = sample_val & 0xFF
		data[i * 2 + 1] = (sample_val >> 8) & 0xFF
	
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = mix_rate
	wav.stereo = false
	wav.data = data
	return wav

func play_bleat() -> void:
	if _bleat_player != null and not _bleat_player.playing:
		_bleat_player.pitch_scale = randf_range(0.90, 1.15)
		_bleat_player.play()

func _pick_target() -> void:
	var ang: float = randf_range(0.0, TAU)
	var rad: float = randf_range(wander_radius * 0.25, wander_radius)
	var cand: Vector3 = _home + Vector3(cos(ang) * rad, 0.0, sin(ang) * rad)
	# Keep sheep out of both the prototype yurt (0, 0) and the player-built yurt (8.35, 2.25)
	if Vector2(cand.x, cand.z).length() < 5.4:
		cand = cand.normalized() * 6.0
		cand.y = 0.0
	var to_built: Vector2 = Vector2(cand.x - 8.35, cand.z - 2.25)
	if to_built.length() < 4.6:
		var push_dir: Vector2 = to_built.normalized() if to_built.length() > 0.01 else Vector2(0.0, -1.0)
		cand.x = 8.35 + push_dir.x * 5.2
		cand.z = 2.25 + push_dir.y * 5.2
	_target = cand

func _physics_process(delta: float) -> void:
	_anim_t += delta
	
	# 1. Automatic wool regrowth 22 seconds after shearing
	if bool(get_meta("sheared", false)):
		if _body_node != null and is_instance_valid(_body_node):
			_body_node.visible = true
			#_body_node.scale = Vector3(0.72, 0.68, 0.88)
			if _body_node is MeshInstance3D and not has_meta("_skin_applied"):
				set_meta("_skin_applied", true)
				var skin_mat := StandardMaterial3D.new()
				skin_mat.albedo_color = Color(0.86, 0.66, 0.58, 1.0)
				skin_mat.roughness = 0.90
				var mi := _body_node as MeshInstance3D
				mi.material_override = skin_mat
				if mi.get_surface_override_material_count() > 0:
					mi.set_surface_override_material(0, skin_mat)
		if _sheared_regrow_timer >= 22.0:
			_sheared_regrow_timer = 0.0
			set_meta("sheared", false)
			remove_meta("_skin_applied")
			for wn: MeshInstance3D in _wool_nodes:
				if is_instance_valid(wn):
					wn.visible = true
			if _body_node != null and is_instance_valid(_body_node):
				_body_node.scale = Vector3.ONE
				if _body_node is MeshInstance3D:
					var mi := _body_node as MeshInstance3D
					mi.material_override = null
					if mi.get_surface_override_material_count() > 0:
						mi.set_surface_override_material(0, null)
			for wn: MeshInstance3D in _wool_nodes:
				if is_instance_valid(wn):
					wn.visible = true
			if _body_node != null and is_instance_valid(_body_node):
				_body_node.scale = Vector3.ONE
				if _body_node is MeshInstance3D:
					(_body_node as MeshInstance3D).material_override = null
	else:
		_sheared_regrow_timer = 0.0
	
	# 2. Periodic natural sheep bleating
	_bleat_cooldown -= delta
	if _bleat_cooldown <= 0.0:
		_bleat_cooldown = randf_range(11.0, 22.0)
		if randf() < 0.65:
			play_bleat()
	
	# 3. Check proximity to Player for dynamic reaction
	var player_node: Node3D = get_tree().root.find_child("Player", true, false) as Node3D
	var dist_to_player: float = 999.0
	var to_player_flat: Vector3 = Vector3.ZERO
	if player_node != null:
		to_player_flat = player_node.global_position - global_position
		to_player_flat.y = 0.0
		dist_to_player = to_player_flat.length()
	
	if dist_to_player < 2.2 and _state != State.WANDER:
		_state = State.WANDER
		_state_t = 3.2
		var away_dir: Vector3 = (-to_player_flat).normalized() if dist_to_player > 0.05 else Vector3.FORWARD
		_target = global_position + away_dir * 4.5
		play_bleat()
	elif dist_to_player < 4.2 and _state == State.GRAZE:
		_state = State.REACT_PLAYER
		_state_t = 2.5
	
	# 4. State Machine Execution (WANDER, GRAZE, REST, REACT_PLAYER)
	var target_head_pitch: float = 0.0
	var target_head_yaw: float = 0.0
	var target_body_y: float = 0.60
	
	if _state == State.WANDER:
		_state_t -= delta
		var to_target: Vector3 = _target - global_position
		to_target.y = 0.0
		var dist: float = to_target.length()
		if dist < 0.35 or _state_t <= 0.0:
			var roll: float = randf()
			if roll < 0.50:
				_state = State.GRAZE
				_state_t = randf_range(3.5, 7.0)
			elif roll < 0.75:
				_state = State.REST
				_state_t = randf_range(5.0, 9.0)
			else:
				_state = State.WANDER
				_state_t = randf_range(3.5, 7.5)
				_pick_target()
			return
		var desired: float = atan2(-to_target.x, -to_target.z)
		_heading = _lerp_angle(_heading, desired, clampf(turn_speed * delta, 0.0, 1.0))
		rotation.y = _heading
		var speed_now: float = walk_speed * _personality_speed_mult * (1.65 if dist_to_player < 2.8 else 1.0)
		var fwd: Vector3 = Vector3(0.0, 0.0, -1.0).rotated(Vector3.UP, _heading)
		global_position += fwd * speed_now * delta
		
		# Realistic 4-beat quadruped walk cycle
		_walk_phase += delta * 7.2 * _personality_speed_mult
		var phase_offsets: Array[float] = [0.0, PI, PI * 0.5, PI * 1.5]
		for i: int in range(_legs.size()):
			var ph: float = _walk_phase + phase_offsets[i % 4]
			_legs[i].rotation_degrees.x = sin(ph) * 26.0
			_legs[i].position.y = _leg_base_y[i] + maxf(0.0, cos(ph)) * 0.045
		target_body_y = 0.60 + absf(sin(_walk_phase)) * 0.028
		target_head_pitch = sin(_walk_phase * 2.0) * 5.5
	elif _state == State.GRAZE:
		_state_t -= delta
		target_head_pitch = -34.0 + sin(_anim_t * 11.5) * 4.5
		target_head_yaw = sin(_anim_t * 1.8) * 10.0
		for i: int in range(_legs.size()):
			_legs[i].rotation_degrees.x = lerpf(_legs[i].rotation_degrees.x, 0.0, clampf(delta * 6.0, 0.0, 1.0))
			_legs[i].position.y = lerpf(_legs[i].position.y, _leg_base_y[i], clampf(delta * 6.0, 0.0, 1.0))
		if _state_t <= 0.0:
			_state = State.WANDER
			_state_t = randf_range(4.0, 8.0)
			_pick_target()
	elif _state == State.REST:
		_state_t -= delta
		target_body_y = 0.42 + sin(_anim_t * 2.2) * 0.012
		target_head_pitch = -6.0 + sin(_anim_t * 1.5) * 3.0
		target_head_yaw = sin(_anim_t * 0.9) * 14.0
		for i: int in range(_legs.size()):
			var fold_ang: float = 72.0 if i < 2 else -72.0
			_legs[i].rotation_degrees.x = lerpf(_legs[i].rotation_degrees.x, fold_ang, clampf(delta * 4.5, 0.0, 1.0))
			_legs[i].position.y = lerpf(_legs[i].position.y, _leg_base_y[i] - 0.14, clampf(delta * 4.5, 0.0, 1.0))
		if _state_t <= 0.0:
			_state = State.WANDER
			_state_t = randf_range(4.0, 7.5)
			_pick_target()
	elif _state == State.REACT_PLAYER:
		_state_t -= delta
		if dist_to_player > 0.1:
			var world_ang_to_p: float = atan2(-to_player_flat.x, -to_player_flat.z)
			var rel_yaw: float = rad_to_deg(wrapf(world_ang_to_p - _heading, -PI, PI))
			target_head_yaw = clampf(rel_yaw, -38.0, 38.0)
		target_head_pitch = 10.0
		for i: int in range(_legs.size()):
			_legs[i].rotation_degrees.x = lerpf(_legs[i].rotation_degrees.x, 0.0, clampf(delta * 6.0, 0.0, 1.0))
			_legs[i].position.y = lerpf(_legs[i].position.y, _leg_base_y[i], clampf(delta * 6.0, 0.0, 1.0))
		if _state_t <= 0.0 or dist_to_player > 5.0:
			_state = State.WANDER
			_state_t = randf_range(3.5, 7.0)
			_pick_target()
	
	# Apply smooth head, ear, body breathing, and tail animations around neck pivot (0.0, 0.70, -0.44)
	_cur_head_pitch = lerpf(_cur_head_pitch, target_head_pitch, clampf(delta * 6.5, 0.0, 1.0))
	_cur_head_yaw = lerpf(_cur_head_yaw, target_head_yaw, clampf(delta * 6.5, 0.0, 1.0))
	var neck_pivot := Vector3(0.0, 0.70, -0.44)
	var head_rot_basis := Basis.from_euler(Vector3(deg_to_rad(_cur_head_pitch), deg_to_rad(_cur_head_yaw), 0.0))
	var body_dy: float = target_body_y - 0.60
	for hi: int in range(_head_parts.size()):
		var hp: Node3D = _head_parts[hi]
		var rel: Vector3 = _head_base_pos[hi] - neck_pivot
		hp.position = neck_pivot + Vector3(0.0, body_dy, 0.0) + (head_rot_basis * rel)
		hp.rotation = head_rot_basis.get_euler()
	
	if _body_node != null:
		_body_node.position.y = lerpf(_body_node.position.y, target_body_y, clampf(delta * 6.0, 0.0, 1.0))
	if _ear_l != null and _ear_r != null:
		var ear_twitch: float = sin(_anim_t * 9.0) * 12.0 if fmod(_anim_t, 3.4) < 0.45 else 0.0
		_ear_l.rotation_degrees.z += 12.0 + ear_twitch
		_ear_r.rotation_degrees.z += -12.0 - ear_twitch
	if _tail_node != null:
		_tail_node.rotation_degrees.z = sin(_anim_t * 6.5) * 14.0

func _lerp_angle(from: float, to: float, weight: float) -> float:
	var diff: float = wrapf(to - from, -PI, PI)
	return from + diff * weight
