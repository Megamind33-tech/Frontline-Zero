extends Control

# First strategic-layer prototype. This scene is intentionally separate from
# the verified tactical battle scene; it does not replace main.tscn.
class ProvinceMap extends Control:
	var controller
	var provinces: Array[Dictionary] = []
	var selected_id := "coast"
	const FONT_SIZE := 15

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		custom_minimum_size = Vector2(360, 400)

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("#17231f"), true)
		# Abstract theatre topology, not a claimed historical boundary map.
		var shapes := {
			"coast": PackedVector2Array([Vector2(.06,.53),Vector2(.27,.49),Vector2(.34,.68),Vector2(.23,.91),Vector2(.07,.82)]),
			"delta": PackedVector2Array([Vector2(.27,.49),Vector2(.51,.43),Vector2(.57,.64),Vector2(.34,.68)]),
			"forest": PackedVector2Array([Vector2(.23,.91),Vector2(.34,.68),Vector2(.57,.64),Vector2(.62,.88),Vector2(.46,.98)]),
			"river": PackedVector2Array([Vector2(.51,.43),Vector2(.65,.20),Vector2(.82,.31),Vector2(.79,.58),Vector2(.57,.64)]),
			"interior": PackedVector2Array([Vector2(.65,.20),Vector2(.76,.06),Vector2(.96,.14),Vector2(.94,.49),Vector2(.79,.58),Vector2(.82,.31)])
		}
		var labels := {
			"coast": Vector2(.14,.68), "delta": Vector2(.36,.55),
			"forest": Vector2(.39,.82), "river": Vector2(.63,.42),
			"interior": Vector2(.81,.29)
		}
		for province in provinces:
			var id: String = province.id
			var points: PackedVector2Array = PackedVector2Array()
			for p in shapes[id]:
				points.append(Vector2(p.x * size.x, p.y * size.y))
			var fill: Color = Color(province.color)
			if id == selected_id:
				fill = fill.lightened(.18)
			draw_colored_polygon(points, fill)
			var outline := points.duplicate()\n\t\t\toutline.append(points[0])\n\t\t\tdraw_polyline(outline, Color("#d7c89b") if id == selected_id else Color("#66766a"), 2.5 if id == selected_id else 1.5, true)
			var label_pos: Vector2 = labels[id] * size
			var font := ThemeDB.fallback_font
			var text_size := font.get_string_size(province.short_name, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE)
			draw_string(font, label_pos - Vector2(text_size.x * .5, 0), province.short_name, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, Color("#f0ead8"))
		# Subtle cartographic grid and compass marker.
		for x in range(1, 6):
			draw_line(Vector2(size.x * x / 6.0, 0), Vector2(size.x * x / 6.0, size.y), Color(1,1,1,.035), 1)
		for y in range(1, 5):
			draw_line(Vector2(0, size.y * y / 5.0), Vector2(size.x, size.y * y / 5.0), Color(1,1,1,.035), 1)
		draw_string(ThemeDB.fallback_font, Vector2(size.x - 34, 34), "N", HORIZONTAL_ALIGNMENT_CENTER, -1, 16, Color("#d9c99c"))
		draw_line(Vector2(size.x - 34, 42), Vector2(size.x - 34, 66), Color("#d9c99c"), 2)

	func _gui_input(event: InputEvent) -> void:
		var point := Vector2.ZERO
		var pressed := false
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			point = event.position
			pressed = true
		elif event is InputEventScreenTouch and event.pressed:
			point = event.position
			pressed = true
		if not pressed:
			return
		var shapes := {
			"coast": PackedVector2Array([Vector2(.06,.53),Vector2(.27,.49),Vector2(.34,.68),Vector2(.23,.91),Vector2(.07,.82)]),
			"delta": PackedVector2Array([Vector2(.27,.49),Vector2(.51,.43),Vector2(.57,.64),Vector2(.34,.68)]),
			"forest": PackedVector2Array([Vector2(.23,.91),Vector2(.34,.68),Vector2(.57,.64),Vector2(.62,.88),Vector2(.46,.98)]),
			"river": PackedVector2Array([Vector2(.51,.43),Vector2(.65,.20),Vector2(.82,.31),Vector2(.79,.58),Vector2(.57,.64)]),
			"interior": PackedVector2Array([Vector2(.65,.20),Vector2(.76,.06),Vector2(.96,.14),Vector2(.94,.49),Vector2(.79,.58),Vector2(.82,.31)])
		}
		for id in shapes:
			var scaled := PackedVector2Array()
			for p in shapes[id]:
				scaled.append(Vector2(p.x * size.x, p.y * size.y))
			if Geometry2D.is_point_in_polygon(point, scaled):
				controller.select_province(id)
				accept_event()
				return

