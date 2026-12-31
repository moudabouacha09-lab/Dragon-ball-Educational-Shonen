class_name GokuForms
extends RefCounted

# Registry for all 11 iconic Goku transformations (for personal use).
# All names, descriptions, and unlock conditions are in child-friendly Arabic.

const FORM_ORDER := [
	"base",
	"kaioken",
	"ssj",
	"ssj2",
	"ssj3",
	"ssj4",
	"ssg",
	"ssb",
	"ssb_kaioken",
	"ui_sign",
	"mui",
]

const FORMS := [
	{
		"id": "base",
		"index": 1,
		"hotkey": "1",
		"name_ar": "غوكو العادي",
		"tag_ar": "بداية الأسطورة",
		"hair_style": "base",
		"hair_color": Color("151926"),
		"hair_rim": Color("7da6d8"),
		"eye_color": Color("141820"),
		"brow_color": Color("151926"),
		"hide_brows": false,
		"eye_rim_red": false,
		"fur": false,
		"aura_inner": Color("e6f7ff"),
		"aura_outer": Color("6cd4ff"),
		"aura_always": false,
		"dual_aura": false,
		"lightning": false,
		"lightning_color": Color("80e8ff"),
		"beam_inner": Color("e8fbff"),
		"beam_outer": Color("2daeff"),
		"badge_color": Color("f27d1c"),
		"speed_mult": 1.0,
		"jump_mult": 1.0,
		"unlock_type": "start",
		"unlock_desc_ar": "مفتوح من البداية",
	},
	{
		"id": "kaioken",
		"index": 2,
		"hotkey": "2",
		"name_ar": "كايوكين",
		"tag_ar": "هالة القوة الحمراء",
		"hair_style": "base",
		"hair_color": Color("2c121b"),
		"hair_rim": Color("ff5c6c"),
		"eye_color": Color("d41f38"),
		"brow_color": Color("2c121b"),
		"hide_brows": false,
		"eye_rim_red": false,
		"fur": false,
		"aura_inner": Color("ff8066"),
		"aura_outer": Color("e61938"),
		"aura_always": true,
		"dual_aura": false,
		"lightning": false,
		"lightning_color": Color("ff6b7a"),
		"beam_inner": Color("ffd4c8"),
		"beam_outer": Color("ff2848"),
		"badge_color": Color("e63244"),
		"speed_mult": 1.12,
		"jump_mult": 1.06,
		"unlock_type": "orbs",
		"orbs": 5,
		"unlock_desc_ar": "اجمع ٥ كرات كي",
	},
	{
		"id": "ssj",
		"index": 3,
		"hotkey": "3",
		"name_ar": "سوبر سايان",
		"tag_ar": "المحارب الذهبي",
		"hair_style": "ssj",
		"hair_color": Color("ffdb4a"),
		"hair_rim": Color("fff8b0"),
		"eye_color": Color("25d9a8"),
		"brow_color": Color("f5c82e"),
		"hide_brows": false,
		"eye_rim_red": false,
		"fur": false,
		"aura_inner": Color("fff699"),
		"aura_outer": Color("ffaa14"),
		"aura_always": true,
		"dual_aura": false,
		"lightning": false,
		"lightning_color": Color("ffe666"),
		"beam_inner": Color("fffbe0"),
		"beam_outer": Color("ffc125"),
		"badge_color": Color("ffca28"),
		"speed_mult": 1.20,
		"jump_mult": 1.12,
		"unlock_type": "beacons_or_orbs",
		"beacons": 1,
		"orbs": 12,
		"unlock_desc_ar": "أضئ منارة واحدة أو اجمع ١٢ كرة كي",
	},
	{
		"id": "ssj2",
		"index": 4,
		"hotkey": "4",
		"name_ar": "سوبر سايان ٢",
		"tag_ar": "البرق الذهبي",
		"hair_style": "ssj2",
		"hair_color": Color("ffe866"),
		"hair_rim": Color("ffffff"),
		"eye_color": Color("28ebb4"),
		"brow_color": Color("ffd83d"),
		"hide_brows": false,
		"eye_rim_red": false,
		"fur": false,
		"aura_inner": Color("ffffb8"),
		"aura_outer": Color("ffbe18"),
		"aura_always": true,
		"dual_aura": false,
		"lightning": true,
		"lightning_color": Color("7eeaff"),
		"beam_inner": Color("eaffff"),
		"beam_outer": Color("ffd230"),
		"badge_color": Color("ffe042"),
		"speed_mult": 1.26,
		"jump_mult": 1.16,
		"unlock_type": "beacons_or_orbs",
		"beacons": 2,
		"orbs": 20,
		"unlock_desc_ar": "أضئ منارتين أو اجمع ٢٠ كرة كي",
	},
	{
		"id": "ssj3",
		"index": 5,
		"hotkey": "5",
		"name_ar": "سوبر سايان ٣",
		"tag_ar": "العاصفة الذهبية الكبرى",
		"hair_style": "ssj3",
		"hair_color": Color("ffdc48"),
		"hair_rim": Color("fff4a8"),
		"eye_color": Color("24e0aa"),
		"brow_color": Color("f2c096"),
		"hide_brows": true,
		"eye_rim_red": false,
		"fur": false,
		"aura_inner": Color("fff2a0"),
		"aura_outer": Color("ff9a14"),
		"aura_always": true,
		"dual_aura": false,
		"lightning": true,
		"lightning_color": Color("82edff"),
		"beam_inner": Color("fff8c8"),
		"beam_outer": Color("ffaa1c"),
		"badge_color": Color("ffad1a"),
		"speed_mult": 1.32,
		"jump_mult": 1.20,
		"unlock_type": "beacons_or_orbs",
		"beacons": 3,
		"orbs": 28,
		"unlock_desc_ar": "أضئ ٣ منارات أو اجمع ٢٨ كرة كي",
	},
	{
		"id": "ssj4",
		"index": 6,
		"hotkey": "6",
		"name_ar": "سوبر سايان ٤",
		"tag_ar": "قوة السايان البرية",
		"hair_style": "ssj4",
		"hair_color": Color("141720"),
		"hair_rim": Color("ff4d6d"),
		"eye_color": Color("ffd438"),
		"brow_color": Color("141720"),
		"hide_brows": false,
		"eye_rim_red": true,
		"fur": true,
		"aura_inner": Color("ffdf7a"),
		"aura_outer": Color("ff4d38"),
		"aura_always": true,
		"dual_aura": false,
		"lightning": false,
		"lightning_color": Color("ff9e4a"),
		"beam_inner": Color("fff0c0"),
		"beam_outer": Color("ff4060"),
		"badge_color": Color("c92448"),
		"speed_mult": 1.36,
		"jump_mult": 1.22,
		"unlock_type": "beacons_or_dbs",
		"beacons": 4,
		"dbs": 3,
		"unlock_desc_ar": "أضئ ٤ منارات أو جد ٣ كرات تنين",
	},
	{
		"id": "ssg",
		"index": 7,
		"hotkey": "7",
		"name_ar": "سوبر سايان غود",
		"tag_ar": "لهب الطاقة القرمزية",
		"hair_style": "ssg",
		"hair_color": Color("eb2355"),
		"hair_rim": Color("ff9eb0"),
		"eye_color": Color("ff2e60"),
		"brow_color": Color("eb2355"),
		"hide_brows": false,
		"eye_rim_red": false,
		"fur": false,
		"aura_inner": Color("ff9a3d"),
		"aura_outer": Color("ff1e56"),
		"aura_always": true,
		"dual_aura": false,
		"lightning": false,
		"lightning_color": Color("ff6e88"),
		"beam_inner": Color("ffe0c4"),
		"beam_outer": Color("ff2a60"),
		"badge_color": Color("ff2e62"),
		"speed_mult": 1.40,
		"jump_mult": 1.25,
		"unlock_type": "beacons",
		"beacons": 5,
		"unlock_desc_ar": "أضئ جميع المنارات الخمس",
	},
	{
		"id": "ssb",
		"index": 8,
		"hotkey": "8",
		"name_ar": "سوبر سايان بلو",
		"tag_ar": "سكون الكي الأزرق",
		"hair_style": "ssj",
		"hair_color": Color("1fd2ff"),
		"hair_rim": Color("c4f6ff"),
		"eye_color": Color("3ce6ff"),
		"brow_color": Color("14b8f0"),
		"hide_brows": false,
		"eye_rim_red": false,
		"fur": false,
		"aura_inner": Color("8cf0ff"),
		"aura_outer": Color("0e7eff"),
		"aura_always": true,
		"dual_aura": false,
		"lightning": false,
		"lightning_color": Color("9af2ff"),
		"beam_inner": Color("e8ffff"),
		"beam_outer": Color("1aa8ff"),
		"badge_color": Color("1ec8ff"),
		"speed_mult": 1.44,
		"jump_mult": 1.28,
		"unlock_type": "stars",
		"stars": 6,
		"unlock_desc_ar": "احصل على ٦ نجوم في التحديات",
	},
	{
		"id": "ssb_kaioken",
		"index": 9,
		"hotkey": "9",
		"name_ar": "بلو كايوكين",
		"tag_ar": "الطاقة المزدوجة الخارقة",
		"hair_style": "ssj2",
		"hair_color": Color("44dcff"),
		"hair_rim": Color("ff7084"),
		"eye_color": Color("6ef0ff"),
		"brow_color": Color("38ccf5"),
		"hide_brows": false,
		"eye_rim_red": false,
		"fur": false,
		"aura_inner": Color("36e0ff"),
		"aura_outer": Color("ff2846"),
		"aura_always": true,
		"dual_aura": true,
		"lightning": true,
		"lightning_color": Color("ff5c72"),
		"beam_inner": Color("7af0ff"),
		"beam_outer": Color("ff2e52"),
		"badge_color": Color("a448e0"),
		"speed_mult": 1.50,
		"jump_mult": 1.32,
		"unlock_type": "stars",
		"stars": 9,
		"unlock_desc_ar": "احصل على ٩ نجوم في التحديات",
	},
	{
		"id": "ui_sign",
		"index": 10,
		"hotkey": "0",
		"name_ar": "الغريزة الفائقة (إشارة)",
		"tag_ar": "سكينة القوة الفضية",
		"hair_style": "base",
		"hair_color": Color("1a2133"),
		"hair_rim": Color("dceeff"),
		"eye_color": Color("e2f0ff"),
		"brow_color": Color("1a2133"),
		"hide_brows": false,
		"eye_rim_red": false,
		"fur": false,
		"aura_inner": Color("e8f4ff"),
		"aura_outer": Color("5892ff"),
		"aura_always": true,
		"dual_aura": false,
		"lightning": false,
		"lightning_color": Color("cce8ff"),
		"beam_inner": Color("ffffff"),
		"beam_outer": Color("6aa4ff"),
		"badge_color": Color("6e9eff"),
		"speed_mult": 1.55,
		"jump_mult": 1.35,
		"unlock_type": "stars",
		"stars": 12,
		"unlock_desc_ar": "احصل على ١٢ نجمة في التحديات",
	},
	{
		"id": "mui",
		"index": 11,
		"hotkey": "-",
		"name_ar": "الغريزة الفائقة المتقنة",
		"tag_ar": "ذروة النور الفضي",
		"hair_style": "ssj2",
		"hair_color": Color("eef4ff"),
		"hair_rim": Color("d8c4ff"),
		"eye_color": Color("ffffff"),
		"brow_color": Color("dce6ff"),
		"hide_brows": false,
		"eye_rim_red": false,
		"fur": false,
		"aura_inner": Color("ffffff"),
		"aura_outer": Color("a680ff"),
		"aura_always": true,
		"dual_aura": true,
		"lightning": true,
		"lightning_color": Color("e4dcff"),
		"beam_inner": Color("ffffff"),
		"beam_outer": Color("9d88ff"),
		"badge_color": Color("d8e4ff"),
		"speed_mult": 1.62,
		"jump_mult": 1.40,
		"unlock_type": "dbs_or_stars",
		"dbs": 7,
		"stars": 15,
		"unlock_desc_ar": "اجمع ٧ كرات تنين أو ١٥ نجمة",
	},
]

