class_name Faction
extends RefCounted

var population:int
var individualSprite: Sprite2D
var individuals:Array[Individual]
var relationships = {}
var factionId:int

func _init(identifier:int, factionSize:int):
	factionId = identifier
	population = factionSize;

func flesh_out():
	pass

func add_faction_relationship(f:Faction):
	pass
