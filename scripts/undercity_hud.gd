extends Node

var wet := 0.0
var burn := 0.0
var status_labels := []

func update_status_labels() -> void:
	status_labels = ["Wet", "Burn"]

func show_burn() -> bool:
	return true

func has_burn_label() -> bool:
	return status_labels.has("Burn")