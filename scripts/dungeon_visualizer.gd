extends TileMapLayer

var dungeon_generator:Dungeon

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	dungeon_generator = Dungeon.new()
	dungeon_generator.set_constraints(Vector2i(3,3), Vector2i(7,5))
	dungeon_generator.determine_rooms(500)
	dungeon_generator.apply_rooms()
	for y in range(dungeon_generator.height):
		for x in range(dungeon_generator.width):
			if dungeon_generator.map[y][x] == 1:
				set_cell(Vector2i(x,y), 1, Vector2i(0,0))
			else:
				set_cell(Vector2i(x,y), 1, Vector2i(2,1))
	
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
