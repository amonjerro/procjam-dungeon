class_name Dungeon
extends RefCounted

class Room:
	var origin:Vector2i
	var dim:Vector2i

class RoomConstraints:
	var minSizeX:int
	var minSizeY:int
	var maxSizeX:int
	var maxSizeY:int

var height: int
var width: int
var map = []
var rooms:Array[Room]
var constraints:RoomConstraints
var generator:RandomNumberGenerator

func _init(h:int = 40, w:int = 60, genSeed:int = 9123849):
	generator = RandomNumberGenerator.new()
	generator.seed = genSeed
	height = h
	width = w
	for k in range(h):
		var row = []
		row.resize(w)
		row.fill(0)
		map.append(row)

func detect_room_collision(r1:Room, r2:Room)->bool:
	return (r1.origin.x < r2.origin.x + r2.dim.x and 
	r1.origin.x + r1.dim.x > r2.origin.x and
	r1.origin.y < r2.origin.y + r2.dim.y and
	r1.origin.y + r1.dim.y > r2.origin.y)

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
	return room

func set_constraints(minSize:Vector2i, maxSize:Vector2i):
	constraints = RoomConstraints.new()
	constraints.maxSizeX = maxSize.x
	constraints.maxSizeY = maxSize.y
	constraints.minSizeX = minSize.x
	constraints.minSizeY = minSize.y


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
			

func apply_rooms():
	for room in rooms:
		for y in range(room.dim.y):
			for x in range(room.dim.x):
				map[room.origin.y+y][room.origin.x+x] = 1
