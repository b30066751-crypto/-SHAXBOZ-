extends Node3D

var stars: int = 0
var active_hero: int = 0
var hero_nodes: Array[Node3D] = []
var interactive_objects: Array[Node3D] = []
var target_item_name: String = ""
var audio_player: AudioStreamPlayer

var items_data = [
	{"name": "Олма", "color": Color(0.95, 0.15, 0.15), "shape": "sphere", "pos": Vector3(-4.2, 0.65, -0.5)},
	{"name": "Сабзи", "color": Color(1.0, 0.45, 0.0), "shape": "cone", "pos": Vector3(-2.8, 0.65, -1.5)},
	{"name": "Лимон", "color": Color(0.98, 0.9, 0.1), "shape": "sphere", "pos": Vector3(-1.4, 0.65, -2.0)},
	{"name": "Тарвуз", "color": Color(0.1, 0.7, 0.2), "shape": "sphere", "pos": Vector3(0.0, 0.7, -2.2)},
	{"name": "Банан", "color": Color(1.0, 0.85, 0.1), "shape": "capsule", "pos": Vector3(1.4, 0.65, -2.0)},
	{"name": "Помидор", "color": Color(0.9, 0.2, 0.1), "shape": "sphere", "pos": Vector3(2.8, 0.65, -1.5)},
	{"name": "Копток", "color": Color(0.1, 0.55, 1.0), "shape": "ball", "pos": Vector3(4.2, 0.75, -0.5)}
]

var poems_and_songs = [
	"🎵 1. Маст айлади — Шахбоз ва Шохруза рақси!",
	"🎵 2. Вачача — Қувноқ болалик қўшиғи!",
	"🎵 3. Жўжаларим — Кип-кичкина жўжаларим, дон териб юрар!",
	"📖 4. Тойчоқ: Менинг кичик тойчоқчам, югуради чопқиллаб!",
	"📖 5. Мушукчам: Оппоқина мушукчам, миёв-миёв дейди у!",
	"📖 6. Қуёнча: Узун қулоқ қуёнча, сакрашади боғчада!",
	"📖 7. Баракалла: Ўқиймиз биз аълога, ёрдам бериб бобога!"
]

var label_score: Label
var label_task: Label
var label_praise: Label
var btn_hero: Button
var math_panel: Panel
var poems_panel: Panel
var math_question_label: Label
var math_buttons: Array[Button] = []
var correct_math_answer: int = 0

func _ready() -> void:
	setup_audio()
	setup_environment()
	setup_ground_and_decor()
	create_heroes()
	spawn_3d_items()
	setup_ui()
	next_find_task()

func setup_audio() -> void:
	audio_player = AudioStreamPlayer.new()
	add_child(audio_player)
	if ResourceLoader.exists("res://barakalla.ogg"):
		audio_player.stream = load("res://barakalla.ogg")
	elif ResourceLoader.exists("res://barakalla.mp3"):
		audio_player.stream = load("res://barakalla.mp3")

func play_barakalla() -> void:
	if audio_player.stream != null:
		audio_player.play()
	elif DisplayServer.tts_get_voices().size() > 0:
		DisplayServer.tts_speak("Баракалла!", DisplayServer.tts_get_voices()[0]["id"])

func setup_environment() -> void:
	var env = WorldEnvironment.new()
	var environment = Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky = Sky.new()
	var sky_mat = ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.22, 0.62, 0.98)
	sky_mat.sky_horizon_color = Color(0.75, 0.92, 1.0)
	sky.sky_material = sky_mat
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_energy = 0.9
	env.environment = environment
	add_child(env)

	var sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, 35, 0)
	sun.light_energy = 1.2
	add_child(sun)

	var cam = Camera3D.new()
	cam.position = Vector3(0, 4.0, 7.2)
	cam.rotation_degrees = Vector3(-24, 0, 0)
	cam.fov = 56.0
	add_child(cam)

func setup_ground_and_decor() -> void:
	var ground = MeshInstance3D.new()
	var plane = PlaneMesh.new()
	plane.size = Vector2(26, 20)
	ground.mesh = plane
	var mat_grass = StandardMaterial3D.new()
	mat_grass.albedo_color = Color(0.28, 0.76, 0.32)
	ground.material_override = mat_grass
	add_child(ground)

	var carpet = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = Vector3(4.6, 0.06, 2.8)
	carpet.mesh = box
	carpet.position = Vector3(0, 0.03, 1.3)
	var mat_carpet = StandardMaterial3D.new()
	mat_carpet.albedo_color = Color(1.0, 0.82, 0.22)
	carpet.material_override = mat_carpet
	add_child(carpet)

	for x_pos in [-6.0, -3.0, 3.0, 6.0]:
		create_tree(Vector3(x_pos, 0, -5.0))

