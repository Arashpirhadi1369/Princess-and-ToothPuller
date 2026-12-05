extends Node2D
## Rebuildable castle rooms with safe obstacles, hiding spots and magical floor hazards.

const DYNAMIC_SCRIPT = preload("res://scripts/room_dynamic.gd")

const WALK_AREA: Rect2 = Rect2(65.0, 125.0, 1150.0, 535.0)
const ROOM_BACKGROUNDS = [
	preload("res://art/world_v24/rooms/princess_bedroom.png"),
	preload("res://art/world_v24/rooms/candy_garden.png"),
	preload("res://art/world_v24/rooms/mystic_library.png"),
	preload("res://art/world_v24/rooms/mirror_hall.png"),
	preload("res://art/world_v24/rooms/tooth_castle.png")
]
const PROP_TEXTURES = {
	"bed": preload("res://art/world_v24/props/bed.png"),
	"shelf": preload("res://art/world_v24/props/shelf.png"),
	"table": preload("res://art/world_v24/props/table.png"),
	"plant": preload("res://art/world_v24/props/plant.png"),
	"sofa": preload("res://art/world_v24/props/sofa.png"),
	"chest": preload("res://art/world_v24/props/chest.png"),
	"candy": preload("res://art/world_v24/props/candy.png"),
	"mirror": preload("res://art/world_v24/props/mirror.png"),
	"tooth": preload("res://art/world_v24/props/tooth.png"),
	"dresser": preload("res://art/world_v24/props/dresser.png")
}
const DOOR_CLOSED_TEXTURE = preload("res://art/world_v24/props/exit_closed.png")
const DOOR_OPEN_TEXTURE = preload("res://art/world_v24/props/exit_open.png")

var obstacles: Array[Rect2] = []
var decorations: Array[Dictionary] = []
var solid_nodes: Array[StaticBody2D] = []
var hide_spots: Array[Dictionary] = []
var hazards: Array = []
var nearby_spot: int = -1
var decorative_clock: float = 0.0
var hazard_clock: float = 0.0
var exit_open: bool = false
var exit_position: Vector2 = Vector2(1153.0, 166.0)
var theme_index: int = 0
var hazard_kind: String = "damage"
var boss_warning_pos: Vector2 = Vector2.ZERO
var boss_warning_progress: float = 0.0
var boss_warning_active: bool = false
var dynamic_layer: Node2D
var reduced_visual_fx: bool = false


func _ready() -> void:
	dynamic_layer = DYNAMIC_SCRIPT.new()
	dynamic_layer.name = "RoomDynamicFX"
	dynamic_layer.set("room", self)
	add_child(dynamic_layer)


func configure_level(level: Dictionary) -> void:
	for body in solid_nodes:
		remove_child(body)
		body.queue_free()
	solid_nodes.clear()
	obstacles.clear()
	decorations.clear()
	hide_spots.clear()
	hazards = level.get("hazards", [])
	hazard_kind = str(level.get("hazard_kind", "damage"))
	boss_warning_active = false
	theme_index = int(level.get("theme", 0))
	exit_position = level.get("exit", Vector2(1153.0, 166.0))
	exit_open = false
	hazard_clock = 0.0
	nearby_spot = -1
	for spot in level.get("hides", []):
		hide_spots.append({"name": "پناهگاه", "at": spot})
	for wall in [Rect2(28,88,35,610),Rect2(1217,88,35,610),Rect2(28,88,1224,37),Rect2(28,661,1224,38)]:
		_add_solid(wall)
	for spec in level.get("props", []):
		_add_prop(str(spec[0]), spec[1])
	queue_redraw()
	if dynamic_layer != null:
		dynamic_layer.queue_redraw()


func _add_prop(kind: String, rect: Rect2) -> void:
	decorations.append({"kind": kind, "rect": rect})
	_add_solid(rect)


func _add_solid(rect: Rect2) -> void:
	obstacles.append(rect)
	var body := StaticBody2D.new()
	body.name = "Solid_%d" % obstacles.size()
	body.position = rect.get_center()
	body.collision_layer = 1
	body.collision_mask = 0
	var collider := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	collider.shape = shape
	body.add_child(collider)
	add_child(body)
	solid_nodes.append(body)


