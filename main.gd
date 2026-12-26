extends Node

@export var pipe_scene : PackedScene

var game_running : bool
var game_over : bool
var scroll
var score
const SCROLL_SPEED : int = 4
var screen_size : Vector2
var ground_top : float
var pipes : Array
const PIPE_DELAY : int = 100
const PIPE_RANGE : int = 100

func _ready():
	screen_size = get_viewport().get_visible_rect().size
	var sprite = $Ground/Sprite2D
	ground_top = sprite.to_global(Vector2(0, sprite.get_rect().position.y)).y
	if not $Ground.hit.is_connected(_on_ground_hit):
		$Ground.hit.connect(_on_ground_hit)
	new_game()

func new_game():
	# reset variables
	game_running = false
	game_over = false
	score = 0
	scroll = 0	
	$ScoreLabel.text = "SCORE: " + str(score)
	$GameOver.hide()
	get_tree().call_group("pipes","queue_free")
	pipes.clear()
	# generate starting pipes
	generate_pipes()
	$Bird.reset()
	
func _input(event):
	if game_over == false:
		if event is InputEventMouseButton:
			if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
				if game_running == false:
					start_game()
				else:
					if $Bird.flying:
						$Bird.flap()
						check_top()
						

func start_game():
	game_running = true
	$Bird.flying = true
	$Bird.flap()
	# start pipe timer
	$PipeTimer.start()
	
func _process(delta):
	if game_running:
		scroll += SCROLL_SPEED
		# reset scroll
		if scroll >= screen_size.x:
			scroll = 0
		# move ground node
		$Ground.position.x = -scroll
		# move pipes
		for pipe in pipes:
			pipe.position.x -= SCROLL_SPEED
			
func _on_pipe_timer_timeout():
	generate_pipes()
	
func generate_pipes():
	var pipe = pipe_scene.instantiate()
	pipe.position.x = screen_size.x + PIPE_DELAY
	pipe.position.y = ground_top / 2 + randi_range(-PIPE_RANGE, PIPE_RANGE)
	pipe.hit.connect(bird_hit)
	pipe.scored.connect(scored)
	pipe.add_to_group("pipes") 
	add_child(pipe)
	pipes.append(pipe)
	
func scored():
	score += 1
	$ScoreLabel.text = "SCORE: " + str(score)
	
func check_top():
	if $Bird.position.y < 0:
		$Bird.falling = true
		stop_game()
		
func stop_game():
	$PipeTimer.stop()
	$GameOver.show()
	$Bird.flying = false
	game_running = false
	game_over = true
	
func bird_hit():
	if game_over:
		return
	$Bird.falling = true
	stop_game()
	
func _on_ground_hit():
	$Bird.falling = false
	if not game_over:
		stop_game()

func _on_game_over_restart():
	new_game()
