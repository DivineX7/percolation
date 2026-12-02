extends Node3D

const LARGE_COLUMNS := 100
const LARGE_ROWS := 100
const SMALL_COLUMNS := 40
const SMALL_ROWS := 25
const HUGE_COLUMNS := 400
const HUGE_ROWS := 250
const MASSIVE_COLUMNS := 1000
const MASSIVE_ROWS := 1000
const CELL_SIZE := 1.0
const GRID_LINE_WIDTH := 0.026
const GRID_Y := 0.045
const INITIAL_PERCENT := 50.0
const PERCOLATION_THRESHOLD := 59.2746
const TREE_CELL_FILL := 0.62
const TREE_GROUND_Y := 0.05
const FIRE_SPREAD_INTERVAL := 0.5
const FIRE_SPEEDS := [0, 1, 2, 4, 8, 16, 32, 64, 128]
const DELAYED_SLIDER_APPLY_SECONDS := 1.0
const FIRE_START_MARKER_SECONDS := 1.0
const FIRE_START_MARKER_MIN_SIZE := 34.0
const FIRE_START_MARKER_MAX_SIZE := 64.0
const FIRE_START_MARKER_FIELD_FRACTION := 0.055
const DISCORD_PROFILE_URL := "https://discord.com/users/222575994026983424"
const CONTACT_EMAIL := "info@divine-labs.link"
const MORE_PROJECTS_URL := "https://divine-labs.link/"
const PERCENT_STEP := 0.01
const MASSIVE_PERCENT_STEP := 0.0001
const SLIDER_WIDTH := 720.0
const CELL_EMPTY := 0
const CELL_TREE := 1
const CELL_FIRE := 2
const CELL_BURNED := 3
const MODE_FOREST := 0
const MODE_ZOMBIES := 1
const PIXEL_EMPTY_COLOR := Color(0.96, 0.98, 0.96, 1.0)
const PIXEL_TREE_COLOR := Color(0.12, 0.78, 0.48, 1.0)
const PIXEL_FIRE_COLOR := Color(0.96, 0.12, 0.16, 1.0)
const PIXEL_BURNED_COLOR := Color(0.62, 0.64, 0.64, 1.0)
const HUMAN_COLOR := Color(0.56, 0.57, 0.55, 1.0)
const ZOMBIE_COLOR := Color(0.12, 0.78, 0.24, 1.0)
const PIXEL_VIEW_MARGIN_X := 24.0
const PIXEL_VIEW_MARGIN_TOP := 22.0
const DENSITY_CONTROL_HEIGHT := 186.0
const PIXEL_VIEW_CONTROL_GAP := 5.0
const PIXEL_VIEW_BOTTOM_RESERVED := DENSITY_CONTROL_HEIGHT + PIXEL_VIEW_CONTROL_GAP
const LARGEST_CLUSTER_COLOR := Color(0.04, 0.22, 0.88, 1.0)
const CLUSTER_PALETTE := [
	Color(0.10, 0.66, 0.42, 1.0),
	Color(0.92, 0.45, 0.12, 1.0),
	Color(0.55, 0.30, 0.82, 1.0),
	Color(0.12, 0.58, 0.86, 1.0),
	Color(0.86, 0.22, 0.42, 1.0),
	Color(0.58, 0.66, 0.08, 1.0),
	Color(0.76, 0.36, 0.70, 1.0),
	Color(0.18, 0.68, 0.74, 1.0),
	Color(0.72, 0.50, 0.16, 1.0),
	Color(0.36, 0.46, 0.86, 1.0),
	Color(0.28, 0.74, 0.24, 1.0),
	Color(0.88, 0.28, 0.20, 1.0),
]
const ZOMBIE_CLUSTER_PALETTE := [
	Color(0.92, 0.45, 0.12, 1.0),
	Color(0.55, 0.30, 0.82, 1.0),
	Color(0.12, 0.42, 0.88, 1.0),
	Color(0.86, 0.22, 0.42, 1.0),
	Color(0.76, 0.28, 0.70, 1.0),
	Color(0.72, 0.45, 0.12, 1.0),
	Color(0.36, 0.35, 0.86, 1.0),
	Color(0.88, 0.28, 0.20, 1.0),
	Color(0.95, 0.34, 0.58, 1.0),
	Color(0.25, 0.36, 0.62, 1.0),
	Color(0.68, 0.34, 0.92, 1.0),
	Color(0.70, 0.24, 0.14, 1.0),
]

var rng := RandomNumberGenerator.new()
var tree_scene: PackedScene
var tree_visual_sources: Array[Dictionary] = []
var human_visual_sources: Array[Dictionary] = []
var current_columns := LARGE_COLUMNS
var current_rows := LARGE_ROWS
var cell_count := LARGE_COLUMNS * LARGE_ROWS
var camera: Camera3D
var field: MeshInstance3D
var grid: MeshInstance3D
var tree_root: Node3D
var fire_root: Node3D
var hud_root: Control
var pixel_view: TextureRect
var fire_start_marker: Panel
var pixel_image: Image
var pixel_texture: ImageTexture
var slider: HSlider
var reroll_button: Button
var fire_button: Button
var speed_down_button: Button
var speed_label: Label
var speed_up_button: Button
var grid_size_button: Button
var show_clusters_button: Button
var largest_fire_button: Button
var mode_button: Button
var burned_label: Label
var percolation_label: Label
var largest_cluster_label: Label
var info_button: Button
var info_overlay: Control
var bubble: PanelContainer
var percent_label: Label
var count_label: Label
var threshold_marker: ColorRect
var threshold_button: Button
var percent_edit: LineEdit
var current_percent := INITIAL_PERCENT
var pending_slider_percent := INITIAL_PERCENT
var slider_apply_pending := false
var slider_apply_timer := 0.0
var target_count := 0
var cell_states := PackedByteArray()
var cluster_ids := PackedInt32Array()
var cluster_sizes := PackedInt32Array()
var occupied_cells := PackedInt32Array()
var burning_cells := PackedInt32Array()
var fire_frontier := PackedInt32Array()
var simulation_mode := MODE_FOREST
var show_clusters := false
var cluster_count := 0
var largest_cluster_id := -1
var largest_cluster_size := 0
var largest_cluster_start_cell := -1
var percolates_left_right := false
var percolates_top_bottom := false
var fire_active := false
var fire_spread_complete := false
var fire_spread_timer := 0.0
var fire_start_marker_timer := 0.0
var fire_start_marker_cell := -1
var fire_speed_index := 1


func _ready() -> void:
	rng.randomize()
	_load_tree_asset()
	_build_tree_visual_sources()
	_build_human_visual_sources()
	_build_world()
	_build_ui()
	_generate_forest(INITIAL_PERCENT)
	_on_info_pressed()

	if "--fire-smoke-test" in OS.get_cmdline_user_args():
		call_deferred("_run_fire_smoke_test")
	if "--fire-10k-test" in OS.get_cmdline_user_args():
		call_deferred("_run_fire_10k_test")
	if "--fire-100k-test" in OS.get_cmdline_user_args():
		call_deferred("_run_fire_100k_test")
	if "--fire-1m-test" in OS.get_cmdline_user_args():
		call_deferred("_run_fire_1m_test")


func _process(delta: float) -> void:
	_process_delayed_slider_apply(delta)
	_process_fire_start_marker(delta)

	if not fire_active or fire_spread_complete:
		return

	var fire_speed := int(FIRE_SPEEDS[fire_speed_index])
	if fire_speed <= 0:
		return

	fire_spread_timer += delta
	var spread_interval := FIRE_SPREAD_INTERVAL / float(fire_speed)
	while fire_spread_timer >= spread_interval and fire_active and not fire_spread_complete:
		fire_spread_timer -= spread_interval
		_advance_fire_spread()


func _load_tree_asset() -> void:
	var loaded_asset := load("res://Assets/tree3.glb")
	if loaded_asset is PackedScene:
		tree_scene = loaded_asset
	else:
		push_error("Could not load res://Assets/tree3.glb as a PackedScene.")


func _build_tree_visual_sources() -> void:
	tree_visual_sources.clear()

	var template := Node3D.new()
	var visual := _instantiate_tree_visual()
	template.add_child(visual)
	_normalize_tree_to_cell(template, visual)
	_collect_tree_visual_sources(template, Transform3D.IDENTITY)
	template.free()

	if tree_visual_sources.is_empty():
		push_error("Could not extract tree meshes for batched rendering.")


func _collect_tree_visual_sources(node: Node, transform_to_root: Transform3D) -> void:
	var node_transform := transform_to_root
	if node is Node3D:
		node_transform = transform_to_root * (node as Node3D).transform

	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		if mesh_instance.mesh:
			tree_visual_sources.append({
				"mesh": mesh_instance.mesh,
				"transform": node_transform,
				"material_override": mesh_instance.material_override,
			})

	for child in node.get_children():
		_collect_tree_visual_sources(child, node_transform)


func _build_human_visual_sources() -> void:
	human_visual_sources.clear()

	var body := BoxMesh.new()
	body.size = Vector3(0.24, 0.46, 0.16)
	_add_human_visual_source(body, Vector3(0.0, 0.48, 0.0))

	var head := SphereMesh.new()
	head.radius = 0.14
	head.height = 0.22
	head.radial_segments = 8
	head.rings = 4
	_add_human_visual_source(head, Vector3(0.0, 0.84, 0.0))

	var arm := BoxMesh.new()
	arm.size = Vector3(0.055, 0.34, 0.055)
	_add_human_visual_source(arm, Vector3(-0.18, 0.50, 0.0))
	_add_human_visual_source(arm, Vector3(0.18, 0.50, 0.0))

	var leg := BoxMesh.new()
	leg.size = Vector3(0.065, 0.30, 0.065)
	_add_human_visual_source(leg, Vector3(-0.07, 0.18, 0.0))
	_add_human_visual_source(leg, Vector3(0.07, 0.18, 0.0))


func _add_human_visual_source(mesh: Mesh, origin: Vector3) -> void:
	human_visual_sources.append({
		"mesh": mesh,
		"transform": Transform3D(Basis.IDENTITY, origin),
	})


func _build_world() -> void:
	var environment_node := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.56, 0.60, 0.55)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.82, 0.88, 0.80)
	environment.ambient_light_energy = 0.38
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.tonemap_exposure = 0.82
	environment.tonemap_white = 1.35
	environment.adjustment_enabled = true
	environment.adjustment_brightness = 0.92
	environment.adjustment_contrast = 1.18
	environment.adjustment_saturation = 1.18
	environment.ssao_enabled = true
	environment.ssao_radius = 1.15
	environment.ssao_intensity = 1.45
	environment_node.environment = environment
	add_child(environment_node)

	var light := DirectionalLight3D.new()
	light.name = "Sun"
	light.light_color = Color(1.0, 0.92, 0.78)
	light.light_energy = 1.55
	light.shadow_enabled = true
	light.rotation_degrees = Vector3(-58.0, -42.0, 0.0)
	add_child(light)

	camera = Camera3D.new()
	camera.name = "Camera"
	camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	camera.current = true
	add_child(camera)

	var floor_mesh := PlaneMesh.new()

	var floor_material := StandardMaterial3D.new()
	floor_material.albedo_color = Color(0.66, 0.70, 0.62)
	floor_material.roughness = 1.0
	floor_material.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON

	field = MeshInstance3D.new()
	field.name = "Field"
	field.mesh = floor_mesh
	field.material_override = floor_material
	add_child(field)

	grid = MeshInstance3D.new()
	grid.name = "Grid"

	var grid_material := StandardMaterial3D.new()
	grid_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	grid_material.albedo_color = Color(0.08, 0.10, 0.09, 0.86)
	grid_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	grid.material_override = grid_material
	add_child(grid)

	_sync_field_geometry()

	tree_root = Node3D.new()
	tree_root.name = "Trees"
	add_child(tree_root)

	fire_root = Node3D.new()
	fire_root.name = "Fire"
	add_child(fire_root)