func create_tree(pos: Vector3) -> void:
	var tree = Node3D.new()
	tree.position = pos
	var trunk = MeshInstance3D.new()
	var cyl = CylinderMesh.new()
	cyl.top_radius = 0.22
	cyl.bottom_radius = 0.32
	cyl.height = 1.8
	trunk.mesh = cyl
	trunk.position.y = 0.9
	var m_trunk = StandardMaterial3D.new()
	m_trunk.albedo_color = Color(0.45, 0.26, 0.12)
	trunk.material_override = m_trunk
	tree.add_child(trunk)

	var crown = MeshInstance3D.new()
	var sph = SphereMesh.new()
	sph.radius = 1.15
	crown.mesh = sph
	crown.position.y = 2.2
	var m_leaf = StandardMaterial3D.new()
	m_leaf.albedo_color = Color(0.14, 0.62, 0.2)
	crown.material_override = m_leaf
	tree.add_child(crown)
	add_child(tree)

func create_heroes() -> void:
	var shaxboz = build_character_3d(Vector3(-2.9, 0, 2.2), Color(0.15, 0.45, 0.92), true)
	hero_nodes.append(shaxboz)
	add_child(shaxboz)

	var shoxruza = build_character_3d(Vector3(2.9, 0, 2.2), Color(0.95, 0.35, 0.65), false)
	hero_nodes.append(shoxruza)
	add_child(shoxruza)

func build_character_3d(pos: Vector3, dress_color: Color, is_boy: bool) -> Node3D:
	var root = Node3D.new()
	root.position = pos

	var body = MeshInstance3D.new()
	var cap = CapsuleMesh.new()
	cap.radius = 0.36
	cap.height = 1.15
	body.mesh = cap
	body.position.y = 0.65
	var m_body = StandardMaterial3D.new()
	m_body.albedo_color = dress_color
	body.material_override = m_body
	root.add_child(body)

	var head = MeshInstance3D.new()
	var sph = SphereMesh.new()
	sph.radius = 0.37
	head.mesh = sph
	head.position.y = 1.5
	var m_skin = StandardMaterial3D.new()
	m_skin.albedo_color = Color(1.0, 0.85, 0.72)
	head.material_override = m_skin
	root.add_child(head)

	for side in [-0.12, 0.12]:
		var eye = MeshInstance3D.new()
		var esph = SphereMesh.new()
		esph.radius = 0.05
		eye.mesh = esph
		eye.position = Vector3(side, 1.54, 0.33)
		var m_eye = StandardMaterial3D.new()
		m_eye.albedo_color = Color(0.05, 0.05, 0.05)
		eye.material_override = m_eye
		root.add_child(eye)

	var hair = MeshInstance3D.new()
	var hsph = SphereMesh.new()
	hsph.radius = 0.38
	hair.mesh = hsph
	hair.position = Vector3(0, 1.56, -0.05)
	var m_hair = StandardMaterial3D.new()
	m_hair.albedo_color = Color(0.06, 0.06, 0.07)
	hair.material_override = m_hair
	root.add_child(hair)

	if is_boy:
		var doppi = MeshInstance3D.new()
		var cyl = CylinderMesh.new()
		cyl.top_radius = 0.26
		cyl.bottom_radius = 0.34
		cyl.height = 0.22
		doppi.mesh = cyl
		doppi.position.y = 1.88
		var m_doppi = StandardMaterial3D.new()
		m_doppi.albedo_color = Color(0.04, 0.04, 0.05)
		doppi.material_override = m_doppi
		root.add_child(doppi)
	else:
		var bow = MeshInstance3D.new()
		var bmesh = BoxMesh.new()
		bmesh.size = Vector3(0.38, 0.15, 0.15)
		bow.mesh = bmesh
		bow.position = Vector3(0, 1.9, 0)
		var m_bow = StandardMaterial3D.new()
		m_bow.albedo_color = Color(1.0, 0.15, 0.4)
		bow.material_override = m_bow
		root.add_child(bow)

	return root

