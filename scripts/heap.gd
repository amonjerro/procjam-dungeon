class_name Heap
extends RefCounted

var size:int
var contents = []
var indeces: Array[int]

func _init():
	size = 0

func get_size():
	return size

func append(element:Object):
	size += 1
	contents.append(element)
	var heap_size = contents.size()
	if (heap_size == 1):
		# This is sorted, no need to swim
		return
	
	var index = heap_size-1
	while index > 0:
		var parent_index = (index-1)/2
		var parent_value = contents[parent_index].get("comparable")
		if element.get("comparable") >= parent_value:
			# This heap is sorted
			break
		# Switch the elements
		var temp = contents[parent_index]
		contents[parent_index] = contents[index]
		contents[index] = temp
		index = parent_index

func get_element(index:int):
	return contents[index]
