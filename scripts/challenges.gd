class_name KiChallenges
extends RefCounted

# Builds five-question interactive rounds for every zone of Hero Worlds.
# Covers all 28 Arabic letters, harakat, interactive dot placement, word building,
# tap-to-count orbs, Goku number line hops, tens & ones place value, analog clock,
# and physics-tilting balance scale equations.

const PLAN := {
	"dojo": ["letter_match", "count", "add", "sentence_complete", "compare"],
	"pyramids": ["dot_place", "letter_form", "harakat_match", "letter_in_word", "dot_place"],
	"bridge": ["number_line", "place_value", "groups", "add", "sub"],
	"clock": ["clock_read", "balance_scale", "pattern", "double", "clock_read"],
	"tower": ["word_build", "word_recall", "sentence_complete", "shamsiya_qamariya", "word_build"],
	"colosseum": ["word_problem", "balance_scale", "sub", "number_line", "word_problem"],
	"taj_mahal": ["sentence_complete", "shamsiya_qamariya", "word_build", "letter_form", "shamsiya_qamariya"],
	"kame_house": ["letter_form", "dot_place", "harakat_match", "word_recall", "letter_form"],
	"capsule_city": ["place_value", "word_problem", "groups", "sentence_complete", "clock_read"],
}
const GROUP_EXTRA := {2: ["ر"], 3: ["د"], 4: ["د"], 5: ["ص"], 6: ["س"], 7: ["ص"], 8: ["ح"], 9: ["و"], 10: ["ب"]}
const BAND_CAPS := [30, 60, 100]
const ROUND_SIZE := 5
const ARABIC_KINDS := ["letter_match", "letter_in_word", "word_build", "word_recall", "dot_place", "harakat_match", "sentence_complete", "letter_form", "shamsiya_qamariya"]
const HARAKAT := [
	{"mark": "\u064E", "name_ar": "فَتْحَة", "sound_ar": "صَوْتٌ مَفْتُوحٌ (ـَ)"},
	{"mark": "\u064F", "name_ar": "ضَمَّة", "sound_ar": "صَوْتٌ مَضْمُومٌ (ـُ)"},
	{"mark": "\u0650", "name_ar": "كَسْرَة", "sound_ar": "صَوْتٌ مَكْسُورٌ (ـِ)"},
]

var arabic: Dictionary = {}
var math: Dictionary = {}
var rng := RandomNumberGenerator.new()
var flat_words: Array = []
var letters_flat: Array = []
var dot_letters: Array = []

func _init(arabic_data: Dictionary, math_data: Dictionary) -> void:
	arabic = arabic_data
	math = math_data
	_index_content()

func _index_content() -> void:
	flat_words.clear()
	letters_flat.clear()
	dot_letters.clear()
	var groups: Array = arabic.get("groups", [])
	var dot_meta: Dictionary = arabic.get("dot_meta", {})
	for gi in range(groups.size()):
		var group: Dictionary = groups[gi]
		for li in range(group.get("letters", []).size()):
			var ltr := str(group.letters[li])
			letters_flat.append({"group": gi, "letter": ltr})
			if dot_meta.has(ltr):
				dot_letters.append({"group": gi, "letter": ltr, "meta": dot_meta[ltr]})
		for wi in range(group.get("words", []).size()):
			flat_words.append({"group": gi, "word": wi})

# ---------------------------------------------------------------------------
# Round generation
# ---------------------------------------------------------------------------

func allowed_kinds(zone_id: String) -> Array:
	var out: Array = []
	var plan: Array = PLAN.get(zone_id, PLAN["dojo"])
	for kind in plan:
		if not out.has(kind):
			out.append(kind)
	return out

func generate_round(zone_id: String, level: int, due_entries: Array, seed_value: int, round_number: int) -> Array:
	rng.seed = seed_value
	var lvl := clampi(level, 0, 2)
	var plan: Array = PLAN.get(zone_id, PLAN["dojo"])
	var allowed := allowed_kinds(zone_id)
	var pending_due: Array = []
	for entry in due_entries:
		if entry is Dictionary and entry.get("recipe") is Dictionary and _recipe_valid(entry.recipe):
			pending_due.append(entry)
	var used_facts: Array = []
	var questions: Array = []
	for slot in range(ROUND_SIZE):
		var desired := str(plan[slot])
		var recipe: Dictionary = {}
		var chosen_due := -1
		for i in range(pending_due.size()):
			var entry: Dictionary = pending_due[i]
			var rec: Dictionary = entry.recipe
			if str(rec.get("kind", "")) == desired and not used_facts.has(str(entry.get("fact", ""))):
				recipe = rec.duplicate(true)
				chosen_due = i
				break
		if chosen_due < 0:
			for i in range(pending_due.size()):
				var entry2: Dictionary = pending_due[i]
				var rec2: Dictionary = entry2.recipe
				if allowed.has(str(rec2.get("kind", ""))) and not used_facts.has(str(entry2.get("fact", ""))):
					recipe = rec2.duplicate(true)
					chosen_due = i
					break
		if chosen_due >= 0:
			pending_due.remove_at(chosen_due)
		else:
			var tries := 0
			while tries < 10:
				tries += 1
				recipe = _fresh_recipe(desired, slot, round_number, lvl)
				if not used_facts.has(fact_for(recipe)):
					break
		var question := make_question(recipe, lvl, rng)
		question["index"] = slot
		question["zone"] = zone_id
		used_facts.append(str(question.fact))
		questions.append(question)
	return questions

