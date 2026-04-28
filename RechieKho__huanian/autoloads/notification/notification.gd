extends CanvasLayer

@warning_ignore("unused_signal")
signal notified(p_notification_type: StringName)

@export_color_no_alpha var info_color := Color.SKY_BLUE
@export_color_no_alpha var success_color := Color.GREEN_YELLOW
@export_color_no_alpha var warning_color := Color.YELLOW
@export_color_no_alpha var error_color := Color.RED

@export_group("Nodes", "node_")
@export var node_display_timer : Timer
@export var node_color_display : ColorRect
@export var node_message_display : Label

var message := "" :
	set(p_value):
		message = p_value
		update_from_message()

func update_from_message() -> void:
	visible = not message.is_empty()
	node_message_display.text = message
	if message.begins_with("SUCCESS:"): 
		node_color_display.color = success_color
		call_deferred(&"emit_signal", &"notified", &"success")
	elif message.begins_with("WARNING:"): 
		node_color_display.color = warning_color
		call_deferred(&"emit_signal", &"notified", &"warning")
	elif message.begins_with("ERROR:"): 
		node_color_display.color = error_color
		call_deferred(&"emit_signal", &"notified", &"error")
	else: node_color_display.color = info_color
	node_display_timer.start()

func _ready() -> void:
	Utility.assure_signal_connected(node_display_timer.timeout, func(): message = "")
	update_from_message()
