extends CharacterBody2D

var world_size := Vector2(960, 720)
var speed := 92.0
var health := 5
var max_health := 5
var last_message := ""
var facing := "down"
var facing_left := false
var attack_timer := 0.0
var invulnerability_timer := 0.0
var sprite: AnimatedSprite2D

const PLAYER_SHEET: Texture2D = preload("res://assets/mystic_woods/sprites/characters/player.png")

func _ready() -> void:
    collision_layer = 1
    collision_mask = 1
    _make_collision()
    _make_animated_sprite()
    var camera := Camera2D.new()
    camera.name = "Camera2D"
    camera.limit_left = 0
    camera.limit_top = 0
    camera.limit_right = int(world_size.x)
    camera.limit_bottom = int(world_size.y)
    camera.position_smoothing_enabled = true
    camera.position_smoothing_speed = 7.0
    add_child(camera)
    camera.make_current()

func _make_collision() -> void:
    var collision := CollisionShape2D.new()
    var shape := RectangleShape2D.new()
    shape.size = Vector2(12, 9)
    collision.shape = shape
    collision.position = Vector2(0, -3)
    add_child(collision)

func _make_animated_sprite() -> void:
    sprite = AnimatedSprite2D.new()
    sprite.name = "AnimatedSprite2D"
    sprite.sprite_frames = _build_frames()
    sprite.position = Vector2(0, -20)
    sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    add_child(sprite)
    sprite.play("idle_down")

func _build_frames() -> SpriteFrames:
    var frames := SpriteFrames.new()
    if frames.has_animation("default"):
        frames.remove_animation("default")
    _add_row(frames, "idle_down", 0, 6, true, 5.0)
    _add_row(frames, "idle_right", 1, 6, true, 5.0)
    _add_row(frames, "idle_up", 2, 6, true, 5.0)
    _add_row(frames, "walk_down", 3, 6, true, 10.0)
    _add_row(frames, "walk_right", 4, 6, true, 10.0)
    _add_row(frames, "walk_up", 5, 6, true, 10.0)
    _add_row(frames, "attack_down", 6, 4, false, 13.0)
    _add_row(frames, "attack_right", 7, 4, false, 13.0)
    _add_row(frames, "attack_up", 8, 4, false, 13.0)
    _add_row(frames, "death", 9, 3, false, 7.0)
    return frames

func _add_row(frames: SpriteFrames, anim_name: String, row: int, frame_count: int, looping: bool, fps: float) -> void:
    frames.add_animation(anim_name)
    frames.set_animation_loop(anim_name, looping)
    frames.set_animation_speed(anim_name, fps)
    for column in range(frame_count):
        var frame := AtlasTexture.new()
        frame.atlas = PLAYER_SHEET
        frame.region = Rect2(column * 48, row * 48, 48, 48)
        frames.add_frame(anim_name, frame)

func _physics_process(delta: float) -> void:
    last_message = ""
    attack_timer = maxf(0.0, attack_timer - delta)
    invulnerability_timer = maxf(0.0, invulnerability_timer - delta)

    if health <= 0:
        velocity = Vector2.ZERO
        if sprite.animation != "death":
            sprite.play("death")
        return

    var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
    if direction.length() > 0.08:
        _update_facing(direction)
    velocity = direction * speed
    move_and_slide()
    position.x = clampf(position.x, 10.0, world_size.x - 10.0)
    position.y = clampf(position.y, 10.0, world_size.y - 10.0)

    if Input.is_action_just_pressed("attack") and attack_timer <= 0.0:
        _attack()
    elif Input.is_action_just_pressed("interact"):
        if global_position.distance_to(Vector2(300, 300)) < 46.0:
            last_message = "The sign reads: Greenwood Trail — watch for slimes!"
        else:
            last_message = "Nothing to interact with nearby."

    if attack_timer <= 0.0:
        var next_animation := ("walk_" if direction.length() > 0.08 else "idle_") + facing
        if sprite.animation != next_animation or not sprite.is_playing():
            sprite.play(next_animation)
    sprite.flip_h = facing_left

func _update_facing(direction: Vector2) -> void:
    if absf(direction.x) > absf(direction.y):
        facing = "right"
        facing_left = direction.x < 0.0
    else:
        facing = "down" if direction.y > 0.0 else "up"
        facing_left = false

func _attack() -> void:
    attack_timer = 0.34
    sprite.flip_h = facing_left
    sprite.play("attack_" + facing)
    last_message = "Slash!"
    var forward := Vector2.DOWN
    match facing:
        "up": forward = Vector2.UP
        "right": forward = Vector2.LEFT if facing_left else Vector2.RIGHT
        "down": forward = Vector2.DOWN
    for target in get_tree().get_nodes_in_group("enemies"):
        if not is_instance_valid(target) or target.is_queued_for_deletion():
            continue
        var offset: Vector2 = target.global_position - global_position
        if offset.length() < 52.0 and (offset.length() < 0.01 or offset.normalized().dot(forward) > -0.15):
            target.call("take_damage", 1, forward)

func take_damage(amount: int) -> void:
    if invulnerability_timer > 0.0 or health <= 0:
        return
    health = maxi(0, health - amount)
    invulnerability_timer = 0.9
    last_message = "Ouch! You were hit."
