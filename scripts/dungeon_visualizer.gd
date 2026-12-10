extends TileMapLayer

@export var factionLayer : TileMapLayer
@export var MapSettings : Map_Generation_Settings

var dungeon_generator:Dungeon

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_build_dungeon()
	_prune_dungeon()
	_paint_map()
	_generate_factions()
	_paint_factions()
	
func _generate_factions():
	dungeon_generator.seed_factions(MapSettings.FactionMinPop, MapSettings.FactionMaxPop)
	for index in dungeon_generator.factionRooms:
		var r = dungeon_generator.rooms[index]
		dungeon_generator.propagate_faction(r)

func _paint_map():
	for y in range(dungeon_generator.height):
		for x in range(dungeon_generator.width):
			if dungeon_generator.map[y][x] == 1:
				set_cell(Vector2i(x,y), 1, Vector2i(0,0))
			else:
				set_cell(Vector2i(x,y), 1, Vector2i(2,1))

func _paint_factions():
	for room in dungeon_generator.rooms:
		if room.faction == null:
			continue
		for y in range(room.dim.y):
			for x in range(room.dim.x):
				factionLayer.set_cell(
					Vector2i(x+room.origin.x, y+room.origin.y), 
					0, Vector2i(0,0), 
					room.faction.factionId)

func _build_dungeon():
	dungeon_generator = Dungeon.new(
		MapSettings.MapHeight,
		MapSettings.MapWidth,
		MapSettings.MaxFactions)
	dungeon_generator.set_constraints(
		Vector2i(MapSettings.MinRoomWidth,MapSettings.MinRoomHeight), 
		Vector2i(MapSettings.MaxRoomWidth,MapSettings.MaxRoomHeight), 
		MapSettings.MaxRoomConnections)
	dungeon_generator.determine_rooms(MapSettings.RoomAttempts)
	dungeon_generator.connect_neighbors()
	dungeon_generator.apply_rooms()
	dungeon_generator.apply_connections()

func _prune_dungeon():
	# Identify map regions
	var map_sections = {}
	for i in range(dungeon_generator.rooms.size()):
		var area = dungeon_generator.flood_fill(dungeon_generator.rooms[i].center,2)
		if area > 0:
			map_sections[i] = area
	
	# Connect the disconnected regions
	var max_area = -1
	var main_room:int
	for k in map_sections.keys():
		if map_sections[k] > max_area:
			max_area = map_sections[k]
			main_room = k
	for k in map_sections.keys():
		if k == main_room:
			continue
		dungeon_generator.rooms[k].connections += 1
		dungeon_generator.determine_room_neighbors(dungeon_generator.rooms[k], false, false)
	dungeon_generator.apply_connections()
	dungeon_generator.apply_rooms()
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
