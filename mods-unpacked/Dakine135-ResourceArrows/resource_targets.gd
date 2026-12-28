extends RefCounted
# What the off-screen arrows may point to: only things that have already been uncovered.
# Based on OffScreenResourceIndicators by Abevol and Gelulacus, GPL-3.0. See CREDITS.md.

const MOD_ID := "Dakine135-ResourceArrows"
const PICTURES := "res://mods-unpacked/Dakine135-ResourceArrows/resource_icons/"

const ORE := ["iron", "sand", "water", "nest"]
# Set to false by the game once the cave has been emptied.
const CAVE_FLAGS := ["hasMushroom", "hasBomb", "hasDrone", "hasHelmet", "hasSeed", "hasScanner", "hasEgg", "hasSkeleton"]
const SPRITES := ["SocketedGizmo", "Sprite", "Sprite2D", "ResourceSprite", "Background", "Sprites/Sprite", "CageSprite",
		"%Skeleton3D", "%Drillmother", "%Egg", "%Lamp"]
const GAME_PICTURES := {
	"Seed": "res://content/gadgets/mineraltree/seeddrop.png",
	"SeedCave": "res://content/gadgets/mineraltree/seeddrop.png",
	"Drillbot": "res://content/gadgets/drillbot/drillbot.png",
	"TeleportCave": "res://content/caves/teleportcave/portal_single.png",
	"RelicChamber": "res://content/map/chamber/relic/artifact_socketed.png",
}
const OWN_PICTURES := ["CobaltCave", "IronTreeCave", "WaterCave", "MushroomCave"]
const REAL_COLOURS := ["DroneCave", "MushroomCave", "PortalCave", "ScannerCave"]      # not palette pictures

static var pictures := {}


class Target:
	var kind: String
	var position: Vector2
	var texture: Texture2D
	var styled: bool


# The settings file is mod_configs/Dakine135-ResourceArrows/default.json in the game's user folder.
static func settings() -> Dictionary:
	var config = ModLoaderConfig.get_current_config(MOD_ID)
	return config.data if config else {}


static func collect(tree: SceneTree, team: String) -> Array[Target]:
	var found: Array[Target] = []
	var wanted := settings()
	var hidden: Array = Array(str(wanted.get("hide", "")).to_lower().split(",", false)).map(func(s): return s.strip_edges())
	if wanted.get("show_ore", true):
		for tile in Level.map.tiles.values():
			if is_instance_valid(tile) and tile.type in ORE:
				add(found, hidden, tile, tile.type)
	if wanted.get("show_drops", true):
		for item in tree.get_nodes_in_group("carryable"):
			if is_free_item(item, team):
				add(found, hidden, item, kind_of(item))
	if wanted.get("show_caves", true):
		for cave in tree.get_nodes_in_group("cave"):
			if cave.isRevealed() and cave.is_visible_in_tree() and has_something(cave):
				add(found, hidden, cave, kind_of(cave))
	if wanted.get("show_chambers", true):
		for chamber in tree.get_nodes_in_group("chamber"):
			if chamber.isRevealed() and chamber.is_visible_in_tree() and chamber.currentState != chamber.State.EMPTY:
				add(found, hidden, chamber, kind_of(chamber))
	return found


static func add(found: Array[Target], hidden: Array, node: Node2D, kind: String) -> void:
	if kind.to_lower() in hidden or node.is_queued_for_deletion():
		return
	var target := Target.new()
	target.kind = kind
	target.position = middle_of(node)
	target.texture = picture_of(node, kind)
	target.styled = not kind in REAL_COLOURS
	found.append(target)


static func kind_of(node: Node) -> String:
	return node.scene_file_path.get_file().get_basename()


# Not "visible": a game client hides every item that is outside its own screen.
static func is_free_item(item: Node, team: String) -> bool:
	return (item is Carryable and not item.forceHide and not item.isCarried() and not item.independent
			and (item.teamId == "" or item.teamId == team))


static func has_something(cave: Node) -> bool:
	for flag in CAVE_FLAGS:
		if flag in cave:
			return cave.get(flag)
	var ores := cave.find_children("*", "Sprite2D", true, false).filter(func(n): return "taken" in n)
	if kind_of(cave) == "CobaltCave" or not ores.is_empty():
		return ores.any(func(n): return not n.taken and not n.is_queued_for_deletion())
	return true


static func middle_of(node: Node2D) -> Vector2:
	for path in ["FocusMarker", "Usable", "AlphaMap"]:
		var spot := node.get_node_or_null(path) as Node2D
		if spot:
			return node.to_global(spot.position)
	return node.global_position


static func picture_of(node: Node, kind: String) -> Texture2D:
	if not is_instance_valid(pictures.get(kind)):
		if kind in OWN_PICTURES:
			pictures[kind] = own_picture(kind)
		elif GAME_PICTURES.has(kind) and ResourceLoader.exists(GAME_PICTURES[kind]):
			pictures[kind] = load(GAME_PICTURES[kind])
		else:
			pictures[kind] = sprite_picture(node)
		if pictures[kind] == null:
			pictures[kind] = own_picture("Unknown")
	return pictures[kind]


# Read as plain files, so the mod needs no imported copies.
static func own_picture(file: String) -> Texture2D:
	var image := Image.new()
	image.load_png_from_buffer(FileAccess.get_file_as_bytes(PICTURES + file + ".png"))
	return ImageTexture.create_from_image(image)


static func sprite_picture(node: Node) -> Texture2D:
	for path in SPRITES:
		var sprite := node.get_node_or_null(path)
		if sprite is AnimatedSprite2D and sprite.sprite_frames:
			return sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
		if sprite is Sprite2D and sprite.texture:
			if sprite.hframes * sprite.vframes == 1:
				return sprite.texture
			var part := AtlasTexture.new()
			part.atlas = sprite.texture
			var frame := Vector2(sprite.texture.get_size()) / Vector2(sprite.hframes, sprite.vframes)
			part.region = Rect2(Vector2(sprite.frame_coords) * frame, frame)
			return part
	return null
