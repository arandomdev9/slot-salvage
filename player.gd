extends CharacterBody3D


const SPEED = 5.0
const JUMP_VELOCITY = 4.5

var lookDir = Vector3.ZERO
@onready var camera = $Camera3D
@onready var raycast = $Camera3D/RayCast3D
@onready var pauseScreen = $"../pauseScreen"
@onready var minigames = $"../minigames"
var mouseSens = 5
var paused = false
var speedMulti = 1.5
var inMinigame
var money = 5
var nextCrankUp = 5

var freezes = 0
var frozen = false
var firstSpinLook = false

var wheel1Num
var wheel2Num
var wheel3Num

var luck = 5

var luckCost = 150

var first = true

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(delta: float) -> void:
	# Add the gravity.
	
	if paused == false:
		if Input.is_action_just_pressed("ui_cancel") and is_on_floor():
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			paused = true
			pauseScreen.visible = true
		# Handle jump.
		if Input.is_action_just_pressed("ui_accept") and is_on_floor():
			velocity.y = JUMP_VELOCITY
		
		if Input.is_action_just_pressed("E"):
			if $"../upgradeScreen".visible == false:
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
				paused = true
				$"../upgradeScreen".visible = true

		# Get the input direction and handle the movement/deceleration.
		# As good practice, you should replace UI actions with custom gameplay actions.
		var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
		var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		if direction:
			velocity.x = direction.x * SPEED
			velocity.z = direction.z * SPEED
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)
			velocity.z = move_toward(velocity.z, 0, SPEED)

		rotateMouse(delta)
	else:
		mouseSens = $"../pauseScreen/HSlider".value
		if Input.is_action_just_pressed("E"):
			upgradeLeave()
		if firstSpinLook == true:
			var target_position = $"../StaticBody3D2".transform.origin
			var new_transform = transform.looking_at(target_position, Vector3.UP)
			transform  = transform.interpolate_with(new_transform, 1 * delta)
		elif Input.is_action_just_pressed("F"):
			freeze()
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		lookDir = event.relative * 0.01
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			if raycast.get_collider() == $"../StaticBody3D2/StaticBody3D" and paused == false:
				if first == true:
					firstSpin()
					first = false
				else:
					spinWheel()

func rotateMouse(delta):
	rotation.y += -lookDir.x * mouseSens * delta
	camera.rotation.x += -lookDir.y * mouseSens * delta
	camera.rotation.x = clamp(camera.rotation.x, -1, 1)
	lookDir = Vector2.ZERO

