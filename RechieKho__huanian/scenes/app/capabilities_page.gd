extends HBoxContainer
class_name CapabilitiesPage

const CAPABILITIES_DATABASE_KEY := &"CapabilitiesPage.capabilities"

@export_color_no_alpha var lowest_rank_color := Color.BLACK
@export_color_no_alpha var highest_rank_color := Color.DARK_BLUE
@export var unnamed_capability_name := "Unnamed Capability"

@export_group("Nodes", "node_")
@export var node_capabilities_list : ItemList
@export var node_add_trigger : Button
@export var node_remove_trigger : Button
@export var node_rank_input : SpinBox
@export var node_name_input : TextEdit
@export var node_description_input : TextEdit

var capabilities : Dictionary[int, Capability] :
	set(p_value):
		Database.entries.set(CAPABILITIES_DATABASE_KEY, p_value)
		update_from_capabilities()
	get: 
		return get_capabilities()

var active_capability_key := -1 :
	set(p_value):
		active_capability_key = max(-1, p_value)
		update_from_active_capability_key()

var ordered_capability_keys : PackedInt64Array

static func get_capabilities(p_default_capabilities : Dictionary[int, Capability] = {}) -> Dictionary[int, Capability]:
	return Database.entries.get_or_add(CAPABILITIES_DATABASE_KEY, p_default_capabilities)

static func get_ordered_capability_keys(p_default_capabilities : Dictionary[int, Capability] = {}) -> PackedInt64Array:
	var all_capabilities := get_capabilities(p_default_capabilities)
	var keys := all_capabilities.keys()
	keys.sort_custom(func(p_a: int, p_b: int): return all_capabilities[p_a].rank > all_capabilities[p_b].rank)
	return keys

func update_from_capabilities() -> void:
	node_capabilities_list.clear()
	ordered_capability_keys = get_ordered_capability_keys()
	active_capability_key = -1
	if ordered_capability_keys.is_empty(): return
	var highest_capability_rank := capabilities[ordered_capability_keys[0]].rank
	var lowest_capability_rank := capabilities[ordered_capability_keys[len(ordered_capability_keys) - 1]].rank
	var rank_range := highest_capability_rank - lowest_capability_rank
	for i in len(ordered_capability_keys): 
		var key := ordered_capability_keys[i]
		var capability := capabilities[key]
		var color : Color = lerp(lowest_rank_color, highest_rank_color, float(capability.rank - lowest_capability_rank) / rank_range)
		node_capabilities_list.add_item(
			rectify_capability_name(capability.name)
		)
		node_capabilities_list.set_item_custom_bg_color(i, color)

func update_from_active_capability_key() -> void:
	node_capabilities_list.deselect_all()
	if active_capability_key >= 0:
		var active_capability := capabilities[active_capability_key]
		node_rank_input.editable = true
		node_rank_input.set_value_no_signal(active_capability.rank)
		node_name_input.editable = true
		node_name_input.text = active_capability.name
		node_description_input.editable = true
		node_description_input.text = active_capability.description
		node_remove_trigger.disabled = false
		var index := ordered_capability_keys.find(active_capability_key)
		node_capabilities_list.select(index)
	else:
		node_rank_input.set_value_no_signal(0)
		node_rank_input.editable = false
		node_name_input.clear()
		node_name_input.editable = false
		node_description_input.clear()
		node_description_input.editable = false
		node_remove_trigger.disabled = true

func remove_active_capability() -> void:
	if active_capability_key < 0: return
	capabilities.erase(active_capability_key)
	ID.unregister(active_capability_key)
	update_from_capabilities()

func append_capability(p_capability: Capability) -> int:
	var id := ID.generate()
	capabilities[id] = p_capability
	update_from_capabilities()
	return id

func rectify_capability_name(p_name: String) -> String:
	return p_name if not p_name.is_empty() else unnamed_capability_name

func _ready():
	update_from_capabilities()
	update_from_active_capability_key()
	
	node_capabilities_list.item_selected.connect(func(p_index: int):
		active_capability_key = ordered_capability_keys[p_index]
	)
	node_add_trigger.pressed.connect(func():
		var highest_rank := capabilities[ordered_capability_keys[0]].rank if not ordered_capability_keys.is_empty() else -1
		active_capability_key = append_capability(Capability.make("", highest_rank + 1, ""))
	)
	node_remove_trigger.pressed.connect(func():
		remove_active_capability()
	)
	node_rank_input.value_changed.connect(func(p_value: float):
		if active_capability_key < 0: return
		var key := active_capability_key
		var active_capability := capabilities[active_capability_key]
		active_capability.rank = roundi(p_value)
		update_from_capabilities()
		active_capability_key = key
	)
	node_name_input.text_changed.connect(func():
		if active_capability_key < 0: return
		var active_capability := capabilities[active_capability_key]
		active_capability.name = node_name_input.text
		node_capabilities_list.set_item_text(
			active_capability_key, 
			rectify_capability_name(node_name_input.text)
		)
	)
	node_description_input.text_changed.connect(func():
		if active_capability_key < 0: return
		var active_capability := capabilities[active_capability_key]
		active_capability.description = node_description_input.text
	)
