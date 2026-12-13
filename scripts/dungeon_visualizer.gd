extends TileMapLayer

@export var factionLayer : TileMapLayer
@export var MapSettings : Map_Generation_Settings

var dungeon_generator:Dungeon



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	make_dungeon()

func make_dungeon():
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
				_paint_ground(x,y)
			else:
				_paint_wall(x,y)

func _paint_wall(x:int,y:int):
	var generator = RandomNumberGenerator.new()
	if y == 0 and x == 0:
		# Top Left Corner
		if dungeon_generator.map[y+2][x+1] > 0:
			set_cell(Vector2i(x,y), 1, Vector2i(1,0))
	
	# Top Row
	if y == 0:
		if dungeon_generator.map[y+2][x] > 0:
			set_cell(Vector2i(x,y), 1, Vector2i(2,0))
			return
		else:
			var roll = generator.randi()%16
			if roll==0:
				set_cell(Vector2i(x,y), 1, Vector2i(0,2))
				return
			elif roll == 7:
				set_cell(Vector2i(x,y), 1, Vector2i(0,1))
				return
			else:
				set_cell(Vector2i(x,y), 1, Vector2i(0,0))
				return
	# Bottom row
	if y == dungeon_generator.height-1:
		if dungeon_generator.map[y-1][x] > 0:
			set_cell(Vector2i(x,y), 1, Vector2i(2,2))
			return
		else:
			var roll = generator.randi()%16
			if roll==0:
				set_cell(Vector2i(x,y), 1, Vector2i(0,2))
				return
			elif roll == 7:
				set_cell(Vector2i(x,y), 1, Vector2i(0,1))
				return
			else:
				set_cell(Vector2i(x,y), 1, Vector2i(0,0))
				return
	# Left column
	if x == 0:
		if dungeon_generator.map[y][x+1] > 0:
			set_cell(Vector2i(x,y), 1, Vector2i(1,1))
			return
		else:
			var roll = generator.randi()%16
			if roll==0:
				set_cell(Vector2i(x,y), 1, Vector2i(0,2))
				return
			elif roll == 7:
				set_cell(Vector2i(x,y), 1, Vector2i(0,1))
				return
			else:
				set_cell(Vector2i(x,y), 1, Vector2i(0,0))
				return
	
	# Left column
	if x == dungeon_generator.width-1:
		if dungeon_generator.map[y][x-1] > 0:
			set_cell(Vector2i(x,y), 1, Vector2i(3,1))
			return
		else:
			var roll = generator.randi()%16
			if roll==0:
				set_cell(Vector2i(x,y), 1, Vector2i(0,2))
				return
			elif roll == 7:
				set_cell(Vector2i(x,y), 1, Vector2i(0,1))
				return
			else:
				set_cell(Vector2i(x,y), 1, Vector2i(0,0))
				return

	# Somewhere in the middle
	if y > 0 and x > 0:
		if dungeon_generator.map[y-1][x] > 0:
			if dungeon_generator.map[y][x-1] > 0:
				set_cell(Vector2i(x,y), 1, Vector2i(4,0))
				return
			elif dungeon_generator.map[y][x+1] > 0:
				set_cell(Vector2i(x,y), 1, Vector2i(5,0))
				return
			else:
				set_cell(Vector2i(x,y), 1, Vector2i(2,2))
				return
		
		if y < dungeon_generator.height-3:
			if (dungeon_generator.map[y+2][x] > 0 and dungeon_generator.map[y+1][x] == 0
				and dungeon_generator.map[y][x-1] > 0):
				set_cell(Vector2i(x,y), 1, Vector2i(4,1))
				return
			if (dungeon_generator.map[y+2][x] > 0 and dungeon_generator.map[y+1][x] == 0
				and dungeon_generator.map[y+1][x-1] > 0):
				set_cell(Vector2i(x,y), 1, Vector2i(4,1))
				return
			if (dungeon_generator.map[y+2][x] > 0 and dungeon_generator.map[y+1][x] == 0
				and dungeon_generator.map[y][x-1] > 0):
				set_cell(Vector2i(x,y), 1, Vector2i(4,1))
				return
			elif(dungeon_generator.map[y+2][x] > 0 and dungeon_generator.map[y+1][x] == 0
				and dungeon_generator.map[y+1][x+1] > 0):
				set_cell(Vector2i(x,y), 1, Vector2i(5,1))
				return
			elif(dungeon_generator.map[y+2][x] > 0 and dungeon_generator.map[y+1][x] == 0):
				set_cell(Vector2i(x,y), 1, Vector2i(2,0))
				return
		
		if dungeon_generator.map[y][x-1] > 0:
			# Check if self a corner
			if dungeon_generator.map[y+1][x] > 0:
				set_cell(Vector2i(x,y), 1, Vector2i(9,4))
				return
			# Check if below is a corner
			elif dungeon_generator.map[y+2][x] > 0:
				set_cell(Vector2i(x,y), 1, Vector2i(4,1))
				return
			else:
				set_cell(Vector2i(x,y), 1, Vector2i(3,1))
				return
		if dungeon_generator.map[y][x+1] > 0:
			# Check if self a corner
			if dungeon_generator.map[y+1][x] > 0:
				set_cell(Vector2i(x,y), 1, Vector2i(11,4))
				return
			# Check if below is a corner
			elif dungeon_generator.map[y+2][x] > 0:
				set_cell(Vector2i(x,y), 1, Vector2i(5,1))
				return
			else:
				set_cell(Vector2i(x,y), 1, Vector2i(1,1))
				return
		
		if (dungeon_generator.map[y-1][x] == 0 and 
			dungeon_generator.map[y+1][x] == 0 and
			dungeon_generator.map[y][x+1] == 0 and dungeon_generator.map[y][x-1] == 0):
				#Check for corner cases
				if dungeon_generator.map[y-1][x-1] > 0:
					set_cell(Vector2i(x,y), 1, Vector2i(3,2))
					return
				if dungeon_generator.map[y-1][x+1] > 0:
					set_cell(Vector2i(x,y), 1, Vector2i(1,2))
					return
					
				if dungeon_generator.map[y+1][x-1] > 0:
					set_cell(Vector2i(x,y), 1, Vector2i(3,1))
					return
				if dungeon_generator.map[y+1][x+1] > 0:
					set_cell(Vector2i(x,y), 1, Vector2i(1,1))
					return
				
				if y < dungeon_generator.height-3:
					if dungeon_generator.map[y+2][x-1] > 0:
						set_cell(Vector2i(x,y), 1, Vector2i(3,0))
						return
					if dungeon_generator.map[y+2][x+1] > 0:
						set_cell(Vector2i(x,y), 1, Vector2i(1,0))
						return
					
				
				var roll = generator.randi()%128
				if roll==0:
					set_cell(Vector2i(x,y), 1, Vector2i(0,2))
					return
				elif roll == 7 or roll == 15:
					set_cell(Vector2i(x,y), 1, Vector2i(0,1))
					return
				else:
					set_cell(Vector2i(x,y), 1, Vector2i(0,0))
					return
	
	set_cell(Vector2i(x,y), 1, Vector2i(4,3))

