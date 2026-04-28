extends HBoxContainer
class_name ChallengesPage

const CHALLENGES_DATABASE_KEY := &"ChallengesPage.challenges"

@export var unnamed_capability_name := "Unnamed Capability"
@export var unnamed_challenge_name := "Unnamed Challenge"

@export_group("Nodes", "node_")
@export var node_challenges_list : ItemList
@export var node_challenges_add_trigger : Button
@export var node_challenges_remove_trigger : Button
@export var node_name_input : TextEdit
@export var node_description_input : TextEdit
@export var node_capabilities_list : ItemList
@export var node_capabilities_add_trigger : Button
@export var node_capabilities_remove_trigger: Button
@export var node_available_capabilities_popup_panel : PopupPanel
@export var node_available_capabilities_list : ItemList
@export var node_available_capabilities_add_trigger : Button

var challenges : Dictionary[int, Challenge] :
	set(p_value): 
		Database.entries.set(CHALLENGES_DATABASE_KEY, p_value)
		update_from_challenges()
	get:
		return get_challenges()

var active_challenge_key := -1 :
	set(p_value):
		active_challenge_key = max(-1, p_value)
		update_from_active_challenge_key()

var ordered_challenge_keys : PackedInt64Array

var capability_keys : PackedInt64Array : 
	set(p_value):
		capability_keys = p_value
		update_from_capability_keys()

var active_capability_key_index := -1 :
	set(p_value):
		active_capability_key_index = clampi(p_value, -1, len(capability_keys) - 1)
		update_from_active_capability_key_index()

var available_capability_keys : PackedInt64Array :
	set(p_value):
		available_capability_keys = p_value
		update_from_available_capability_keys()

var active_available_capability_key_index := -1 :
	set(p_value):
		active_available_capability_key_index = clampi(p_value, -1, len(available_capability_keys) - 1)
		update_from_active_available_capability_key_index()

static func get_challenges(p_default_challenges : Dictionary[int, Challenge] = {}) -> Dictionary[int, Challenge]:
	return Database.entries.get_or_add(CHALLENGES_DATABASE_KEY, p_default_challenges)

static func get_ordered_challenge_keys(p_default_challenges : Dictionary[int, Challenge] = {}) -> PackedInt64Array:
	var keys : PackedInt64Array = get_challenges(p_default_challenges).keys()
	return keys

static func clean_invalid_capability_key(p_challenge: Challenge) -> void:
	var capabilities := CapabilitiesPage.get_capabilities()
	var all_capability_keys := capabilities.keys()
	var old_capability_keys := p_challenge.capability_keys
	p_challenge.capability_keys = []
	for key in old_capability_keys:
		if key in all_capability_keys:
			p_challenge.capability_keys.append(key)

static func clean_all_invalid_capabilities() -> void:
	for challenge in get_challenges().values():
		clean_invalid_capability_key(challenge)

func update_from_challenges() -> void:
	node_challenges_list.clear()
	ordered_challenge_keys = get_ordered_challenge_keys()
	for key in ordered_challenge_keys:
		node_challenges_list.add_item(
			rectify_challenge_name(challenges[key].name)
		)
	active_challenge_key = -1

func update_from_active_challenge_key() -> void:
	node_challenges_list.deselect_all()
	if active_challenge_key >= 0:
		var active_challenge := challenges[active_challenge_key]
		var index := ordered_challenge_keys.find(active_challenge_key)
		node_name_input.editable = true
		node_name_input.text = active_challenge.name
		node_description_input.editable = true
		node_description_input.text = active_challenge.description
		node_challenges_remove_trigger.disabled = false
		node_challenges_list.select(index)
		clean_invalid_capability_key(active_challenge)
		capability_keys = active_challenge.capability_keys
		node_capabilities_add_trigger.disabled = false
	else:
		node_name_input.clear()
		node_name_input.editable = false
		node_description_input.clear()
		node_description_input.editable = false
		node_challenges_remove_trigger.disabled = true
		capability_keys = []
		node_capabilities_add_trigger.disabled = true