func _fresh_recipe(kind: String, slot: int, round_number: int, level: int) -> Dictionary:
	match kind:
		"letter_match":
			return _letter_recipe(kind, slot, round_number, 0)
		"letter_in_word":
			return _letter_recipe(kind, slot, round_number, 1)
		"dot_place":
			if dot_letters.is_empty():
				return _letter_recipe("letter_match", slot, round_number, 0)
			var idx: int = posmod(round_number * 3 + slot + rng.randi_range(0, dot_letters.size() - 1), dot_letters.size())
			var item: Dictionary = dot_letters[idx]
			var meta: Dictionary = item.meta
			return {
				"kind": "dot_place",
				"group": int(item.group),
				"letter": str(item.letter),
				"base": str(meta.get("base", "")),
				"dots": int(meta.get("dots", 0)),
				"pos": str(meta.get("pos", "none")),
			}
		"harakat_match":
			var le := _letter_recipe("letter_match", slot, round_number, rng.randi_range(0, 6))
			var v_idx := rng.randi_range(0, 2)
			return {"kind": "harakat_match", "group": int(le.group), "letter": str(le.letter), "vowel": v_idx}
		"word_build", "word_recall":
			var total: int = maxi(1, flat_words.size())
			var widx: int = posmod(round_number * ROUND_SIZE + slot + rng.randi_range(0, 3), total)
			var entry: Dictionary = flat_words[widx]
			return {"kind": kind, "group": int(entry.group), "word": int(entry.word)}
		"count":
			return {"kind": "count", "a": rng.randi_range(3, BAND_CAPS[level])}
		"compare":
			var cap: int = BAND_CAPS[level]
			var a := rng.randi_range(3, cap)
			var b := rng.randi_range(3, cap)
			var limit: int = [5, 12, 999][level]
			var guard := 0
			while (a == b or absi(a - b) > int(limit)) and guard < 60:
				guard += 1
				b = rng.randi_range(3, cap)
			return {"kind": "compare", "a": a, "b": b}
		"add":
			var ai := 1
			var bi := 1
			if level == 0:
				ai = rng.randi_range(6, 20)
				bi = rng.randi_range(2, 30 - ai)
			elif level == 1:
				ai = rng.randi_range(12, 42)
				bi = rng.randi_range(5, 60 - ai)
			else:
				ai = rng.randi_range(22, 68)
				bi = rng.randi_range(10, 100 - ai)
			return {"kind": "add", "a": ai, "b": bi}
		"sub":
			var sa := 12
			var sb := 4
			if level == 0:
				sa = rng.randi_range(10, 30)
				sb = rng.randi_range(2, mini(sa - 1, 14))
			elif level == 1:
				sa = rng.randi_range(22, 60)
				sb = rng.randi_range(5, mini(sa - 2, 28))
			else:
				sa = rng.randi_range(40, 100)
				sb = rng.randi_range(10, mini(sa - 5, 48))
			return {"kind": "sub", "a": sa, "b": sb}
		"groups":
			var pairs: Array = []
			for rows in range(2, 7):
				for cols in range(2, 7):
					if rows * cols <= mini(36, BAND_CAPS[level]):
						pairs.append(Vector2i(rows, cols))
			var pick: Vector2i = pairs[rng.randi_range(0, pairs.size() - 1)]
			return {"kind": "groups", "rows": pick.x, "cols": pick.y}
		"double":
			var max_a: int = [12, 25, 45][level]
			return {"kind": "double", "a": rng.randi_range(2, max_a)}
		"pattern":
			var step_choices: Array = [[2, 5, 10], [2, 3, 5, 10], [3, 4, 5, 10]][level]
			var step: int = int(step_choices[rng.randi_range(0, step_choices.size() - 1)])
			var mult_max: int = 2 if level < 2 else 5
			var mult := rng.randi_range(1, mult_max)
			while step * mult + 4 * step > 120 and mult > 1:
				mult -= 1
			return {"kind": "pattern", "start": step * mult, "step": step}
		"number_line":
			var is_add := rng.randf() < 0.65
			if level == 0:
				var na := rng.randi_range(4, 18) if is_add else rng.randi_range(10, 26)
				var nb := rng.randi_range(2, mini(12, 30 - na)) if is_add else rng.randi_range(2, mini(12, na - 1))
				return {"kind": "number_line", "a": na, "b": nb, "op": "+" if is_add else "-"}
			elif level == 1:
				var na2 := rng.randi_range(12, 38) if is_add else rng.randi_range(24, 58)
				var nb2 := rng.randi_range(5, mini(20, 60 - na2)) if is_add else rng.randi_range(5, mini(24, na2 - 2))
				return {"kind": "number_line", "a": na2, "b": nb2, "op": "+" if is_add else "-"}
			else:
				var na3 := rng.randi_range(22, 65) if is_add else rng.randi_range(42, 96)
				var nb3 := rng.randi_range(10, mini(32, 100 - na3)) if is_add else rng.randi_range(10, mini(42, na3 - 2))
				return {"kind": "number_line", "a": na3, "b": nb3, "op": "+" if is_add else "-"}
		"place_value":
			var target := rng.randi_range(12, 39) if level == 0 else (rng.randi_range(21, 69) if level == 1 else rng.randi_range(31, 99))
			return {"kind": "place_value", "target": target}
		"clock_read":
			var hr := rng.randi_range(1, 12)
			var mins: Array = [0, 30] if level == 0 else ([0, 15, 30, 45] if level == 1 else [0, 5, 10, 15, 20, 25, 30, 35, 40, 45, 50, 55])
			var mn: int = int(mins[rng.randi_range(0, mins.size() - 1)])
			return {"kind": "clock_read", "hour": hr, "minute": mn}
		"balance_scale":
			var la := rng.randi_range(4, 12) if level == 0 else (rng.randi_range(8, 22) if level == 1 else rng.randi_range(14, 34))
			var lb := rng.randi_range(4, 12) if level == 0 else (rng.randi_range(6, 18) if level == 1 else rng.randi_range(10, 28))
			var total := la + lb
			var ra := rng.randi_range(2, total - 2)
			return {"kind": "balance_scale", "left_a": la, "left_b": lb, "right_a": ra}
		"word_problem":
			var wps: Array = math.get("word_problems", [])
			var filtered: Array = []
			for i in range(wps.size()):
				var wp: Dictionary = wps[i]
				if int(wp.get("band", 0)) <= level:
					filtered.append(i)
			if filtered.is_empty():
				return {"kind": "add", "a": 12, "b": 8}
			var pick_i: int = int(filtered[posmod(round_number * 3 + slot + rng.randi_range(0, filtered.size() - 1), filtered.size())])
			return {"kind": "word_problem", "idx": pick_i}
		"sentence_complete":
			var sents: Array = arabic.get("sentences", [])
			if sents.is_empty():
				return _letter_recipe("letter_match", slot, round_number, 0)
			var si: int = posmod(round_number * 3 + slot + rng.randi_range(0, sents.size() - 1), sents.size())
			return {"kind": "sentence_complete", "idx": si}
		"letter_form":
			var lfs: Array = arabic.get("letter_forms", [])
			if lfs.is_empty():
				return _letter_recipe("letter_match", slot, round_number, 0)
			var lfi: int = posmod(round_number * 3 + slot + rng.randi_range(0, lfs.size() - 1), lfs.size())
			return {"kind": "letter_form", "idx": lfi}
		"shamsiya_qamariya":
			var sqs: Array = arabic.get("shamsiya_qamariya", [])
			if sqs.is_empty():
				return _letter_recipe("letter_match", slot, round_number, 0)
			var sqi: int = posmod(round_number * 3 + slot + rng.randi_range(0, sqs.size() - 1), sqs.size())
			return {"kind": "shamsiya_qamariya", "idx": sqi}
	return _letter_recipe("letter_match", slot, round_number, 0)