func _create_grid_mesh() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var half_width := current_columns * CELL_SIZE * 0.5
	var half_depth := current_rows * CELL_SIZE * 0.5
	var half_line := GRID_LINE_WIDTH * 0.5
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var indices := PackedInt32Array()

	for column in range(current_columns + 1):
		var x := -half_width + column * CELL_SIZE
		_append_grid_quad(
			vertices,
			normals,
			indices,
			Vector3(x - half_line, GRID_Y, -half_depth),
			Vector3(x + half_line, GRID_Y, -half_depth),
			Vector3(x + half_line, GRID_Y, half_depth),
			Vector3(x - half_line, GRID_Y, half_depth)
		)
	for row in range(current_rows + 1):
		var z := -half_depth + row * CELL_SIZE
		_append_grid_quad(
			vertices,
			normals,
			indices,
			Vector3(-half_width, GRID_Y, z - half_line),
			Vector3(half_width, GRID_Y, z - half_line),
			Vector3(half_width, GRID_Y, z + half_line),
			Vector3(-half_width, GRID_Y, z + half_line)
		)

	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_INDEX] = indices
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


func _append_grid_quad(
	vertices: PackedVector3Array,
	normals: PackedVector3Array,
	indices: PackedInt32Array,
	a: Vector3,
	b: Vector3,
	c: Vector3,
	d: Vector3
) -> void:
	var start := vertices.size()
	vertices.append_array([a, b, c, d])
	normals.append_array([Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP])
	indices.append_array([start, start + 1, start + 2, start, start + 2, start + 3])


func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "Hud"
	add_child(layer)

	hud_root = Control.new()
	hud_root.name = "HudRoot"
	hud_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud_root.resized.connect(_sync_pixel_view_layout)
	layer.add_child(hud_root)

	pixel_view = TextureRect.new()
	pixel_view.name = "PixelPercolationView"
	pixel_view.visible = false
	pixel_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pixel_view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pixel_view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pixel_view.stretch_mode = TextureRect.STRETCH_SCALE
	pixel_view.set_anchors_preset(Control.PRESET_TOP_LEFT)
	hud_root.add_child(pixel_view)

	fire_start_marker = Panel.new()
	fire_start_marker.name = "FireStartMarker"
	fire_start_marker.visible = false
	fire_start_marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fire_start_marker.z_index = 5
	var marker_style := StyleBoxFlat.new()
	marker_style.bg_color = Color(1.0, 0.18, 0.02, 0.10)
	marker_style.border_color = Color(1.0, 0.82, 0.04, 0.96)
	marker_style.border_width_left = 4
	marker_style.border_width_top = 4
	marker_style.border_width_right = 4
	marker_style.border_width_bottom = 4
	marker_style.corner_radius_top_left = 32
	marker_style.corner_radius_top_right = 32
	marker_style.corner_radius_bottom_left = 32
	marker_style.corner_radius_bottom_right = 32
	fire_start_marker.add_theme_stylebox_override("panel", marker_style)
	hud_root.add_child(fire_start_marker)

	var bar := Control.new()
	bar.name = "DensityControl"
	bar.anchor_left = 0.5
	bar.anchor_right = 0.5
	bar.anchor_top = 1.0
	bar.anchor_bottom = 1.0
	bar.offset_left = -SLIDER_WIDTH * 0.5
	bar.offset_right = SLIDER_WIDTH * 0.5
	bar.offset_top = -DENSITY_CONTROL_HEIGHT
	bar.offset_bottom = -16.0
	hud_root.add_child(bar)

	bubble = PanelContainer.new()
	bubble.name = "ValueBubble"
	bubble.custom_minimum_size = Vector2(136.0, 44.0)
	var bubble_style := StyleBoxFlat.new()
	bubble_style.bg_color = Color(0.08, 0.09, 0.09, 0.78)
	bubble_style.corner_radius_top_left = 8
	bubble_style.corner_radius_top_right = 8
	bubble_style.corner_radius_bottom_left = 8
	bubble_style.corner_radius_bottom_right = 8
	bubble.add_theme_stylebox_override("panel", bubble_style)
	bar.add_child(bubble)

	percent_label = Label.new()
	percent_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	percent_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	percent_label.add_theme_font_size_override("font_size", 24)
	percent_label.add_theme_color_override("font_color", Color.WHITE)
	bubble.add_child(percent_label)
	bubble.gui_input.connect(_on_percent_bubble_input)

	percent_edit = LineEdit.new()
	percent_edit.visible = false
	percent_edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
	percent_edit.max_length = 8
	percent_edit.custom_minimum_size = Vector2(136.0, 44.0)
	percent_edit.add_theme_font_size_override("font_size", 24)
	percent_edit.add_theme_color_override("font_color", Color.WHITE)
	var percent_edit_style := StyleBoxEmpty.new()
	percent_edit.add_theme_stylebox_override("normal", percent_edit_style)
	percent_edit.add_theme_stylebox_override("focus", percent_edit_style)
	percent_edit.add_theme_stylebox_override("read_only", percent_edit_style)
	percent_edit.text_submitted.connect(_on_percent_edit_submitted)
	percent_edit.focus_exited.connect(_on_percent_edit_focus_exited)
	percent_edit.gui_input.connect(_on_percent_edit_input)
	bubble.add_child(percent_edit)

	slider = HSlider.new()
	slider.name = "TreePercentSlider"
	slider.min_value = 0.0
	slider.max_value = 100.0
	slider.step = PERCENT_STEP
	slider.value = INITIAL_PERCENT
	slider.position = Vector2(0.0, 40.0)
	slider.size = Vector2(SLIDER_WIDTH, 28.0)
	_style_density_slider()
	slider.value_changed.connect(_on_slider_value_changed)
	bar.add_child(slider)

	threshold_marker = ColorRect.new()
	threshold_marker.name = "ThresholdMarker"
	threshold_marker.color = Color(0.13, 0.15, 0.15, 0.9)
	threshold_marker.size = Vector2(2.0, 18.0)
	threshold_marker.position = Vector2(0.0, 68.0)
	bar.add_child(threshold_marker)

	threshold_button = Button.new()
	threshold_button.text = "Threshold 59.27%"
	threshold_button.add_theme_font_size_override("font_size", 13)
	threshold_button.size = Vector2(168.0, 30.0)
	threshold_button.position = Vector2(0.0, 82.0)
	threshold_button.pressed.connect(_on_threshold_pressed)
	bar.add_child(threshold_button)

	count_label = Label.new()
	count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	count_label.add_theme_font_size_override("font_size", 18)
	count_label.add_theme_color_override("font_color", Color(0.10, 0.12, 0.11, 0.96))
	count_label.position = Vector2(0.0, 74.0)
	count_label.size = Vector2(SLIDER_WIDTH, 24.0)
	bar.add_child(count_label)

	reroll_button = Button.new()
	reroll_button.text = "Reroll"
	reroll_button.position = Vector2(SLIDER_WIDTH + 16.0, 44.0)
	reroll_button.size = Vector2(126.0, 36.0)
	reroll_button.pressed.connect(func() -> void: _generate_forest(current_percent))
	bar.add_child(reroll_button)

	fire_button = Button.new()
	fire_button.text = "Start Random Fire"
	fire_button.position = Vector2(SLIDER_WIDTH + 16.0, 2.0)
	fire_button.size = Vector2(142.0, 36.0)
	fire_button.add_theme_font_size_override("font_size", 14)
	fire_button.pressed.connect(_on_fire_button_pressed)
	bar.add_child(fire_button)

	speed_down_button = Button.new()
	speed_down_button.text = "<<"
	speed_down_button.position = Vector2(SLIDER_WIDTH + 182.0, 2.0)
	speed_down_button.size = Vector2(32.0, 36.0)
	speed_down_button.pressed.connect(func() -> void: _change_fire_speed(-1))
	bar.add_child(speed_down_button)

	speed_label = Label.new()
	speed_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	speed_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	speed_label.add_theme_font_size_override("font_size", 18)
	speed_label.add_theme_color_override("font_color", Color(0.10, 0.12, 0.11, 0.96))
	speed_label.position = Vector2(SLIDER_WIDTH + 218.0, 6.0)
	speed_label.size = Vector2(54.0, 28.0)
	bar.add_child(speed_label)

	speed_up_button = Button.new()
	speed_up_button.text = ">>"
	speed_up_button.position = Vector2(SLIDER_WIDTH + 266.0, 2.0)
	speed_up_button.size = Vector2(32.0, 36.0)
	speed_up_button.pressed.connect(func() -> void: _change_fire_speed(1))
	bar.add_child(speed_up_button)
	_sync_fire_speed_controls()

	grid_size_button = Button.new()
	grid_size_button.text = "Use 10,000"
	grid_size_button.position = Vector2(SLIDER_WIDTH + 16.0, 86.0)
	grid_size_button.size = Vector2(170.0, 36.0)
	grid_size_button.add_theme_font_size_override("font_size", 13)
	grid_size_button.pressed.connect(_on_grid_size_pressed)
	bar.add_child(grid_size_button)
	_sync_grid_size_button()

	show_clusters_button = Button.new()
	show_clusters_button.text = "Show Clusters"
	show_clusters_button.position = Vector2(SLIDER_WIDTH + 196.0, 86.0)
	show_clusters_button.size = Vector2(142.0, 36.0)
	show_clusters_button.add_theme_font_size_override("font_size", 13)
	show_clusters_button.pressed.connect(_on_show_clusters_pressed)
	bar.add_child(show_clusters_button)

	mode_button = Button.new()
	mode_button.text = "Use Zombies"
	mode_button.position = Vector2(SLIDER_WIDTH + 196.0, 128.0)
	mode_button.size = Vector2(142.0, 36.0)
	mode_button.add_theme_font_size_override("font_size", 13)
	mode_button.pressed.connect(_on_mode_pressed)
	bar.add_child(mode_button)

	largest_fire_button = Button.new()
	largest_fire_button.text = "Start Largest Fire"
	largest_fire_button.position = Vector2(SLIDER_WIDTH + 16.0, 128.0)
	largest_fire_button.size = Vector2(170.0, 36.0)
	largest_fire_button.add_theme_font_size_override("font_size", 13)
	largest_fire_button.pressed.connect(_on_largest_fire_pressed)
	bar.add_child(largest_fire_button)

	burned_label = Label.new()
	burned_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	burned_label.add_theme_font_size_override("font_size", 16)
	burned_label.add_theme_color_override("font_color", Color(0.10, 0.12, 0.11, 0.96))
	burned_label.position = Vector2(SLIDER_WIDTH + 154.0, 50.0)
	burned_label.size = Vector2(180.0, 28.0)
	bar.add_child(burned_label)

	percolation_label = Label.new()
	percolation_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	percolation_label.add_theme_font_size_override("font_size", 16)
	percolation_label.add_theme_color_override("font_color", Color(0.10, 0.12, 0.11, 0.96))
	percolation_label.position = Vector2(0.0, 112.0)
	percolation_label.size = Vector2(320.0, 22.0)
	bar.add_child(percolation_label)

	largest_cluster_label = Label.new()
	largest_cluster_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	largest_cluster_label.add_theme_font_size_override("font_size", 16)
	largest_cluster_label.add_theme_color_override("font_color", Color(0.10, 0.12, 0.11, 0.96))
	largest_cluster_label.position = Vector2(0.0, 136.0)
	largest_cluster_label.size = Vector2(420.0, 22.0)
	bar.add_child(largest_cluster_label)

	_build_info_popup()