func hazard_at(point: Vector2) -> bool:
	if hazard_kind == "sticky":
		return false
	for spec in hazards:
		if point.distance_to(spec[0]) < float(spec[1]) + 15.0 and hazard_is_active():
			return true
	return false


func slow_at(point: Vector2) -> bool:
	if hazard_kind != "sticky":
		return false
	for spec in hazards:
		if point.distance_to(spec[0]) < float(spec[1]) + 16.0:
			return true
	return false


func set_boss_warning(at: Vector2, progress: float, enabled: bool) -> void:
	boss_warning_pos = at
	boss_warning_progress = progress
	boss_warning_active = enabled
	if dynamic_layer != null:
		dynamic_layer.queue_redraw()


func hazard_is_active() -> bool:
	# A predictable interval leaves time for the player to cross.
	return fmod(hazard_clock, 4.0) < 2.1


func is_walk_blocked(point: Vector2, margin: float = 0.0) -> bool:
	if not WALK_AREA.grow(-margin).has_point(point):
		return true
	for rect in obstacles:
		if rect.grow(margin).has_point(point):
			return true
	return false


func set_exit_open(enabled: bool) -> void:
	exit_open = enabled
	queue_redraw()


func find_hiding_spot(at: Vector2) -> int:
	for i in range(hide_spots.size()):
		if at.distance_to(hide_spots[i]["at"]) < 58.0:
			return i
	return -1


func has_line_of_sight(a: Vector2, b: Vector2) -> bool:
	for rect in obstacles:
		if rect.has_point(a) or rect.has_point(b):
			continue
		if _line_crosses_rect(a, b, rect):
			return false
	return true


func _line_crosses_rect(a: Vector2, b: Vector2, rect: Rect2) -> bool:
	if rect.has_point(a) or rect.has_point(b):
		return true
	var tl: Vector2 = rect.position
	var tr: Vector2 = Vector2(rect.end.x, rect.position.y)
	var br: Vector2 = rect.end
	var bl: Vector2 = Vector2(rect.position.x, rect.end.y)
	var edges: Array[Vector2] = [tl, tr, br, bl, tl]
	for i in range(4):
		if Geometry2D.segment_intersects_segment(a, b, edges[i], edges[i + 1]) != null:
			return true
	return false


func _process(delta: float) -> void:
	hazard_clock += delta
	decorative_clock += delta
	if decorative_clock > (0.22 if reduced_visual_fx else 0.12):
		decorative_clock = 0.0
		if dynamic_layer != null:
			dynamic_layer.queue_redraw()


func _draw() -> void:
	# One poster-inspired PNG backdrop per stage keeps rendering cheap on mobile.
	# Collision is still built exclusively from the original Rect2 prop geometry.
	var room_texture: Texture2D = ROOM_BACKGROUNDS[clampi(theme_index, 0, ROOM_BACKGROUNDS.size() - 1)]
	draw_texture_rect(room_texture, Rect2(0.0, 0.0, 1280.0, 720.0), false)

	# Stage props are standalone transparent assets; replacing images does not alter hitboxes.
	for prop in decorations:
		_draw_prop(str(prop["kind"]), prop["rect"])

	# Dedicated magic-door artwork; a sparkle ring signals when it unlocks.
	var door_texture: Texture2D = DOOR_OPEN_TEXTURE if exit_open else DOOR_CLOSED_TEXTURE
	draw_texture_rect(door_texture, Rect2(1114.0, 118.0, 92.0, 79.0), false)
	if exit_open:
		draw_arc(Vector2(1159.0, 162.0), 48.0, 0.0, TAU, 48, Color("#ffdc62", 0.84), 4.0)




func _draw_prop(kind: String, r: Rect2) -> void:
	# Texture source is a generated 520x330 PNG with transparency and soft shadow.
	# A modest 6 px overhang is cosmetic; physics uses the unchanged Rect2.
	if not PROP_TEXTURES.has(kind):
		# Visible fallback for any unknown future object type.
		draw_rect(r, Color("#e5a4d2"))
		return
	var texture: Texture2D = PROP_TEXTURES[kind]
	draw_texture_rect(texture, r.grow(6.0), false)
