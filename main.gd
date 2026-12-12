extends Node2D

const FLOOR_Y := 640.0
const BIRD_X := 135.0
const RADIUS := 16.0
const GAP := 185.0
const PIPE_W := 76.0
enum State { READY, PLAYING, OVER }
var state := State.READY
var bird_y := 320.0
var velocity := 0.0
var pipes: Array[Dictionary] = []
var score := 0
var best := 0
var spawn_time := 0.7
var clock := 0.0
var ground := 0.0
var death_time := 0.0
var flash := 0.0
var paused := false
var font: Font = ThemeDB.fallback_font

func _ready() -> void:
	randomize()
	var save := ConfigFile.new()
	if save.load("user://best.cfg") == OK:
		best = int(save.get_value("score", "best", 0))

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			get_tree().quit()
		elif event.keycode == KEY_P and state == State.PLAYING:
			paused = not paused
			queue_redraw()
		elif event.keycode == KEY_SPACE or event.keycode == KEY_UP:
			action()
		elif event.keycode == KEY_R:
			reset_game()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		action()
	elif event is InputEventScreenTouch and event.pressed:
		action()

func action() -> void:
	if paused:
		paused = false
		return
	if state == State.OVER:
		if death_time > 0.4:
			reset_game()
		return
	state = State.PLAYING
	velocity = -390.0

func reset_game() -> void:
	state = State.READY
	bird_y = 320.0
	velocity = 0.0
	score = 0
	spawn_time = 0.7
	pipes.clear()
	paused = false
	flash = 0.0

func game_over() -> void:
	if state != State.PLAYING:
		return
	state = State.OVER
	death_time = 0.0
	flash = 0.5
	if score > best:
		best = score
		var save := ConfigFile.new()
		save.set_value("score", "best", best)
		save.save("user://best.cfg")

func hits(rect: Rect2) -> bool:
	var nearest := Vector2(clampf(BIRD_X, rect.position.x, rect.end.x), clampf(bird_y, rect.position.y, rect.end.y))
	return Vector2(BIRD_X, bird_y).distance_squared_to(nearest) <= RADIUS * RADIUS

func _physics_process(delta: float) -> void:
	if paused:
		return
	clock += delta
	flash = maxf(0.0, flash - delta * 2.0)
	if state != State.OVER:
		ground = fmod(ground + 180.0 * delta, 32.0)
	if state == State.READY:
		bird_y = 320.0 + sin(clock * 3.5) * 9.0
	elif state == State.PLAYING:
		velocity += 1250.0 * delta
		bird_y += velocity * delta
		spawn_time -= delta
		if spawn_time <= 0:
			pipes.append({"x": 500.0, "gap_y": randf_range(185.0, 450.0), "scored": false})
			spawn_time += 1.55
		for pipe in pipes:
			pipe.x -= 180.0 * delta
			if not pipe.scored and pipe.x + PIPE_W < BIRD_X:
				pipe.scored = true
				score += 1
			if hits(Rect2(pipe.x - 5, 0, PIPE_W + 10, pipe.gap_y - GAP / 2.0)) or hits(Rect2(pipe.x - 5, pipe.gap_y + GAP / 2.0, PIPE_W + 10, FLOOR_Y - pipe.gap_y - GAP / 2.0)):
				game_over()
				break
		while not pipes.is_empty() and pipes[0].x < -PIPE_W - 10:
			pipes.pop_front()
		if bird_y - RADIUS <= 0 or bird_y + RADIUS >= FLOOR_Y:
			game_over()
	elif state == State.OVER:
		death_time += delta
		velocity += 1250.0 * delta
		bird_y = minf(bird_y + velocity * delta, FLOOR_Y - RADIUS)
	queue_redraw()

func centered(label: String, y: float, size: int, tint := Color.WHITE) -> void:
	var x := (480 - font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x) / 2.0
	draw_string(font, Vector2(x + 2, y + 3), label, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(0.1, 0.2, 0.25, 0.3))
	draw_string(font, Vector2(x, y), label, HORIZONTAL_ALIGNMENT_LEFT, -1, size, tint)

func pipe_shape(x: float, y: float, height: float, upper: bool) -> void:
	draw_rect(Rect2(x + 4, y + 4, PIPE_W, height), Color(0.1, 0.3, 0.3, 0.18))
	draw_rect(Rect2(x, y, PIPE_W, height), Color("28584a"))
	draw_rect(Rect2(x + 3, y, PIPE_W - 6, height), Color("56bc68"))
	draw_rect(Rect2(x + 8, y, 10, height), Color("a6e678"))
	draw_rect(Rect2(x + PIPE_W - 14, y, 10, height), Color("36995b"))
	var cap_y := y + height - 25 if upper else y
	draw_rect(Rect2(x - 5, cap_y, PIPE_W + 10, 25), Color("28584a"))
	draw_rect(Rect2(x - 2, cap_y + 3, PIPE_W + 4, 18), Color("75d76d"))

