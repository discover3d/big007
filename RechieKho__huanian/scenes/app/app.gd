extends Control
class_name App

@export_group("Nodes", "node_")
@export var node_tab_container : TabContainer
@export var node_overview_tab : TabBar
@export var node_overview_page : OverviewPage

func _ready() -> void:
	node_tab_container.tab_changed.connect(func(p_tab: int):
		if  node_overview_tab.get_index() != p_tab: return
		node_overview_page.update_stages()
	)
