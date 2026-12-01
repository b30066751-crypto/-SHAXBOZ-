extends Control

var current_hero = "Bek"
var score = 0
var target_animal = ""
var math_ans = 0
var selected_color = Color.RED
var current_paint_idx = 0
var shape_type = 0
var rot_angle = 0.0

var hayvonlar = [
	"Ot", "Sigir", "Sher", "Fil", "Quyon",
	"Ayiq", "Yo'lbars", "Maymun", "Tulki", "Qo'y",
	"Kuchuk", "Mushuk", "Bo'ri", "Tuya", "Echki",
	"Tovuq", "Xo'roz", "O'rdak", "G'oz", "Burgut",
	"Boyo'g'li", "Qarg'a", "Kabutar", "Laylak", "Tovus",
	"Jirafa", "Zebra", "Karkidon", "Begemot", "Kenguru",
	"Panda", "Koala", "Olmaxon", "Tipratikan", "Toshbaqa",
	"Ilon", "Timsoh", "Qurbaqa", "Baliq", "Akula",
	"Delfin", "Kit", "Sakkizoyoq", "Qisqichbaqa", "Kapalak",
	"Asalari", "Chumoli", "Ninachi", "Xonqizi", "Pingvin"
]

var boyash_rasmlari = [
	"1. Quyosh", "2. Uy", "3. Mashina", "4. Daraxt", "5. Gul",
	"6. Olma", "7. Kapalak", "8. Baliq", "9. Raketa", "10. Kema",
	"11. Samolyot", "12. Poyezd", "13. Ayiqcha", "14. Quyoncha", "15. Mushukcha",
	"16. Kuchukcha", "17. Tovuq", "18. O'rdakcha", "19. Toshbaqa", "20. Tipratikan",
	"21. Qo'ziqorin", "22. Qulupnay", "23. Uzum", "24. Tarvuz", "25. Sabzi",
	"26. Koptok", "27. Qo'g'irchoq", "28. Robot", "29. Qal'a", "30. Ko'prik",
	"31. Bulut", "32. Kamalak", "33. Oy va Yulduz", "34. Qorbobo", "35. Archa",
	"36. Sirk", "37. Havo shari", "38. Velosiped", "39. Avtobus", "40. Traktor",
	"41. Filcha", "42. Jirafa", "43. Sher", "44. Pingvin", "45. Delfin",
	"46. Kitob", "47. Qalam", "48. Soat", "49. Soyabon", "50. Bayroq"
]

var main_container: Control
var score_label: Label
var hero_btn: Button
var shape_draw_area: Control

