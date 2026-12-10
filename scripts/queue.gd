class_name Queue
extends RefCounted

var queue_contents = []
var queue_index:int

func _init():
	queue_index = 0
	
func size()->int:
	return queue_contents.size() - queue_index

func enqueue(element:Object):
	queue_contents.append(element)

func dequeue()->Object:
	var returnable = queue_contents[queue_index]
	queue_index +=1
	return returnable

func compress():
	var new_queue = []
	for i in range(queue_index, queue_contents.size()):
		new_queue.append(queue_contents[i])
	
	queue_contents.clear()
	queue_contents = new_queue
	queue_index = 0