func spinWheel():
	nextCrankUp += -1
	if nextCrankUp <= 0:
		$"../UI/RichTextLabel6".visible = true
		await get_tree().create_timer(2).timeout
		$"../UI/RichTextLabel6".visible = false
		speedMulti += 0.5
		nextCrankUp = 5
	changeMoney(-5)
	$"../StaticBody3D2/StaticBody3D/AnimationPlayer".play("spin")
	await get_tree().create_timer(1.2).timeout
	var ovverride
	var num = randi_range(0, 100)
	print(num)
	if num <= luck:
		ovverride = randi_range(1, 8)
	else:
		ovverride = 0
	var a = 0.01
	var minigamePicked = minigames.get_children().pick_random()
	minigamePicked.get_child(2).value = 5
	minigamePicked.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	paused = true
	while minigamePicked.visible == true:
		$"../StaticBody3D2/wheel1".rotate_x(deg_to_rad(15))
		$"../StaticBody3D2/wheel2".rotate_x(deg_to_rad(15))
		$"../StaticBody3D2/wheel3".rotate_x(deg_to_rad(15))
		
		if frozen == false:
			minigamePicked.get_child(2).value += -a * speedMulti
		if minigamePicked.get_child(2).value <= 0:
			dead()
		await get_tree().create_timer(a).timeout
	for i in 221:
		if i < 80:
			$"../StaticBody3D2/wheel1".rotate_x(deg_to_rad(15))
		if i == 80:
			stopWheel($"../StaticBody3D2/wheel1", ovverride)
		if i < 140:
			$"../StaticBody3D2/wheel2".rotate_x(deg_to_rad(15))
		if i == 140:
			stopWheel($"../StaticBody3D2/wheel2", ovverride)
		if i < 220:
			$"../StaticBody3D2/wheel3".rotate_x(deg_to_rad(15))
		if i == 220:
			stopWheel($"../StaticBody3D2/wheel3", ovverride)
		await get_tree().create_timer(a).timeout
	await get_tree().create_timer(1).timeout
	if wheel1Num == wheel2Num and wheel2Num == wheel3Num:
		if wheel1Num == 8:
			changeMoney(1000)
			$"../UI/RichTextLabel4".visible = true
			await get_tree().create_timer(2).timeout
			$"../UI/RichTextLabel4".visible = false
		else:
			changeMoney(200)
			$"../UI/RichTextLabel3".visible = true
			await get_tree().create_timer(2).timeout
			$"../UI/RichTextLabel3".visible = false
	if money <= 0:
		$"../deathScreen2".visible = true
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func firstSpin():
	changeMoney(-5)
	$"../StaticBody3D2/StaticBody3D/AnimationPlayer".play("spin")
	await get_tree().create_timer(1.2).timeout
	paused = true
	firstSpinLook = true
	await get_tree().create_timer(1).timeout
	$"../StaticBody3D2/smokeSpawner".smoking = true
	$"../StaticBody3D2/CSGBox3D/AnimationPlayer".play("open")
	await get_tree().create_timer(3).timeout
	$"../UI/ColorRect".visible = true
	firstSpinLook = false
	await get_tree().create_timer(3).timeout
	$"../UI/ColorRect".visible = false
	var minigamePicked = minigames.get_children().pick_random()
	minigamePicked.get_child(2).value = 5
	$"../AudioStreamPlayer".play()
	minigamePicked.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	$"../UI/ColorRect2".visible = true
	while minigamePicked.visible == true:
		$"../StaticBody3D2/wheel1".rotate_x(deg_to_rad(15))
		$"../StaticBody3D2/wheel2".rotate_x(deg_to_rad(15))
		$"../StaticBody3D2/wheel3".rotate_x(deg_to_rad(15))
		
		if frozen == false:
			minigamePicked.get_child(2).value += -0.01
		if minigamePicked.get_child(2).value <= 0:
			dead()
		await get_tree().create_timer(0.01).timeout
	$"../UI/ColorRect2".visible = false
	var b = randi_range(1, 8)
	for i in 221:
		if i < 80:
			$"../StaticBody3D2/wheel1".rotate_x(deg_to_rad(15))
		if i == 80:
			stopWheel($"../StaticBody3D2/wheel1", b)
		if i < 140:
			$"../StaticBody3D2/wheel2".rotate_x(deg_to_rad(15))
		if i == 140:
			stopWheel($"../StaticBody3D2/wheel2", b)
		if i < 220:
			$"../StaticBody3D2/wheel3".rotate_x(deg_to_rad(15))
		if i == 220:
			stopWheel($"../StaticBody3D2/wheel3", b)
		await get_tree().create_timer(0.01).timeout
	await get_tree().create_timer(1).timeout
	if wheel1Num == wheel2Num and wheel2Num == wheel3Num:
		if wheel1Num == 8:
			changeMoney(1000)
			$"../UI/RichTextLabel4".visible = true
			await get_tree().create_timer(2).timeout
			$"../UI/RichTextLabel4".visible = false
		else:
			changeMoney(200)
			$"../UI/RichTextLabel3".visible = true
			await get_tree().create_timer(2).timeout
			$"../UI/RichTextLabel3".visible = false
	$"../UI/RichTextLabel5/AnimationPlayer".play("showUp")
	await get_tree().create_timer(3).timeout
	$"../UI/RichTextLabel5/AnimationPlayer".play("RESET")

