extends Control

signal outgoing_regen_signal()

@export var dataObject : Map_Generation_Settings

@onready var minWidthRange = $"Menu/PanelContainer/MarginContainer/Main Container/VBoxContainer/GridContainer/MinWidthVal"
@onready var maxWidthRange = $"Menu/PanelContainer/MarginContainer/Main Container/VBoxContainer/GridContainer/MaxWidthVal"
@onready var minHeightRange = $"Menu/PanelContainer/MarginContainer/Main Container/VBoxContainer/GridContainer/MinHeightVal"
@onready var maxHeightRange = $"Menu/PanelContainer/MarginContainer/Main Container/VBoxContainer/GridContainer/MaxHeightVal"
@onready var roomAttempts = $"Menu/PanelContainer/MarginContainer/Main Container/VBoxContainer/AttemptsCount"
@onready var connectionCount = $"Menu/PanelContainer/MarginContainer/Main Container/VBoxContainer/ConnectionsCount"
@onready var factionCount = $"Menu/PanelContainer/MarginContainer/Main Container/VBoxContainer2/FactionCount"
@onready var maxPop = $"Menu/PanelContainer/MarginContainer/Main Container/VBoxContainer2/MaxPopValue"

var movementTween:Tween
var uiVisible:bool

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	uiVisible = true
	minWidthRange.value = dataObject.MinRoomWidth
	maxWidthRange.value = dataObject.MaxRoomWidth
	minHeightRange.value = dataObject.MinRoomHeight
	maxHeightRange.value = dataObject.MaxRoomHeight
	roomAttempts.value = dataObject.RoomAttempts
	connectionCount.value = dataObject.MaxRoomConnections
	factionCount.value = dataObject.MaxFactions
	maxPop.value = dataObject.FactionMaxPop
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_regen_button_pressed() -> void:
	outgoing_regen_signal.emit()


func _on_hide_pressed() -> void:
	if movementTween:
		movementTween.kill()
	
	movementTween = create_tween()
	movementTween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	if uiVisible:
		# Hide the UI
		uiVisible = false
		movementTween.tween_property(self, "position", Vector2(1265,0),0.4)

	else:
		# Show the UI
		uiVisible = true
		movementTween.tween_property(self, "position", Vector2(1048,0), 0.4)


func _on_min_width_val_value_changed(value: float) -> void:
	dataObject.MinRoomWidth = int(value)
	if dataObject.MaxRoomWidth <= dataObject.MinRoomWidth:
		dataObject.MaxRoomWidth = dataObject.MinRoomWidth+1
		maxWidthRange.value = dataObject.MaxRoomWidth


func _on_max_width_val_value_changed(value: float) -> void:
	dataObject.MaxRoomWidth = int(value)
	if dataObject.MaxRoomWidth <= dataObject.MinRoomWidth and dataObject.MinRoomWidth > minWidthRange.min_value:
		dataObject.MinRoomWidth = dataObject.MaxRoomWidth-1
		minWidthRange.value = dataObject.MinRoomWidth
	elif dataObject.MinRoomWidth <= minWidthRange.min_value and dataObject.MaxRoomWidth <= dataObject.MaxRoomWidth:
		dataObject.MaxRoomWidth = dataObject.MinRoomWidth+1
		maxWidthRange.value = dataObject.MaxRoomWidth

func _on_min_height_val_value_changed(value: float) -> void:
	dataObject.MinRoomHeight = int(value)
	if dataObject.MaxRoomHeight <= dataObject.MinRoomHeight:
		dataObject.MaxRoomHeight = dataObject.MinRoomHeight+1
		maxHeightRange.value = dataObject.MaxRoomHeight

func _on_max_height_val_value_changed(value: float) -> void:
	dataObject.MaxRoomHeight = int(value)
	if dataObject.MaxRoomHeight <= dataObject.MinRoomHeight and dataObject.MinRoomHeight > minHeightRange.min_value:
		dataObject.MinRoomHeight = dataObject.MaxRoomHeight-1
		minHeightRange.value = dataObject.MinRoomHeight
	elif dataObject.MinRoomHeight <= minHeightRange.min_value and dataObject.MaxRoomHeight <= dataObject.MinRoomHeight:
		dataObject.MaxRoomHeight = dataObject.MinRoomWidth+1
		maxWidthRange.value = dataObject.MaxRoomHeight

func _on_attempts_count_value_changed(value: float) -> void:
	dataObject.RoomAttempts = int(value)

func _on_connections_count_value_changed(value: float) -> void:
	dataObject.MaxRoomConnections = int(value)

func _on_faction_count_value_changed(value: float) -> void:
	dataObject.MaxFactions = int(value)

func _on_max_pop_value_value_changed(value: float) -> void:
	dataObject.FactionMaxPop = int(value)
