extends CanvasLayer

signal editing_changed(editing: bool)

const SAVE_PATH := "user://appearance.cfg"
const SETTINGS := "appearance"
const GOLD := Color("#e1b982")
const PANEL := Color("#252b35")
const FRAME := Color("#566071")

var target: ProceduralPlayerVisual
var _preview := ProceduralPlayerVisual.new()
var _overlay := CenterContainer.new()
var _outfits := OptionButton.new()
var _pickers: Array[ColorPickerButton] = []
var _compass := CheckButton.new()
var _apply := Button.new()
var _status := Label.new()
var _directions := [Vector2.DOWN, Vector2.LEFT, Vector2.UP, Vector2.RIGHT]
var _direction := 0


func _ready() -> void:
	layer = 30
	_load_appearance()
	var open_button := Button.new()
	open_button.text = "Aparência  [O]"
	open_button.position = Vector2(24, 24)
	open_button.focus_mode = Control.FOCUS_NONE
	open_button.pressed.connect(open)
	add_child(open_button)

	add_child(_overlay)
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.hide()
	var backdrop := ColorRect.new()
	backdrop.color = Color("#10121bc9")
	add_child(backdrop)
	move_child(backdrop, _overlay.get_index())
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.hide()
	_overlay.visibility_changed.connect(func() -> void: backdrop.visible = _overlay.visible)
	_build_panel()


func _build_panel() -> void:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = PANEL
	style.border_color = FRAME
	style.set_border_width_all(1)
	style.set_corner_radius_all(12)
	for side in [SIDE_TOP, SIDE_BOTTOM, SIDE_LEFT, SIDE_RIGHT]:
		style.set_content_margin(side, 24)
	panel.add_theme_stylebox_override("panel", style)
	_overlay.add_child(panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 16)
	panel.add_child(layout)
	var title := Label.new()
	title.text = "Aparência"
	title.add_theme_font_size_override("font_size", 27)
	title.add_theme_color_override("font_color", GOLD)
	layout.add_child(title)

	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 24)
	layout.add_child(columns)
	var preview_column := VBoxContainer.new()
	columns.add_child(preview_column)

	var stage := ColorRect.new()
	stage.color = Color("#182027")
	stage.custom_minimum_size = Vector2(230, 210)
	preview_column.add_child(stage)
	stage.add_child(_preview)
	_preview.position = Vector2(112, 166)
	_preview.scale = Vector2(5, 5)
	_preview.walking = true
	var rotate := Button.new()
	rotate.text = "Girar personagem"
	rotate.pressed.connect(_rotate_preview)
	preview_column.add_child(rotate)

	var options := VBoxContainer.new()
	options.custom_minimum_size.x = 250
	options.add_theme_constant_override("separation", 10)
	columns.add_child(options)
	for name in ProceduralPlayerVisual.OUTFITS:
		_outfits.add_item(name)
	_outfits.item_selected.connect(_select_outfit)
	_add_field(options, "Outfit", _outfits)

	for index in range(ProceduralPlayerVisual.COLOR_NAMES.size()):
		var picker := ColorPickerButton.new()
		picker.edit_alpha = false
		picker.custom_minimum_size = Vector2(84, 26)
		picker.color_changed.connect(_set_color.bind(index))
		_pickers.append(picker)
		_add_field(options, ProceduralPlayerVisual.COLOR_NAMES[index], picker)

	_compass.text = "Bússola"
	_compass.toggled.connect(func(enabled: bool) -> void: _preview.show_compass = enabled)
	options.add_child(_compass)

	_status.add_theme_color_override("font_color", GOLD)
	_status.hide()
	layout.add_child(_status)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_END
	layout.add_child(buttons)
	var cancel := Button.new()
	cancel.text = "Cancelar"
	cancel.pressed.connect(_close)
	buttons.add_child(cancel)
	_apply.text = "Aplicar"
	_apply.pressed.connect(_apply_appearance)
	buttons.add_child(_apply)


func _add_field(parent: VBoxContainer, text: String, control: Control) -> void:
	var field := HBoxContainer.new()
	parent.add_child(field)
	var label := Label.new()
	label.text = text
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	field.add_child(label)
	field.add_child(control)


func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if not _overlay.visible and event.keycode == KEY_O:
		open()
		get_viewport().set_input_as_handled()
	elif _overlay.visible and event.keycode == KEY_ESCAPE:
		_close()
		get_viewport().set_input_as_handled()


func open() -> void:
	if _overlay.visible:
		return
	_preview.outfit = target.outfit
	_preview.colors = target.colors.duplicate()
	_preview.show_compass = target.show_compass
	_outfits.select(_preview.outfit)
	_compass.set_pressed_no_signal(_preview.show_compass)
	_sync_pickers()
	_status.hide()
	_overlay.show()
	_outfits.grab_focus()
	editing_changed.emit(true)


func _close() -> void:
	_overlay.hide()
	editing_changed.emit(false)


func _select_outfit(index: int) -> void:
	_preview.select_outfit(index)
	_sync_pickers()


func _sync_pickers() -> void:
	for index in range(_pickers.size()):
		_pickers[index].color = _preview.colors[index]


func _set_color(color: Color, index: int) -> void:
	_preview.colors[index] = color


func _rotate_preview() -> void:
	_direction = (_direction + 1) % _directions.size()
	_preview.facing = _directions[_direction]


func _apply_appearance() -> void:
	var config := ConfigFile.new()
	config.set_value(SETTINGS, "outfit", _preview.outfit)
	config.set_value(SETTINGS, "colors", _preview.colors)
	config.set_value(SETTINGS, "compass", _preview.show_compass)
	if config.save(SAVE_PATH) != OK:
		_status.text = "Não foi possível salvar a aparência."
		_status.show()
		return
	target.outfit = _preview.outfit
	target.colors = _preview.colors.duplicate()
	target.show_compass = _preview.show_compass
	_close()


func _load_appearance() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	var outfit: Variant = config.get_value(SETTINGS, "outfit", 0)
	if outfit is int:
		target.select_outfit(outfit)
	var colors: Variant = config.get_value(SETTINGS, "colors", [])
	if colors is Array and colors.size() == target.colors.size():
		for index in range(colors.size()):
			if colors[index] is Color:
				target.colors[index] = colors[index]
	var compass: Variant = config.get_value(SETTINGS, "compass", true)
	if compass is bool:
		target.show_compass = compass