var province_data: Array[Dictionary] = [
	{"id":"coast","name":"Coastal Province","short_name":"COAST","owner":"Coastal Administration","polity":"Harbour Council","status":"Chartered administration","population":84000,"income":18,"development":42,"legitimacy":61,"resistance":24,"autonomy":35,"color":"#806c4d"},
	{"id":"delta","name":"Lower River Province","short_name":"LOWER RIVER","owner":"Coastal Administration","polity":"River Communities","status":"Contested jurisdiction","population":126000,"income":14,"development":31,"legitimacy":48,"resistance":39,"autonomy":42,"color":"#6b795d"},
	{"id":"forest","name":"Forest Province","short_name":"FOREST","owner":"Local Authority","polity":"Forest Council","status":"Self-governing polity","population":173000,"income":12,"development":27,"legitimacy":78,"resistance":8,"autonomy":100,"color":"#536d52"},
	{"id":"river","name":"Upper River Province","short_name":"UPPER RIVER","owner":"Local Authority","polity":"River Confederation","status":"Independent polity","population":112000,"income":10,"development":23,"legitimacy":83,"resistance":5,"autonomy":100,"color":"#5f7567"},
	{"id":"interior","name":"Interior Province","short_name":"INTERIOR","owner":"Local Authority","polity":"Interior States","status":"Independent polity","population":196000,"income":16,"development":35,"legitimacy":74,"resistance":11,"autonomy":100,"color":"#66705a"}
]

var selected_id := "coast"
var treasury := 240
var manpower := 12500
var month := 1
var year := 1770
var map_view: ProvinceMap
var title_label: Label
var owner_label: Label
var polity_label: Label
var status_label: Label
var population_label: Label
var economy_label: Label
var legitimacy_label: Label
var resistance_label: Label
var autonomy_label: Label
var feedback_label: Label
var treasury_label: Label
var month_label: Label
var action_buttons: Array[Button] = []

func _ready() -> void:
	_build_interface()
	_refresh()

func _panel_style(bg: Color, edge: Color = Color("#49594d")) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = edge
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	return style

func _label(parent: Node, value: String, font_size: int = 15, color: Color = Color("#e4e5d9")) -> Label:
	var item := Label.new()
	item.text = value
	item.add_theme_font_size_override("font_size", font_size)
	item.add_theme_color_override("font_color", color)
	parent.add_child(item)
	return item

func _button(parent: Node, value: String, callback: Callable) -> Button:
	var item := Button.new()
	item.text = value
	item.custom_minimum_size = Vector2(0, 44)
	item.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	item.focus_mode = Control.FOCUS_NONE
	item.add_theme_font_size_override("font_size", 14)
	item.add_theme_color_override("font_color", Color("#e8e5d6"))
	item.add_theme_stylebox_override("normal", _panel_style(Color("#28362e")))
	item.add_theme_stylebox_override("hover", _panel_style(Color("#3b4b3d"), Color("#c4b17e")))
	item.add_theme_stylebox_override("pressed", _panel_style(Color("#4c563d"), Color("#d7c89b")))
	parent.add_child(item)
	item.pressed.connect(callback)
	return item

func _build_interface() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var background := ColorRect.new()
	background.color = Color("#101914")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 12)
	root.offset_left = 18
	root.offset_top = 16
	root.offset_right = -18
	root.offset_bottom = -16
	add_child(root)

	var header := PanelContainer.new()
	header.add_theme_stylebox_override("panel", _panel_style(Color("#1b2821")))
	header.custom_minimum_size.y = 76
	root.add_child(header)
	var header_row := HBoxContainer.new()
	header_row.add_theme_constant_override("separation", 18)
	header.add_child(header_row)
	var identity := VBoxContainer.new()
	identity.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_row.add_child(identity)
	_label(identity, "EMPIRES OF THE FRONTIER", 22, Color("#eee7d4"))
	_label(identity, "WEST AFRICAN THEATRE  /  STRATEGIC COMMAND", 11, Color("#a9b69a"))
	var resources := VBoxContainer.new()
	resources.alignment = BoxContainer.ALIGNMENT_CENTER
	header_row.add_child(resources)
	treasury_label = _label(resources, "", 16, Color("#ddc88d"))
	_label(resources, "TREASURY", 10, Color("#9ca997"))
	var calendar := VBoxContainer.new()
	calendar.alignment = BoxContainer.ALIGNMENT_CENTER
	header_row.add_child(calendar)
	month_label = _label(calendar, "", 16, Color("#e2e4d7"))
	_label(calendar, "CAMPAIGN DATE", 10, Color("#9ca997"))
	var advance := _button(header_row, "Advance month", advance_month)
	advance.custom_minimum_size.x = 150

	var content := HBoxContainer.new()
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 12)
	root.add_child(content)

	var map_panel := PanelContainer.new()
	map_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_panel.add_theme_stylebox_override("panel", _panel_style(Color("#1a2620")))
	content.add_child(map_panel)
	var map_box := VBoxContainer.new()
	map_box.add_theme_constant_override("separation", 8)
	map_panel.add_child(map_box)
	var map_header := HBoxContainer.new()
	map_box.add_child(map_header)
	_label(map_header, "PROVINCIAL THEATRE", 13, Color("#d6c99e"))
	var map_note := _label(map_header, "SELECT A PROVINCE", 10, Color("#91a08f"))
	map_note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	map_view = ProvinceMap.new()
	map_view.controller = self
	map_view.provinces = province_data
	map_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_box.add_child(map_view)
	var legend := _label(map_box, "■ ADMINISTERED   ■ LOCAL POLITIES   /   ABSTRACT PROTOTYPE GEOGRAPHY", 10, Color("#9eaa98"))
	legend.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	var inspector := PanelContainer.new()
	inspector.custom_minimum_size.x = 270
	inspector.size_flags_vertical = Control.SIZE_EXPAND_FILL
	inspector.add_theme_stylebox_override("panel", _panel_style(Color("#1b2821")))
	content.add_child(inspector)
	var details := VBoxContainer.new()
	details.add_theme_constant_override("separation", 10)
	inspector.add_child(details)
	_label(details, "PROVINCE DOSSIER", 11, Color("#b4bd9e"))
	title_label = _label(details, "", 21, Color("#f0e8d2"))
	owner_label = _label(details, "", 13, Color("#d9c58f"))
	polity_label = _label(details, "", 13, Color("#b9c5b4"))
	status_label = _label(details, "", 12, Color("#9eae9c"))
	var rule := HSeparator.new()
	details.add_child(rule)
	population_label = _label(details, "", 13)
	economy_label = _label(details, "", 13)
	legitimacy_label = _label(details, "", 13)
	resistance_label = _label(details, "", 13)
	autonomy_label = _label(details, "", 13)
	var action_title := _label(details, "GOVERNANCE ACTIONS", 11, Color("#d6c99e"))
	var invest := _button(details, "Invest in infrastructure  /  40", func(): apply_action("invest"))
	var reform := _button(details, "Political reform  /  20", func(): apply_action("reform"))
	var compact := _button(details, "Negotiate local compact  /  15", func(): apply_action("compact"))
	action_buttons = [invest, reform, compact]
	feedback_label = _label(details, "Select a province to inspect its political and economic condition.", 12, Color("#c7c19f"))
	feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	details.add_child(spacer)
	_label(details, "TWO-FRONT STRATEGY", 11, Color("#d6c99e"))
	var doctrine := _label(details, "Internal legitimacy and resistance matter alongside external rivalry. Local polities retain agency.", 12, Color("#aab7a7"))
	doctrine.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func _province(id: String) -> Dictionary:
	for item in province_data:
		if item.id == id:
			return item
	return province_data[0]

