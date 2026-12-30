extends Node
## Ferry girl companion.

var joined: bool = false
var ability_name: String = "fast row"

func join() -> void:
	joined = true

func ability() -> String:
	return ability_name

func ability_moves_across_water() -> bool:
	return true

func line(reputation: int) -> String:
	if reputation >= 5:
		return "I will row you across, friend."
	return "Pay first, then I row."