func spawn_3d_items() -> void:
	for data in items_data:
		var holder = Area3D.new()
		holder.position = data["pos"]
		holder.set_meta("item_name", data["name"])
		holder.set_meta("is_ball", data["shape"] == "ball")

		var mesh_inst = MeshInstance3D.new()
		if data["shape"] == "cone":
			var cm = CylinderMesh.new()
			cm.top_radius = 0.02
			cm.bottom_radius = 0.28
			cm.height = 0.85
			mesh_inst.mesh = cm
		elif data["shape"] == "capsule":
			var capm = CapsuleMesh.new()
			capm.radius = 0.18
			capm.height = 0.75
			mesh_inst.mesh = capm
			mesh_inst.rotation_degrees.z = 35
		elif data["shape"] == "ball":
			var sm = SphereMesh.new()
			sm.radius = 0.55
			mesh_inst.mesh = sm
		else:
			var sm = SphereMesh.new()
			sm.radius = 0.42
			mesh_inst.mesh = sm

		var mat = StandardMaterial3D.new()
		mat.albedo_color = data["color"]
		mat.roughness = 0.28
		mesh_inst.material_override = mat
		holder.add_child(mesh_inst)

		var col = CollisionShape3D.new()
		var shape = SphereShape3D.new()
		shape.radius = 0.7
		col.shape = shape
		holder.add_child(col)

		holder.input_event.connect(_on_item_clicked.bind(holder))
		interactive_objects.append(holder)
		add_child(holder)

func _process(delta: float) -> void:
	var t = Time.get_ticks_msec() * 0.004
	for i in range(hero_nodes.size()):
		var h = hero_nodes[i]
		var jump = abs(sin(t + i)) * (0.28 if i == active_hero else 0.08)
		h.position.y = jump
		h.rotation.y = sin(t * 0.6 + i) * 0.25

	for i in range(interactive_objects.size()):
		var obj = interactive_objects[i]
		obj.rotation.y += delta * 1.5
		obj.position.y = 0.68 + sin(t * 1.3 + i) * 0.12

func _on_item_clicked(_camera: Node, event: InputEvent, _pos: Vector3, _normal: Vector3, _idx: int, item: Area3D) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var clicked_name: String = item.get_meta("item_name")
		var is_ball: bool = item.get_meta("is_ball")

		var tw = create_tween()
		tw.tween_property(item, "scale", Vector3(1.45, 1.45, 1.45), 0.14)
		tw.tween_property(item, "scale", Vector3(1.0, 1.0, 1.0), 0.14)

		if is_ball:
			spawn_diamonds_burst(item.position)
			play_barakalla()
			add_star("💎 Олмослар йиғилди! БАРАКАЛЛА!")
			return

		if clicked_name == target_item_name:
			play_barakalla()
			add_star("🎉 БАРАКАЛЛА! " + clicked_name + " топилди!")
			next_find_task()
		else:
			label_praise.text = "Бу " + clicked_name + ". Яна уриниб кўр!"
			label_praise.visible = true

func spawn_diamonds_burst(origin: Vector3) -> void:
	for i in range(6):
		var diamond = MeshInstance3D.new()
		var pm = PrismMesh.new()
		pm.size = Vector3(0.32, 0.42, 0.32)
		diamond.mesh = pm
		diamond.position = origin + Vector3(0, 0.5, 0)
		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color(0.1, 0.95, 1.0)
		mat.emission_enabled = true
		mat.emission = Color(0.2, 0.85, 1.0)
		diamond.material_override = mat
		add_child(diamond)

		var target_pos = origin + Vector3(randf_range(-2.0, 2.0), randf_range(1.5, 3.0), randf_range(-1.0, 1.0))
		var tw = create_tween()
		tw.tween_property(diamond, "position", target_pos, 0.6)
		tw.tween_property(diamond, "scale", Vector3.ZERO, 0.3)
		tw.tween_callback(diamond.queue_free)

func setup_ui() -> void:
	var canvas = CanvasLayer.new()
	add_child(canvas)

	var top_bar = HBoxContainer.new()
	top_bar.position = Vector2(20, 15)
	top_bar.add_theme_constant_override("separation", 15)
	canvas.add_child(top_bar)

	btn_hero = Button.new()
	btn_hero.text = "👦 Герой: Шахбоз"
	btn_hero.add_theme_font_size_override("font_size", 22)
	btn_hero.pressed.connect(_switch_hero)
	top_bar.add_child(btn_hero)

	var btn_math = Button.new()
	btn_math.text = "🧮 Примеры (0-1 класс)"
	btn_math.add_theme_font_size_override("font_size", 22)
	btn_math.pressed.connect(_open_math_panel)
	top_bar.add_child(btn_math)

	var btn_poems = Button.new()
	btn_poems.text = "🎵 Стихи и Песни"
	btn_poems.add_theme_font_size_override("font_size", 22)
	btn_poems.pressed.connect(_open_poems_panel)
	top_bar.add_child(btn_poems)

	label_score = Label.new()
	label_score.text = "⭐ Звезды: 0"
	label_score.add_theme_font_size_override("font_size", 26)
	label_score.add_theme_color_override("font_color", Color(1, 0.9, 0.1))
	top_bar.add_child(label_score)

	label_task = Label.new()
	label_task.position = Vector2(20, 75)
	label_task.add_theme_font_size_override("font_size", 28)
	label_task.add_theme_color_override("font_color", Color.WHITE)
	canvas.add_child(label_task)

	label_praise = Label.new()
	label_praise.position = Vector2(300, 140)
	label_praise.add_theme_font_size_override("font_size", 36)
	label_praise.add_theme_color_override("font_color", Color(0.2, 1.0, 0.3))
	label_praise.visible = false
	canvas.add_child(label_praise)

	build_math_modal(canvas)
	build_poems_modal(canvas)

