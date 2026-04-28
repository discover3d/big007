extends Resource
class_name Challenge

@export var name : String
@export var description : String
@export var capability_keys : PackedInt64Array

static func make(p_name: String, p_description: String, p_capability_keys : PackedInt64Array = []) -> Challenge:
	var challenge := Challenge.new()
	challenge.name = p_name
	challenge.description = p_description
	challenge.capability_keys = p_capability_keys
	return challenge

static func make_default() -> Challenge:
	return make("", "")