func _style_density_slider() -> void:
	var track_style := StyleBoxFlat.new()
	track_style.bg_color = Color(0.24, 0.28, 0.25, 0.74)
	track_style.corner_radius_top_left = 5
	track_style.corner_radius_top_right = 5
	track_style.corner_radius_bottom_left = 5
	track_style.corner_radius_bottom_right = 5
	track_style.content_margin_top = 5
	track_style.content_margin_bottom = 5
	slider.add_theme_stylebox_override("slider", track_style)

	var fill_style := StyleBoxFlat.new()
	fill_style.bg_color = Color(0.62, 0.65, 0.62, 0.9)
	fill_style.corner_radius_top_left = 5
	fill_style.corner_radius_top_right = 5
	fill_style.corner_radius_bottom_left = 5
	fill_style.corner_radius_bottom_right = 5
	fill_style.content_margin_top = 5
	fill_style.content_margin_bottom = 5
	slider.add_theme_stylebox_override("grabber_area", fill_style)
	slider.add_theme_stylebox_override("grabber_area_highlight", fill_style)


func _build_info_popup() -> void:
	info_button = Button.new()
	info_button.name = "InfoButton"
	info_button.text = "i"
	info_button.position = Vector2(14.0, 14.0)
	info_button.size = Vector2(34.0, 34.0)
	info_button.add_theme_font_size_override("font_size", 18)
	var info_button_style := StyleBoxFlat.new()
	info_button_style.bg_color = Color(0.08, 0.09, 0.09, 0.72)
	info_button_style.corner_radius_top_left = 17
	info_button_style.corner_radius_top_right = 17
	info_button_style.corner_radius_bottom_left = 17
	info_button_style.corner_radius_bottom_right = 17
	info_button.add_theme_stylebox_override("normal", info_button_style)
	info_button.add_theme_stylebox_override("hover", info_button_style)
	info_button.add_theme_stylebox_override("pressed", info_button_style)
	info_button.pressed.connect(_on_info_pressed)
	hud_root.add_child(info_button)

	info_overlay = Control.new()
	info_overlay.name = "InfoOverlay"
	info_overlay.visible = false
	info_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	info_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud_root.add_child(info_overlay)

	var dimmer := ColorRect.new()
	dimmer.name = "InfoDimmer"
	dimmer.color = Color(0.04, 0.05, 0.05, 0.42)
	dimmer.set_anchors_preset(Control.PRESET_FULL_RECT)
	info_overlay.add_child(dimmer)

	var panel := PanelContainer.new()
	panel.name = "InfoPanel"
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -330.0
	panel.offset_right = 330.0
	panel.offset_top = -260.0
	panel.offset_bottom = 260.0
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.09, 0.10, 0.10, 0.84)
	panel_style.border_color = Color(1.0, 1.0, 1.0, 0.14)
	panel_style.border_width_left = 1
	panel_style.border_width_top = 1
	panel_style.border_width_right = 1
	panel_style.border_width_bottom = 1
	panel_style.corner_radius_top_left = 8
	panel_style.corner_radius_top_right = 8
	panel_style.corner_radius_bottom_left = 8
	panel_style.corner_radius_bottom_right = 8
	panel_style.content_margin_left = 24.0
	panel_style.content_margin_right = 24.0
	panel_style.content_margin_top = 20.0
	panel_style.content_margin_bottom = 20.0
	panel.add_theme_stylebox_override("panel", panel_style)
	info_overlay.add_child(panel)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	panel.add_child(content)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	content.add_child(header)

	var title := Label.new()
	title.text = "Percolation Simulation"
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color.WHITE)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)

	var close_button := Button.new()
	close_button.text = "X"
	close_button.custom_minimum_size = Vector2(34.0, 32.0)
	close_button.pressed.connect(_close_info_popup)
	header.add_child(close_button)

	var body := RichTextLabel.new()
	body.bbcode_enabled = true
	body.fit_content = true
	body.scroll_active = false
	body.focus_mode = Control.FOCUS_NONE
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_font_size_override("normal_font_size", 16)
	body.add_theme_font_size_override("bold_font_size", 16)
	body.add_theme_color_override("default_color", Color(0.94, 0.96, 0.94, 0.95))
	body.text = "\n\n".join([
		"This minigame demonstrates site percolation on a square grid. Use the slider to set the probability that each cell is occupied, then click [b]Reroll[/b] to generate a new grid. Each cell is sampled independently, so the total number of occupied cells can vary from one grid to the next.",
		"The grid percolates when a connected cluster of occupied cells reaches from one edge to the opposite edge. The theoretical threshold for an infinite square grid is about [b]59.2746%[/b]. On a finite grid, a crossing can still form at [b]59.26%[/b] or fail to form at [b]59.28%[/b]. The larger the grid, the sharper the transition.",
		"[b]Start Random Fire[/b] and [b]Start Random Infection[/b] each begin in one randomly chosen occupied cell. Fire and infection spread only between cells that share an edge: up, down, left, or right.",
		"[b]Show Clusters[/b] colors connected groups so you can see which cells belong together. [b]Start Largest Fire[/b] and [b]Start Largest Infection[/b] begin in the largest cluster.",
	])
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(body)

	var creator_row := HBoxContainer.new()
	creator_row.add_theme_constant_override("separation", 8)
	content.add_child(creator_row)

	var creator_label := Label.new()
	creator_label.text = "Creator:"
	creator_label.add_theme_font_size_override("font_size", 16)
	creator_label.add_theme_color_override("font_color", Color.WHITE)
	creator_row.add_child(creator_label)

	var discord_badge := Button.new()
	discord_badge.text = "Discord"
	discord_badge.custom_minimum_size = Vector2(78.0, 24.0)
	discord_badge.add_theme_font_size_override("font_size", 13)
	discord_badge.add_theme_color_override("font_color", Color.WHITE)
	var discord_style := StyleBoxFlat.new()
	discord_style.bg_color = Color(0.345, 0.396, 0.949, 1.0)
	discord_style.corner_radius_top_left = 6
	discord_style.corner_radius_top_right = 6
	discord_style.corner_radius_bottom_left = 6
	discord_style.corner_radius_bottom_right = 6
	discord_badge.add_theme_stylebox_override("normal", discord_style)
	discord_badge.add_theme_stylebox_override("hover", discord_style)
	discord_badge.add_theme_stylebox_override("pressed", discord_style)
	discord_badge.pressed.connect(_on_discord_pressed)
	creator_row.add_child(discord_badge)

	var creator_name := Label.new()
	creator_name.text = "divine7865"
	creator_name.add_theme_font_size_override("font_size", 16)
	creator_name.add_theme_color_override("font_color", Color.WHITE)
	creator_row.add_child(creator_name)

	_add_info_contact_link(creator_row, "EmailLink", CONTACT_EMAIL, "mailto:" + CONTACT_EMAIL)
	_add_info_contact_link(creator_row, "MoreProjectsLink", "More Projects", MORE_PROJECTS_URL)


func _add_info_contact_link(row: HBoxContainer, link_name: String, text: String, uri: String) -> void:
	row.add_child(VSeparator.new())
	var link := LinkButton.new()
	link.name = link_name
	link.text = text
	link.uri = uri
	link.focus_mode = Control.FOCUS_ALL
	link.add_theme_font_size_override("font_size", 16)
	link.add_theme_color_override("font_color", Color(0.68, 0.86, 1.0))
	row.add_child(link)


func _on_slider_value_changed(value: float) -> void:
	if _uses_delayed_slider_apply():
		_queue_delayed_slider_apply(value)
		return
	_generate_forest(value)


func _process_delayed_slider_apply(delta: float) -> void:
	if not slider_apply_pending:
		return

	slider_apply_timer -= delta
	if slider_apply_timer <= 0.0:
		_apply_pending_slider_percent()


func _queue_delayed_slider_apply(value: float) -> void:
	pending_slider_percent = clampf(value, 0.0, 100.0)
	slider_apply_pending = true
	slider_apply_timer = DELAYED_SLIDER_APPLY_SECONDS
	_sync_ui()


func _apply_pending_slider_percent() -> void:
	if not slider_apply_pending:
		return

	var value := pending_slider_percent
	_clear_pending_slider_apply(false)
	_generate_forest(value)


func _clear_pending_slider_apply(sync_ui_after_clear := true) -> void:
	if not slider_apply_pending:
		return

	slider_apply_pending = false
	slider_apply_timer = 0.0
	if sync_ui_after_clear:
		_sync_ui()


func _process_fire_start_marker(delta: float) -> void:
	if fire_start_marker_timer <= 0.0:
		return

	fire_start_marker_timer -= delta
	if fire_start_marker_timer <= 0.0:
		_hide_fire_start_marker()


func _on_info_pressed() -> void:
	if info_overlay:
		info_overlay.visible = true


func _close_info_popup() -> void:
	if info_overlay:
		info_overlay.visible = false


func _on_discord_pressed() -> void:
	OS.shell_open(DISCORD_PROFILE_URL)


func _on_percent_bubble_input(event: InputEvent) -> void:
	if fire_active:
		return
	if percent_edit.visible:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_begin_percent_edit()


func _begin_percent_edit() -> void:
	var precision := _get_percent_precision()
	percent_edit.max_length = 8 if precision == 4 else 6
	percent_edit.text = _format_percent_input(current_percent)
	percent_label.visible = false
	percent_edit.visible = true
	percent_edit.grab_focus()
	percent_edit.select_all()


func _on_percent_edit_submitted(text: String) -> void:
	_commit_percent_edit(text)


func _on_percent_edit_focus_exited() -> void:
	if percent_edit.visible:
		_commit_percent_edit(percent_edit.text)


func _on_percent_edit_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		_cancel_percent_edit()


func _commit_percent_edit(text: String) -> void:
	if not percent_edit.visible:
		return

	var normalized_text := text.strip_edges().replace(",", ".")
	if not normalized_text.is_valid_float():
		_cancel_percent_edit()
		return

	var multiplier := _get_percent_multiplier()
	var value: float = roundf(clampf(normalized_text.to_float(), 0.0, 100.0) * multiplier) / multiplier
	percent_edit.visible = false
	percent_label.visible = true
	_generate_forest(value)


func _cancel_percent_edit() -> void:
	percent_edit.visible = false
	percent_label.visible = true


func _on_threshold_pressed() -> void:
	if fire_active or slider_apply_pending:
		return
	_generate_forest(PERCOLATION_THRESHOLD)


func _on_grid_size_pressed() -> void:
	if fire_active or slider_apply_pending:
		return

	if cell_count == SMALL_COLUMNS * SMALL_ROWS:
		_set_grid_size(LARGE_COLUMNS, LARGE_ROWS)
	elif cell_count == LARGE_COLUMNS * LARGE_ROWS:
		_set_grid_size(HUGE_COLUMNS, HUGE_ROWS)
	elif cell_count == HUGE_COLUMNS * HUGE_ROWS:
		_set_grid_size(MASSIVE_COLUMNS, MASSIVE_ROWS)
	else:
		_set_grid_size(SMALL_COLUMNS, SMALL_ROWS)


func _set_grid_size(columns: int, rows: int) -> void:
	current_columns = columns
	current_rows = rows
	cell_count = current_columns * current_rows
	if not _is_zombie_available():
		simulation_mode = MODE_FOREST
		show_clusters = false
	slider.step = _get_percent_step()
	_sync_field_geometry()
	_generate_forest(current_percent)


