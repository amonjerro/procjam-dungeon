class_name Dungeon
extends RefCounted

class Room:
	var origin:Vector2i
	var dim:Vector2i
	var center:Vector2i
	var neighbors:Array[Room]
	var connections:int
	
	func get_center()->Vector2i:
		return Vector2i(origin.x+(dim.x)/2, origin.y+(dim.y/2))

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
		
var height: int
var width: int
var map = []
var rooms:Array[Room]
var constraints:RoomConstraints
var generator:RandomNumberGenerator

func _init(h:int = 40, w:int = 60, genSeed:int = 276):
	generator = RandomNumberGenerator.new()
	#generator.seed = genSeed
	height = h
	width = w
	for k in range(h):
		var row = []
		row.resize(w)
		row.fill(0)
		map.append(row)

func detect_room_collision(r1:Room, r2:Room)->bool:
	return (r1.origin.x < r2.origin.x + r2.dim.x + 1 and 
	r1.origin.x + r1.dim.x + 1 > r2.origin.x and
	r1.origin.y < r2.origin.y + r2.dim.y + 1 and
	r1.origin.y + r1.dim.y + 1 > r2.origin.y)

func build_room()->Room:
	var room = Room.new()
	var maxOriginX = width-2-constraints.maxSizeX
	var maxOriginY = height-2-constraints.maxSizeY
	var xOr = generator.randi()%maxOriginX+1
	var yOr = generator.randi()%maxOriginY+1
	var sizeX = generator.randi()%(constraints.maxSizeX-constraints.minSizeX)+constraints.minSizeX
	var sizeY = generator.randi()%(constraints.maxSizeY-constraints.minSizeY)+constraints.minSizeY
	room.origin = Vector2i(xOr, yOr)
	room.dim = Vector2i(sizeX, sizeY)
	room.center = room.get_center()
	room.connections = generator.randi()%constraints.maxNeighbors+1
	return room

func set_constraints(minSize:Vector2i, maxSize:Vector2i, maxNeighbors:int):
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
		var existing_neighbors = rooms[i].neighbors.size()
		# This room has already been connected
		if(existing_neighbors == rooms[i].connections):
			continue
		var heap = Heap.new()
		
		#Calculate neighbor distances
		for j in range(rooms.size()):
			if i == j:
				#Don't check self
				continue
			if rooms[j].neighbors.size() == rooms[j].connections:
				#Don't check already fully connected rooms
				continue
			if rooms[j].neighbors.find(rooms[i]) > -1:
				#Don't redundantly connect rooms
				continue
			var dist = RoomDistance.new(rooms[j])
			dist.manhattan(rooms[i])
			heap.append(dist)
		
		if heap.get_size() == 0:
			# There are no available rooms to connect to
			return

		for k in range(min(rooms[i].connections, heap.get_size()) - existing_neighbors):
			# Connect these rooms
			var neighbor = heap.get_element(k).room
			neighbor.neighbors.append(rooms[i])
			rooms[i].neighbors.append(neighbor)
			
		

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
			map[corner_point.y][corner_point.x] = 2

func _make_corridor(from:Vector2i, to:Vector2i):
	if from.x < to.x:
		for x in range(from.x, to.x):
			map[from.y][x] = 2
	else:
		for x in range(to.x, from.x):
			map[from.y][x] = 2
	
	if from.y < to.y:
		for y in range(from.y, to.y):
			map[y][from.x] = 2
	else:
		for y in range(to.y, from.y):
			map[y][from.x] = 2

func flood_fill(starting_location:Vector2i, value:int):
	var horizon = []
	map[starting_location.y][starting_location.x] = value
	if map[starting_location.y-1][starting_location.x] != 0:
		horizon.append(Vector2i(starting_location.x,starting_location.y-1))
	if map[starting_location.y+1][starting_location.x] != 0:
		horizon.append(Vector2i(starting_location.x,starting_location.y+1))
	if map[starting_location.y][starting_location.x-1] != 0:
		horizon.append(Vector2i(starting_location.x-1,starting_location.y))
	if map[starting_location.y][starting_location.x+1] != 0:
		horizon.append(Vector2i(starting_location.x+1,starting_location.y))
	
	while horizon.size() > 0:
		print(horizon.size())
		var current = horizon.pop_back()
		map[current.y][current.x] = value
		if map[current.y-1][current.x] == 1:
			horizon.append(Vector2i(current.x,current.y-1))
		if map[current.y+1][current.x] == 1:
			horizon.append(Vector2i(current.x,current.y+1))
		if map[current.y][current.x-1] == 1:
			horizon.append(Vector2i(current.x-1,current.y))
		if map[current.y][current.x+1] == 1:
			horizon.append(Vector2i(current.x+1,current.y))