func update_from_capability_keys() -> void:
	node_capabilities_list.deselect_all()
	node_capabilities_list.clear()
	var all_capabilities := CapabilitiesPage.get_capabilities()
	for key in capability_keys:
		node_capabilities_list.add_item(
			rectify_capability_name(all_capabilities[key].name)
		)
	active_capability_key_index = -1
	if active_challenge_key >= 0: challenges[active_challenge_key].capability_keys = capability_keys

func update_from_active_capability_key_index() -> void:
	node_capabilities_list.deselect_all()
	node_capabilities_remove_trigger.disabled = active_capability_key_index < 0
	if active_capability_key_index >= 0: node_capabilities_list.select(active_capability_key_index)

func update_from_available_capability_keys() -> void:
	node_available_capabilities_list.deselect_all()
	node_available_capabilities_list.clear()
	var all_capabilities := CapabilitiesPage.get_capabilities()
	for key in available_capability_keys:
		node_available_capabilities_list.add_item(
			rectify_capability_name(all_capabilities[key].name)
		)
	active_available_capability_key_index = -1

func update_from_active_available_capability_key_index() -> void:
	node_available_capabilities_list.deselect_all()
	node_available_capabilities_add_trigger.disabled = active_available_capability_key_index < 0
	if active_available_capability_key_index >= 0: node_available_capabilities_list.select((active_available_capability_key_index))

func update_available_capability_keys() -> void:
	var all_capabilities := CapabilitiesPage.get_capabilities()
	var keys : PackedInt64Array = []
	for key in all_capabilities.keys():
		if not key in challenges[active_challenge_key].capability_keys:
			keys.append(key)
	available_capability_keys = keys

func remove_active_challenge() -> void:
	if active_challenge_key < 0: return
	challenges.erase(active_challenge_key)
	ID.unregister(active_challenge_key)
	update_from_challenges()

func append_challenge(p_challenge: Challenge) -> int:
	var id := ID.generate()
	challenges[id] = p_challenge
	update_from_challenges()
	return id

func append_capability_key(p_capability_key: int) -> void:
	capability_keys.append(p_capability_key)
	update_from_capability_keys()

func remove_active_capability_key() -> void:
	if active_capability_key_index < 0: return
	capability_keys.remove_at(active_capability_key_index)
	update_from_capability_keys()

func rectify_capability_name(p_name: String) -> String:
	return p_name if not p_name.is_empty() else unnamed_capability_name

func rectify_challenge_name(p_name: String) -> String:
	return p_name if not p_name.is_empty() else unnamed_challenge_name

func _ready() -> void:
	update_from_challenges()
	update_from_active_challenge_key()
	
	node_challenges_list.item_selected.connect(func(p_index: int):
		active_challenge_key = ordered_challenge_keys[p_index]
	)
	node_challenges_add_trigger.pressed.connect(func():
		active_challenge_key = append_challenge(Challenge.make_default())
	)
	node_challenges_remove_trigger.pressed.connect(func():
		remove_active_challenge()
	)
	node_name_input.text_changed.connect(func():
		if active_challenge_key < 0: return
		var active_challenge := challenges[active_challenge_key]
		var index := ordered_challenge_keys.find(active_challenge_key)
		active_challenge.name = node_name_input.text
		node_challenges_list.set_item_text(
			index,
			rectify_challenge_name(node_name_input.text)
		)
	)
	node_description_input.text_changed.connect(func():
		if active_challenge_key < 0: return
		var active_challenge := challenges[active_challenge_key]
		active_challenge.description = node_description_input.text
	)
	node_capabilities_list.item_selected.connect(func(p_index: int):
		active_capability_key_index = p_index
	)
	node_capabilities_add_trigger.pressed.connect(func():
		update_available_capability_keys()
		node_available_capabilities_popup_panel.show()
	)
	node_capabilities_remove_trigger.pressed.connect(func():
		remove_active_capability_key()
	)
	node_available_capabilities_list.item_selected.connect(func(p_index: int):
		active_available_capability_key_index = p_index
	)
	node_available_capabilities_add_trigger.pressed.connect(func():
		append_capability_key(available_capability_keys[active_available_capability_key_index])
		node_available_capabilities_popup_panel.hide()
	)