func _letter_recipe(kind: String, slot: int, round_number: int, offset: int) -> Dictionary:
	var total: int = maxi(1, letters_flat.size())
	var idx: int = posmod(round_number * 2 + slot + offset, total)
	var entry: Dictionary = letters_flat[idx]
	return {"kind": kind, "group": int(entry.group), "letter": str(entry.letter)}

# ---------------------------------------------------------------------------
# Recipes -> facts and validation
# ---------------------------------------------------------------------------

func fact_for(recipe: Dictionary) -> String:
	match str(recipe.get("kind", "")):
		"letter_match":
			return "letter:" + str(recipe.get("letter", ""))
		"letter_in_word":
			return "find:" + str(recipe.get("letter", ""))
		"dot_place":
			return "dot:" + str(recipe.get("letter", ""))
		"harakat_match":
			return "haraka:%s:%d" % [str(recipe.get("letter", "")), int(recipe.get("vowel", 0))]
		"word_build":
			return "build:" + _word_text(recipe)
		"word_recall":
			return "recall:" + _word_text(recipe)
		"count":
			return "count:%d" % int(recipe.get("a", 0))
		"compare":
			return "compare:%d,%d" % [int(recipe.get("a", 0)), int(recipe.get("b", 0))]
		"add":
			return "add:%d+%d" % [int(recipe.get("a", 0)), int(recipe.get("b", 0))]
		"sub":
			return "sub:%d-%d" % [int(recipe.get("a", 0)), int(recipe.get("b", 0))]
		"groups":
			return "groups:%dx%d" % [int(recipe.get("rows", 0)), int(recipe.get("cols", 0))]
		"double":
			return "double:%d" % int(recipe.get("a", 0))
		"pattern":
			return "pattern:%d+%d" % [int(recipe.get("start", 0)), int(recipe.get("step", 0))]
		"number_line":
			return "nline:%d%s%d" % [int(recipe.get("a", 0)), str(recipe.get("op", "+")), int(recipe.get("b", 0))]
		"place_value":
			return "pv:%d" % int(recipe.get("target", 0))
		"clock_read":
			return "clock:%02d:%02d" % [int(recipe.get("hour", 1)), int(recipe.get("minute", 0))]
		"balance_scale":
			return "bal:%d+%d=%d" % [int(recipe.get("left_a", 0)), int(recipe.get("left_b", 0)), int(recipe.get("right_a", 0))]
		"word_problem":
			return "wp:%d" % int(recipe.get("idx", 0))
		"sentence_complete":
			return "sent:%d" % int(recipe.get("idx", 0))
		"letter_form":
			return "lform:%d" % int(recipe.get("idx", 0))
		"shamsiya_qamariya":
			return "sq:%d" % int(recipe.get("idx", 0))
	return "unknown"

func _word_text(recipe: Dictionary) -> String:
	return str(_word_for(recipe).get("text", ""))

func _word_for(recipe: Dictionary) -> Dictionary:
	var groups: Array = arabic.get("groups", [])
	var gi := int(recipe.get("group", 0))
	var wi := int(recipe.get("word", 0))
	if gi < 0 or gi >= groups.size():
		return {}
	var words: Array = groups[gi].get("words", [])
	if wi < 0 or wi >= words.size():
		return {}
	return words[wi]

func _letter_in_group(group_index: int, letter: String) -> bool:
	var groups: Array = arabic.get("groups", [])
	if group_index < 0 or group_index >= groups.size():
		return false
	return (groups[group_index].get("letters", []) as Array).has(letter)

