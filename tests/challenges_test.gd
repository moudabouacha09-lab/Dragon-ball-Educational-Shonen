extends SceneTree

# Content and scoring checks for KiChallenges (all 28 Arabic letters + 17 question kinds):
#   godot --headless --path . -s tests/challenges_test.gd

const Challenges = preload("res://scripts/challenges.gd")
const Layout = preload("res://scripts/world_layout.gd")

var errors: Array = []

func _initialize() -> void:
	_run()

func _fail(msg: String) -> void:
	if errors.size() < 40:
		errors.append(msg)

func _load_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var parsed = JSON.parse_string(f.get_as_text())
	return parsed if parsed is Dictionary else {}

func _run() -> void:
	var arabic := _load_json("res://data/arabic_world.json")
	var math := _load_json("res://data/math_world.json")
	if arabic.is_empty() or math.is_empty():
		_fail("World data JSON files are missing or unreadable.")
		_finish()
		return
	var ki = Challenges.new(arabic, math)

	# Verify all 28 Arabic letters are present
	var all_letters := {}
	for entry in ki.letters_flat:
		all_letters[str(entry.letter)] = true
	if all_letters.size() < 28:
		_fail("Expected all 28 Arabic letters, got %d" % all_letters.size())
	if ki.flat_words.size() < 30:
		_fail("Expected 30+ Arabic words, got %d" % ki.flat_words.size())

	# Test all zones, bands, and 15 seeds
	for zone_id in Layout.ZONE_ORDER:
		var allowed: Array = ki.allowed_kinds(zone_id)
		if allowed.is_empty():
			_fail("No allowed kinds for %s" % zone_id)
		for level in range(3):
			for seed_i in range(1, 16):
				var round_number := seed_i - 1
				var seed_value := seed_i * 7919 + level * 101 + round_number
				var questions: Array = ki.generate_round(zone_id, level, [], seed_value, round_number)
				var tag := "%s L%d seed%d" % [zone_id, level, seed_i]
				if questions.size() != 5:
					_fail("%s: expected 5 questions, got %d" % [tag, questions.size()])
					continue
				var facts := {}
				for qi in range(questions.size()):
					_check_question(ki, questions[qi], level, allowed, "%s q%d" % [tag, qi], facts)
				if errors.size() >= 40:
					_finish()
					return

	# Determinism
	var a: Array = ki.generate_round("clock", 1, [], 4242, 3)
	var b: Array = ki.generate_round("clock", 1, [], 4242, 3)
	for i in range(5):
		if str(a[i].fact) != str(b[i].fact) or str(a[i].answer) != str(b[i].answer) or a[i].choices != b[i].choices:
			_fail("generate_round is not deterministic for clock seed 4242 q%d" % i)

	# Due entries
	var base_dojo: Array = ki.generate_round("dojo", 0, [], 555, 0)
	var due: Array = []
	for q in base_dojo:
		if str(q.kind) == "letter_match" or str(q.kind) == "compare":
			due.append({"fact": str(q.fact), "recipe": (q.recipe as Dictionary).duplicate(true), "interval": 0, "due_at": 0.0})
	var injected: Array = ki.generate_round("dojo", 0, due, 999, 4)
	var injected_facts: Array = []
	for q in injected:
		injected_facts.append(str(q.fact))
	for d in due:
		if not injected_facts.has(str(d.fact)):
			_fail("Due fact %s was not used in the dojo round" % str(d.fact))
	if str(injected[0].kind) != "letter_match":
		_fail("Dojo slot 0 should keep its letter_match kind, got %s" % str(injected[0].kind))

	# Recipe validation
	if ki._recipe_valid({}):
		_fail("Empty recipe must be invalid")
	if ki._recipe_valid({"kind": "add", "a": 60, "b": 60}):
		_fail("Sum above 100 must be invalid")
	if ki._recipe_valid({"kind": "sub", "a": 3, "b": 7}):
		_fail("Negative subtraction must be invalid")
	if ki._recipe_valid({"kind": "clock_read", "hour": 13, "minute": 0}):
		_fail("Invalid clock hour must be rejected")
	if ki._recipe_valid({"kind": "place_value", "target": 5}):
		_fail("Single-digit place_value must be rejected")
	if ki._recipe_valid({"kind": "balance_scale", "left_a": 2, "left_b": 2, "right_a": 5}):
		_fail("Negative balance_scale answer must be rejected")

	# Scoring helpers
	var star_cases := {0: 1, 1: 1, 2: 1, 3: 2, 4: 2, 5: 3}
	for fc in star_cases:
		if Challenges.score_stars(int(fc)) != int(star_cases[fc]):
			_fail("score_stars(%d) should be %d" % [int(fc), int(star_cases[fc])])

	_finish()