func stopWheel(wheel, override):
	var num
	if override == 0:
		num = randi_range(1, 8)
	else:
		num = override
	var wheelRotating = true
	
	match num:
		1:
			while wheelRotating == true:
				wheel.rotate_x(deg_to_rad(15))
				if round(wheel.rotation_degrees.x) == -15:
					wheelRotating = false
				await get_tree().create_timer(0.01).timeout
		2:
			while wheelRotating == true:
				wheel.rotate_x(deg_to_rad(15))
				if round(wheel.rotation_degrees.x) == 30:
					wheelRotating = false
				await get_tree().create_timer(0.01).timeout
		3:
			while wheelRotating == true:
				wheel.rotate_x(deg_to_rad(15))
				if round(wheel.rotation_degrees.x) == 75:
					wheelRotating = false
				await get_tree().create_timer(0.01).timeout
		4:
			while wheelRotating == true:
				wheel.rotate_x(deg_to_rad(15))
				if round(wheel.rotation_degrees.x) == 120:
					wheelRotating = false
				await get_tree().create_timer(0.01).timeout
		5:
			while wheelRotating == true:
				wheel.rotate_x(deg_to_rad(15))
				if round(wheel.rotation_degrees.x) == 165:
					wheelRotating = false
				await get_tree().create_timer(0.01).timeout
		6:
			while wheelRotating == true:
				wheel.rotate_x(deg_to_rad(15))
				if round(wheel.rotation_degrees.x) == -150:
					wheelRotating = false
				await get_tree().create_timer(0.01).timeout
		7:
			while wheelRotating == true:
				wheel.rotate_x(deg_to_rad(15))
				if round(wheel.rotation_degrees.x) == -105:
					wheelRotating = false
				await get_tree().create_timer(0.01).timeout
		8:
			while wheelRotating == true:
				wheel.rotate_x(deg_to_rad(15))
				if round(wheel.rotation_degrees.x) == -60:
					wheelRotating = false
				await get_tree().create_timer(0.01).timeout
	if wheel == $"../StaticBody3D2/wheel1":
		wheel1Num = num
	elif wheel == $"../StaticBody3D2/wheel2":
		wheel2Num = num
	else:
		wheel3Num = num

func _unpause() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	paused = false
	pauseScreen.visible = false

func upgradeLeave() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	paused = false
	$"../upgradeScreen".visible = false

func minigameEnd() -> void:
	for i in minigames.get_children():
		i.visible = false
		i.resetGame()
	paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func dead():
	$"../AudioStreamPlayer".stop()
	minigameEnd()
	paused = true
	firstSpinLook = true
	await get_tree().create_timer(2).timeout
	$"../AudioStreamPlayer2".play()
	$"../UI/AnimatedSprite2D".play("default")
	await get_tree().create_timer(0.3).timeout
	$"../UI/AnimatedSprite2D".visible = true
	await get_tree().create_timer(1.5).timeout
	$"../AudioStreamPlayer2".stop()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	paused = true
	$"../deathScreen".visible = true


func _on_button_pressed() -> void:
	get_tree().reload_current_scene()

func changeMoney(value):
	money += value
	$"../UI/RichTextLabel".text = str(money)

func changeFreezes(value):
	freezes += value
	if freezes > 0:
		$"../UI/RichTextLabel2".visible = true
		$"../UI/Sprite2D2".visible = true
		$"../UI/RichTextLabel2".text = "      " + str(freezes) + "\n" + "F TO FREEZE"
	else:
		$"../UI/RichTextLabel2".visible = false
		$"../UI/Sprite2D2".visible = false

func freeze():
	if freezes > 0:
		changeFreezes(-1)
		$"../UI/freezeShown".visible = true
		frozen = true
		await get_tree().create_timer(3.0).timeout
		$"../UI/freezeShown".visible = false
		frozen = false


func freezeUpgrade() -> void:
	if money >= 50:
		changeMoney(-50)
		changeFreezes(1)


func increceLuck() -> void:
	if money >= luckCost:
		changeMoney(-luckCost)
		luck += 5
		luckCost = round(luckCost * 1.5)
		$"../upgradeScreen/Button3/RichTextLabel2".text = str(luckCost)
		$"../upgradeScreen/Button3/RichTextLabel".text = "Increces chance of a jackpot from " + str(luck) + "% to " + str(luck + 5) + "%"
