extends Control

@export_file("*.tscn") var app_scene_file : String

@export_group("Nodes", "node_")
@export var node_new_file_dialog : FileDialog
@export var node_open_file_dialog : FileDialog


func _on_open_file_dialog_file_selected(path: String) -> void:
	Database.path = path
	var notification_type := await Notification.notified as StringName
	if notification_type == &"success": get_tree().change_scene_to_file(app_scene_file)

func _on_new_file_dialog_file_selected(path: String) -> void:
	Database.create(path)
	var notification_type := await Notification.notified as StringName
	if notification_type == &"success": get_tree().change_scene_to_file(app_scene_file)
