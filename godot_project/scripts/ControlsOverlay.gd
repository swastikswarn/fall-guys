class_name ControlsOverlay
extends CanvasLayer

signal confirmed

var _prompt_lbl: Label
var _start_btn: Button
var _active: bool = false
var _input_cooldown: float = 0.0


func _ready() -> void:
	layer = 40
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()


func _build_ui() -> void:
	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.14, 0.06, 0.36, 0.78)
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(860, 540)
	card.add_theme_stylebox_override("panel", UIStyle.make_glass_card(Color(1.0, 1.0, 1.0, 0.98), Color(0.98, 0.20, 0.56), 32))
	center.add_child(card)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 16)
	card.add_child(vbox)

	# Hot-Pink Header Banner
	var hdr := PanelContainer.new()
	hdr.add_theme_stylebox_override("panel", UIStyle.make_panel_style(Color(0.98, 0.20, 0.56), Color.WHITE, 20, 3, 6))
	vbox.add_child(hdr)
	var title := UIStyle.make_label("HOW TO PLAY — CONTROLS", 32, Color.WHITE, 5)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hdr.add_child(title)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 12)
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(grid)

	var bindings := [
		["MOVE", "Left Stick / D-Pad", "WASD / Arrow Keys", Color(0.06, 0.76, 0.94)],
		["CAMERA", "Right Stick", "Mouse / Q & E", Color(0.54, 0.24, 0.94)],
		["JUMP", "Button A  (Cross)", "Spacebar", Color(0.14, 0.80, 0.46)],
		["DIVE LUNGE", "Button X  (Square)", "Left Shift", Color(0.98, 0.20, 0.56)],
		["GRAB / PUSH", "Button B  (Circle)", "F Key", Color(1.0, 0.48, 0.10)],
		["PAUSE", "Start / Options", "Escape", Color(0.96, 0.72, 0.08)],
	]

	for b in bindings:
		var row_panel := PanelContainer.new()
		row_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row_panel.add_theme_stylebox_override("panel", UIStyle.make_panel_style(Color(0.95, 0.97, 1.0), b[3], 18, 3, 6))
		grid.add_child(row_panel)

		var row_v := VBoxContainer.new()
		row_v.add_theme_constant_override("separation", 3)
		row_panel.add_child(row_v)

		var action_lbl := UIStyle.make_label(b[0], 19, b[3], 2)
		row_v.add_child(action_lbl)
		var pad_lbl := UIStyle.make_label("Gamepad: " + b[1], 16, Color(0.14, 0.12, 0.34), 0)
		row_v.add_child(pad_lbl)
		var kb_lbl := UIStyle.make_label("Keyboard: " + b[2], 14, Color(0.38, 0.40, 0.58), 0)
		row_v.add_child(kb_lbl)

	_prompt_lbl = UIStyle.make_label("PRESS  [ A ]  ON CONTROLLER  (OR SPACE / ENTER)  TO START!", 21, Color(0.12, 0.66, 0.34), 0)
	_prompt_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(_prompt_lbl)

	var btn_row := CenterContainer.new()
	vbox.add_child(btn_row)
	_start_btn = Button.new()
	_start_btn.text = "  [ A ]  LET'S GO!  "
	_start_btn.custom_minimum_size = Vector2(340, 62)
	UIStyle.style_button(_start_btn, Color(0.14, 0.80, 0.46), Color(0.22, 0.90, 0.56), Color(1.0, 0.88, 0.16), 24, 24)
	_start_btn.pressed.connect(_confirm)
	btn_row.add_child(_start_btn)


func open_overlay() -> void:
	_active = true
	_input_cooldown = 0.25
	visible = true
	_start_btn.grab_focus()


func close_overlay() -> void:
	_active = false
	visible = false


func _process(delta: float) -> void:
	if not _active:
		return
	if _input_cooldown > 0.0:
		_input_cooldown -= delta
	var pulse := 0.78 + 0.22 * sin(Time.get_ticks_msec() * 0.008)
	_prompt_lbl.modulate = Color(1, 1, 1, pulse)


func _input(event: InputEvent) -> void:
	if not _active or _input_cooldown > 0.0:
		return
	if event is InputEventJoypadButton and event.pressed:
		if event.button_index == JOY_BUTTON_A or event.button_index == JOY_BUTTON_START:
			get_viewport().set_input_as_handled()
			_confirm()
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
			get_viewport().set_input_as_handled()
			_confirm()


func _confirm() -> void:
	if not _active:
		return
	AudioManager.play("go")
	close_overlay()
	confirmed.emit()
