extends SceneTree

const Progression = preload("res://scripts/progression.gd")

func _initialize() -> void:
	var day_1 := Time.get_unix_time_from_datetime_string("2026-01-01T00:00:00")
	var records := {
		"2026-01-01": {"accuracy": 0.8},
		"2026-01-03": {"accuracy": 0.92},
		"2026-01-04": {"accuracy": 0.79}
	}
	assert(not Progression.can_unlock(records, day_1 + 10.0 * 86400.0), "Only two days met accuracy")
	records["2026-01-04"] = {"accuracy": 0.8}
	assert(not Progression.can_unlock(records, day_1 + 6.0 * 86400.0), "Seven-day wait not met")
	assert(Progression.can_unlock(records, day_1 + 8.0 * 86400.0), "Three qualifying days after seven days should unlock")
	var retried := Progression.next_review_time(3, false, 500.0)
	assert(retried.interval == 0 and retried.due_at == 530.0, "Mistake should schedule the soonest review")
	var advanced := Progression.next_review_time(1, true, 500.0)
	assert(advanced.interval == 2 and advanced.due_at == 500.0 and advanced.next_session, "Third review waits until next session")
	var later := Progression.next_review_time(2, true, 500.0)
	assert(later.due_at == 500.0 + 259200.0, "Next review waits three days")
	print("Progression tests passed")
	quit()
