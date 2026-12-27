
static func get_node_aabb(root: Node3D) -> AABB:
	if not root: return AABB()

	var meshes = find_all_meshes(root)
	if meshes.is_empty(): return AABB()

	var aabb = null
	for mesh in meshes:
		var transform = mesh.transform
		var parent = mesh.get_parent()
		if mesh == root:
			transform = Transform3D()
		else:
			while parent != root and parent is Node3D:
				transform = parent.transform * transform
				parent = parent.get_parent()
		
		if aabb == null: 
			aabb = transform * mesh.get_aabb()
		else: 
			aabb = aabb.merge(transform * mesh.get_aabb())
	return aabb

static func find_all_meshes(node: Node) -> Array[MeshInstance3D]:
	var children = node.find_children("*", "MeshInstance3D")
	if node is MeshInstance3D:
		children = [node] + children
	
	return children as Array[MeshInstance3D]

static func find_all_shapes(node: Node) -> Array[CollisionShape3D]:
	var children = node.find_children("*", "CollisionShape3D")
	if node is CollisionShape3D:
		children = [node] + children
	
	return children as Array[CollisionShape3D]

static func find_box_parts(node: Node) -> Array:
	var node_meshes: Array = find_all_meshes(node)
	var node_shapes: Array = find_all_shapes(node)

	if (
		len(node_meshes) == 1 and
		len(node_shapes) == 1 and
		node_meshes[0].mesh is BoxMesh and
		node_shapes[0].shape is BoxShape3D
	): return [node_meshes[0], node_shapes[0]]

	return []

static func get_prop_aabb(prop: PackedScene) -> AABB:
	if not prop: return AABB()

	var root = prop.instantiate()
	var aabb: AABB = AABB()
	if root is Node3D: aabb = Transform3D(root.basis, Vector3.ZERO) * get_node_aabb(root)
	root.free()

	return aabb

static func make_mesh(mesh: ImmediateMesh, aabb: AABB) -> void:
	var a = aabb.grow(0.005).position
	var b = aabb.grow(0.005).end

	# bottom vertices
	var bottom_aa = Vector3(a.x, a.y, a.z)
	var bottom_ab = Vector3(a.x, a.y, b.z)
	var bottom_ba = Vector3(b.x, a.y, a.z)
	var bottom_bb = Vector3(b.x, a.y, b.z)

	# top vertices
	var top_aa = Vector3(a.x, b.y, a.z)
	var top_ab = Vector3(a.x, b.y, b.z)
	var top_ba = Vector3(b.x, b.y, a.z)
	var top_bb = Vector3(b.x, b.y, b.z)

	# draw immediate mesh lines
	mesh.clear_surfaces()
	mesh.surface_begin(Mesh.PRIMITIVE_LINES)

	# ----- bottom --------------
	# aa -> ab
	mesh.surface_add_vertex(bottom_aa)
	mesh.surface_add_vertex(bottom_ab)

	# ab -> bb
	mesh.surface_add_vertex(bottom_ab)
	mesh.surface_add_vertex(bottom_bb)

	# bb -> ba
	mesh.surface_add_vertex(bottom_bb)
	mesh.surface_add_vertex(bottom_ba)

	# ba -> aa
	mesh.surface_add_vertex(bottom_ba)
	mesh.surface_add_vertex(bottom_aa)

	# ----- top ------------------
	# aa -> ab
	mesh.surface_add_vertex(top_aa)
	mesh.surface_add_vertex(top_ab)

	# ab -> bb
	mesh.surface_add_vertex(top_ab)
	mesh.surface_add_vertex(top_bb)

	# bb -> ba
	mesh.surface_add_vertex(top_bb)
	mesh.surface_add_vertex(top_ba)

	# ba -> aa
	mesh.surface_add_vertex(top_ba)
	mesh.surface_add_vertex(top_aa)

	# ----- sides ----------------- 
	# bottom aa -> top aa
	mesh.surface_add_vertex(bottom_aa)
	mesh.surface_add_vertex(top_aa)

	# bottom ab -> top ab
	mesh.surface_add_vertex(bottom_ab)
	mesh.surface_add_vertex(top_ab)

	# bottom bb -> top bb
	mesh.surface_add_vertex(bottom_bb)
	mesh.surface_add_vertex(top_bb)

	# bottom ba -> top ba
	mesh.surface_add_vertex(bottom_ba)
	mesh.surface_add_vertex(top_ba)

	mesh.surface_end()