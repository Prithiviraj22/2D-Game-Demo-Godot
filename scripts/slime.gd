extends CharacterBody2D

var world_size := Vector2(960, 720)
var target: Node2D
var speed := 42.0
var health := 3
var attack_cooldown := 0.0
var hurt_timer := 0.0
var facing := "down"
var facing_left := false
var sprite: AnimatedSprite2D

const SLIME_SHEET: Texture2D = preload("res://assets/mystic_woods/sprites/characters/slime.png")

func _ready() -> void:
    collision_layer = 1
    collision_mask = 1
    add_to_group("enemies")
    var collision := CollisionShape2D.new()
    var shape := RectangleShape2D.new()
    shape.size = Vector2(14, 10)
    collision.shape = shape
    collision.position = Vector2(0, -2)
    add_child(collision)
    sprite = AnimatedSprite2D.new()
    sprite.name = "AnimatedSprite2D"
    sprite.sprite_frames = _build_frames()
    sprite.position = Vector2(0, -8)
    sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    add_child(sprite)
    sprite.play("idle_down")

func _build_frames() -> SpriteFrames:
    var frames := SpriteFrames.new()
    if frames.has_animation("default"):
        frames.remove_animation("default")
    _add_row(frames, "idle_down", 0, 4, true, 5.0)
    _add_row(frames, "idle_right", 1, 4, true, 5.0)
    _add_row(frames, "idle_up", 2, 4, true, 5.0)
    _add_row(frames, "walk_down", 3, 7, true, 9.0)
    _add_row(frames, "walk_right", 4, 7, true, 9.0)
    _add_row(frames, "walk_up", 5, 7, true, 9.0)
    _add_row(frames, "attack_down", 6, 7, false, 10.0)
    _add_row(frames, "attack_right", 7, 7, false, 10.0)
    _add_row(frames, "attack_up", 8, 7, false, 10.0)
    _add_row(frames, "hurt_down", 9, 3, false, 9.0)
    _add_row(frames, "hurt_right", 10, 3, false, 9.0)
    _add_row(frames, "hurt_up", 11, 3, false, 9.0)
    _add_row(frames, "death", 12, 6, false, 8.0)
    return frames

func _add_row(frames: SpriteFrames, anim_name: String, row: int, frame_count: int, looping: bool, fps: float) -> void:
    frames.add_animation(anim_name)
    frames.set_animation_loop(anim_name, looping)
    frames.set_animation_speed(anim_name, fps)
    for column in range(frame_count):
        var frame := AtlasTexture.new()
        frame.atlas = SLIME_SHEET
        frame.region = Rect2(column * 32, row * 32, 32, 32)
        frames.add_frame(anim_name, frame)

func _physics_process(delta: float) -> void:
    attack_cooldown = maxf(0.0, attack_cooldown - delta)
    hurt_timer = maxf(0.0, hurt_timer - delta)
    if health <= 0:
        queue_free()
        return

    if not is_instance_valid(target) or int(target.get("health")) <= 0:
        velocity = Vector2.ZERO
        _play_animation("idle_down")
        return

    var offset: Vector2 = target.global_position - global_position
    if offset.length() < 170.0:
        if absf(offset.x) > absf(offset.y):
            facing = "right"
            facing_left = offset.x < 0.0
        else:
            facing = "down" if offset.y >= 0.0 else "up"
            facing_left = false
        if offset.length() > 25.0:
            velocity = offset.normalized() * speed
            move_and_slide()
            _play_animation("walk_" + facing)
        else:
            velocity = Vector2.ZERO
            _play_animation("idle_" + facing)
            if attack_cooldown <= 0.0:
                target.call("take_damage", 1)
                attack_cooldown = 1.1
    else:
        velocity = Vector2.ZERO
        _play_animation("idle_" + facing)

    position.x = clampf(position.x, 10.0, world_size.x - 10.0)
    position.y = clampf(position.y, 10.0, world_size.y - 10.0)
    sprite.flip_h = facing_left

func _play_animation(animation_name: String) -> void:
    if sprite.animation != animation_name or not sprite.is_playing():
        sprite.play(animation_name)
    sprite.flip_h = facing_left

func take_damage(amount: int, knockback: Vector2 = Vector2.ZERO) -> void:
    health = maxi(0, health - amount)
    hurt_timer = 0.2
    global_position += knockback * 10.0
    if health <= 0:
        sprite.play("death")