func _paint_ground(x:int,y:int):
	if dungeon_generator.map[y-1][x] == 0:
		if dungeon_generator.map[y][x-1] == 0:
			set_cell(Vector2i(x,y), 1, Vector2i(4,4),1)
			return
		else:
			set_cell(Vector2i(x,y), 1, Vector2i(2,4))
			return
	elif dungeon_generator.map[y][x-1] == 0:
		set_cell(Vector2i(x,y), 1, Vector2i(2,4),1)
		return
	elif dungeon_generator.map[y-1][x-1] == 0:
		set_cell(Vector2i(x,y), 1, Vector2i(5,4))
		return
	else:
		var generator = RandomNumberGenerator.new()
		var roll = generator.randi()%8
		if roll==0:
			set_cell(Vector2i(x,y), 1, Vector2i(1,4))
			return
		elif roll == 7:
			set_cell(Vector2i(x,y), 1, Vector2i(6,3))
			return
		else:
			set_cell(Vector2i(x,y), 1, Vector2i(0,4))
			return

func _paint_factions():
	factionLayer.clear()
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
	dungeon_generator.eliminate_regions()
	
	#Eliminate spaces that are too thin
	dungeon_generator.eliminate_blocks()
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_control_outgoing_regen_signal() -> void:
	print("Received signal")
	make_dungeon()
