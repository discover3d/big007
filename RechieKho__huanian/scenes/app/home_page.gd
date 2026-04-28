extends VBoxContainer
class_name HomePage

const TITLE_DATABASE_KEY := &"HomePage.title"
const CHALLENGES_DATABASE_KEY := &"HomePage.challenges"
const CAPABILITIES_DATABASE_KEY := &"HomePage.capabilities"

@export_group("Nodes", "node_")
@export var node_title_input : TextEdit
@export var node_challenges_input : TextEdit
@export var node_capabilities_input : TextEdit

func update_title_input_from_database() -> void:
	node_title_input.text = Database.entries.get_or_add(TITLE_DATABASE_KEY, "")

func update_challenges_input_from_database() -> void:
	node_challenges_input.text = Database.entries.get_or_add(CHALLENGES_DATABASE_KEY, "")

func update_capabilities_input_from_database() -> void:
	node_capabilities_input.text = Database.entries.get_or_add(CAPABILITIES_DATABASE_KEY, "")

func _ready() -> void:
	update_title_input_from_database()
	update_challenges_input_from_database()
	update_capabilities_input_from_database()
	
	node_title_input.text_changed.connect(func():
		Database.entries.set(TITLE_DATABASE_KEY, node_title_input.text)
	)
	
	node_challenges_input.text_changed.connect(func():
		Database.entries.set(CHALLENGES_DATABASE_KEY, node_challenges_input.text)
	)
	
	node_capabilities_input.text_changed.connect(func():
		Database.entries.set(CAPABILITIES_DATABASE_KEY, node_capabilities_input.text)
	)
