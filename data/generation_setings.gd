## This class stores the parameters that govern all the procedural generation
## happening for this dungeon-creation system.
## Author: Eduardo Escudero

class_name Map_Generation_Settings
extends Resource

@export var FactionMinPop:int
@export var FactionMaxPop:int
@export var MaxFactions:int
@export var RoomAttempts:int
@export var MapWidth:int
@export var MapHeight:int
@export var MinRoomWidth:int
@export var MaxRoomWidth:int
@export var MinRoomHeight:int
@export var MaxRoomHeight:int
@export var MaxRoomConnections:int