func panel(rect: Rect2) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("fff8dc")
	style.set_corner_radius_all(18)
	style.shadow_color = Color(0.1, 0.25, 0.2, 0.2)
	style.shadow_size = 8
	style.shadow_offset = Vector2(0, 5)
	draw_style_box(style, rect)

func _draw() -> void:
	draw_rect(Rect2(0, 0, 480, 720), Color("70c9df"))
	draw_circle(Vector2(395, 105), 48, Color("ffe8a6"))
	for i in range(5):
		var cx := fposmod(float(i) * 145.0 - clock * 13.0, 690.0) - 100.0
		var cy := 145.0 + float(i % 3) * 85.0
		draw_circle(Vector2(cx, cy), 20, Color(1, 1, 1, 0.7))
		draw_circle(Vector2(cx + 25, cy - 10), 28, Color(1, 1, 1, 0.7))
		draw_circle(Vector2(cx + 55, cy), 21, Color(1, 1, 1, 0.7))
	for i in range(9):
		draw_circle(Vector2(float(i) * 75 - fposmod(clock * 22, 75), 635), 65, Color("9eddb6"))
	for pipe in pipes:
		pipe_shape(pipe.x, 0, pipe.gap_y - GAP / 2.0, true)
		pipe_shape(pipe.x, pipe.gap_y + GAP / 2.0, FLOOR_Y - pipe.gap_y - GAP / 2.0, false)
	var tilt := clampf(velocity / 850.0, -0.4, 1.1) if state != State.READY else -0.08
	draw_set_transform(Vector2(BIRD_X, bird_y), tilt)
	draw_circle(Vector2(1, 3), 20, Color("544533"))
	draw_circle(Vector2.ZERO, 18, Color("ffd34e"))
	draw_circle(Vector2(0, 6), 13, Color("ffe992"))
	var wing := sin(clock * 23.0) * 3.0 if state != State.OVER else 2.0
	draw_circle(Vector2(-9, wing + 4), 10, Color("dca13b"))
	draw_circle(Vector2(-10, wing + 2), 8, Color("fff0a2"))
	draw_circle(Vector2(8, -6), 9, Color("544533"))
	draw_circle(Vector2(9, -7), 7, Color.WHITE)
	draw_circle(Vector2(12, -6), 3, Color("253743"))
	draw_colored_polygon(PackedVector2Array([Vector2(13, 1), Vector2(31, 5), Vector2(14, 11)]), Color("ed8049"))
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(0, FLOOR_Y, 480, 80), Color("e9d59b"))
	draw_rect(Rect2(0, FLOOR_Y, 480, 8), Color("477d48"))
	draw_rect(Rect2(0, FLOOR_Y + 8, 480, 8), Color("a9df70"))
	for i in range(17):
		var gx := float(i) * 32.0 - ground
		draw_line(Vector2(gx, FLOOR_Y + 18), Vector2(gx + 14, FLOOR_Y + 29), Color("d2ba7e"), 6)
	centered("SPACE / CLICK TO FLAP", 699, 15, Color("5f684d"))
	if state == State.PLAYING:
		centered(str(score), 90, 64)
		draw_string(font, Vector2(20, 30), "BEST  " + str(best), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("28584a"))
	elif state == State.READY:
		centered("FLAPPY BIRD", 145, 48)
		centered("S K Y B O U N D", 180, 17, Color("28584a"))
		panel(Rect2(62, 400, 356, 142))
		centered("READY TO FLY?", 441, 24, Color("28584a"))
		centered("Space, Up, or click to start", 477, 19, Color("566c64"))
		centered("Best flight: " + str(best), 516, 17, Color("566c64"))
	elif state == State.OVER:
		draw_rect(Rect2(0, 0, 480, FLOOR_Y), Color(0.1, 0.2, 0.2, 0.22))
		centered("GAME OVER", 228, 44)
		panel(Rect2(70, 258, 340, 236))
		centered("SCORE", 303, 18, Color("566c64"))
		centered(str(score), 358, 52, Color("28584a"))
		centered("BEST  " + str(best), 398, 22, Color("566c64"))
		centered("Click or Space to retry", 455, 19, Color("28584a"))
	if paused:
		draw_rect(Rect2(0, 0, 480, FLOOR_Y), Color(0.1, 0.2, 0.2, 0.4))
		centered("PAUSED", 310, 42)
		centered("P or click to resume", 355, 21)
	if flash > 0:
		draw_rect(Rect2(0, 0, 480, 720), Color(1, 1, 1, flash))

