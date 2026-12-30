extends Node
## Courier board in the city plaza.

const JOBS: Array = [
	{"id": "courier_docks", "destination": "docks", "pay": 15, "time_limit": 60.0},
	{"id": "courier_harbour", "destination": "harbour", "pay": 25, "time_limit": 90.0},
	{"id": "courier_undercity", "destination": "undercity", "pay": 35, "time_limit": 120.0},
]

var jobs: Array = []
var current_day: int = 1
var last_refill_day: int = 0

func _ready() -> void:
	refill()

func refill() -> void:
	jobs.clear()
	for j in JOBS:
		var copy: Dictionary = j.duplicate()
		copy["status"] = "open"
		copy["time_left"] = float(copy.get("time_limit", 60.0))
		jobs.append(copy)
	last_refill_day = current_day

func get_jobs() -> Array:
	return jobs.duplicate()

func accept(job_id: String) -> bool:
	for j in jobs:
		if str(j.get("id", "")) == job_id and str(j.get("status", "")) == "open":
			j["status"] = "active"
			return true
	return false

func tick(seconds: float) -> void:
	for j in jobs:
		if str(j.get("status", "")) == "active":
			j["time_left"] = float(j.get("time_left", 0.0)) - seconds
			if float(j.get("time_left", 0.0)) <= 0.0:
				j["status"] = "failed"

func deliver(job_id: String, district: String) -> bool:
	for j in jobs:
		if str(j.get("id", "")) == job_id and str(j.get("status", "")) == "active":
			if str(j.get("destination", "")) == district and float(j.get("time_left", 0.0)) > 0.0:
				j["status"] = "delivered"
				GameManager.coin += int(j.get("pay", 0))
				if StatsScreen:
					StatsScreen.record_gold_earned(int(j.get("pay", 0)))
				return true
			j["status"] = "failed"
			return false
	return false

func fail(job_id: String) -> void:
	for j in jobs:
		if str(j.get("id", "")) == job_id:
			j["status"] = "failed"

func advance_day() -> void:
	current_day += 1
	if current_day > last_refill_day:
		refill()