func _on_fire_button_pressed() -> void:
	if slider_apply_pending and not fire_active:
		return

	fire_active = not fire_active
	if fire_active:
		_start_fire_spread()
	else:
		_stop_fire()
	_sync_generation_controls()
	_sync_fire_button()


func _on_largest_fire_pressed() -> void:
	if fire_active or slider_apply_pending or largest_cluster_start_cell < 0:
		return

	fire_active = true
	_start_fire_spread(largest_cluster_start_cell)
	_sync_generation_controls()
	_sync_fire_button()


func _on_show_clusters_pressed() -> void:
	if not _can_toggle_clusters():
		return
	show_clusters = not show_clusters
	if _is_pixel_mode():
		_sync_pixel_texture_from_state()
	else:
		_sync_tree_renderers()
	_sync_cluster_controls()


func _can_toggle_clusters() -> bool:
	return target_count > 0 and not slider_apply_pending


func _on_mode_pressed() -> void:
	if fire_active or slider_apply_pending:
		return

	if _is_zombie_mode():
		simulation_mode = MODE_FOREST
	else:
		if not _is_zombie_available():
			return
		simulation_mode = MODE_ZOMBIES
		show_clusters = false

	_generate_forest(current_percent)


func _change_fire_speed(direction: int) -> void:
	fire_speed_index = clampi(fire_speed_index + direction, 0, FIRE_SPEEDS.size() - 1)
	_sync_fire_speed_controls()


func _expected_probability_count(seed_value: int, percent: float, total_cells: int) -> int:
	var test_rng := RandomNumberGenerator.new()
	test_rng.seed = seed_value
	var probability := clampf(percent, 0.0, 100.0) / 100.0
	var count := 0
	for _index in range(total_cells):
		if test_rng.randf() < probability:
			count += 1
	return count


func _analyze_clusters() -> void:
	cluster_count = 0
	largest_cluster_id = -1
	largest_cluster_size = 0
	largest_cluster_start_cell = -1
	percolates_left_right = false
	percolates_top_bottom = false
	cluster_sizes.clear()
	cluster_ids.resize(cell_count)
	cluster_ids.fill(-1)

	if target_count == 0:
		return

	var queue := PackedInt32Array()
	queue.resize(target_count)

	for start_cell in occupied_cells:
		if cluster_ids[start_cell] != -1 or cell_states[start_cell] == CELL_EMPTY:
			continue

		var head := 0
		var tail := 0
		var cluster_id := cluster_count
		var cluster_size := 0
		var cluster_start_cell := int(start_cell)
		var touches_left := false
		var touches_right := false
		var touches_top := false
		var touches_bottom := false

		queue[tail] = start_cell
		tail += 1
		cluster_ids[start_cell] = cluster_id

		while head < tail:
			var cell_index := int(queue[head])
			head += 1
			cluster_size += 1

			var column := cell_index % current_columns
			var row := floori(float(cell_index) / current_columns)
			touches_left = touches_left or column == 0
			touches_right = touches_right or column == current_columns - 1
			touches_top = touches_top or row == 0
			touches_bottom = touches_bottom or row == current_rows - 1

			if column > 0:
				tail = _try_enqueue_cluster_cell(cell_index - 1, cluster_id, queue, tail)
			if column < current_columns - 1:
				tail = _try_enqueue_cluster_cell(cell_index + 1, cluster_id, queue, tail)
			if row > 0:
				tail = _try_enqueue_cluster_cell(cell_index - current_columns, cluster_id, queue, tail)
			if row < current_rows - 1:
				tail = _try_enqueue_cluster_cell(cell_index + current_columns, cluster_id, queue, tail)

		cluster_sizes.append(cluster_size)
		if touches_left and touches_right:
			percolates_left_right = true
		if touches_top and touches_bottom:
			percolates_top_bottom = true
		if cluster_size > largest_cluster_size:
			largest_cluster_id = cluster_id
			largest_cluster_size = cluster_size
			largest_cluster_start_cell = cluster_start_cell

		cluster_count += 1


func _try_enqueue_cluster_cell(cell_index: int, cluster_id: int, queue: PackedInt32Array, tail: int) -> int:
	if cell_states[cell_index] != CELL_TREE or cluster_ids[cell_index] != -1:
		return tail

	cluster_ids[cell_index] = cluster_id
	queue[tail] = cell_index
	return tail + 1


