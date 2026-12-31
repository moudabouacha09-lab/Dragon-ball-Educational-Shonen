class_name TextureKit
extends RefCounted

# Loads and caches seamless stylized 512x512 PNG textures from res://assets/textures/.
# Safe in headless mode: returns null gracefully if a texture is not yet imported.

static var _cache: Dictionary = {}

static func get_tex(tex_name: String) -> Texture2D:
	if tex_name == "":
		return null
	if _cache.has(tex_name):
		return _cache[tex_name]
	var path := "res://assets/textures/%s.png" % tex_name
	var tex: Texture2D = null
	if ResourceLoader.exists(path):
		var loaded = load(path)
		if loaded is Texture2D:
			tex = loaded
	_cache[tex_name] = tex
	return tex

static func clear_cache() -> void:
	_cache.clear()
