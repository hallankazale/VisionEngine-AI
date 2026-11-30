extends Reference

var cache = {}

func material(color):
	var key = str(color)
	if cache.has(key):
		return cache[key]
	var mat = SpatialMaterial.new()
	mat.albedo_color = color
	mat.roughness = 0.85
	mat.params_diffuse_mode = SpatialMaterial.DIFFUSE_LAMBERT
	mat.params_specular_mode = SpatialMaterial.SPECULAR_DISABLED
	if color.a < 1.0:
		mat.flags_transparent = true
	cache[key] = mat
	return mat

func apply_to_tree(node):
	if node is MeshInstance and node.material_override is SpatialMaterial:
		var old = node.material_override
		if not old.flags_transparent and not old.flags_unshaded and not old.emission_enabled:
			node.material_override = material(old.albedo_color)
	for child in node.get_children():
		apply_to_tree(child)
