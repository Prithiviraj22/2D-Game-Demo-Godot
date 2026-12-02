extends Node2D

const WORLD_SIZE := Vector2(960, 720)
const TILE_SIZE := 16
const GRASS_TILE: Texture2D = preload("res://assets/mystic_woods/sprites/tilesets/grass.png")
const PLAINS_ATLAS: Texture2D = preload("res://assets/mystic_woods/sprites/tilesets/plains.png")
const DECOR_ATLAS: Texture2D = preload("res://assets/mystic_woods/sprites/tilesets/decor_16x16.png")
const OBJECTS_ATLAS: Texture2D = preload("res://assets/mystic_woods/sprites/objects/objects.png")
const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const SLIME_SCRIPT = preload("res://scripts/slime.gd")

var world_sort: Node2D
var player: CharacterBody2D
var slime: CharacterBody2D
var health_label: Label
var message_label: Label
var sign_position := Vector2(300, 300)

func _ready() -> void:
    _register_inputs()
    world_sort = Node2D.new()
    world_sort.name = "YSortedWorld"
    world_sort.y_sort_enabled = true
    add_child(world_sort)

    _add_decorations()
    _create_player()
    _create_slime()
    _create_hud()
    queue_redraw()

func _register_inputs() -> void:
    _register_key_action("move_up", [KEY_W, KEY_UP])
    _register_key_action("move_down", [KEY_S, KEY_DOWN])
    _register_key_action("move_left", [KEY_A, KEY_LEFT])
    _register_key_action("move_right", [KEY_D, KEY_RIGHT])
    _register_key_action("attack", [KEY_SPACE])
    _register_key_action("interact", [KEY_E])
    _register_key_action("restart", [KEY_R])
    var mouse := InputEventMouseButton.new()
    mouse.button_index = MOUSE_BUTTON_LEFT
    InputMap.action_add_event("attack", mouse)

func _register_key_action(action_name: String, key_codes: Array) -> void:
    if not InputMap.has_action(action_name):
        InputMap.add_action(action_name)
    for key_code in key_codes:
        var key_event := InputEventKey.new()
        key_event.physical_keycode = key_code
        InputMap.action_add_event(action_name, key_event)

func _create_player() -> void:
    player = CharacterBody2D.new()
    player.name = "Player"
    player.set_script(PLAYER_SCRIPT)
    player.set("world_size", WORLD_SIZE)
    player.position = Vector2(250, 360)
    player.add_to_group("player")
    world_sort.add_child(player)

func _create_slime() -> void:
    slime = CharacterBody2D.new()
    slime.name = "Slime"
    slime.set_script(SLIME_SCRIPT)
    slime.set("target", player)
    slime.set("world_size", WORLD_SIZE)
    slime.position = Vector2(375, 360)
    slime.add_to_group("enemies")
    world_sort.add_child(slime)

func _add_decorations() -> void:
    # Tree atlas region is a clean, non-watermarked 48x48 sprite in the free pack.
    for pos in [
        Vector2(80, 120), Vector2(160, 220), Vector2(270, 135),
        Vector2(570, 115), Vector2(720, 165), Vector2(860, 230),
        Vector2(90, 475), Vector2(195, 565), Vector2(330, 500),
        Vector2(570, 535), Vector2(770, 500), Vector2(885, 580)
    ]:
        _add_tree(pos)
    _add_sign(sign_position)
    _add_rock(Vector2(688, 270))
    _add_rock(Vector2(748, 316))

func _add_tree(pos: Vector2) -> void:
    var tree_root := Node2D.new()
    tree_root.name = "Tree"
    tree_root.position = pos
    world_sort.add_child(tree_root)

    var sprite := Sprite2D.new()
    sprite.texture = OBJECTS_ATLAS
    sprite.region_enabled = true
    sprite.region_rect = Rect2(0, 80, 48, 48)
    sprite.centered = true
    sprite.offset = Vector2(0, -20)
    sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    tree_root.add_child(sprite)

    var body := StaticBody2D.new()
    body.position = Vector2(0, -5)
    tree_root.add_child(body)
    var collision := CollisionShape2D.new()
    var shape := RectangleShape2D.new()
    shape.size = Vector2(12, 10)
    collision.shape = shape
    collision.position = Vector2(0, -1)
    body.add_child(collision)

func _add_sign(pos: Vector2) -> void:
    var sign_root := Node2D.new()
    sign_root.name = "Signpost"
    sign_root.position = pos
    world_sort.add_child(sign_root)
    var sprite := Sprite2D.new()
    sprite.texture = OBJECTS_ATLAS
    sprite.region_enabled = true
    sprite.region_rect = Rect2(0, 0, 16, 16)
    sprite.centered = true
    sprite.offset = Vector2(0, -6)
    sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    sign_root.add_child(sprite)

