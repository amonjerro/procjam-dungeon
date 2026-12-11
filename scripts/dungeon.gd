class_name Dungeon
extends RefCounted

class Room:
	var origin:Vector2i
	var dim:Vector2i
	var center:Vector2i
	var neighbors:Array[Room]
	var connections:int
	var faction:Faction = null
	var maxOccupancy:int
	func get_center()->Vector2i:
		return Vector2i(origin.x+(dim.x/2), origin.y+(dim.y/2))
	func calculate_occupancy():
		maxOccupancy = int((dim.x*dim.y)/3)

class RoomConstraints:
	var minSizeX:int
	var minSizeY:int
	var maxSizeX:int
	var maxSizeY:int
	var maxNeighbors:int

class RoomDistance:
	var room:Room
	var comparable:int
	func _init(r:Room):
		room = r
	
	func manhattan(other:Room):
		comparable = abs(other.center.x - room.center.x)+abs(other.center.y-room.center.y)

var factionCount: int
var factionRooms: Array[int]
var height: int
var width: int
var map = []
var rooms:Array[Room]
var constraints:RoomConstraints
var generator:RandomNumberGenerator

func _init(h:int = 40, w:int = 60, factions:int = 0,genSeed:int = 276):
	generator = RandomNumberGenerator.new()
	#generator.seed = genSeed
	height = h
	width = w
	factionCount = factions
	for k in range(h):
		var row = []
		row.resize(w)
		row.fill(0)
		map.append(row)

func detect_room_collision(r1:Room, r2:Room)->bool:
	return (r1.origin.x < r2.origin.x + r2.dim.x + 2 and 
	r1.origin.x + r1.dim.x + 2 > r2.origin.x and
	r1.origin.y < r2.origin.y + r2.dim.y + 3 and
	r1.origin.y + r1.dim.y + 3 > r2.origin.y)

func build_room()->Room:
	var room = Room.new()
	var maxOriginX = width-2-constraints.maxSizeX
	var maxOriginY = height-2-constraints.maxSizeY
	var xOr = generator.randi()%maxOriginX+2
	var yOr = generator.randi()%maxOriginY+2
	var sizeX = generator.randi()%(constraints.maxSizeX-constraints.minSizeX)+constraints.minSizeX
	var sizeY = generator.randi()%(constraints.maxSizeY-constraints.minSizeY)+constraints.minSizeY
	room.origin = Vector2i(xOr, yOr)
	room.dim = Vector2i(sizeX, sizeY)
	room.center = room.get_center()
	room.connections = generator.randi()%constraints.maxNeighbors+1
	room.calculate_occupancy()
	return room

func set_constraints(minSize:Vector2i, maxSize:Vector2i, maxNeighbors:int):
	print(minSize)
	print(maxSize)
	constraints = RoomConstraints.new()
	constraints.maxSizeX = maxSize.x
	constraints.maxSizeY = maxSize.y
	constraints.minSizeX = minSize.x
	constraints.minSizeY = minSize.y
	constraints.maxNeighbors = maxNeighbors


func determine_rooms(attempts:int):
	for i in range(attempts):
		var collision = false
		var newRoom = build_room()
		for room in rooms:
			if detect_room_collision(room, newRoom):
				collision = true
				break
				
		if collision:
			continue
		
		rooms.append(newRoom)
			

func connect_neighbors():
	for i in range(rooms.size()):
		determine_room_neighbors(rooms[i])

func determine_room_neighbors(r:Room, pick_head:bool = true, ignore_fully_connected:bool = true):
	var existing_neighbors = r.neighbors.size()
	# This room has already been connected
	if(existing_neighbors == r.connections):
		return
	var heap = Heap.new()
	
	#Calculate neighbor distances
	for j in range(rooms.size()):
		if r.center.x == rooms[j].center.x and r.center.y == rooms[j].center.y:
			#Don't check self
			continue
		if ignore_fully_connected and rooms[j].neighbors.size() == rooms[j].connections:
			#Don't check fully-connected rooms
			continue
		if rooms[j].neighbors.find(r) > -1:
			#Don't redundantly connect rooms
			continue
		var dist = RoomDistance.new(rooms[j])
		dist.manhattan(r)
		heap.append(dist)
	
	if heap.get_size() == 0:
		# There are no available rooms to connect to
		return
	
	if pick_head:
		for k in range(min(r.connections, heap.get_size()) - existing_neighbors):
			# Connect these rooms
			var neighbor = heap.get_element(k).room
			neighbor.neighbors.append(r)
			r.neighbors.append(neighbor)
	else:
		for k in range(min(r.connections, heap.get_size()) - existing_neighbors, 0, -1):
			# Connect these rooms
			var neighbor = heap.get_element(k).room
			neighbor.neighbors.append(r)
			r.neighbors.append(neighbor)

func apply_rooms():
	for room in rooms:
		for y in range(room.dim.y):
			for x in range(room.dim.x):
				map[room.origin.y+y][room.origin.x+x] = 1