func _run_fire_smoke_test() -> void:
	if cell_count != 10000:
		push_error("Fire smoke test failed: expected 10000 initial cells, got %d." % cell_count)
		return
	if not is_equal_approx(slider.step, PERCENT_STEP):
		push_error("Fire smoke test failed: slider step should stay at 0.01 percent for two-decimal probability input.")
		return
	if grid_size_button.text != "Use 100,000":
		push_error("Fire smoke test failed: initial grid size button text should be Use 100,000.")
		return
	if speed_label.text != "1x":
		push_error("Fire smoke test failed: initial fire speed should be 1x.")
		return
	_change_fire_speed(1)
	_change_fire_speed(1)
	_change_fire_speed(1)
	_change_fire_speed(1)
	_change_fire_speed(1)
	_change_fire_speed(1)
	_change_fire_speed(1)
	if speed_label.text != "128x":
		push_error("Fire smoke test failed: fire speed should clamp at 128x.")
		return
	_change_fire_speed(-1)
	_change_fire_speed(-1)
	_change_fire_speed(-1)
	_change_fire_speed(-1)
	_change_fire_speed(-1)
	_change_fire_speed(-1)
	_change_fire_speed(-1)
	if speed_label.text != "1x":
		push_error("Fire smoke test failed: fire speed should clamp at 1x.")
		return
	_change_fire_speed(-1)
	if speed_label.text != "0x":
		push_error("Fire smoke test failed: fire speed should expose 0x pause below 1x.")
		return
	_change_fire_speed(-1)
	if speed_label.text != "0x":
		push_error("Fire smoke test failed: fire speed should clamp at 0x.")
		return
	_change_fire_speed(1)
	if speed_label.text != "1x":
		push_error("Fire smoke test failed: fire speed should return from 0x to 1x.")
		return
	_set_grid_size(SMALL_COLUMNS, SMALL_ROWS)
	if cell_count != 1000 or grid_size_button.text != "Use 10,000":
		push_error("Fire smoke test failed: 1000-cell mode should be available after starting from 10000.")
		return
	if not is_equal_approx(current_percent, INITIAL_PERCENT) or target_count != occupied_cells.size():
		push_error("Fire smoke test failed: initial probability state is inconsistent.")
		return

	_on_mode_pressed()
	if not _is_zombie_mode() or mode_button.text != "Use Trees":
		push_error("Fire smoke test failed: zombie mode did not activate in 1000-cell mode.")
		return
	if fire_button.text != "Start Random Infection" or largest_fire_button.text != "Start Largest Infection":
		push_error("Fire smoke test failed: zombie mode did not relabel infection controls.")
		return
	if not count_label.text.ends_with("Humans"):
		push_error("Fire smoke test failed: zombie mode should label occupied cells as Humans.")
		return
	_generate_forest(100.0)
	if tree_root.get_child_count() == 0:
		push_error("Fire smoke test failed: zombie mode should render low-poly humans.")
		return
	_on_show_clusters_pressed()
	if not show_clusters or show_clusters_button.text != "Hide Clusters":
		push_error("Fire smoke test failed: zombie mode should allow cluster colors in 1000-cell mode.")
		return
	if ZOMBIE_CLUSTER_PALETTE.has(ZOMBIE_COLOR):
		push_error("Fire smoke test failed: zombie cluster palette should not reuse the infection green.")
		return
	_on_show_clusters_pressed()
	_on_fire_button_pressed()
	if not fire_active or fire_button.text != "Stop Infection" or not burned_label.text.begins_with("Infected:"):
		push_error("Fire smoke test failed: zombie infection did not start with infection labels.")
		return
	if fire_root.get_child_count() != 0:
		push_error("Fire smoke test failed: zombie infection should recolor humans without fire VFX.")
		return
	_advance_fire_spread()
	if burning_cells.size() <= 1:
		push_error("Fire smoke test failed: zombie infection did not spread to cardinal neighbors.")
		return
	_on_fire_button_pressed()
	_on_mode_pressed()
	if _is_zombie_mode() or fire_button.text != "Start Random Fire":
		push_error("Fire smoke test failed: zombie mode did not switch back to forest mode.")
		return

	var probability_seed := 12001
	rng.seed = probability_seed
	_generate_forest(52.27)
	var expected_count := _expected_probability_count(probability_seed, 52.27, cell_count)
	if target_count != expected_count:
		push_error("Fire smoke test failed: 52.27 percent probability should create the seeded Bernoulli count %d, got %d." % [expected_count, target_count])
		return

	probability_seed = 12002
	rng.seed = probability_seed
	_begin_percent_edit()
	_commit_percent_edit("12,34")
	expected_count = _expected_probability_count(probability_seed, 12.34, cell_count)
	if target_count != expected_count or not is_equal_approx(current_percent, 12.34):
		push_error("Fire smoke test failed: keyboard percent entry should accept comma decimals and create the seeded Bernoulli count %d, got %d." % [expected_count, target_count])
		return

	probability_seed = 12003
	rng.seed = probability_seed
	_generate_forest(0.01)
	expected_count = _expected_probability_count(probability_seed, 0.01, cell_count)
	if target_count != expected_count:
		push_error("Fire smoke test failed: 0.01 percent probability should create the seeded Bernoulli count %d, got %d." % [expected_count, target_count])
		return

	probability_seed = 12004
	rng.seed = probability_seed
	_on_threshold_pressed()
	expected_count = _expected_probability_count(probability_seed, PERCOLATION_THRESHOLD, cell_count)
	if target_count != expected_count:
		push_error("Fire smoke test failed: threshold snap should create the seeded Bernoulli count %d, got %d." % [expected_count, target_count])
		return

	if get_cardinal_neighbors(0).size() != 2:
		push_error("Fire smoke test failed: corner cell should have 2 cardinal neighbors.")
		return
	if get_cardinal_neighbors(current_columns + 1).size() != 4:
		push_error("Fire smoke test failed: inner cell should have 4 cardinal neighbors.")
		return

	probability_seed = 12005
	rng.seed = probability_seed
	_generate_forest(1.0)
	expected_count = _expected_probability_count(probability_seed, 1.0, cell_count)
	if target_count != expected_count or target_count == 0:
		push_error("Fire smoke test failed: 1.00 percent probability should create the seeded Bernoulli count %d, got %d." % [expected_count, target_count])
		return
	if cluster_count <= 0 or largest_cluster_size <= 0:
		push_error("Fire smoke test failed: cluster analysis should find clusters after forest generation.")
		return

	_on_fire_button_pressed()

	if fire_root.get_child_count() != 4:
		push_error("Fire smoke test failed: expected 4 batched fire renderers, got %d." % fire_root.get_child_count())
		return

	var first_renderer := fire_root.get_child(0)
	if not first_renderer is MultiMeshInstance3D:
		push_error("Fire smoke test failed: fire renderer should be a MultiMeshInstance3D.")
		return
	if first_renderer.multimesh.instance_count != 1:
		push_error("Fire smoke test failed: fire should start with exactly 1 burning tree, got %d." % first_renderer.multimesh.instance_count)
		return
	_change_fire_speed(-1)
	_process(FIRE_SPREAD_INTERVAL * 4.0)
	if speed_label.text != "0x" or first_renderer.multimesh.instance_count != 1:
		push_error("Fire smoke test failed: 0x speed should pause active fire spread.")
		return
	_change_fire_speed(1)
	if slider.editable or not reroll_button.disabled:
		push_error("Fire smoke test failed: generation controls were not disabled while fire was active.")
		return
	if not threshold_button.disabled:
		push_error("Fire smoke test failed: threshold button was not disabled while fire was active.")
		return
	if not grid_size_button.disabled:
		push_error("Fire smoke test failed: grid size button was not disabled while fire was active.")
		return
	if show_clusters_button.disabled:
		push_error("Fire smoke test failed: show cluster button should stay available while fire is active.")
		return
	var burning_count: int = fire_root.get_child_count()
	var fire_instance_count: int = first_renderer.multimesh.instance_count
	_on_show_clusters_pressed()
	if not fire_active or not show_clusters or show_clusters_button.text != "Hide Clusters":
		push_error("Fire smoke test failed: show clusters should toggle while fire is active.")
		return
	if fire_root.get_child_count() != burning_count or first_renderer.multimesh.instance_count != fire_instance_count:
		push_error("Fire smoke test failed: toggling clusters should not reset active fire renderers.")
		return
	_on_show_clusters_pressed()
	if show_clusters or show_clusters_button.text != "Show Clusters":
		push_error("Fire smoke test failed: show clusters should toggle off while fire is active.")
		return
	var expected_burned_text := "Burned: %.2f%%" % (100.0 / float(target_count))
	if burned_label.text != expected_burned_text:
		push_error("Fire smoke test failed: burned label should show %s after one burning tree, got %s." % [expected_burned_text, burned_label.text])
		return

	_on_fire_button_pressed()
	if fire_active or fire_root.get_child_count() != 0:
		push_error("Fire smoke test failed: stop fire did not clear active fire.")
		return
	if not slider.editable or reroll_button.disabled:
		push_error("Fire smoke test failed: generation controls were not re-enabled after stopping fire.")
		return
	if threshold_button.disabled:
		push_error("Fire smoke test failed: threshold button was not re-enabled after stopping fire.")
		return
	if grid_size_button.disabled:
		push_error("Fire smoke test failed: grid size button was not re-enabled after stopping fire.")
		return

	probability_seed = 12006
	rng.seed = probability_seed
	_on_grid_size_pressed()
	expected_count = _expected_probability_count(probability_seed, current_percent, cell_count)
	if cell_count != 10000 or not is_equal_approx(slider.step, PERCENT_STEP) or target_count != expected_count:
		push_error("Fire smoke test failed: 10000-cell mode should keep 0.01 percent steps and create the seeded Bernoulli count %d, got %d." % [expected_count, target_count])
		return
	if grid_size_button.text != "Use 100,000":
		push_error("Fire smoke test failed: 10000-cell mode should offer Use 100,000.")
		return

	_on_mode_pressed()
	if not _is_zombie_mode() or mode_button.text != "Use Trees" or not count_label.text.ends_with("Humans"):
		push_error("Fire smoke test failed: zombie mode did not activate in 10000-cell mode.")
		return
	_on_show_clusters_pressed()
	if not show_clusters or show_clusters_button.text != "Hide Clusters":
		push_error("Fire smoke test failed: zombie mode should allow cluster colors in 10000-cell mode.")
		return
	_on_show_clusters_pressed()
	_on_largest_fire_pressed()
	if not fire_active or fire_button.text != "Stop Infection" or fire_root.get_child_count() != 0:
		push_error("Fire smoke test failed: largest-cluster zombie infection should start without fire VFX in 10000-cell mode.")
		return
	_on_fire_button_pressed()
	_on_mode_pressed()
	if _is_zombie_mode() or fire_button.text != "Start Random Fire":
		push_error("Fire smoke test failed: 10000-cell zombie mode did not switch back to forest mode.")
		return

	_generate_forest(100.0)
	if cluster_count != 1 or largest_cluster_size != target_count or not percolates_left_right or not percolates_top_bottom:
		push_error("Fire smoke test failed: full 10000-cell mode should be one percolating cluster.")
		return
	_on_show_clusters_pressed()
	if not show_clusters or show_clusters_button.text != "Hide Clusters":
		push_error("Fire smoke test failed: show cluster button did not enable cluster colors.")
		return
	_on_show_clusters_pressed()
	if show_clusters or show_clusters_button.text != "Show Clusters":
		push_error("Fire smoke test failed: show cluster button did not disable cluster colors.")
		return
	_on_largest_fire_pressed()
	if not fire_active:
		push_error("Fire smoke test failed: start largest fire did not activate fire.")
		return
	first_renderer = fire_root.get_child(0)
	if first_renderer.multimesh.instance_count != 1:
		push_error("Fire smoke test failed: largest-cluster fire should start with 1 burning tree.")
		return
	_on_fire_button_pressed()

	_on_fire_button_pressed()
	first_renderer = fire_root.get_child(0)
	if first_renderer.multimesh.instance_count != 1:
		push_error("Fire smoke test failed: 10000-cell spread test should start with 1 burning tree.")
		return
	_advance_fire_spread()
	first_renderer = fire_root.get_child(0)
	if first_renderer.multimesh.instance_count <= 1:
		push_error("Fire smoke test failed: fire did not spread to cardinal neighbors in full 10000-cell mode.")
		return
	_on_fire_button_pressed()

	_on_grid_size_pressed()
	if cell_count != 100000 or not is_equal_approx(slider.step, MASSIVE_PERCENT_STEP) or target_count != 100000:
		push_error("Fire smoke test failed: 100000-cell mode should use pixel precision and keep 100 percent as 100000 trees.")
		return
	if grid_size_button.text != "Use 1,000,000":
		push_error("Fire smoke test failed: 100000-cell mode should offer Use 1,000,000.")
		return
	if not pixel_view.visible or tree_root.get_child_count() != 0:
		push_error("Fire smoke test failed: 100000-cell mode should use the 2D pixel renderer.")
		return
	if mode_button.visible or _is_zombie_mode():
		push_error("Fire smoke test failed: 100000-cell mode should hide and disable zombie mode.")
		return
	if pixel_image.get_width() != HUGE_COLUMNS or pixel_image.get_height() != HUGE_ROWS:
		push_error("Fire smoke test failed: 100000-cell pixel image should match the 400x250 grid.")
		return
	_on_slider_value_changed(0.0)
	if not slider_apply_pending or not is_equal_approx(current_percent, 100.0) or target_count != 100000:
		push_error("Fire smoke test failed: 100000-cell slider should wait before regenerating.")
		return
	if percent_label.text != "0.0000 %" or slider.modulate.a > 0.5 or not fire_button.disabled:
		push_error("Fire smoke test failed: 100000-cell pending slider should show the pending value and disable start.")
		return
	_process(DELAYED_SLIDER_APPLY_SECONDS * 0.5)
	if not slider_apply_pending or target_count != 100000:
		push_error("Fire smoke test failed: 100000-cell pending slider applied too early.")
		return
	_process(DELAYED_SLIDER_APPLY_SECONDS * 0.6)
	if slider_apply_pending or not is_equal_approx(current_percent, 0.0) or target_count != 0 or slider.modulate.a < 0.99:
		push_error("Fire smoke test failed: 100000-cell pending slider did not apply after the idle delay.")
		return
	_generate_forest(100.0)

	_on_grid_size_pressed()
	if cell_count != 1000000 or not is_equal_approx(slider.step, MASSIVE_PERCENT_STEP) or target_count != 1000000:
		push_error("Fire smoke test failed: 1000000-cell mode should use 0.0001 percent steps and keep 100 percent as 1000000 trees.")
		return
	if not pixel_view.visible or tree_root.get_child_count() != 0:
		push_error("Fire smoke test failed: 1000000-cell mode should use the 2D pixel renderer.")
		return
	if grid_size_button.text != "Use 1,000":
		push_error("Fire smoke test failed: 1000000-cell mode should offer Use 1,000.")
		return
	if mode_button.visible or _is_zombie_mode():
		push_error("Fire smoke test failed: 1000000-cell mode should hide and disable zombie mode.")
		return
	_on_slider_value_changed(0.0)
	if not slider_apply_pending or not is_equal_approx(current_percent, 100.0) or target_count != 1000000:
		push_error("Fire smoke test failed: 1000000-cell slider should wait before regenerating.")
		return
	if percent_label.text != "0.0000 %" or slider.modulate.a > 0.5 or not fire_button.disabled:
		push_error("Fire smoke test failed: 1000000-cell pending slider should show the pending value and disable start.")
		return
	_process(DELAYED_SLIDER_APPLY_SECONDS * 1.1)
	if slider_apply_pending or not is_equal_approx(current_percent, 0.0) or target_count != 0 or slider.modulate.a < 0.99:
		push_error("Fire smoke test failed: 1000000-cell pending slider did not apply after the idle delay.")
		return
	_generate_forest(100.0)

	_on_grid_size_pressed()
	if cell_count != 1000 or not is_equal_approx(slider.step, PERCENT_STEP) or target_count != 1000:
		push_error("Fire smoke test failed: 1000-cell mode should use 0.01 percent steps and keep 100 percent as 1000 trees.")
		return

	print("Fire smoke test passed: %d batched fire renderers with %d instances each; stop cleared all fire." % [burning_count, fire_instance_count])


func _run_fire_10k_test() -> void:
	if cell_count != LARGE_COLUMNS * LARGE_ROWS:
		_set_grid_size(LARGE_COLUMNS, LARGE_ROWS)
	_generate_forest(100.0)
	if target_count != 10000:
		push_error("10k fire test failed: expected 10000 trees, got %d." % target_count)
		return

	_on_fire_button_pressed()
	if fire_root.get_child_count() != 4:
		push_error("10k fire test failed: expected 4 batched fire renderers, got %d." % fire_root.get_child_count())
		return

	var first_renderer := fire_root.get_child(0)
	if not first_renderer is MultiMeshInstance3D:
		push_error("10k fire test failed: fire renderer should be a MultiMeshInstance3D.")
		return
	if first_renderer.multimesh.instance_count != 1:
		push_error("10k fire test failed: fire should start with 1 burning tree, got %d." % first_renderer.multimesh.instance_count)
		return

	_advance_fire_spread()
	first_renderer = fire_root.get_child(0)
	if first_renderer.multimesh.instance_count <= 1:
		push_error("10k fire test failed: fire did not spread to cardinal neighbors.")
		return

	_on_fire_button_pressed()
	if fire_active or fire_root.get_child_count() != 0:
		push_error("10k fire test failed: stop fire did not clear active fire.")
		return

	print("10k fire test passed: 10000 trees generated; fire starts at 1 tree and spreads by cardinal neighbors.")