func _add_rock(pos: Vector2) -> void:
    var rock := Sprite2D.new()
    rock.name = "Rock"
    rock.texture = OBJECTS_ATLAS
    rock.region_enabled = true
    rock.region_rect = Rect2(0, 16, 16, 16)
    rock.centered = true
    rock.position = pos
    rock.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    world_sort.add_child(rock)

func _create_hud() -> void:
    var canvas := CanvasLayer.new()
    canvas.name = "HUD"
    add_child(canvas)

    var panel := PanelContainer.new()
    panel.position = Vector2(7, 7)
    panel.custom_minimum_size = Vector2(214, 53)
    canvas.add_child(panel)

    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation", 1)
    panel.add_child(column)

    var title := Label.new()
    title.text = "MYSTIC WOODS"
    title.add_theme_font_size_override("font_size", 10)
    column.add_child(title)

    health_label = Label.new()
    health_label.text = "HP: 5/5   SLIME: 3 HP"
    health_label.add_theme_font_size_override("font_size", 9)
    column.add_child(health_label)

    var controls := Label.new()
    controls.text = "WASD / arrows: Move   SPACE / Click: Slash"
    controls.add_theme_font_size_override("font_size", 7)
    column.add_child(controls)

    message_label = Label.new()
    message_label.position = Vector2(20, 246)
    message_label.size = Vector2(440, 18)
    message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    message_label.add_theme_font_size_override("font_size", 8)
    message_label.text = "Find the slime, or press E beside the sign."
    canvas.add_child(message_label)

func _process(_delta: float) -> void:
    if not is_instance_valid(player):
        return
    var hp := int(player.get("health"))
    var slime_hp := "defeated"
    if is_instance_valid(slime) and not slime.is_queued_for_deletion():
        slime_hp = str(int(slime.get("health")))
    health_label.text = "HP: %d/5   SLIME: %s HP" % [hp, slime_hp]

    if hp <= 0:
        message_label.text = "You were defeated. Press R to restart."
    elif not is_instance_valid(slime) or slime.is_queued_for_deletion():
        message_label.text = "Slime defeated! Explore the woods or press R to restart."
    elif str(player.get("last_message")) != "":
        message_label.text = str(player.get("last_message"))
    else:
        message_label.text = "Find the slime, or press E beside the sign."

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("restart"):
        get_tree().reload_current_scene()

func _draw() -> void:
    # Base grass is the actual 16x16 Mystic Woods grass tile.
    for y in range(0, int(WORLD_SIZE.y), TILE_SIZE):
        for x in range(0, int(WORLD_SIZE.x), TILE_SIZE):
            draw_texture_rect(GRASS_TILE, Rect2(x, y, TILE_SIZE, TILE_SIZE), false)

    # Main dirt trail and a short vertical branch.
    draw_rect(Rect2(0, 336, WORLD_SIZE.x, 48), Color("#785a43"))
    draw_rect(Rect2(416, 160, 48, 448), Color("#785a43"))
    for y in range(0, int(WORLD_SIZE.y), TILE_SIZE):
        for x in range(0, int(WORLD_SIZE.x), TILE_SIZE):
            var on_path := (y >= 336 and y < 384) or (x >= 416 and x < 464 and y >= 160 and y < 608)
            if on_path:
                # This crop comes from the clean dirt/ground section of plains.png, away from its premium watermark.
                draw_texture_rect_region(PLAINS_ATLAS, Rect2(x, y, TILE_SIZE, TILE_SIZE), Rect2(0, 128, 16, 16))
            elif ((x * 3 + y * 7) % 19 == 0):
                # Scatter subtle grass tufts from the 16x16 decoration sheet.
                draw_texture_rect_region(DECOR_ATLAS, Rect2(x, y, TILE_SIZE, TILE_SIZE), Rect2(0, 0, 16, 16))

    # Pond and highlights are simple drawn water because this free pack's water sheets carry premium marks.
    draw_circle(Vector2(720, 282), 46, Color("#286b80"))
    draw_circle(Vector2(720, 278), 41, Color("#438eaa"))
    draw_circle(Vector2(709, 267), 8, Color(0.55, 0.83, 0.87, 0.5))
    draw_circle(Vector2(735, 293), 5, Color(0.55, 0.83, 0.87, 0.4))

    draw_rect(Rect2(0, 0, WORLD_SIZE.x, 4), Color("#245238"))
    draw_rect(Rect2(0, WORLD_SIZE.y - 4, WORLD_SIZE.x, 4), Color("#245238"))
    draw_rect(Rect2(0, 0, 4, WORLD_SIZE.y), Color("#245238"))
    draw_rect(Rect2(WORLD_SIZE.x - 4, 0, 4, WORLD_SIZE.y), Color("#245238"))