func _recipe_valid(recipe: Dictionary) -> bool:
	match str(recipe.get("kind", "")):
		"letter_match", "letter_in_word":
			return _letter_in_group(int(recipe.get("group", -1)), str(recipe.get("letter", "")))
		"dot_place":
			var pos := str(recipe.get("pos", ""))
			return _letter_in_group(int(recipe.get("group", -1)), str(recipe.get("letter", ""))) and str(recipe.get("base", "")) != "" and pos in ["above", "below", "none"]
		"harakat_match":
			return _letter_in_group(int(recipe.get("group", -1)), str(recipe.get("letter", ""))) and int(recipe.get("vowel", -1)) >= 0 and int(recipe.get("vowel", -1)) <= 2
		"word_build", "word_recall":
			return not _word_for(recipe).is_empty()
		"count":
			return int(recipe.get("a", 0)) >= 1 and int(recipe.get("a", 0)) <= 100
		"compare":
			return int(recipe.get("a", 0)) >= 1 and int(recipe.get("b", 0)) >= 1 and int(recipe.get("a", 0)) != int(recipe.get("b", 0))
		"add", "sub":
			var aa := int(recipe.get("a", 0))
			var bb := int(recipe.get("b", 0))
			return aa >= 1 and bb >= 1 and (aa + bb <= 100 if str(recipe.kind) == "add" else aa > bb)
		"groups":
			return int(recipe.get("rows", 0)) >= 2 and int(recipe.get("cols", 0)) >= 2 and int(recipe.rows) * int(recipe.cols) <= 36
		"double":
			return int(recipe.get("a", 0)) >= 1 and int(recipe.get("a", 0)) <= 50
		"pattern":
			return int(recipe.get("step", 0)) >= 1 and int(recipe.get("start", 0)) >= 0
		"number_line":
			var na := int(recipe.get("a", 0))
			var nb := int(recipe.get("b", 0))
			var op := str(recipe.get("op", "+"))
			return na >= 0 and nb >= 1 and (op == "+" and na + nb <= 100 or op == "-" and na >= nb)
		"place_value":
			var t := int(recipe.get("target", 0))
			return t >= 10 and t <= 99
		"clock_read":
			var hr := int(recipe.get("hour", 0))
			var mn := int(recipe.get("minute", -1))
			return hr >= 1 and hr <= 12 and mn >= 0 and mn < 60 and mn % 5 == 0
		"balance_scale":
			var la := int(recipe.get("left_a", 0))
			var lb := int(recipe.get("left_b", 0))
			var ra := int(recipe.get("right_a", 0))
			return la >= 1 and lb >= 1 and ra >= 1 and (la + lb) > ra
		"word_problem":
			var wps: Array = math.get("word_problems", [])
			var wi := int(recipe.get("idx", -1))
			return wi >= 0 and wi < wps.size()
		"sentence_complete":
			var sents: Array = arabic.get("sentences", [])
			var si := int(recipe.get("idx", -1))
			return si >= 0 and si < sents.size()
		"letter_form":
			var lfs: Array = arabic.get("letter_forms", [])
			var lfi := int(recipe.get("idx", -1))
			return lfi >= 0 and lfi < lfs.size()
		"shamsiya_qamariya":
			var sqs: Array = arabic.get("shamsiya_qamariya", [])
			var sqi := int(recipe.get("idx", -1))
			return sqi >= 0 and sqi < sqs.size()
	return false

# ---------------------------------------------------------------------------
# Question builders
# ---------------------------------------------------------------------------

func make_question(recipe: Dictionary, level: int, r: RandomNumberGenerator) -> Dictionary:
	match str(recipe.get("kind", "")):
		"letter_match":
			return _q_letter_match(recipe, r)
		"letter_in_word":
			return _q_letter_in_word(recipe, r)
		"dot_place":
			return _q_dot_place(recipe)
		"harakat_match":
			return _q_harakat_match(recipe, r)
		"word_build":
			return _q_word_build(recipe, level, r)
		"word_recall":
			return _q_word_recall(recipe, r)
		"count":
			return _q_count(recipe, r)
		"compare":
			return _q_compare(recipe, r)
		"add":
			return _q_add(recipe, r)
		"sub":
			return _q_sub(recipe, r)
		"groups":
			return _q_groups(recipe, r)
		"double":
			return _q_double(recipe, r)
		"pattern":
			return _q_pattern(recipe, r)
		"number_line":
			return _q_number_line(recipe)
		"place_value":
			return _q_place_value(recipe)
		"clock_read":
			return _q_clock_read(recipe, r)
		"balance_scale":
			return _q_balance_scale(recipe, r)
		"word_problem":
			return _q_word_problem(recipe, r)
		"sentence_complete":
			return _q_sentence_complete(recipe, r)
		"letter_form":
			return _q_letter_form(recipe, r)
		"shamsiya_qamariya":
			return _q_shamsiya_qamariya(recipe)
	return {}

func _base(recipe: Dictionary, kind: String, topic: String) -> Dictionary:
	return {
		"kind": kind,
		"topic": topic,
		"recipe": recipe.duplicate(true),
		"fact": fact_for(recipe),
		"index": 0,
		"zone": "",
		"prompt_en": "",
		"prompt_ar": "",
		"big_text": "",
		"visual": {},
		"meaning": "",
		"choices": [],
		"answer": "",
		"tiles": [],
		"choices_rtl": topic == "arabic",
		"choice_font": 64,
		"hint_en": "",
		"hint_ar": "",
	}

func _shuffle(arr: Array, r: RandomNumberGenerator) -> Array:
	for i in range(arr.size() - 1, 0, -1):
		var j := r.randi_range(0, i)
		var tmp = arr[i]
		arr[i] = arr[j]
		arr[j] = tmp
	return arr

func _letter_choices(group_index: int, letter: String, r: RandomNumberGenerator) -> Array:
	var groups: Array = arabic.get("groups", [])
	var own: Array = (groups[group_index].get("letters", []) as Array).duplicate()
	var siblings: Array = []
	for item in own:
		if str(item) != letter:
			siblings.append(str(item))
	_shuffle(siblings, r)
	var choices: Array = [letter]
	for item in siblings:
		if choices.size() < 3:
			choices.append(item)
	var extras: Array = (GROUP_EXTRA.get(group_index, []) as Array).duplicate()
	_shuffle(extras, r)
	for extra in extras:
		if choices.size() < 3 and not choices.has(str(extra)) and str(extra) != letter:
			choices.append(str(extra))
	for gi in range(groups.size()):
		if choices.size() >= 3:
			break
		for item in groups[gi].get("letters", []):
			if choices.size() < 3 and not choices.has(str(item)):
				choices.append(str(item))
	_shuffle(choices, r)
	return choices