func make_pixel_art(seed_id: int, main_col: Color, target_size: int = 120) -> ImageTexture:
	var img = Image.create(16, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var rng = RandomNumberGenerator.new()
	rng.seed = seed_id * 997 + 13
	for y in range(2, 15):
		for x in range(2, 8):
			if rng.randf() > 0.35:
				img.set_pixel(x, y, main_col)
				img.set_pixel(15 - x, y, main_col)
	img.set_pixel(5, 6, Color.WHITE)
	img.set_pixel(10, 6, Color.WHITE)
	img.set_pixel(5, 7, Color.BLACK)
	img.set_pixel(10, 7, Color.BLACK)
	img.resize(target_size, target_size, Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(img)

func make_pixel_apple(col: Color) -> ImageTexture:
	var pattern = [
		"0000001100000000",
		"0000011000000000",
		"0002222222200000",
		"0022222222220000",
		"0223322222222000",
		"0223222222222000",
		"0222222222222000",
		"0222222222222000",
		"0022222222220000",
		"0002222222200000",
		"0000222022000000"
	]
	var img = Image.create(16, 11, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in range(11):
		for x in range(16):
			var ch = pattern[y][x]
			if ch == "1": img.set_pixel(x, y, Color.FOREST_GREEN)
			elif ch == "2": img.set_pixel(x, y, col)
			elif ch == "3": img.set_pixel(x, y, Color.WHITE)
	img.resize(64, 44, Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(img)

func _ready():
	get_tree().root.content_scale_size = Vector2i(2000, 1000)
	get_tree().root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	get_tree().root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	
	var bg = ColorRect.new()
	bg.color = Color(0.15, 0.45, 0.75)
	bg.size = Vector2(2000, 1000)
	add_child(bg)
	
	setup_ui()
	show_main_menu()

func _process(delta):
	rot_angle += delta * 2.0
	if shape_draw_area and shape_draw_area.visible:
		shape_draw_area.queue_redraw()

func setup_ui():
	var top_bar = ColorRect.new()
	top_bar.color = Color(0.08, 0.12, 0.25, 0.95)
	top_bar.size = Vector2(2000, 110)
	add_child(top_bar)
	
	var home_btn = Button.new()
	home_btn.text = "[ BOSH MENYU ]"
	home_btn.position = Vector2(30, 20)
	home_btn.size = Vector2(340, 70)
	home_btn.add_theme_font_size_override("font_size", 32)
	home_btn.pressed.connect(show_main_menu)
	top_bar.add_child(home_btn)
	
	hero_btn = Button.new()
	hero_btn.text = "Qahramon: BEK [Almashtirish]"
	hero_btn.position = Vector2(400, 20)
	hero_btn.size = Vector2(520, 70)
	hero_btn.add_theme_font_size_override("font_size", 30)
	hero_btn.pressed.connect(switch_hero)
	top_bar.add_child(hero_btn)
	
	score_label = Label.new()
	score_label.text = "Yulduzlar: 0"
	score_label.position = Vector2(1620, 25)
	score_label.add_theme_font_size_override("font_size", 42)
	top_bar.add_child(score_label)
	
	main_container = Control.new()
	main_container.position = Vector2(0, 110)
	main_container.size = Vector2(2000, 890)
	add_child(main_container)

func clear_container():
	for child in main_container.get_children():
		child.queue_free()

func switch_hero():
	current_hero = "Lola" if current_hero == "Bek" else "Bek"
	hero_btn.text = "Qahramon: " + current_hero.to_upper() + " [Almashtirish]"

func add_score(pts: int):
	score += pts
	score_label.text = "Yulduzlar: " + str(score)

func show_main_menu():
	clear_container()
	
	var title = Label.new()
	title.text = "BEK VA LOLA: 3D BILIMLAR DUNYOSI (1-SINF)"
	title.position = Vector2(400, 70)
	title.add_theme_font_size_override("font_size", 52)
	main_container.add_child(title)
	
	var modes = [
		{"t": "50 TA HAYVON\n(Topish o'yini)", "c": Color(0.2, 0.8, 0.3), "f": start_animals_mode},
		{"t": "1-SINF MATEMATIKA\n(Hisob-kitob)", "c": Color(0.2, 0.6, 1.0), "f": start_math_mode},
		{"t": "BO'YASH KITOBI\n(50 ta rasm)", "c": Color(1.0, 0.5, 0.2), "f": start_paint_mode},
		{"t": "3D SHAKLLAR\n(Geometriya)", "c": Color(0.7, 0.4, 1.0), "f": start_shapes_mode}
	]
	
	for i in range(modes.size()):
		var btn = Button.new()
		btn.text = modes[i]["t"]
		btn.icon = make_pixel_art(i + 10, modes[i]["c"], 130)
		btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		btn.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		btn.position = Vector2(140 + i * 440, 260)
		btn.size = Vector2(400, 380)
		btn.add_theme_font_size_override("font_size", 34)
		btn.pressed.connect(modes[i]["f"])
		main_container.add_child(btn)

func start_animals_mode():
	clear_container()
	
	var target_idx = randi() % hayvonlar.size()
	target_animal = hayvonlar[target_idx]
	
	var sample_pic = TextureRect.new()
	sample_pic.texture = make_pixel_art(target_idx, Color.from_hsv(float(target_idx) / 50.0, 0.8, 0.9), 110)
	sample_pic.position = Vector2(450, 10)
	main_container.add_child(sample_pic)
	
	var ask_lbl = Label.new()
	ask_lbl.text = current_hero + " aytadi: " + target_animal.to_upper() + "ni top!"
	ask_lbl.position = Vector2(590, 35)
	ask_lbl.add_theme_font_size_override("font_size", 50)
	main_container.add_child(ask_lbl)
	
	var options = [target_idx]
	while options.size() < 10:
		var r = randi() % hayvonlar.size()
		if not options.has(r):
			options.append(r)
	options.shuffle()
	
	for i in range(10):
		var h_idx = options[i]
		var btn = Button.new()
		btn.text = hayvonlar[h_idx]
		btn.icon = make_pixel_art(h_idx, Color.from_hsv(float(h_idx) / 50.0, 0.8, 0.9), 140)
		btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		btn.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		var col = i % 5
		var row = i / 5
		btn.position = Vector2(120 + col * 360, 150 + row * 340)
		btn.size = Vector2(320, 300)
		btn.add_theme_font_size_override("font_size", 38)
		btn.pressed.connect(func():
			if h_idx == target_idx:
				add_score(10)
				ask_lbl.text = "BARAKALLA, " + current_hero.to_upper() + "! TO'G'RI!"
				await get_tree().create_timer(1.2).timeout
				start_animals_mode()
			else:
				ask_lbl.text = "Xato! Qayta urinib ko'r: " + target_animal
		)
		main_container.add_child(btn)

func start_math_mode():
	clear_container()
	
	var a = randi_range(1, 10)
	var b = randi_range(1, 10)
	var is_plus = randi() % 2 == 0
	var q_text = ""
	if is_plus:
		math_ans = a + b
		q_text = str(a) + " + " + str(b) + " = ?"
	else:
		if a < b:
			var t = a
			a = b
			b = t
		math_ans = a - b
		q_text = str(a) + " - " + str(b) + " = ?"
		
	var q_lbl = Label.new()
	q_lbl.text = "Misolni yeching:   " + q_text
	q_lbl.position = Vector2(550, 30)
	q_lbl.add_theme_font_size_override("font_size", 64)
	main_container.add_child(q_lbl)
	
	var apple_row = HBoxContainer.new()
	apple_row.position = Vector2(300, 140)
	main_container.add_child(apple_row)
	
	var red_tex = make_pixel_apple(Color.RED)
	var green_tex = make_pixel_apple(Color.LIME_GREEN)
	for k in range(a):
		var tr = TextureRect.new()
		tr.texture = red_tex
		apple_row.add_child(tr)
	var sign_lbl = Label.new()
	sign_lbl.text = "   " + ("+" if is_plus else "-") + "   "
	sign_lbl.add_theme_font_size_override("font_size", 48)
	apple_row.add_child(sign_lbl)
	for k in range(b):
		var tr = TextureRect.new()
		tr.texture = green_tex
		apple_row.add_child(tr)
	
	for num in range(21):
		var btn = Button.new()
		btn.text = str(num)
		var col = num % 7
		var row = num / 7
		btn.position = Vector2(180 + col * 240, 290 + row * 185)
		btn.size = Vector2(200, 150)
		btn.add_theme_font_size_override("font_size", 54)
		btn.pressed.connect(func():
			if num == math_ans:
				add_score(10)
				q_lbl.text = "BARAKALLA! Javob: " + str(math_ans)
				await get_tree().create_timer(1.2).timeout
				start_math_mode()
			else:
				q_lbl.text = "Xato! Yana o'ylab ko'r: " + q_text
		)
		main_container.add_child(btn)

func start_paint_mode():
	clear_container()
	
	var scroll = ScrollContainer.new()
	scroll.position = Vector2(30, 30)
	scroll.size = Vector2(520, 820)
	main_container.add_child(scroll)
	
	var vbox = VBoxContainer.new()
	scroll.add_child(vbox)
	
	for i in range(50):
		var r_btn = Button.new()
		r_btn.text = boyash_rasmlari[i]
		r_btn.icon = make_pixel_art(i + 200, Color.GRAY, 48)
		r_btn.custom_minimum_size = Vector2(490, 65)
		r_btn.add_theme_font_size_override("font_size", 28)
		var idx = i
		r_btn.pressed.connect(func():
			current_paint_idx = idx
			start_paint_mode()
		)
		vbox.add_child(r_btn)
		
	var title = Label.new()
	title.text = "Bo'yash: " + boyash_rasmlari[current_paint_idx]
	title.position = Vector2(650, 20)
	title.add_theme_font_size_override("font_size", 44)
	main_container.add_child(title)
	
	var canvas_bg = ColorRect.new()
	canvas_bg.color = Color.WHITE
	canvas_bg.position = Vector2(620, 90)
	canvas_bg.size = Vector2(950, 750)
	main_container.add_child(canvas_bg)
	
	for p in range(6):
		var part_btn = Button.new()
		part_btn.text = "Qism " + str(p + 1)
		part_btn.icon = make_pixel_art(current_paint_idx * 10 + p, Color.LIGHT_GRAY, 130)
		part_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		part_btn.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		part_btn.position = Vector2(660 + (p % 3) * 300, 150 + (p / 3) * 320)
		part_btn.size = Vector2(260, 260)
		part_btn.add_theme_font_size_override("font_size", 28)
		part_btn.pressed.connect(func():
			part_btn.modulate = selected_color
			add_score(2)
		)
		main_container.add_child(part_btn)
		
	var colors = [
		{"n": "Qizil", "c": Color.RED},
		{"n": "Ko'k", "c": Color.DODGER_BLUE},
		{"n": "Yashil", "c": Color.LIME_GREEN},
		{"n": "Sariq", "c": Color.YELLOW},
		{"n": "To'q sariq", "c": Color.ORANGE},
		{"n": "Binafsha", "c": Color.MEDIUM_PURPLE},
		{"n": "Pushti", "c": Color.HOT_PINK},
		{"n": "Jigarrang", "c": Color.SADDLE_BROWN}
	]
	
	for c_i in range(colors.size()):
		var c_btn = Button.new()
		c_btn.text = colors[c_i]["n"]
		c_btn.position = Vector2(1620, 90 + c_i * 95)
		c_btn.size = Vector2(330, 80)
		c_btn.modulate = colors[c_i]["c"]
		c_btn.add_theme_font_size_override("font_size", 30)
		var col_val = colors[c_i]["c"]
		c_btn.pressed.connect(func():
			selected_color = col_val
		)
		main_container.add_child(c_btn)

func start_shapes_mode():
	clear_container()
	
	var info = Label.new()
	info.text = "3D Shaklni tanlang va aylantiring!"
	info.position = Vector2(620, 30)
	info.add_theme_font_size_override("font_size", 46)
	main_container.add_child(info)
	
	shape_draw_area = Control.new()
	shape_draw_area.position = Vector2(700, 150)
	shape_draw_area.size = Vector2(600, 450)
	shape_draw_area.draw.connect(func():
		var center = Vector2(300, 220)
		var dx = cos(rot_angle) * 140
		if shape_type == 0:
			shape_draw_area.draw_rect(Rect2(center.x - 100 + dx * 0.2, center.y - 100, 200, 200), Color.CYAN, true)
			shape_draw_area.draw_rect(Rect2(center.x - 70 - dx * 0.2, center.y - 130, 200, 200), Color.DODGER_BLUE, false, 6.0)
		elif shape_type == 1:
			shape_draw_area.draw_circle(center, 140, Color.ORANGE)
			shape_draw_area.draw_arc(center, 140, rot_angle, rot_angle + PI, 32, Color.YELLOW, 8.0)
		elif shape_type == 2:
			var pts = PackedVector2Array([
				Vector2(center.x, center.y - 150),
				Vector2(center.x - 140 + dx * 0.3, center.y + 120),
				Vector2(center.x + 140 + dx * 0.3, center.y + 120)
			])
			shape_draw_area.draw_colored_polygon(pts, Color.MEDIUM_PURPLE)
	)
	main_container.add_child(shape_draw_area)
	
	var shapes = ["3D KUB", "3D SHAR", "3D PIRAMIDA"]
	for i in range(shapes.size()):
		var btn = Button.new()
		btn.text = shapes[i]
		btn.position = Vector2(350 + i * 450, 680)
		btn.size = Vector2(400, 120)
		btn.add_theme_font_size_override("font_size", 36)
		var s_idx = i
		btn.pressed.connect(func():
			shape_type = s_idx
			add_score(5)
		)
		main_container.add_child(btn)
