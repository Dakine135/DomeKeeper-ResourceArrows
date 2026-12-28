extends Control
# Arrows at the edge of one player's screen towards resources that are out of view.
# Based on OffScreenResourceIndicators by Abevol and Gelulacus, GPL-3.0. See CREDITS.md.

const Targets := preload("res://mods-unpacked/Dakine135-ResourceArrows/resource_targets.gd")
const REACH := 3.0            # screen widths from the middle of the view
const REFRESH := 0.25         # seconds between searches for targets
const MERGE := 12.0           # world pixels; arrows of one kind closer than this become one
const MOST := 40
const INSET := 14.0           # world pixels from the screen edge, so arrows are not cut off
const ICON := 14.0            # largest side of the picture, in world pixels

var canvas: CanvasLayer         # the PlayerCanvas, which knows its player
var targets: Array[Targets.Target] = []
var arrows: Array[Sprite2D] = []
var wait := 0.0

static var pointer: Texture2D


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if pointer == null:
		pointer = Targets.own_picture("Indicator")


func _process(delta: float) -> void:
	var used := 0
	if can_show():
		wait -= delta
		if wait <= 0.0:
			wait = REFRESH
			targets = Targets.collect(get_tree(), Keepers.getKeeper(canvas.playerId).teamId)
		used = place_arrows()
	else:
		wait = 0.0
	for i in range(used, arrows.size()):
		arrows[i].hide()


func can_show() -> bool:
	var player_id: String = canvas.playerId
	if not Keepers.hasKeeper(player_id) or not is_instance_valid(Level.map) or not is_instance_valid(Level.viewports):
		return false
	var keeper = Keepers.getKeeper(player_id)
	return (is_instance_valid(keeper) and not keeper.isInsideDome and not keeper.isInsideStation
			and is_instance_valid(Level.viewports.getPlayerCam(player_id)))


func place_arrows() -> int:
	var world: Viewport = Level.viewports.getPlayerCam(canvas.playerId).get_viewport()
	var to_canvas := size / world.get_visible_rect().size
	var to_screen := world.get_canvas_transform()
	var pixel: float = to_screen.get_scale().x * to_canvas.x      # a world pixel on this canvas
	var middle := size * 0.5
	var reach := middle - Vector2.ONE * INSET * pixel
	var near := []
	for target in targets:
		var at: Vector2 = (to_screen * target.position) * to_canvas
		if not Rect2(Vector2.ZERO, size).has_point(at) and at.distance_to(middle) <= size.x * REACH:
			near.append([at.distance_squared_to(middle), at, target])
	near.sort_custom(func(a, b): return a[0] < b[0])

	var taken := {}      # kind -> places at the edge
	var used := 0
	for entry in near:
		var way: Vector2 = entry[1] - middle
		var edge := middle + way * minf(reach.x / maxf(absf(way.x), 0.001), reach.y / maxf(absf(way.y), 0.001))
		var target: Targets.Target = entry[2]
		var others: Array = taken.get_or_add(target.kind, [])
		if others.any(func(p): return p.distance_to(edge) < MERGE * pixel):
			continue
		others.append(edge)
		show_arrow(used, edge, way.angle(), pixel, target)
		used += 1
		if used == MOST:
			break
	return used


func show_arrow(index: int, at: Vector2, angle: float, pixel: float, target: Targets.Target) -> void:
	if index == arrows.size():
		arrows.append(new_arrow())
	var arrow := arrows[index]
	arrow.position = at
	arrow.rotation = angle
	arrow.scale = Vector2.ONE * pixel
	var icon: Sprite2D = arrow.get_child(0)
	icon.rotation = -angle
	icon.texture = target.texture
	var side := maxf(target.texture.get_width(), target.texture.get_height())
	icon.scale = Vector2.ONE * minf(0.438, ICON / maxf(side, 1.0))
	icon.material = Style.spriteShader if target.styled else null
	arrow.show()


func new_arrow() -> Sprite2D:
	var arrow := Sprite2D.new()
	arrow.texture = pointer
	arrow.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	arrow.material = Style.spriteShader
	var icon := Sprite2D.new()
	icon.position = Vector2(-10, 0)
	arrow.add_child(icon)
	arrow.add_to_group("unstyled")      # both already have their material
	icon.add_to_group("unstyled")
	add_child(arrow)
	return arrow
