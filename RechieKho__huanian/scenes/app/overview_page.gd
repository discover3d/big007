extends HBoxContainer
class_name OverviewPage

@export_multiline var inactive_challenge_name_display_text := "Please select a challenge."
@export_multiline var inactive_challenge_description_display_text := "Here will display the selected challenge to you."
@export var unnamed_capability_name := "Unnamed Capability"
@export var unnamed_challenge_name := "Unnamed Challenge"

@export_group("Nodes", "node_")
@export var node_stages_list : ItemList
@export var node_challenges_list : ItemList
@export var node_challenge_name_display : Label
@export var node_challenge_description_display: RichTextLabel
@export var node_capabilities_list : ItemList

var stages : Array[PackedInt64Array] :
	set(p_value):
		stages = p_value
		update_from_stages()

var active_stage_index : int :
	set(p_value):
		active_stage_index = clampi(p_value, -1, len(stages) - 1)
		update_from_active_stage_index()

var stage_challenges : Array[Challenge] :
	set(p_value):
		stage_challenges = p_value
		update_from_stage_challenges()

var active_stage_challenge_index : int :
	set(p_value):
		active_stage_challenge_index = clampi(p_value, -1, len(stage_challenges) - 1)
		update_from_active_stage_challenge_index()

static func compile() -> Array[PackedInt64Array]:
	ChallengesPage.clean_all_invalid_capabilities()
	var challenges := ChallengesPage.get_challenges().duplicate()
	var reversed_ordered_capability_keys := CapabilitiesPage.get_ordered_capability_keys()
	reversed_ordered_capability_keys.reverse()
	
	var resulting_stages : Array[PackedInt64Array] = []
	for capability_key in reversed_ordered_capability_keys:
		var stage : PackedInt64Array
		for challenge_key in challenges.keys():
			var challenge := challenges[challenge_key] as Challenge
			if not challenge.capability_keys.has(capability_key): continue
			stage.append(challenge_key)
			challenges.erase(challenge_key)
		resulting_stages.push_front(stage)
	
	return resulting_stages

func update_from_stages() -> void:
	node_stages_list.clear()
	for i in len(stages):
		node_stages_list.add_item("Stage #{0}".format([i]))
	active_stage_index = -1

func update_stages() -> void:
	stages = compile()

func update_from_active_stage_index() -> void:
	node_stages_list.deselect_all()
	if active_stage_index >= 0:
		node_stages_list.select(active_stage_index)
		var stage := stages[active_stage_index]
		var challenges := ChallengesPage.get_challenges()
		var new_stage_challenges : Array[Challenge] = []
		for key in stage:
			new_stage_challenges.append(challenges[key])
		stage_challenges = new_stage_challenges
	else:
		stage_challenges = []

func update_from_stage_challenges() -> void:
	node_challenges_list.clear()
	for challenge in stage_challenges:
		node_challenges_list.add_item(
			rectify_challenge_name(challenge.name)
		)
	active_stage_challenge_index = -1

func update_from_active_stage_challenge_index() -> void:
	node_challenges_list.deselect_all()
	node_capabilities_list.clear()
	if active_stage_challenge_index >= 0:
		node_challenges_list.select(active_stage_challenge_index)
		var challenge := stage_challenges[active_stage_challenge_index]
		node_challenge_name_display.text = rectify_challenge_name(challenge.name)
		node_challenge_description_display.text = challenge.description
		var capabilities := CapabilitiesPage.get_capabilities()
		for key in challenge.capability_keys:
			node_capabilities_list.add_item(
				rectify_capability_name(capabilities[key].name)
			)
	else:
		node_challenge_name_display.text = inactive_challenge_name_display_text
		node_challenge_description_display.text = inactive_challenge_description_display_text

func rectify_capability_name(p_name: String) -> String:
	return p_name if not p_name.is_empty() else unnamed_capability_name

func rectify_challenge_name(p_name: String) -> String:
	return p_name if not p_name.is_empty() else unnamed_challenge_name

func _ready() -> void:
	update_stages()
	
	node_stages_list.item_selected.connect(func(p_index: int):
		active_stage_index = p_index
	)
	node_challenges_list.item_selected.connect(func(p_index: int):
		active_stage_challenge_index = p_index
	)
