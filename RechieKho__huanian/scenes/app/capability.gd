extends Resource
class_name Capability

@export var name : String
@export var rank : int
@export var description : String

static func make(p_name: String, p_rank: int, p_description: String) -> Capability:
	var capability := Capability.new()
	capability.name = p_name
	capability.rank = p_rank
	capability.description = p_description
	return capability