func apply_connections():
	for room in rooms:
		for n in room.neighbors:
			var corner_point:Vector2i
			if (n.center.y < room.center.y and n.center.x > room.center.x) or (n.center.x < room.center.x and n.center.y > room.center.y):
				corner_point = Vector2i(max(room.center.x, n.center.x), max(room.center.y, n.center.y))	
			else:
				corner_point = Vector2i(min(room.center.x, n.center.x), max(room.center.y, n.center.y))
			_make_corridor(n.center, corner_point)
			_make_corridor(room.center, corner_point)
			map[corner_point.y][corner_point.x] = 1

func _make_corridor(from:Vector2i, to:Vector2i):
	if from.x < to.x:
		for x in range(from.x, to.x):
			map[from.y][x] = 1
	else:
		for x in range(to.x, from.x):
			map[from.y][x] = 1
	
	if from.y < to.y:
		for y in range(from.y, to.y):
			map[y][from.x] = 1
	else:
		for y in range(to.y, from.y):
			map[y][from.x] = 1

func flood_fill(starting_location:Vector2i, value:int)->int:
	var horizon = []
	if map[starting_location.y][starting_location.x] == value:
		return 0
	var flood_size = 1
	map[starting_location.y][starting_location.x] = value
	if map[starting_location.y-1][starting_location.x] == 1:
		horizon.append(Vector2i(starting_location.x,starting_location.y-1))
	if map[starting_location.y+1][starting_location.x] == 1:
		horizon.append(Vector2i(starting_location.x,starting_location.y+1))
	if map[starting_location.y][starting_location.x-1] == 1:
		horizon.append(Vector2i(starting_location.x-1,starting_location.y))
	if map[starting_location.y][starting_location.x+1] == 1:
		horizon.append(Vector2i(starting_location.x+1,starting_location.y))
	
	while horizon.size() > 0:
		var current = horizon.pop_back()
		map[current.y][current.x] = value
		flood_size += 1
		if map[current.y-1][current.x] == 1:
			horizon.append(Vector2i(current.x,current.y-1))
		if map[current.y+1][current.x] == 1:
			horizon.append(Vector2i(current.x,current.y+1))
		if map[current.y][current.x-1] == 1:
			horizon.append(Vector2i(current.x-1,current.y))
		if map[current.y][current.x+1] == 1:
			horizon.append(Vector2i(current.x+1,current.y))
	return flood_size


func seed_factions(minPopSize:int,maxPopSize:int):
	print(factionCount)
	var visited_indeces = []
	for i in range(factionCount):
		var random_index = generator.randi()%(rooms.size()-1)
		while random_index in visited_indeces:
			random_index = generator.randi()%(rooms.size()-1)
		visited_indeces.append(random_index)
		var factionSize = generator.randi()%(maxPopSize-minPopSize)+minPopSize
		rooms[random_index].faction = Faction.new(i, factionSize)
		factionRooms.append(random_index)
		
func propagate_faction(factionHeadquarters:Room):
	var lookingForHome = factionHeadquarters.faction.population - factionHeadquarters.maxOccupancy
	if lookingForHome <= 0:
		# Small faction, ig
		return
	var horizon = Queue.new()
	for room in factionHeadquarters.neighbors:
		if room.faction == null:
			horizon.enqueue(room)
	
	while horizon.size() > 0 and lookingForHome > 0:
		var currentRoom = horizon.dequeue()
		currentRoom.faction = factionHeadquarters.faction
		lookingForHome -= currentRoom.maxOccupancy
		for neighbor in currentRoom.neighbors:
			if neighbor.faction == null:
				horizon.enqueue(neighbor)

func eliminate_regions():
	var map_sections = {}
	for i in range(rooms.size()):
		var area = flood_fill(rooms[i].center,2)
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
		rooms[k].connections += 1
		determine_room_neighbors(rooms[k], false, false)
	apply_connections()
	apply_rooms()

func count_neighboring_walls(x:int, y:int)->int:
	var result = 0
	result += 1 if map[y][x-1] == 0 else 0
	result += 1 if map[y][x+1] == 0 else 0
	result += 1 if map[y-1][x] == 0 else 0
	result += 1 if map[y+1][x] == 0 else 0
	return result

func horizontally_isolated(x,y)->bool:
	return map[y][x-1] > 0 and map[y][x+1] > 0 and map[y-1][x] == 0 and map[y+1][x] == 0

func vertically_isolated(x,y)->bool:
	return map[y][x-1] == 0 and map[y][x+1] == 0 and map[y-1][x] > 0 and map[y+1][x] > 0

func double_height(x,y)->bool:
	if y < height-3 and y > 2:
		return map[y+2][x] > 0 and map[y-1][x] > 0 and map[y][x] == 0
	else:
		return false
func fully_isolated(x,y)->bool:
	return map[y][x-1] > 0 and map[y][x+1] > 0 and map[y-1][x] > 0 and map[y+1][x] > 0

func eliminate_blocks():
	for y in range(1, height-1):
		for x in range(1, width-1):
			var count = count_neighboring_walls(x,y)
			if count == 1 or vertically_isolated(x,y) or horizontally_isolated(x,y) or fully_isolated(x,y):
				map[y][x] = 1
			elif double_height(x,y):
				map[y][x] = 1
