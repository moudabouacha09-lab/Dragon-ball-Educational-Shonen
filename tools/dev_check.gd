extends SceneTree

func _initialize() -> void:
	var w := World.new()
	root.add_child(w)
	var env_node := w.get_node("WorldEnvironment") as WorldEnvironment
	print("CHECK amb=", env_node.environment.ambient_light_energy, " sun=", w.sun.light_energy, " exp=", env_node.environment.tonemap_exposure)
	var labels := 0
	var limited := 0
	var stack: Array = [w]
	while stack.size() > 0:
		var n: Node = stack.pop_back()
		for c in n.get_children():
			stack.append(c)
		if n is Label3D:
			labels += 1
			var l := n as Label3D
			if l.visibility_range_end > 0.0:
				limited += 1
			if l.text.find("Eiffel") >= 0 or l.text.find("Tower") >= 0:
				print("CHECK label '", l.text, "' range=", l.visibility_range_end, " pos=", l.global_position, " parent=", l.get_parent().name)
	print("CHECK labels=", labels, " limited=", limited)
	quit()