static func by_id(form_id: String) -> Dictionary:
	for f in FORMS:
		if str(f.id) == form_id:
			return f
	return FORMS[0]

static func count_stats(progress: Dictionary) -> Dictionary:
	var orbs := (progress.get("orbs", []) as Array).size() if progress.get("orbs") is Array else 0
	var dbs := (progress.get("dragon_balls", []) as Array).size() if progress.get("dragon_balls") is Array else 0
	var beacons := 0
	var stars := 0
	var zones = progress.get("zones", {})
	if zones is Dictionary:
		for zid in zones:
			var zs = zones[zid]
			if zs is Dictionary:
				stars += int(zs.get("stars", 0))
				if bool(zs.get("seal", false)):
					beacons += 1
	return {"orbs": orbs, "dbs": dbs, "beacons": beacons, "stars": stars}

static func is_unlocked(progress: Dictionary, form_id: String) -> bool:
	if form_id == "base":
		return true
	var settings = progress.get("settings", {})
	if settings is Dictionary and bool(settings.get("unlock_all_forms", false)):
		return true
	var stats := count_stats(progress)
	var f := by_id(form_id)
	match str(f.get("unlock_type", "start")):
		"start":
			return true
		"orbs":
			return int(stats.orbs) >= int(f.get("orbs", 999))
		"beacons":
			return int(stats.beacons) >= int(f.get("beacons", 999))
		"stars":
			return int(stats.stars) >= int(f.get("stars", 999))
		"beacons_or_orbs":
			return int(stats.beacons) >= int(f.get("beacons", 999)) or int(stats.orbs) >= int(f.get("orbs", 999))
		"beacons_or_dbs":
			return int(stats.beacons) >= int(f.get("beacons", 999)) or int(stats.dbs) >= int(f.get("dbs", 999))
		"dbs_or_stars":
			return int(stats.dbs) >= int(f.get("dbs", 999)) or int(stats.stars) >= int(f.get("stars", 999))
	return false

static func compute_unlocked(progress: Dictionary) -> Array:
	var out: Array = []
	for fid in FORM_ORDER:
		if is_unlocked(progress, str(fid)):
			out.append(str(fid))
	return out

static func form_id_for_hotkey(keycode: int) -> String:
	match keycode:
		KEY_1: return "base"
		KEY_2: return "kaioken"
		KEY_3: return "ssj"
		KEY_4: return "ssj2"
		KEY_5: return "ssj3"
		KEY_6: return "ssj4"
		KEY_7: return "ssg"
		KEY_8: return "ssb"
		KEY_9: return "ssb_kaioken"
		KEY_0: return "ui_sign"
		KEY_MINUS: return "mui"
	return ""
