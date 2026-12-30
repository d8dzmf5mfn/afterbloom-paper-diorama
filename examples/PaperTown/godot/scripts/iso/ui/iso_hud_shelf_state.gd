extends RefCounted

var clock_expanded: bool = false

func set_clock_expanded(expanded: bool) -> bool:
	if clock_expanded == expanded:
		return false
	clock_expanded = expanded
	return true


func toggle_clock() -> bool:
	clock_expanded = not clock_expanded
	return clock_expanded