func _example_for(group_index: int, letter: String) -> Dictionary:
	var groups: Array = arabic.get("groups", [])
	if group_index < 0 or group_index >= groups.size():
		return {"text": letter, "mode": "letter"}
	var group: Dictionary = groups[group_index]
	for word in group.get("words", []):
		if str(word.get("text", "")).contains(letter):
			return {"text": str(word.text), "mode": "word"}
	for practice in group.get("practice", []):
		if str(practice).contains(letter):
			return {"text": str(practice), "mode": "pattern"}
	return {"text": letter, "mode": "letter"}

func _q_letter_match(recipe: Dictionary, r: RandomNumberGenerator) -> Dictionary:
	var letter := str(recipe.letter)
	var q := _base(recipe, "letter_match", "arabic")
	q.prompt_en = "Tap the same letter."
	q.prompt_ar = "المس الحرف نفسه."
	q.big_text = letter
	q.choices = _letter_choices(int(recipe.group), letter, r)
	q.answer = letter
	q.choice_font = 96
	q.hint_en = "Look at the dots and the curve of the letter."
	q.hint_ar = "انظر إلى النقط وشكل الحرف جيدًا."
	return q

func _q_letter_in_word(recipe: Dictionary, r: RandomNumberGenerator) -> Dictionary:
	var letter := str(recipe.letter)
	var example := _example_for(int(recipe.group), letter)
	var q := _base(recipe, "letter_in_word", "arabic")
	match str(example.mode):
		"word":
			q.prompt_en = "Find this letter inside the word."
			q.prompt_ar = "ابحث عن هذا الحرف داخل الكلمة."
		"pattern":
			q.prompt_en = "Find this letter inside the two-letter pattern."
			q.prompt_ar = "ابحث عن هذا الحرف داخل المثال."
		_:
			q.prompt_en = "Tap this letter again."
			q.prompt_ar = "المس الحرف نفسه مرة أخرى."
	q.big_text = str(example.text)
	q.choices = _letter_choices(int(recipe.group), letter, r)
	q.answer = letter
	q.choice_font = 92
	q.hint_en = "Read from right to left and look for the dots."
	q.hint_ar = "اقرأ من اليمين إلى اليسار وابحث عن النقط."
	return q

func _q_dot_place(recipe: Dictionary) -> Dictionary:
	var letter := str(recipe.letter)
	var base := str(recipe.base)
	var dots := int(recipe.dots)
	var pos := str(recipe.pos)
	var q := _base(recipe, "dot_place", "arabic")
	q.prompt_en = "Place the correct dots on the letter."
	q.prompt_ar = "ضع النقط الصحيحة للحرف:  %s" % letter
	q.big_text = ""
	q.visual = {"type": "dot_place", "base": base, "target_letter": letter, "target_dots": dots, "target_pos": pos}
	q.answer = "%s:%d" % [pos, dots]
	q.choices = []
	q.hint_en = "Check if the dots are above, below, or none."
	if dots == 0:
		q.hint_ar = "هذا الحرف ليس له نقط! اضغط تحقق مباشرة."
	elif pos == "above":
		q.hint_ar = "تلميح: حرف (%s) له %d نقط فوق الحرف." % [letter, dots]
	else:
		q.hint_ar = "تلميح: حرف (%s) له %d نقط تحت الحرف." % [letter, dots]
	return q

func _q_harakat_match(recipe: Dictionary, r: RandomNumberGenerator) -> Dictionary:
	var letter := str(recipe.letter)
	var v_idx := clampi(int(recipe.vowel), 0, 2)
	var target_h: Dictionary = HARAKAT[v_idx]
	var q := _base(recipe, "harakat_match", "arabic")
	q.prompt_en = "Match the haraka vowel."
	q.prompt_ar = "اختر الحرف الذي يحمل:  %s" % str(target_h.name_ar)
	q.big_text = str(target_h.sound_ar)
	var choices: Array = []
	for i in range(3):
		choices.append(letter + str(HARAKAT[i].mark))
	_shuffle(choices, r)
	q.choices = choices
	q.answer = letter + str(target_h.mark)
	q.choice_font = 96
	q.hint_en = "Fatha is above, Damma is a loop above, Kasra is below."
	q.hint_ar = "الفتحة فوق الحرف، الضمة واو صغيرة فوقه، والكسرة تحته."
	return q

func _q_word_build(recipe: Dictionary, level: int, r: RandomNumberGenerator) -> Dictionary:
	var word := _word_for(recipe)
	var tiles: Array = (word.get("tiles", []) as Array).duplicate()
	var q := _base(recipe, "word_build", "arabic")
	q.prompt_en = "Build the word from right to left."
	q.prompt_ar = "ركّب الكلمة من اليمين إلى اليسار."
	q.big_text = str(word.get("text", ""))
	q.meaning = str(word.get("meaning", ""))
	q.visual = {"type": "picture", "picture": str(word.get("picture", ""))}
	var choices: Array = tiles.duplicate()
	if level >= 2:
		var decoy := _decoy_tile(tiles, r)
		if decoy != "":
			choices.append(decoy)
	_shuffle(choices, r)
	q.choices = choices
	q.tiles = tiles
	q.answer = " ".join(tiles)
	q.choice_font = 68
	q.hint_en = "Compare with the model above, then undo one piece."
	q.hint_ar = "قارن مع النموذج فوق ثم تراجع عن قطعة واحدة إذا أخطأت."
	return q

