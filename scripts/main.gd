extends Node2D

const OBSTACLE_SCENE: PackedScene = preload("res://scenes/obstacle.tscn")

@onready var player: Node2D = $"Plen Body 2D"
@onready var player_collision: CollisionPolygon2D = $"Plen Body 2D/CollisionPolygon2D"
@onready var game_over_ui: CanvasLayer = $GameOverUI
@onready var restart_button: TextureButton = $GameOverUI/DimBackground/CenterContainer/PanelContainer/VBoxContainer/Sprite2D/RestartButton
@onready var lil_guy_animation = $"Lil Guy/AnimatedSprite2D"
@onready var lil_guy = $"Lil Guy"
@export var spawn_distance: float = 500.0
@export var spawn_y_range: float = 110.0
@export var min_spawn_interval: float = 1.0
@export var max_spawn_interval: float = 2.0

@onready var welcome_ui: CanvasLayer = $WelcomeUI
@onready var start_btn: TextureButton = $WelcomeUI/StartBtn
@onready var hud_canvas: CanvasLayer = $"HUD canvas"
var game_started = Global.game_started
var intro_playing := false
var spawn_timer: Timer
var shield_spawn_timer: Timer
var game_over := false

var unpassed_birds: Array[Area2D] = []


func _ready() -> void:
	randomize()

	Global.reset_score()
	Global.reset_lifetime()
	Global.game_started = false
	game_started = false

	welcome_ui.process_mode = Node.PROCESS_MODE_ALWAYS
	game_over_ui.process_mode = Node.PROCESS_MODE_ALWAYS

	welcome_ui.show()
	game_over_ui.hide()
	hud_canvas.hide()

	start_btn.start_requested.connect(_start_game)

	restart_button.restart_requested.connect(_restart_game)

	if player.has_signal("crashed"):
		player.crashed.connect(_on_player_crashed)

	spawn_timer = Timer.new()
	spawn_timer.one_shot = true
	add_child(spawn_timer)
	spawn_timer.timeout.connect(_spawn_bird)

	shield_spawn_timer = Timer.new()
	shield_spawn_timer.one_shot = true
	add_child(shield_spawn_timer)
	shield_spawn_timer.timeout.connect(_spawn_shield)
	
	# Let the animation play while the game is paused.
	lil_guy.process_mode = Node.PROCESS_MODE_ALWAYS

	# Make sure the intro plays only once.
	lil_guy_animation.sprite_frames.set_animation_loop("intro", false)
	lil_guy_animation.animation_finished.connect(_on_lil_guy_animation_finished)
	

	get_tree().paused = true

func _on_lil_guy_animation_finished() -> void:
	if not intro_playing:
		return

	if lil_guy_animation.animation != "intro":
		return

	intro_playing = false
	game_started = true
	Global.game_started = true
	hud_canvas.show()
	Global.game_started_signal.emit()

	get_tree().paused = false
	spawn_timer.start(1.0)
	_schedule_next_shield_spawn()

func _start_game() -> void:
	if game_started or game_over or intro_playing:
		return

	intro_playing = true
	welcome_ui.hide()
	# The settings button lives on the welcome screen, so close the panel too.
	Global.settings_active = false

	lil_guy_animation.play("intro")

const SHIELD_SCENE: PackedScene = preload("res://scenes/shield.tscn")
@export var min_shield_spawn_interval: float = 4.0
@export var max_shield_spawn_interval: float = 10.0
@export var shield_spawn_chance: float = 0.70

func _schedule_next_shield_spawn() -> void:
	if game_over:
		return
	shield_spawn_timer.start(randf_range(min_shield_spawn_interval, max_shield_spawn_interval))

func _spawn_shield() -> void:
	if game_over:
		return
	_schedule_next_shield_spawn()
	if randf() > shield_spawn_chance:
		return

	var shield := SHIELD_SCENE.instantiate() as Area2D
	add_child(shield)

	var origin: Vector2 = player_collision.global_position if is_instance_valid(player_collision) else player.global_position
	shield.global_position = origin + Vector2(
		200.0,
		randf_range(-spawn_y_range, spawn_y_range)
	)
	shield.body_entered.connect(_on_shield_body_entered.bind(shield))


func _spawn_bird() -> void:
	if game_over:
		return

	var bird := OBSTACLE_SCENE.instantiate() as Area2D

	add_child(bird)
	
	unpassed_birds.append(bird)

	# Spawn ahead of the player, at a slightly varied height.
	bird.global_position = Vector2(
		player.global_position.x + spawn_distance,
		player.global_position.y + randf_range(
			-spawn_y_range,
			spawn_y_range
		)
	)

	# Detect when this bird hits the player.
	bird.body_entered.connect(_on_bird_body_entered.bind(bird))

	# Schedule the next bird.
	spawn_timer.start(
		randf_range(min_spawn_interval, max_spawn_interval)
	)


func _on_bird_body_entered(body: Node2D, bird: Area2D) -> void:
	if body != player or game_over:
		return
	if not is_instance_valid(bird) or bird.is_queued_for_deletion():
		return

	unpassed_birds.erase(bird)
	bird.queue_free()

	if Global.lifetime > 0.0:
		Global.lifetime_on_crash()
	else:
		_end_game()



func _on_shield_body_entered(body: Node2D, shield: Area2D) -> void:
	if game_over or body != player:
		return
	if not is_instance_valid(shield) or shield.is_queued_for_deletion():
		return

	Global.add_lifetime(5)
	shield.queue_free()

func _on_player_crashed() -> void:
	_end_game()

func _process(_delta: float) -> void:
	if not game_started or game_over:
		return
		
	if Input.is_action_pressed("esc"):
		get_tree().paused = !get_tree().paused
		
	for bird in unpassed_birds.duplicate():
		if not is_instance_valid(bird):
			unpassed_birds.erase(bird)
			continue
		if player_collision.global_position.x > bird.hitbox_right_x():
			unpassed_birds.erase(bird)
			Global.add_score(1)


	var screen_pos: Vector2 = player.get_global_transform_with_canvas().origin

	var viewport_height: float = get_viewport().get_visible_rect().size.y

	if screen_pos.y > viewport_height - 20.0:
		_end_game()


func _end_game() -> void:
	if game_over:
		return
	game_over = true
	game_started = false
	Global.game_started = false
	hud_canvas.hide()
	spawn_timer.stop()
	if is_instance_valid(shield_spawn_timer):
		shield_spawn_timer.stop()

	if player.has_method("crash"):
		player.crash()
		await get_tree().create_timer(1.2).timeout
	game_over_ui.show()
	get_tree().paused = true


func _restart_game() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