func select_province(id: String) -> void:
	selected_id = id
	map_view.selected_id = id
	map_view.queue_redraw()
	_refresh()

func _refresh() -> void:
	var p := _province(selected_id)
	treasury_label.text = "£%d" % treasury
	month_label.text = "%02d / %d" % [month, year]
	title_label.text = p.name
	owner_label.text = "ADMINISTRATION: " + p.owner
	polity_label.text = "LOCAL POLITY: " + p.polity
	status_label.text = p.status
	population_label.text = "Population: %s" % _format_number(p.population)
	economy_label.text = "Monthly income: £%d  /  Development: %d" % [p.income, p.development]
	legitimacy_label.text = "Political legitimacy: %d / 100" % p.legitimacy
	resistance_label.text = "Resistance pressure: %d / 100" % p.resistance
	autonomy_label.text = "Local autonomy: %d / 100" % p.autonomy

func _format_number(value: int) -> String:
	var raw := str(value)
	var output := ""
	for i in range(raw.length()):
		if i > 0 and (raw.length() - i) % 3 == 0:
			output += ","
		output += raw[i]
	return output

func apply_action(action: String) -> void:
	var p := _province(selected_id)
	if action != "compact" and p.owner != "Coastal Administration":
		feedback_label.text = "This province is not administered by your authority. Negotiate a local compact instead."
		return
	if action == "invest":
		if treasury < 40:
			feedback_label.text = "Insufficient treasury. Infrastructure investment requires £40."
			return
		treasury -= 40
		p.development = mini(100, p.development + 8)
		p.income += 2
		feedback_label.text = "Investment completed. Development and recurring provincial income increased."
	elif action == "reform":
		if treasury < 20:
			feedback_label.text = "Insufficient treasury. Political reform requires £20."
			return
		treasury -= 20
		p.legitimacy = mini(100, p.legitimacy + 8)
		p.resistance = maxi(0, p.resistance - 5)
		feedback_label.text = "Representation and administrative reform improved legitimacy and eased resistance pressure."
	elif action == "compact":
		if treasury < 15:
			feedback_label.text = "Insufficient treasury. Negotiation requires £15."
			return
		treasury -= 15
		p.autonomy = mini(100, p.autonomy + 8)
		p.legitimacy = mini(100, p.legitimacy + 6)
		p.resistance = maxi(0, p.resistance - 9)
		feedback_label.text = "Local compact agreed in this prototype. Autonomy increased; resistance pressure eased."
	_refresh()

func advance_month() -> void:
	var income := 0
	for p in province_data:
		if p.owner == "Coastal Administration":
			income += p.income
	treasury += income
	month += 1
	if month > 12:
		month = 1
		year += 1
	feedback_label.text = "Month advanced. The administration collected £%d in provincial income." % income
	_refresh()