func _decoy_tile(tiles: Array, r: RandomNumberGenerator) -> String:
	var start := r.randi_range(0, maxi(0, flat_words.size() - 1))
	for step in range(flat_words.size()):
		var entry: Dictionary = flat_words[(start + step) % flat_words.size()]
		var word := _word_for(entry)
		for tile in word.get("tiles", []):
			if not tiles.has(str(tile)):
				return str(tile)
	return ""

func _q_word_recall(recipe: Dictionary, r: RandomNumberGenerator) -> Dictionary:
	var word := _word_for(recipe)
	var target := str(word.get("text", ""))
	var groups: Array = arabic.get("groups", [])
	var gi := int(recipe.get("group", 0))
	var q := _base(recipe, "word_recall", "arabic")
	q.prompt_en = "Which word names the picture?"
	q.prompt_ar = "أيّ كلمة تدلّ على هذه الصورة؟"
	q.big_text = ""
	q.meaning = str(word.get("meaning", ""))
	q.visual = {"type": "picture", "picture": str(word.get("picture", ""))}
	var pool: Array = []
	if gi >= 0 and gi < groups.size():
		for other in groups[gi].get("words", []):
			var text := str(other.get("text", ""))
			if text != target and not pool.has(text):
				pool.append(text)
	for other_group in groups:
		for other in other_group.get("words", []):
			var text2 := str(other.get("text", ""))
			if text2 != target and not pool.has(text2):
				pool.append(text2)
	_shuffle(pool, r)
	var choices: Array = [target]
	for item in pool:
		if choices.size() < 3:
			choices.append(str(item))
	_shuffle(choices, r)
	q.choices = choices
	q.answer = target
	q.choice_font = 60
	q.hint_en = "Look at the first letter and the dots."
	q.hint_ar = "انظر إلى الحرف الأول والنقط وتذكّر الكلمة."
	return q

func _number_choices(correct: int, r: RandomNumberGenerator, offsets: Array = []) -> Array:
	var source: Array = offsets if not offsets.is_empty() else [1, -1, 2, -2, 3, -3, 4, -4, 5, -5, 10, -10]
	var offs: Array = source.duplicate()
	_shuffle(offs, r)
	var cands: Array = []
	for off in offs:
		var v: int = correct + int(off)
		if v >= 0 and v != correct and not cands.has(v):
			cands.append(v)
		if cands.size() == 2:
			break
	var extra := 1
	while cands.size() < 2:
		var v2 := correct + extra
		if v2 != correct and not cands.has(v2):
			cands.append(v2)
		extra += 1
	var all: Array = [correct, cands[0], cands[1]]
	_shuffle(all, r)
	var out: Array = []
	for v in all:
		out.append(str(int(v)))
	return out

func _q_count(recipe: Dictionary, r: RandomNumberGenerator) -> Dictionary:
	var a := int(recipe.a)
	var q := _base(recipe, "count", "math")
	q.prompt_en = "Count the stones and choose the number."
	q.prompt_ar = "اضغط على كل كرة كي لتعدّها، ثم اختر العدد."
	q.visual = {"type": "count", "n": a}
	q.choices = _number_choices(a, r)
	q.answer = str(a)
	q.hint_en = "Touch each stone and count out loud."
	q.hint_ar = "المس كل كرة كي وعدّها بصوتٍ عالٍ."
	return q

func _q_compare(recipe: Dictionary, r: RandomNumberGenerator) -> Dictionary:
	var a := int(recipe.a)
	var b := int(recipe.b)
	var answer := maxi(a, b)
	var other := mini(a, b)
	var third := other - 1
	if third < 0 or third == answer:
		third = answer + 2
	var all: Array = [answer, other, third]
	_shuffle(all, r)
	var q := _base(recipe, "compare", "math")
	q.prompt_en = "Which pile has more stones?"
	q.prompt_ar = "أيّ مجموعة فيها كرات كي أكثر؟"
	q.visual = {"type": "compare", "a": a, "b": b}
	q.choices = []
	for v in all:
		q.choices.append(str(int(v)))
	q.answer = str(answer)
	q.hint_en = "Count both piles, then pick the bigger number."
	q.hint_ar = "عدّ المجموعتين ثم اختر العدد الأكبر."
	return q

func _q_add(recipe: Dictionary, r: RandomNumberGenerator) -> Dictionary:
	var a := int(recipe.a)
	var b := int(recipe.b)
	var answer := a + b
	var q := _base(recipe, "add", "math")
	q.prompt_en = "Add the two groups together."
	q.prompt_ar = "اجمع المجموعتين معًا."
	q.big_text = "%d + %d = ?" % [a, b]
	q.visual = {"type": "add", "a": a, "b": b}
	q.choices = _number_choices(answer, r)
	q.answer = str(answer)
	q.hint_en = "Start with the first group and count on."
	q.hint_ar = "ابدأ بالمجموعة الأولى وتابع العدّ."
	return q

func _q_sub(recipe: Dictionary, r: RandomNumberGenerator) -> Dictionary:
	var a := int(recipe.a)
	var b := int(recipe.b)
	var answer := a - b
	var q := _base(recipe, "sub", "math")
	q.prompt_en = "Take away the crossed stones."
	q.prompt_ar = "اطرح الكرات المشطوبة."
	q.big_text = "%d − %d = ?" % [a, b]
	q.visual = {"type": "sub", "a": a, "b": b}
	q.choices = _number_choices(answer, r)
	q.answer = str(answer)
	q.hint_en = "Count only the stones that are not crossed out."
	q.hint_ar = "عدّ الكرات التي لم تُشطب فقط."
	return q