func _run_fire_100k_test() -> void:
	_set_grid_size(HUGE_COLUMNS, HUGE_ROWS)
	if cell_count != 100000:
		push_error("100k fire test failed: expected 100000 cells, got %d." % cell_count)
		return
	if not is_equal_approx(slider.step, MASSIVE_PERCENT_STEP):
		push_error("100k fire test failed: slider step should be 0.0001 percent in pixel mode.")
		return
	if not pixel_view.visible or tree_root.visible or fire_root.visible:
		push_error("100k fire test failed: 100k mode should use the 2D pixel renderer.")
		return
	if mode_button.visible or _is_zombie_mode():
		push_error("100k fire test failed: zombie mode button should be hidden in 100k pixel mode.")
		return

	var probability_seed := 13001
	rng.seed = probability_seed
	_generate_forest(PERCOLATION_THRESHOLD)
	var expected_count := _expected_probability_count(probability_seed, PERCOLATION_THRESHOLD, cell_count)
	if target_count != expected_count:
		push_error("100k fire test failed: threshold probability should create the seeded Bernoulli count %d, got %d." % [expected_count, target_count])
		return
	if pixel_image.get_width() != HUGE_COLUMNS or pixel_image.get_height() != HUGE_ROWS:
		push_error("100k fire test failed: pixel image should match the 400x250 grid.")
		return

	_on_fire_button_pressed()
	if fire_frontier.size() != 1:
		push_error("100k fire test failed: random fire should start with one red frontier cell.")
		return
	var start_cell := int(fire_frontier[0])
	var start_column := start_cell % current_columns
	var start_row := floori(float(start_cell) / current_columns)
	if not _pixel_color_matches(pixel_image.get_pixel(start_column, start_row), PIXEL_FIRE_COLOR):
		push_error("100k fire test failed: active fire cell should be red.")
		return
	if not fire_start_marker.visible or fire_start_marker_cell != start_cell:
		push_error("100k fire test failed: random fire should show a temporary start marker around the first cell.")
		return

	_advance_fire_spread()
	if not _pixel_color_matches(pixel_image.get_pixel(start_column, start_row), PIXEL_BURNED_COLOR):
		push_error("100k fire test failed: old frontier cell should turn gray after burning.")
		return

	_on_fire_button_pressed()
	if fire_active or fire_root.get_child_count() != 0:
		push_error("100k fire test failed: stop fire did not clear active fire.")
		return

	print("100k fire test passed: %d cells, %d probabilistic trees, 2D pixel renderer active." % [cell_count, target_count])


func _run_fire_1m_test() -> void:
	_set_grid_size(MASSIVE_COLUMNS, MASSIVE_ROWS)
	if cell_count != 1000000:
		push_error("1m fire test failed: expected 1000000 cells, got %d." % cell_count)
		return
	if not is_equal_approx(slider.step, MASSIVE_PERCENT_STEP):
		push_error("1m fire test failed: slider step should be 0.0001 percent in 1m mode.")
		return
	if not pixel_view.visible:
		push_error("1m fire test failed: pixel view should be visible.")
		return
	var viewport_size := get_viewport().get_visible_rect().size
	if not is_equal_approx(pixel_view.size.x, pixel_view.size.y):
		push_error("1m fire test failed: pixel view should be laid out as a square.")
		return
	if pixel_view.position.y < PIXEL_VIEW_MARGIN_TOP or pixel_view.position.y + pixel_view.size.y > viewport_size.y - PIXEL_VIEW_BOTTOM_RESERVED + 1.0:
		push_error("1m fire test failed: pixel view should keep top and bottom margins.")
		return
	if tree_root.visible or fire_root.visible:
		push_error("1m fire test failed: 3D tree and fire roots should be hidden.")
		return
	if mode_button.visible or _is_zombie_mode():
		push_error("1m fire test failed: zombie mode button should be hidden in 1m mode.")
		return

	var probability_seed := 14001
	rng.seed = probability_seed
	_generate_forest(PERCOLATION_THRESHOLD)
	var expected_count := _expected_probability_count(probability_seed, PERCOLATION_THRESHOLD, cell_count)
	if target_count != expected_count:
		push_error("1m fire test failed: threshold probability should create the seeded Bernoulli count %d, got %d." % [expected_count, target_count])
		return
	if cluster_count <= 0 or largest_cluster_size <= 0 or largest_cluster_start_cell < 0:
		push_error("1m fire test failed: cluster analysis should find a largest cluster.")
		return
	if percent_label.text != "59.2746 %" or threshold_button.text != "Threshold 59.2746%":
		push_error("1m fire test failed: threshold should be displayed with four decimal places.")
		return
	if pixel_image.get_width() != MASSIVE_COLUMNS or pixel_image.get_height() != MASSIVE_ROWS:
		push_error("1m fire test failed: pixel image should match the 1000x1000 grid.")
		return
	if tree_root.get_child_count() != 0:
		push_error("1m fire test failed: 1m mode should not create 3D tree renderers.")
		return
	_on_show_clusters_pressed()
	var largest_column := largest_cluster_start_cell % current_columns
	var largest_row := floori(float(largest_cluster_start_cell) / current_columns)
	if not show_clusters or not _pixel_color_matches(pixel_image.get_pixel(largest_column, largest_row), LARGEST_CLUSTER_COLOR):
		push_error("1m fire test failed: show clusters should color the largest cluster blue.")
		return
	_on_show_clusters_pressed()

	_on_fire_button_pressed()
	if fire_frontier.size() != 1:
		push_error("1m fire test failed: random fire should start with one red frontier cell.")
		return
	var start_cell := int(fire_frontier[0])
	var start_column := start_cell % current_columns
	var start_row := floori(float(start_cell) / current_columns)
	if not _pixel_color_matches(pixel_image.get_pixel(start_column, start_row), PIXEL_FIRE_COLOR):
		push_error("1m fire test failed: active fire cell should be red.")
		return
	if not fire_start_marker.visible or fire_start_marker_cell != start_cell:
		push_error("1m fire test failed: random fire should show a temporary start marker around the first cell.")
		return
	_process_fire_start_marker(FIRE_START_MARKER_SECONDS * 1.1)
	if fire_start_marker.visible or fire_start_marker_cell != -1:
		push_error("1m fire test failed: fire start marker should disappear after one second.")
		return

	_advance_fire_spread()
	if not _pixel_color_matches(pixel_image.get_pixel(start_column, start_row), PIXEL_BURNED_COLOR):
		push_error("1m fire test failed: old frontier cell should turn gray after burning.")
		return

	_on_fire_button_pressed()
	if fire_active:
		push_error("1m fire test failed: stop fire did not clear active fire.")
		return

	print("1m fire test passed: %d cells, %d probabilistic trees, 2D pixel renderer active." % [cell_count, target_count])


func _generate_forest(percent: float) -> void:
	_clear_pending_slider_apply(false)
	current_percent = clampf(percent, 0.0, 100.0)
	target_count = 0
	fire_active = false
	_reset_fire_state()
	_clear_trees()
	_clear_fireballs()
	cell_states.resize(cell_count)
	cell_states.fill(CELL_EMPTY)

	var tree_probability := current_percent / 100.0
	for cell_index in range(cell_count):
		if rng.randf() >= tree_probability:
			continue

		target_count += 1
		occupied_cells.append(cell_index)
		cell_states[cell_index] = CELL_TREE

	_analyze_clusters()
	if _is_pixel_mode():
		_sync_pixel_texture_from_state()
	else:
		_sync_tree_renderers()
	_sync_ui()


func _sync_tree_renderers() -> void:
	for child in tree_root.get_children():
		child.free()

	if _is_pixel_mode():
		return
	if occupied_cells.is_empty():
		return
	if _is_zombie_mode():
		_sync_human_renderers()
		return
	if tree_visual_sources.is_empty():
		_build_tree_visual_sources()

	for source_index in range(tree_visual_sources.size()):
		var source: Dictionary = tree_visual_sources[source_index]
		var source_mesh := source.get("mesh") as Mesh
		if not source_mesh:
			continue

		var local_transform: Transform3D = source.get("transform", Transform3D.IDENTITY)
		if show_clusters and cluster_count > 0:
			_add_clustered_tree_renderers(source_index, source_mesh, local_transform)
		else:
			_add_tree_renderer(source_index, source_mesh, local_transform, occupied_cells, source.get("material_override"))


func _add_tree_renderer(
	source_index: int,
	source_mesh: Mesh,
	local_transform: Transform3D,
	cells: PackedInt32Array,
	material_override: Variant,
	cluster_group := -1
) -> void:
	if cells.is_empty():
		return

	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = source_mesh
	multimesh.instance_count = cells.size()

	for instance_index in range(cells.size()):
		var cell_transform := Transform3D(Basis.IDENTITY, _cell_to_world(cells[instance_index]))
		multimesh.set_instance_transform(instance_index, cell_transform * local_transform)

	var renderer := MultiMeshInstance3D.new()
	renderer.name = "Trees_%d" % source_index if cluster_group < 0 else "Trees_%d_ClusterColor_%d" % [source_index, cluster_group]
	renderer.multimesh = multimesh
	if cluster_group >= 0:
		renderer.material_override = _create_cluster_tree_material(_get_cluster_group_color(cluster_group))
	elif material_override is Material:
		renderer.material_override = material_override
	tree_root.add_child(renderer)


func _add_clustered_tree_renderers(source_index: int, source_mesh: Mesh, local_transform: Transform3D) -> void:
	_add_clustered_cell_renderers(source_index, source_mesh, local_transform, occupied_cells)


func _add_clustered_cell_renderers(
	source_index: int,
	source_mesh: Mesh,
	local_transform: Transform3D,
	cells_to_render: PackedInt32Array
) -> void:
	var grouped_cells := []
	var group_count := _get_cluster_group_count()
	for _group_index in range(group_count):
		grouped_cells.append(PackedInt32Array())

	for cell_index in cells_to_render:
		var group := _get_cluster_group_for_cell(cell_index)
		var cells: PackedInt32Array = grouped_cells[group]
		cells.append(cell_index)
		grouped_cells[group] = cells

	for group in range(group_count):
		_add_tree_renderer(source_index, source_mesh, local_transform, grouped_cells[group], null, group)


func _create_cluster_tree_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.92
	material.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	return material


func _sync_human_renderers() -> void:
	if human_visual_sources.is_empty():
		_build_human_visual_sources()

	var healthy_cells := PackedInt32Array()
	var infected_cells := PackedInt32Array()
	for cell_index in occupied_cells:
		if cell_states[cell_index] == CELL_TREE:
			healthy_cells.append(cell_index)
		else:
			infected_cells.append(cell_index)

	var healthy_material := _create_cluster_tree_material(HUMAN_COLOR)
	var infected_material := _create_cluster_tree_material(ZOMBIE_COLOR)
	for source_index in range(human_visual_sources.size()):
		var source: Dictionary = human_visual_sources[source_index]
		var source_mesh := source.get("mesh") as Mesh
		if not source_mesh:
			continue
		var local_transform: Transform3D = source.get("transform", Transform3D.IDENTITY)
		if show_clusters and cluster_count > 0:
			_add_clustered_cell_renderers(source_index, source_mesh, local_transform, healthy_cells)
		else:
			_add_tree_renderer(source_index, source_mesh, local_transform, healthy_cells, healthy_material)
		_add_tree_renderer(source_index + 1000, source_mesh, local_transform, infected_cells, infected_material)


func _sync_pixel_texture_from_state() -> void:
	if not _is_pixel_mode():
		return

	_sync_pixel_view_layout()
	pixel_image = Image.create(current_columns, current_rows, false, Image.FORMAT_RGBA8)
	pixel_image.fill(PIXEL_EMPTY_COLOR)

	for cell_index in range(cell_count):
		var state := int(cell_states[cell_index])
		if state == CELL_EMPTY:
			continue
		_set_pixel_cell_color(cell_index, _get_pixel_color_for_cell(cell_index))

	_update_pixel_texture()


func _set_pixel_cell_color(cell_index: int, color: Color) -> void:
	if not pixel_image:
		return
	var column := cell_index % current_columns
	var row := floori(float(cell_index) / current_columns)
	pixel_image.set_pixel(column, row, color)


func _get_pixel_color_for_cell(cell_index: int) -> Color:
	var state := int(cell_states[cell_index])
	if state == CELL_TREE:
		return _get_cluster_color_for_cell(cell_index) if show_clusters and cluster_count > 0 else PIXEL_TREE_COLOR
	if state == CELL_FIRE:
		return PIXEL_FIRE_COLOR
	if state == CELL_BURNED:
		return PIXEL_BURNED_COLOR
	return PIXEL_EMPTY_COLOR


