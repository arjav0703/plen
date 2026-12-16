extends Node2D

const OBSTACLE_SCENE: PackedScene = preload("res://scenes/obstacle.tscn")

@onready var player: Node2D = $"Plen Body 2D"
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
var game_started = Global.game_started
var intro_playing := false
var spawn_timer: Timer
var game_over := false

var unpassed_birds: Array[Area2D] = []


func _ready() -> void:
	randomize()
	
	Global.reset_score()

	welcome_ui.process_mode = Node.PROCESS_MODE_ALWAYS
	game_over_ui.process_mode = Node.PROCESS_MODE_ALWAYS

	welcome_ui.show()
	game_over_ui.hide()

	start_btn.start_requested.connect(_start_game)

	restart_button.restart_requested.connect(_restart_game)

	if player.has_signal("crashed"):
		player.crashed.connect(_end_game)

	spawn_timer = Timer.new()
	spawn_timer.one_shot = true
	add_child(spawn_timer)
	spawn_timer.timeout.connect(_spawn_bird)
	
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

	get_tree().paused = false
	spawn_timer.start(1.0)

func _start_game() -> void:
	if game_started or game_over or intro_playing:
		return

	intro_playing = true
	welcome_ui.hide()

	lil_guy_animation.play("intro")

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
	bird.body_entered.connect(_on_bird_body_entered)

	# Schedule the next bird.
	spawn_timer.start(
		randf_range(min_spawn_interval, max_spawn_interval)
	)


func _on_bird_body_entered(body: Node2D) -> void:
	if body == player and not game_over:
		_end_game()

func _process(_delta: float) -> void:
	if not game_started or game_over:
		return
		
	for bird in unpassed_birds.duplicate():
		if not is_instance_valid(bird):
			unpassed_birds.erase(bird)
			continue
		if player.global_position.x > bird.global_position.x:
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
	spawn_timer.stop()

	if player.has_method("crash"):
		player.crash()
		await get_tree().create_timer(1.2).timeout
	game_over_ui.show()
	get_tree().paused = true


func _restart_game() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
