extends RefCounted
class_name KiProgression

const REVIEW_DELAYS := [30, 120, 0, 259200, 604800]

static func can_unlock(day_records: Dictionary, now_unix: float) -> bool:
	var qualified_days: Array[float] = []
	for day_key in day_records:
		if float(day_records[day_key].get("accuracy", 0.0)) >= 0.8:
			var stamp := Time.get_unix_time_from_datetime_string(str(day_key) + "T00:00:00")
			qualified_days.append(stamp)
	if qualified_days.size() < 3: return false
	qualified_days.sort()
	return now_unix - qualified_days[0] >= 604800.0

static func next_review_time(previous_interval: int, correct: bool, now_unix: float) -> Dictionary:
	var interval := mini(REVIEW_DELAYS.size() - 1, previous_interval + 1) if correct else 0
	var delay: int = REVIEW_DELAYS[interval]
	return {"interval": interval, "due_at": now_unix + delay, "next_session": interval == 2}