func _q_groups(recipe: Dictionary, r: RandomNumberGenerator) -> Dictionary:
	var rows := int(recipe.rows)
	var cols := int(recipe.cols)
	var answer := rows * cols
	var q := _base(recipe, "groups", "math")
	q.prompt_en = "%d equal groups of %d. How many altogether?" % [rows, cols]
	q.prompt_ar = "%d مجموعات متساوية، في كلٍّ منها %d. كم المجموع؟" % [rows, cols]
	q.big_text = "%d × %d = ?" % [rows, cols]
	q.visual = {"type": "groups", "rows": rows, "cols": cols}
	q.choices = _number_choices(answer, r)
	q.answer = str(answer)
	q.hint_en = "Count one group, then count the groups together."
	q.hint_ar = "عدّ مجموعة واحدة ثم اجمع كل المجموعات معًا."
	return q

func _q_double(recipe: Dictionary, r: RandomNumberGenerator) -> Dictionary:
	var a := int(recipe.a)
	var answer := a + a
	var q := _base(recipe, "double", "math")
	q.prompt_en = "Double the number: add it to itself."
	q.prompt_ar = "ضاعف العدد: اجمعه مع نفسه."
	q.big_text = "%d + %d = ?" % [a, a]
	q.visual = {"type": "double", "a": a}
	q.choices = _number_choices(answer, r)
	q.answer = str(answer)
	q.hint_en = "Both groups are the same size. Count them together."
	q.hint_ar = "المجموعتان متساويتان. عدّهما معًا."
	return q

func _q_pattern(recipe: Dictionary, r: RandomNumberGenerator) -> Dictionary:
	var start := int(recipe.start)
	var step := int(recipe.step)
	var seq: Array = []
	for i in range(4):
		seq.append(start + step * i)
	var answer := start + step * 4
	var q := _base(recipe, "pattern", "math")
	q.prompt_en = "What number comes next?"
	q.prompt_ar = "ما العدد التالي في النمط؟"
	q.visual = {"type": "pattern", "seq": seq}
	q.choices = _number_choices(answer, r, [step, -step, 1, -1, 2, -2, 10, -10])
	q.answer = str(answer)
	q.hint_en = "Look at how much the numbers grow each time."
	q.hint_ar = "انظر كم يزيد العدد في كل خطوة."
	return q

func _q_number_line(recipe: Dictionary) -> Dictionary:
	var a := int(recipe.a)
	var b := int(recipe.b)
	var op := str(recipe.op)
	var answer := (a + b) if op == "+" else (a - b)
	var min_v := maxi(0, mini(a, answer) - 3)
	var max_v := maxi(a, answer) + 5
	var q := _base(recipe, "number_line", "math")
	q.prompt_en = "Hop Goku on the number line to solve."
	var verb := "اقفز إلى الأمام" if op == "+" else "اقفز إلى الخلف"
	q.prompt_ar = "ساعد غوكو: %s على خط الأعداد لإيجاد الناتج!" % verb
	q.big_text = "%d %s %d = ?" % [a, op if op == "+" else "−", b]
	q.visual = {"type": "number_line", "start": a, "target": answer, "min": min_v, "max": max_v, "op": op, "delta": b}
	q.answer = str(answer)
	q.choices = []
	q.hint_en = "Use +10/+1 or -10/-1 to move Goku to the answer."
	q.hint_ar = "استخدم +١٠ و+١ أو -١٠ و-١ لتحريك غوكو إلى %d." % answer
	return q

func _q_place_value(recipe: Dictionary) -> Dictionary:
	var target := int(recipe.target)
	var tens := target / 10
	var ones := target % 10
	var q := _base(recipe, "place_value", "math")
	q.prompt_en = "Build the number with tens rods and ones cubes."
	q.prompt_ar = "كوّن العدد (%d) باستخدام أعمدة العشرات ومكعبات الآحاد!" % target
	q.big_text = str(target)
	q.visual = {"type": "place_value", "target": target}
	q.answer = str(target)
	q.choices = []
	q.hint_en = "Add tens rods and ones cubes."
	q.hint_ar = "تحتاج إلى %d عشرات و%d آحاد." % [tens, ones]
	return q

func _format_clock(hr: int, mn: int) -> String:
	return "%d:%02d" % [hr, mn]

func _q_clock_read(recipe: Dictionary, r: RandomNumberGenerator) -> Dictionary:
	var hr := int(recipe.hour)
	var mn := int(recipe.minute)
	var ans := _format_clock(hr, mn)
	var q := _base(recipe, "clock_read", "math")
	q.prompt_en = "What time is shown on Big Ben?"
	q.prompt_ar = "كم الساعة في برج بيغ بن الآن؟"
	q.visual = {"type": "clock_read", "hour": hr, "minute": mn}
	var cands: Array = [ans]
	var offsets := [[1, 0], [-1, 0], [0, 30], [2, 0], [0, 15]]
	_shuffle(offsets, r)
	for off in offsets:
		var nh := posmod(hr - 1 + int(off[0]), 12) + 1
		var nm := posmod(mn + int(off[1]), 60)
		var txt := _format_clock(nh, nm)
		if not cands.has(txt):
			cands.append(txt)
		if cands.size() >= 3:
			break
	_shuffle(cands, r)
	q.choices = cands
	q.answer = ans
	q.choice_font = 58
	q.hint_en = "Short hand is hours, long hand is minutes."
	q.hint_ar = "العقرب القصير للساعات (%d) والطويل للدقائق (%02d)." % [hr, mn]
	return q

func _q_balance_scale(recipe: Dictionary, r: RandomNumberGenerator) -> Dictionary:
	var la := int(recipe.left_a)
	var lb := int(recipe.left_b)
	var ra := int(recipe.right_a)
	var answer := (la + lb) - ra
	var q := _base(recipe, "balance_scale", "math")
	q.prompt_en = "Find the number that balances the scale."
	q.prompt_ar = "اختر العدد الذي يوازن كفتَي الميزان!"
	q.big_text = "%d + %d = %d + ?" % [la, lb, ra]
	q.visual = {"type": "balance_scale", "left_a": la, "left_b": lb, "right_a": ra, "answer": answer}
	q.choices = _number_choices(answer, r)
	q.answer = str(answer)
	q.hint_en = "Make both sides equal the same total."
	q.hint_ar = "مجموع الكفة اليسرى هو %d. كم نضيف إلى %d؟" % [la + lb, ra]
	return q