func _check_question(ki, q: Dictionary, level: int, allowed: Array, tag: String, facts: Dictionary) -> void:
	for key in ["kind", "topic", "recipe", "fact", "choices", "answer", "prompt_en", "prompt_ar", "hint_en", "hint_ar", "visual", "tiles", "big_text"]:
		if not q.has(key):
			_fail("%s: missing field %s" % [tag, key])
			return
	var kind := str(q.kind)
	var topic := str(q.topic)
	var recipe: Dictionary = q.recipe
	if not allowed.has(kind):
		_fail("%s: kind %s not allowed here" % [tag, kind])
	if not ki._recipe_valid(recipe):
		_fail("%s: recipe invalid: %s" % [tag, str(recipe)])
	var fact := str(q.fact)
	if facts.has(fact):
		_fail("%s: duplicate fact %s in round" % [tag, fact])
	facts[fact] = true
	if str(q.prompt_ar).contains("?") or str(q.hint_ar).contains("?"):
		_fail("%s: Arabic text must not use ASCII '?'" % tag)
	var answer := str(q.answer)
	var choices: Array = q.choices
	var visual: Dictionary = q.visual

	match kind:
		"letter_match", "letter_in_word", "harakat_match":
			if topic != "arabic": _fail("%s: needs topic arabic" % tag)
			_check_choices(choices, answer, 3, tag)
		"dot_place":
			if topic != "arabic": _fail("%s: dot_place needs topic arabic" % tag)
			if str(visual.get("type", "")) != "dot_place": _fail("%s: visual type mismatch" % tag)
			if not answer.contains(":"): _fail("%s: dot_place answer must be pos:count" % tag)
		"word_build":
			if topic != "arabic": _fail("%s: word_build needs topic arabic" % tag)
			var tiles: Array = q.tiles
			if tiles.size() < 2: _fail("%s: word_build needs >=2 tiles" % tag)
			if answer != " ".join(tiles): _fail("%s: answer mismatch" % tag)
			if level >= 2 and choices.size() != tiles.size() + 1: _fail("%s: L2 word_build needs decoy tile" % tag)
		"word_recall":
			if topic != "arabic": _fail("%s: word_recall needs topic arabic" % tag)
			_check_choices(choices, answer, 3, tag)
		"number_line":
			if topic != "math": _fail("%s: number_line needs topic math" % tag)
			var exp := (int(recipe.a) + int(recipe.b)) if str(recipe.op) == "+" else (int(recipe.a) - int(recipe.b))
			if int(answer) != exp: _fail("%s: number_line answer mismatch" % tag)
		"place_value":
			if topic != "math": _fail("%s: place_value needs topic math" % tag)
			if int(answer) != int(recipe.target): _fail("%s: place_value answer mismatch" % tag)
		"clock_read":
			if topic != "math": _fail("%s: clock_read needs topic math" % tag)
			_check_choices(choices, answer, 3, tag)
			if not answer.contains(":"): _fail("%s: clock_read answer must be H:MM" % tag)
		"balance_scale":
			if topic != "math": _fail("%s: balance_scale needs topic math" % tag)
			_check_choices(choices, answer, 3, tag)
			if int(answer) != int(recipe.left_a) + int(recipe.left_b) - int(recipe.right_a):
				_fail("%s: balance_scale answer mismatch" % tag)
		"count", "compare", "add", "sub", "groups", "double", "pattern", "word_problem":
			if topic != "math": _fail("%s: %s needs topic math" % [tag, kind])
			_check_choices(choices, answer, 3, tag)
		"sentence_complete", "letter_form":
			if topic != "arabic": _fail("%s: %s needs topic arabic" % [tag, kind])
			_check_choices(choices, answer, 3, tag)
		"shamsiya_qamariya":
			if topic != "arabic": _fail("%s: shamsiya_qamariya needs topic arabic" % tag)
			_check_choices(choices, answer, 2, tag)
		_:
			_fail("%s: unknown kind %s" % [tag, kind])

func _check_choices(choices: Array, answer: String, expected_size: int, tag: String) -> void:
	if choices.size() != expected_size:
		_fail("%s: expected %d choices, got %d" % [tag, expected_size, choices.size()])
	var seen := {}
	for c in choices:
		var k := str(c)
		if seen.has(k):
			_fail("%s: duplicate choice %s" % [tag, k])
		seen[k] = true
	if not choices.has(answer):
		_fail("%s: answer %s missing from choices %s" % [tag, answer, str(choices)])

func _finish() -> void:
	if errors.is_empty():
		print("Challenges tests passed (28 Arabic letters, 9 zones, 21 question kinds)")
		quit(0)
	else:
		for e in errors:
			push_error(str(e))
		print("Challenges tests FAILED: %d problem(s)" % errors.size())
		quit(1)
