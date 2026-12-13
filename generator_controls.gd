extends Control

signal outgoing_regen_signal()

var movementTween:Tween
var uiVisible:bool

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	uiVisible = true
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