func _get_cluster_group_count() -> int:
	return _get_active_cluster_palette().size() + 1


func _get_cluster_group_for_cell(cell_index: int) -> int:
	if cell_index < 0 or cell_index >= cluster_ids.size():
		return 1

	var cluster_id := int(cluster_ids[cell_index])
	if cluster_id == largest_cluster_id:
		return 0
	if cluster_id < 0:
		return 1
	return 1 + (abs(cluster_id) % _get_active_cluster_palette().size())


func _get_cluster_color_for_cell(cell_index: int) -> Color:
	return _get_cluster_group_color(_get_cluster_group_for_cell(cell_index))


func _get_cluster_group_color(group: int) -> Color:
	if group == 0:
		return LARGEST_CLUSTER_COLOR
	var palette := _get_active_cluster_palette()
	return palette[(group - 1) % palette.size()]


func _get_active_cluster_palette() -> Array:
	return ZOMBIE_CLUSTER_PALETTE if _is_zombie_mode() else CLUSTER_PALETTE


func _pixel_color_matches(a: Color, b: Color) -> bool:
	return (
		absf(a.r - b.r) < 0.01
		and absf(a.g - b.g) < 0.01
		and absf(a.b - b.b) < 0.01
		and absf(a.a - b.a) < 0.01
	)


func _update_pixel_texture() -> void:
	if not pixel_image:
		return
	_sync_pixel_view_layout()
	if not pixel_texture or pixel_texture.get_width() != pixel_image.get_width() or pixel_texture.get_height() != pixel_image.get_height():
		pixel_texture = ImageTexture.create_from_image(pixel_image)
	else:
		pixel_texture.update(pixel_image)
	pixel_view.texture = pixel_texture


func _sync_pixel_view_layout() -> void:
	if not pixel_view:
		return

	var viewport_size := get_viewport().get_visible_rect().size
	if hud_root and hud_root.size.x > 0.0 and hud_root.size.y > 0.0:
		viewport_size = hud_root.size

	var usable_width: float = maxf(1.0, viewport_size.x - PIXEL_VIEW_MARGIN_X * 2.0)
	var usable_height: float = maxf(1.0, viewport_size.y - PIXEL_VIEW_MARGIN_TOP - PIXEL_VIEW_BOTTOM_RESERVED)
	var field_aspect := float(current_columns) / float(current_rows)
	var view_width := usable_width
	var view_height := view_width / field_aspect
	if view_height > usable_height:
		view_height = usable_height
		view_width = view_height * field_aspect
	view_width = floorf(view_width)
	view_height = floorf(view_height)
	pixel_view.position = Vector2(
		floorf((viewport_size.x - view_width) * 0.5),
		floorf(PIXEL_VIEW_MARGIN_TOP + (usable_height - view_height) * 0.5)
	)
	pixel_view.size = Vector2(view_width, view_height)
	_sync_fire_start_marker_position()


func _instantiate_tree_visual() -> Node3D:
	if tree_scene:
		var instance: Node = tree_scene.instantiate()
		if instance is Node3D:
			return instance
	return _create_fallback_tree()


func _normalize_tree_to_cell(container: Node3D, visual: Node3D) -> void:
	var bounds: AABB = _get_local_mesh_bounds(container)
	if bounds.size.x <= 0.0 or bounds.size.z <= 0.0:
		return

	var center: Vector3 = bounds.position + bounds.size * 0.5
	visual.position -= Vector3(center.x, bounds.position.y, center.z)

	var footprint: float = maxf(bounds.size.x, bounds.size.z)
	var scale_factor: float = (CELL_SIZE * TREE_CELL_FILL) / footprint
	container.scale = Vector3.ONE * scale_factor


func _get_local_mesh_bounds(root: Node3D) -> AABB:
	var has_bounds := false
	var bounds := AABB()
	var nodes: Array[Node] = [root]
	var transforms: Array[Transform3D] = [Transform3D.IDENTITY]

	while not nodes.is_empty():
		var node: Node = nodes.pop_back()
		var transform_to_root: Transform3D = transforms.pop_back()
		var node_transform := transform_to_root
		if node is Node3D:
			node_transform = transform_to_root * (node as Node3D).transform

		if node is MeshInstance3D:
			var mesh_instance := node as MeshInstance3D
			if mesh_instance.mesh:
				var mesh_bounds: AABB = _transform_aabb(mesh_instance.mesh.get_aabb(), node_transform)
				if has_bounds:
					bounds = bounds.merge(mesh_bounds)
				else:
					bounds = mesh_bounds
					has_bounds = true

		for child in node.get_children():
			nodes.append(child)
			transforms.append(node_transform)

	return bounds


func _transform_aabb(aabb: AABB, transform: Transform3D) -> AABB:
	var min_point: Vector3 = aabb.position
	var max_point: Vector3 = aabb.position + aabb.size
	var corners: Array[Vector3] = [
		Vector3(min_point.x, min_point.y, min_point.z),
		Vector3(max_point.x, min_point.y, min_point.z),
		Vector3(min_point.x, max_point.y, min_point.z),
		Vector3(max_point.x, max_point.y, min_point.z),
		Vector3(min_point.x, min_point.y, max_point.z),
		Vector3(max_point.x, min_point.y, max_point.z),
		Vector3(min_point.x, max_point.y, max_point.z),
		Vector3(max_point.x, max_point.y, max_point.z),
	]
	var transformed_bounds := AABB(transform * corners[0], Vector3.ZERO)

	for i in range(1, corners.size()):
		transformed_bounds = transformed_bounds.expand(transform * corners[i])

	return transformed_bounds


func _create_fallback_tree() -> Node3D:
	var root := Node3D.new()

	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.08
	trunk_mesh.bottom_radius = 0.10
	trunk_mesh.height = 0.55
	trunk.mesh = trunk_mesh
	trunk.position.y = 0.275

	var trunk_material := StandardMaterial3D.new()
	trunk_material.albedo_color = Color(0.38, 0.21, 0.10)
	trunk.material_override = trunk_material
	root.add_child(trunk)

	var crown := MeshInstance3D.new()
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 0.35
	crown_mesh.height = 0.52
	crown.mesh = crown_mesh
	crown.position.y = 0.72

	var crown_material := StandardMaterial3D.new()
	crown_material.albedo_color = Color(0.05, 0.68, 0.43)
	crown.material_override = crown_material
	root.add_child(crown)

	return root


func _start_fire_spread(preferred_start_cell := -1) -> void:
	_reset_fire_state()
	if occupied_cells.is_empty():
		fire_active = false
		return

	var start_cell := preferred_start_cell
	if start_cell < 0 or start_cell >= cell_states.size() or cell_states[start_cell] != CELL_TREE:
		start_cell = occupied_cells[rng.randi_range(0, occupied_cells.size() - 1)]
	_mark_cell_burning(start_cell, fire_frontier)
	_show_fire_start_marker(start_cell)
	_sync_fire_renderers()
	_sync_burned_label()


func _stop_fire() -> void:
	fire_active = false
	_reset_fire_state()
	_clear_fireballs()
	if _is_zombie_mode():
		_sync_tree_renderers()


func _reset_fire_state() -> void:
	_restore_fire_cells_to_trees()
	_hide_fire_start_marker()
	burning_cells.clear()
	fire_frontier.clear()
	fire_spread_complete = false
	fire_spread_timer = 0.0
	_sync_burned_label()


func _advance_fire_spread() -> void:
	var next_frontier := PackedInt32Array()

	for cell_index in fire_frontier:
		cell_states[cell_index] = CELL_BURNED
		if _is_pixel_mode():
			_set_pixel_cell_color(cell_index, PIXEL_BURNED_COLOR)
		for neighbor in get_cardinal_neighbors(cell_index):
			if cell_states[neighbor] == CELL_TREE:
				_mark_cell_burning(neighbor, next_frontier)

	fire_frontier = next_frontier
	if fire_frontier.is_empty():
		fire_spread_complete = true
	_sync_fire_renderers()
	_sync_burned_label()


func _mark_cell_burning(cell_index: int, frontier: PackedInt32Array) -> void:
	cell_states[cell_index] = CELL_FIRE
	burning_cells.append(cell_index)
	frontier.append(cell_index)
	if _is_pixel_mode():
		_set_pixel_cell_color(cell_index, PIXEL_FIRE_COLOR)


func _show_fire_start_marker(cell_index: int) -> void:
	if not fire_start_marker or not _is_pixel_mode():
		return

	fire_start_marker_cell = cell_index
	fire_start_marker_timer = FIRE_START_MARKER_SECONDS
	fire_start_marker.visible = true
	_sync_fire_start_marker_position()


func _hide_fire_start_marker() -> void:
	fire_start_marker_timer = 0.0
	fire_start_marker_cell = -1
	if fire_start_marker:
		fire_start_marker.visible = false


func _sync_fire_start_marker_position() -> void:
	if not fire_start_marker or not pixel_view or fire_start_marker_cell < 0:
		return
	if not _is_pixel_mode():
		_hide_fire_start_marker()
		return

	var marker_size := clampf(
		pixel_view.size.x * FIRE_START_MARKER_FIELD_FRACTION,
		FIRE_START_MARKER_MIN_SIZE,
		FIRE_START_MARKER_MAX_SIZE
	)
	var column := fire_start_marker_cell % current_columns
	var row := floori(float(fire_start_marker_cell) / current_columns)
	var cell_center := Vector2(
		(float(column) + 0.5) / float(current_columns) * pixel_view.size.x,
		(float(row) + 0.5) / float(current_rows) * pixel_view.size.y
	)
	fire_start_marker.size = Vector2(marker_size, marker_size)
	fire_start_marker.position = pixel_view.position + cell_center - fire_start_marker.size * 0.5


func _restore_fire_cells_to_trees() -> void:
	if cell_states.is_empty() or burning_cells.is_empty():
		return
	for cell_index in burning_cells:
		if cell_index >= 0 and cell_index < cell_states.size() and cell_states[cell_index] != CELL_EMPTY:
			cell_states[cell_index] = CELL_TREE
			if _is_pixel_mode():
				_set_pixel_cell_color(cell_index, _get_pixel_color_for_cell(cell_index))
	if _is_pixel_mode():
		_update_pixel_texture()


func _sync_fire_renderers() -> void:
	if _is_pixel_mode():
		_update_pixel_texture()
		return
	if _is_zombie_mode():
		_clear_fireballs()
		_sync_tree_renderers()
		return
	_clear_fireballs()
	if burning_cells.is_empty():
		return

	var fire_scale := _get_fire_visibility_scale()
	_add_fire_multimesh(
		"OuterFlames",
		_create_fire_cone_mesh(0.42, 0.08, 1.35),
		_create_fire_material(Color(1.0, 0.16, 0.01, 1.0), Color(1.0, 0.08, 0.01), 2.7, false),
		Vector3(0.0, 1.12 * fire_scale, 0.0),
		Vector3(1.20 * fire_scale, 1.00 * fire_scale, 1.20 * fire_scale)
	)
	_add_fire_multimesh(
		"InnerFlames",
		_create_fire_cone_mesh(0.22, 0.04, 1.05),
		_create_fire_material(Color(1.0, 0.76, 0.02, 1.0), Color(1.0, 0.36, 0.01), 3.2, false),
		Vector3(0.0, 1.22 * fire_scale, 0.0),
		Vector3(1.00 * fire_scale, 1.00 * fire_scale, 1.00 * fire_scale)
	)
	_add_fire_multimesh(
		"SmokePuffs",
		_create_smoke_mesh(),
		_create_fire_material(Color(0.08, 0.07, 0.06, 0.42), Color.BLACK, 0.0, false),
		Vector3(0.0, 1.95 * fire_scale, 0.0),
		Vector3(0.45 * fire_scale, 0.26 * fire_scale, 0.45 * fire_scale)
	)
	_add_fire_multimesh(
		"Embers",
		_create_ember_mesh(),
		_create_fire_material(Color(1.0, 0.38, 0.02, 1.0), Color(1.0, 0.18, 0.01), 2.4, true),
		Vector3(0.0, 1.55 * fire_scale, 0.0),
		Vector3(0.22 * fire_scale, 0.22 * fire_scale, 0.22 * fire_scale)
	)


