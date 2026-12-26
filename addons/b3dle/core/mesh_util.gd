
static func get_prop_aabb(prop: PackedScene) -> AABB:
	var root = prop.instantiate()
	var mesh = find_mesh(root)
	
	var aabb: AABB = AABB()
	if mesh: aabb = mesh.get_aabb().grow(0.005)
	
	root.free()
	return aabb

static func find_mesh(node: Node) -> MeshInstance3D:
	if node is MeshInstance3D:
		return node
	
	var children = node.find_children("*", "MeshInstance3D")
	if children.is_empty():
		return null
	
	return children[0]

static func make_mesh(mesh: ImmediateMesh, a: Vector3, b: Vector3) -> void:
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