func _switch_hero() -> void:
	active_hero = (active_hero + 1) % 2
	btn_hero.text = "👦 Герой: Шахбоз" if active_hero == 0 else "👧 Герой: Шохруза"

func next_find_task() -> void:
	var candidates = ["Олма", "Сабзи", "Лимон", "Тарвуз", "Банан", "Помидор"]
	target_item_name = candidates[randi() % candidates.size()]
	label_task.text = "🔍 Найди: " + target_item_name + " (или нажми на Мяч!)"

func add_star(msg: String) -> void:
	stars += 1
	label_score.text = "⭐ Звезды: " + str(stars)
	label_praise.text = msg
	label_praise.visible = true
	await get_tree().create_timer(1.8).timeout
	label_praise.visible = false

func build_math_modal(parent: Node) -> void:
	math_panel = Panel.new()
	math_panel.size = Vector2(560, 260)
	math_panel.position = Vector2(280, 120)
	math_panel.visible = false
	parent.add_child(math_panel)

	var vbox = VBoxContainer.new()
	vbox.position = Vector2(30, 20)
	vbox.add_theme_constant_override("separation", 18)
	math_panel.add_child(vbox)

	math_question_label = Label.new()
	math_question_label.add_theme_font_size_override("font_size", 32)
	vbox.add_child(math_question_label)

	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 20)
	vbox.add_child(hbox)

	for i in range(3):
		var b = Button.new()
		b.custom_minimum_size = Vector2(110, 60)
		b.add_theme_font_size_override("font_size", 28)
		b.pressed.connect(_check_math.bind(b))
		hbox.add_child(b)
		math_buttons.append(b)

	var close_b = Button.new()
	close_b.text = "✖ Закрыть"
	close_b.pressed.connect(func(): math_panel.visible = false)
	vbox.add_child(close_b)

func _open_math_panel() -> void:
	poems_panel.visible = false
	math_panel.visible = true
	var a = randi_range(1, 5)
	var b = randi_range(1, 5)
	correct_math_answer = a + b
	math_question_label.text = "🍎 " + str(a) + " + " + str(b) + " = ?"
	var opts = [correct_math_answer, correct_math_answer + 1, max(1, correct_math_answer - 1)]
	opts.shuffle()
	for i in range(3):
		math_buttons[i].text = str(opts[i])

func _check_math(btn: Button) -> void:
	if int(btn.text) == correct_math_answer:
		math_panel.visible = false
		play_barakalla()
		add_star("🌟 БАРАКАЛЛА! Ответ: " + str(correct_math_answer))
	else:
		btn.text = "❌"

func build_poems_modal(parent: Node) -> void:
	poems_panel = Panel.new()
	poems_panel.size = Vector2(680, 340)
	poems_panel.position = Vector2(220, 90)
	poems_panel.visible = false
	parent.add_child(poems_panel)

	var vbox = VBoxContainer.new()
	vbox.position = Vector2(25, 18)
	vbox.add_theme_constant_override("separation", 10)
	poems_panel.add_child(vbox)

	var title = Label.new()
	title.text = "🎵 Детские стихи и песни (Шахбоз и Шохруза):"
	title.add_theme_font_size_override("font_size", 22)
	vbox.add_child(title)

	var text = Label.new()
	text.text = "\n".join(poems_and_songs)
	text.add_theme_font_size_override("font_size", 18)
	vbox.add_child(text)

	var close_b = Button.new()
	close_b.text = "✖ Закрыть"
	close_b.pressed.connect(func(): poems_panel.visible = false)
	vbox.add_child(close_b)

func _open_poems_panel() -> void:
	math_panel.visible = false
	poems_panel.visible = true