func _q_word_problem(recipe: Dictionary, r: RandomNumberGenerator) -> Dictionary:
	var wps: Array = math.get("word_problems", [])
	var wp: Dictionary = wps[int(recipe.idx)]
	var a := int(wp.a)
	var b := int(wp.b)
	var op := str(wp.op)
	var ans := (a + b) if op == "+" else ((a - b) if op == "-" else (a * b))
	var sym := "+" if op == "+" else ("−" if op == "-" else "×")
	var q := _base(recipe, "word_problem", "math")
	q.prompt_en = "Solve the story problem."
	q.prompt_ar = str(wp.story_ar)
	q.big_text = "%d %s %d = ?" % [a, sym, b]
	q.visual = {"type": "word_problem", "a": a, "b": b, "op": op, "icon": str(wp.get("icon", "⚡")), "unit_ar": str(wp.get("unit_ar", ""))}
	q.choices = _number_choices(ans, r, [1, -1, 2, -2, 5, -5, 10, -10])
	q.answer = str(ans)
	q.choice_font = 52
	q.hint_en = "Use the tens rods and ones cubes to check."
	q.hint_ar = str(wp.get("hint_ar", "انظر إلى أعمدة العشرات ومكعبات الآحاد."))
	return q

func _q_sentence_complete(recipe: Dictionary, r: RandomNumberGenerator) -> Dictionary:
	var sents: Array = arabic.get("sentences", [])
	var s: Dictionary = sents[int(recipe.idx)]
	var ans := str(s.answer)
	var dist: Array = s.get("distractors", [])
	var choices: Array = [ans]
	for d in dist:
		if choices.size() < 3 and str(d) != ans:
			choices.append(str(d))
	_shuffle(choices, r)
	var q := _base(recipe, "sentence_complete", "arabic")
	q.prompt_en = "Complete the Arabic sentence."
	q.prompt_ar = "اختر الكلمة المناسبة لإكمال الجملة!"
	q.big_text = ""
	q.visual = {"type": "sentence_complete", "before": str(s.before), "after": str(s.after), "icon": str(s.get("icon", "📖"))}
	q.choices = choices
	q.answer = ans
	q.choice_font = 42
	q.hint_en = "Read the sentence out loud with each choice."
	q.hint_ar = str(s.get("hint_ar", "اقرأ الجملة مع كل خيار واختر الأنسب للمعنى."))
	return q

func _q_letter_form(recipe: Dictionary, r: RandomNumberGenerator) -> Dictionary:
	var lfs: Array = arabic.get("letter_forms", [])
	var lf: Dictionary = lfs[int(recipe.idx)]
	var ans := str(lf.answer)
	var choices: Array = (lf.get("choices", []) as Array).duplicate()
	_shuffle(choices, r)
	var q := _base(recipe, "letter_form", "arabic")
	q.prompt_en = "Pick the matching connected letter form."
	q.prompt_ar = "اختر شكل حرف (%s) في %s!" % [str(lf.letter), str(lf.position_ar)]
	q.big_text = ""
	q.visual = {"type": "letter_form", "word": str(lf.word), "letter": str(lf.letter), "position_ar": str(lf.position_ar)}
	q.choices = choices
	q.answer = ans
	q.choice_font = 64
	q.hint_en = "Look at whether it connects left, right, or both."
	q.hint_ar = str(lf.get("hint_ar", "لاحظ هل يتصل الحرف من اليمين أو اليسار أو الجهتين."))
	return q

func _q_shamsiya_qamariya(recipe: Dictionary) -> Dictionary:
	var sqs: Array = arabic.get("shamsiya_qamariya", [])
	var sq: Dictionary = sqs[int(recipe.idx)]
	var is_sun := str(sq.kind) == "shamsiya"
	var sun_lbl := "☀️ شَمْسِيَّة"
	var moon_lbl := "🌙 قَمَرِيَّة"
	var q := _base(recipe, "shamsiya_qamariya", "arabic")
	q.prompt_en = "Is this Sun Lam or Moon Lam?"
	q.prompt_ar = "هل (ال) في هذه الكلمة شمسية أم قمرية؟"
	q.big_text = ""
	q.visual = {"type": "shamsiya_qamariya", "word": str(sq.word), "icon": str(sq.get("icon", "✨"))}
	q.choices = [sun_lbl, moon_lbl]
	q.answer = sun_lbl if is_sun else moon_lbl
	q.choice_font = 40
	q.hint_en = "If you pronounce the Lam clearly, it is Moon Lam."
	q.hint_ar = str(sq.get("hint_ar", "إذا نطقت اللام بوضوح فهي قمرية، وإذا اختفت فهي شمسية."))
	return q

# ---------------------------------------------------------------------------
# Scoring helpers
# ---------------------------------------------------------------------------

static func score_stars(first_correct: int) -> int:
	if first_correct >= 5:
		return 3
	if first_correct >= 3:
		return 2
	return 1

static func next_zone_level(current: int, first_correct: int, _strong_streak: int) -> Dictionary:
	if first_correct >= 4:
		return {"level": clampi(current + 1, 0, 2), "streak": 0}
	if first_correct <= 2:
		return {"level": clampi(current - 1, 0, 2), "streak": 0}
	return {"level": clampi(current, 0, 2), "streak": 0}

static func effective_level(zone_level: int, support_mode: int) -> int:
	return clampi(zone_level + (support_mode - 1), 0, 2)
