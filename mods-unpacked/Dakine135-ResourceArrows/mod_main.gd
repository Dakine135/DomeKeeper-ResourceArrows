extends Node
# Adds the resource arrows to every player's own screen.
# Nothing in the game is replaced, and nothing is sent over the network.

const PLAYER_CANVAS := "res://stages/level/PlayerCanvas.gd"
const ResourceArrows := preload("res://mods-unpacked/Dakine135-ResourceArrows/resource_arrows.gd")


func _ready() -> void:
	get_tree().node_added.connect(_on_node_added)


func _on_node_added(node: Node) -> void:
	if not node is CanvasLayer:
		return
	var script: Script = node.get_script()
	# Deferred: the node is still being set up at this point.
	if script and script.resource_path == PLAYER_CANVAS:
		_attach.call_deferred(node)


# Behind everything else on the player's own HUD.
func _attach(canvas: CanvasLayer) -> void:
	if not is_instance_valid(canvas) or canvas.has_node("AreaLimiter/ResourceArrows"):
		return
	var arrows: Control = ResourceArrows.new()
	arrows.name = "ResourceArrows"
	arrows.canvas = canvas
	var area := canvas.get_node("AreaLimiter")
	area.add_child(arrows)
	area.move_child(arrows, 0)