func _get_fire_visibility_scale() -> float:
	if cell_count >= HUGE_COLUMNS * HUGE_ROWS:
		return 2.6
	if cell_count >= LARGE_COLUMNS * LARGE_ROWS:
		return 1.45
	return 1.0


func _add_fire_multimesh(
	node_name: String,
	mesh: Mesh,
	material: Material,
	local_offset: Vector3,
	base_scale: Vector3
) -> void:
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = mesh
	multimesh.instance_count = burning_cells.size()

	for i in range(burning_cells.size()):
		var cell_index := int(burning_cells[i])
		var basis := Basis().scaled(base_scale)
		var origin := _cell_to_world(cell_index) + local_offset
		multimesh.set_instance_transform(i, Transform3D(basis, origin))

	var renderer := MultiMeshInstance3D.new()
	renderer.name = node_name
	renderer.multimesh = multimesh
	renderer.material_override = material
	fire_root.add_child(renderer)


func _create_fire_cone_mesh(bottom_radius: float, top_radius: float, height: float) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = bottom_radius
	mesh.top_radius = top_radius
	mesh.height = height
	mesh.radial_segments = 8
	mesh.rings = 2
	return mesh


func _create_smoke_mesh() -> SphereMesh:
	var mesh := SphereMesh.new()
	mesh.radius = 0.45
	mesh.height = 0.62
	mesh.radial_segments = 8
	mesh.rings = 4
	return mesh


func _create_ember_mesh() -> SphereMesh:
	var mesh := SphereMesh.new()
	mesh.radius = 0.08
	mesh.height = 0.08
	mesh.radial_segments = 6
	mesh.rings = 3
	return mesh


func _create_fire_material(albedo: Color, emission: Color, emission_energy: float, additive: bool) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if additive or albedo.a < 0.99:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD if additive else BaseMaterial3D.BLEND_MODE_MIX
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.albedo_color = albedo
	if emission_energy > 0.0:
		material.emission_enabled = true
		material.emission = emission
		material.emission_energy_multiplier = emission_energy
	return material


func _clear_trees() -> void:
	for child in tree_root.get_children():
		child.free()
	occupied_cells.clear()
	cluster_ids.clear()
	cluster_sizes.clear()


func _clear_fireballs() -> void:
	if not fire_root:
		return
	for child in fire_root.get_children():
		child.free()


func _cell_to_world(cell_index: int) -> Vector3:
	var column := cell_index % current_columns
	var row := floori(float(cell_index) / current_columns)
	var x := (float(column) - (current_columns - 1) * 0.5) * CELL_SIZE
	var z := (float(row) - (current_rows - 1) * 0.5) * CELL_SIZE
	return Vector3(x, TREE_GROUND_Y, z)


func _is_pixel_mode() -> bool:
	return cell_count == HUGE_COLUMNS * HUGE_ROWS or cell_count == MASSIVE_COLUMNS * MASSIVE_ROWS


func _is_zombie_available() -> bool:
	return not _is_pixel_mode()


func _is_zombie_mode() -> bool:
	return simulation_mode == MODE_ZOMBIES and _is_zombie_available()


func _uses_delayed_slider_apply() -> bool:
	return cell_count == HUGE_COLUMNS * HUGE_ROWS or cell_count == MASSIVE_COLUMNS * MASSIVE_ROWS


func _get_percent_step() -> float:
	return MASSIVE_PERCENT_STEP if _is_pixel_mode() else PERCENT_STEP


func _get_percent_precision() -> int:
	return 4 if _is_pixel_mode() else 2


func _get_percent_multiplier() -> float:
	return 10000.0 if _get_percent_precision() == 4 else 100.0


func _format_percent_input(value: float) -> String:
	if _get_percent_precision() == 4:
		return "%.4f" % value
	return "%.2f" % value


func _format_threshold_label() -> String:
	return "Threshold %s%%" % _format_percent_input(PERCOLATION_THRESHOLD)


func get_cardinal_neighbors(cell_index: int) -> PackedInt32Array:
	var neighbors := PackedInt32Array()
	var column := cell_index % current_columns
	var row := floori(float(cell_index) / current_columns)

	if column > 0:
		neighbors.append(cell_index - 1)
	if column < current_columns - 1:
		neighbors.append(cell_index + 1)
	if row > 0:
		neighbors.append(cell_index - current_columns)
	if row < current_rows - 1:
		neighbors.append(cell_index + current_columns)

	return neighbors


func _sync_ui() -> void:
	if not slider:
		return

	var displayed_percent := pending_slider_percent if slider_apply_pending else current_percent
	slider.step = _get_percent_step()
	slider.set_value_no_signal(displayed_percent)
	percent_label.text = "%s %%" % _format_percent_input(displayed_percent)
	count_label.text = "%d / %d %s" % [target_count, cell_count, "Humans" if _is_zombie_mode() else "Trees"]

	var slider_width: float = maxf(slider.size.x, SLIDER_WIDTH)
	var normalized: float = inverse_lerp(slider.min_value, slider.max_value, displayed_percent)
	var bubble_width: float = maxf(bubble.size.x, bubble.custom_minimum_size.x)
	bubble.position = Vector2(
		clampf(normalized * slider_width - bubble_width * 0.5, 0.0, slider_width - bubble_width),
		0.0
	)

	var threshold_normalized: float = PERCOLATION_THRESHOLD / 100.0
	var threshold_x: float = threshold_normalized * slider_width
	threshold_marker.position.x = threshold_x
	threshold_button.text = _format_threshold_label()
	threshold_button.position.x = clampf(threshold_x - threshold_button.size.x * 0.5, 0.0, slider_width - threshold_button.size.x)
	_sync_generation_controls()
	_sync_fire_button()
	_sync_burned_label()
	_sync_cluster_labels()
	_sync_cluster_controls()
	_sync_mode_controls()
	_sync_slider_apply_visual()


func _sync_generation_controls() -> void:
	if slider:
		slider.editable = not fire_active
	if reroll_button:
		reroll_button.disabled = fire_active or slider_apply_pending
	if threshold_button:
		threshold_button.disabled = fire_active or slider_apply_pending
	if grid_size_button:
		grid_size_button.disabled = fire_active or slider_apply_pending
	if show_clusters_button:
		show_clusters_button.disabled = not _can_toggle_clusters()
	if largest_fire_button:
		largest_fire_button.disabled = fire_active or slider_apply_pending or largest_cluster_start_cell < 0
	if mode_button:
		mode_button.disabled = fire_active or slider_apply_pending or not _is_zombie_available()
	if fire_button:
		fire_button.disabled = slider_apply_pending and not fire_active


func _sync_fire_button() -> void:
	if not fire_button:
		return
	if _is_zombie_mode():
		fire_button.text = "Stop Infection" if fire_active else "Start Random Infection"
	else:
		fire_button.text = "Stop Fire" if fire_active else "Start Random Fire"


func _sync_fire_speed_controls() -> void:
	if speed_label:
		speed_label.text = "%dx" % FIRE_SPEEDS[fire_speed_index]
	if speed_down_button:
		speed_down_button.disabled = fire_speed_index == 0
	if speed_up_button:
		speed_up_button.disabled = fire_speed_index == FIRE_SPEEDS.size() - 1


func _sync_cluster_controls() -> void:
	if show_clusters_button:
		show_clusters_button.text = "Hide Clusters" if show_clusters else "Show Clusters"
		show_clusters_button.disabled = not _can_toggle_clusters()
	if largest_fire_button:
		largest_fire_button.text = "Start Largest Infection" if _is_zombie_mode() else "Start Largest Fire"
		largest_fire_button.disabled = fire_active or slider_apply_pending or largest_cluster_start_cell < 0


func _sync_mode_controls() -> void:
	if not mode_button:
		return
	mode_button.visible = _is_zombie_available()
	mode_button.text = "Use Trees" if _is_zombie_mode() else "Use Zombies"
	mode_button.disabled = fire_active or slider_apply_pending or not _is_zombie_available()


func _sync_slider_apply_visual() -> void:
	var alpha := 0.48 if slider_apply_pending else 1.0
	var tint := Color(1.0, 1.0, 1.0, alpha)
	if slider:
		slider.modulate = tint
	if bubble:
		bubble.modulate = tint


func _sync_cluster_labels() -> void:
	if percolation_label:
		var percolation_state := "Yes" if percolates_left_right or percolates_top_bottom else "No"
		percolation_label.text = "Percolates: %s" % percolation_state

	if largest_cluster_label:
		var largest_percent := 0.0
		if target_count > 0:
			largest_percent = float(largest_cluster_size) / float(target_count) * 100.0
		largest_cluster_label.text = "Largest Cluster: %d (%.2f%%)" % [largest_cluster_size, largest_percent]


func _sync_burned_label() -> void:
	if not burned_label:
		return
	var burned_percent := 0.0
	if target_count > 0:
		burned_percent = float(burning_cells.size()) / float(target_count) * 100.0
	burned_label.text = "%s: %.2f%%" % ["Infected" if _is_zombie_mode() else "Burned", burned_percent]


func _sync_field_geometry() -> void:
	var pixel_mode := _is_pixel_mode()
	field.visible = not pixel_mode
	grid.visible = not pixel_mode
	if tree_root:
		tree_root.visible = not pixel_mode
	if fire_root:
		fire_root.visible = not pixel_mode
	if pixel_view:
		pixel_view.visible = pixel_mode

	var floor_mesh := field.mesh as PlaneMesh
	floor_mesh.size = Vector2(current_columns * CELL_SIZE + 1.0, current_rows * CELL_SIZE + 1.0)
	grid.mesh = _create_grid_mesh()

	if pixel_mode:
		camera.fov = 45.0
		camera.position = Vector3(0.0, 520.0, 720.0)
	elif cell_count == HUGE_COLUMNS * HUGE_ROWS:
		camera.fov = 45.0
		camera.position = Vector3(0.0, 230.0, 360.0)
	elif cell_count == LARGE_COLUMNS * LARGE_ROWS:
		camera.fov = 45.0
		camera.position = Vector3(0.0, 80.0, 115.0)
	else:
		camera.fov = 42.0
		camera.position = Vector3(0.0, 25.0, 30.0)
	camera.look_at_from_position(camera.position, Vector3.ZERO, Vector3.UP)

	_sync_grid_size_button()


func _sync_grid_size_button() -> void:
	if not grid_size_button:
		return
	if cell_count == SMALL_COLUMNS * SMALL_ROWS:
		grid_size_button.text = "Use 10,000"
	elif cell_count == LARGE_COLUMNS * LARGE_ROWS:
		grid_size_button.text = "Use 100,000"
	elif cell_count == HUGE_COLUMNS * HUGE_ROWS:
		grid_size_button.text = "Use 1,000,000"
	else:
		grid_size_button.text = "Use 1,000"
