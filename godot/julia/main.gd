extends Control

const SHADER := preload("res://julia.gdshader")

const PRESETS := [
    {"name": "经典树枝", "re": -0.8, "im": 0.156},
    {"name": "螺旋", "re": -0.4, "im": 0.6},
    {"name": "闪电", "re": 0.285, "im": 0.01},
    {"name": "羽毛", "re": -0.702, "im": -0.384},
    {"name": "兔子", "re": -0.123, "im": 0.745},
    {"name": "漩涡", "re": -0.727, "im": 0.189},
    {"name": "雪花", "re": 0.355, "im": 0.355},
]
const CUSTOM_PRESET_INDEX := 7
const DEFAULT_C := Vector2(-0.8, 0.156)
const BASE_SPAN := 3.2
const MIN_ZOOM := 0.4
const MAX_ZOOM := 300.0
const MAX_ITER := 600

const COL_TEXT := Color("e8ecf5")
const COL_MUTED := Color("9aa3b5")
const COL_ACCENT := Color("44aaff")

var ui_font: SystemFont
var bold_font: SystemFont
var mono_font: SystemFont

var bg: ColorRect
var bg_material: ShaderMaterial
var drag_hint_label: Label
var mode_c_btn: Button
var mode_pan_btn: Button
var preset_btn: OptionButton
var random_btn: Button
var re_slider: HSlider
var im_slider: HSlider
var re_val_label: Label
var im_val_label: Label
var zoom_in_btn: Button
var zoom_out_btn: Button
var reset_view_btn: Button
var stats_label: Label

var _c := DEFAULT_C
var _zoom := 1.0
var _center := Vector2.ZERO
var _drag_mode := "c"
var _active_drag_mode := "c"
var _dragging := false
var _drag_start_pos := Vector2.ZERO
var _drag_start_center := Vector2.ZERO


func _ready() -> void:
    randomize()
    _build_ui()
    _set_drag_mode("c")
    _apply_c(DEFAULT_C)
    _reset_view()
    call_deferred("_update_shader")


# ---------- 纯逻辑（同时供 test_logic.gd 调用） ----------

static func round3(v: float) -> float:
    return roundf(v * 1000.0) / 1000.0


static func clamp_zoom(z: float) -> float:
    return clampf(z, MIN_ZOOM, MAX_ZOOM)


static func iter_for_zoom(z: float) -> int:
    var it := int(floor(80.0 + log(z + 1.0) / log(10.0) * 160.0))
    return mini(MAX_ITER, it)


static func aspect_for_size(size: Vector2) -> float:
    return size.x / maxf(size.y, 1.0)


static func c_from_canvas(pos: Vector2, size: Vector2) -> Vector2:
    var sx := maxf(size.x, 1.0)
    var sy := maxf(size.y, 1.0)
    var re := -2.0 + (pos.x / sx) * 4.0
    var im := 2.0 - (pos.y / sy) * 4.0
    return Vector2(clampf(round3(re), -2.0, 2.0), clampf(round3(im), -2.0, 2.0))


static func zoom_at(center: Vector2, z: float, pos: Vector2, size: Vector2, factor: float) -> Dictionary:
    var half := size * 0.5
    var height := maxf(size.y, 1.0)
    var scale_before := height * z / BASE_SPAN
    var point := center + (pos - half) / scale_before
    var new_zoom := clamp_zoom(z * factor)
    var scale_after := height * new_zoom / BASE_SPAN
    return {
        "center": point - (pos - half) / scale_after,
        "zoom": new_zoom,
    }


static func pan_center(start_center: Vector2, delta: Vector2, z: float, height: float) -> Vector2:
    var scale := maxf(height, 1.0) * z / BASE_SPAN
    return start_center - delta / scale


static func preset_index_for(c: Vector2) -> int:
    # Vector2 分量是 32 位浮点，与字面量双精度比较时留出容差
    for i in PRESETS.size():
        var p: Dictionary = PRESETS[i]
        if absf(float(p["re"]) - c.x) < 1e-4 and absf(float(p["im"]) - c.y) < 1e-4:
            return i
    return -1


# ---------- 渲染与状态 ----------

func _update_shader() -> void:
    if bg == null or bg_material == null:
        return
    bg_material.set_shader_parameter("u_c", _c)
    bg_material.set_shader_parameter("u_center", _center)
    bg_material.set_shader_parameter("u_zoom", _zoom)
    bg_material.set_shader_parameter("u_base_span", BASE_SPAN)
    bg_material.set_shader_parameter("u_max_iter", iter_for_zoom(_zoom))
    bg_material.set_shader_parameter("u_aspect", aspect_for_size(bg.size))


func _update_stats() -> void:
    if stats_label == null:
        return
    stats_label.text = "Zoom: %.2fx\nIter: %d\nc = (%.3f, %.3f)\nCenter: (%.3f, %.3f)" % [
        _zoom, iter_for_zoom(_zoom), _c.x, _c.y, _center.x, _center.y
    ]


func _apply_c(v: Vector2) -> void:
    _c = Vector2(clampf(round3(v.x), -2.0, 2.0), clampf(round3(v.y), -2.0, 2.0))
    _sync_c_controls()
    _update_shader()
    _update_stats()


func _sync_c_controls() -> void:
    if re_slider == null:
        return
    re_slider.set_value_no_signal(_c.x)
    im_slider.set_value_no_signal(_c.y)
    re_val_label.text = "%.3f" % _c.x
    im_val_label.text = "%.3f" % _c.y
    var idx := preset_index_for(_c)
    preset_btn.select(idx if idx >= 0 else CUSTOM_PRESET_INDEX)


func _set_drag_mode(mode: String) -> void:
    _drag_mode = mode
    if mode_c_btn != null:
        mode_c_btn.set_pressed_no_signal(mode == "c")
        mode_pan_btn.set_pressed_no_signal(mode == "pan")
    if drag_hint_label != null:
        drag_hint_label.text = "拖动画面：实时调整参数 c" if mode == "c" else "拖动画面：移动视图"
    if bg != null:
        bg.mouse_default_cursor_shape = Control.CURSOR_CROSS if mode == "c" else Control.CURSOR_MOVE


func _reset_view() -> void:
    _zoom = 1.0
    _center = Vector2.ZERO
    _update_shader()
    _update_stats()


func _reset_c() -> void:
    _apply_c(DEFAULT_C)


func _random_c() -> void:
    _apply_c(Vector2(randf_range(-1.6, 1.6), randf_range(-1.2, 1.2)))


func _zoom_in() -> void:
    _zoom = clamp_zoom(_zoom * 1.5)
    _update_shader()
    _update_stats()


func _zoom_out() -> void:
    _zoom = clamp_zoom(_zoom / 1.5)
    _update_shader()
    _update_stats()


func _apply_zoom_result(res: Dictionary) -> void:
    _center = res["center"]
    _zoom = res["zoom"]
    _update_shader()
    _update_stats()


func _zoom_at(pos: Vector2, factor: float) -> void:
    if bg == null:
        return
    _apply_zoom_result(zoom_at(_center, _zoom, pos, bg.size, factor))


func _on_bg_resized() -> void:
    _update_shader()


func _on_preset_selected(index: int) -> void:
    if index < 0 or index >= PRESETS.size():
        return
    var p: Dictionary = PRESETS[index]
    _apply_c(Vector2(float(p["re"]), float(p["im"])))


func _begin_drag(pos: Vector2) -> void:
    _dragging = true
    _active_drag_mode = _drag_mode
    if _active_drag_mode == "c":
        _apply_c(c_from_canvas(pos, bg.size))
    else:
        _drag_start_pos = pos
        _drag_start_center = _center


func _drag_to(pos: Vector2) -> void:
    if _active_drag_mode == "c":
        _apply_c(c_from_canvas(pos, bg.size))
    else:
        _center = pan_center(_drag_start_center, pos - _drag_start_pos, _zoom, bg.size.y)
        _update_shader()
        _update_stats()


func _to_bg_local(viewport_pos: Vector2) -> Vector2:
    return bg.get_global_transform().affine_inverse() * viewport_pos


func _on_bg_gui_input(event: InputEvent) -> void:
    if not (event is InputEventMouseButton):
        return
    var mb := event as InputEventMouseButton
    if not mb.pressed:
        return
    # gui_input 的鼠标坐标已经相对 bg 局部，无需再换算
    if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
        _zoom_at(mb.position, 1.2)
    elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
        _zoom_at(mb.position, 1.0 / 1.2)
    elif mb.button_index == MOUSE_BUTTON_LEFT:
        _begin_drag(mb.position)


func _input(event: InputEvent) -> void:
    if not _dragging:
        return
    # 不标记为已处理：让 GUI 正常收到松开事件并清除 mouse_focus，否则拖动后按钮会失灵
    if event is InputEventMouseMotion:
        var motion := event as InputEventMouseMotion
        # 鼠标在窗口外松开或焦点丢失时收不到 ButtonUp，用 button_mask 兜底结束拖动
        if (motion.button_mask & MOUSE_BUTTON_MASK_LEFT) == 0:
            _dragging = false
            return
        _drag_to(_to_bg_local(motion.position))
    elif event is InputEventMouseButton:
        var mb := event as InputEventMouseButton
        if mb.button_index == MOUSE_BUTTON_LEFT and not mb.pressed:
            _dragging = false


func _notification(what: int) -> void:
    if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
        _dragging = false


func _unhandled_key_input(event: InputEvent) -> void:
    if not (event is InputEventKey):
        return
    var key := event as InputEventKey
    if not key.pressed or key.echo:
        return
    if key.keycode == KEY_SPACE:
        _reset_view()
        accept_event()
    elif key.keycode == KEY_R:
        _reset_c()
        accept_event()


# ---------- 界面构建 ----------

func _make_fonts() -> void:
    var names := PackedStringArray(["PingFang SC", "Hiragino Sans GB", "Microsoft YaHei", "Noto Sans CJK SC", "sans-serif"])
    ui_font = SystemFont.new()
    ui_font.font_names = names
    bold_font = SystemFont.new()
    bold_font.font_names = names
    bold_font.font_weight = 700
    mono_font = SystemFont.new()
    mono_font.font_names = PackedStringArray(["Menlo", "SF Mono", "Consolas", "monospace"])


func _flat(bg_color: Color, radius: int, pad_h: int = 0, pad_v: int = 0, border_color: Color = Color.TRANSPARENT, border_width: int = 0) -> StyleBoxFlat:
    var sb := StyleBoxFlat.new()
    sb.bg_color = bg_color
    sb.set_corner_radius_all(radius)
    sb.content_margin_left = pad_h
    sb.content_margin_right = pad_h
    sb.content_margin_top = pad_v
    sb.content_margin_bottom = pad_v
    if border_width > 0:
        sb.set_border_width_all(border_width)
        sb.border_color = border_color
    return sb


func _style_small_button(btn: Button) -> void:
    btn.focus_mode = Control.FOCUS_ALL
    btn.custom_minimum_size = Vector2(0, 30)
    btn.add_theme_stylebox_override("normal", _flat(Color("262a36"), 6, 10, 5, Color("4a5060"), 1))
    btn.add_theme_stylebox_override("hover", _flat(Color("2f3648"), 6, 10, 5, COL_ACCENT, 1))
    btn.add_theme_stylebox_override("pressed", _flat(Color("1f3550"), 6, 10, 5, COL_ACCENT, 1))
    btn.add_theme_stylebox_override("focus", _flat(Color(0, 0, 0, 0), 6, 0, 0, COL_ACCENT, 2))
    btn.add_theme_font_size_override("font_size", 14)
    btn.add_theme_color_override("font_color", COL_TEXT)
    btn.add_theme_color_override("font_hover_color", Color.WHITE)
    btn.add_theme_color_override("font_pressed_color", Color.WHITE)
    btn.add_theme_color_override("font_focus_color", COL_TEXT)
    btn.add_theme_color_override("font_disabled_color", COL_MUTED)


func _style_mode_button(btn: Button) -> void:
    btn.focus_mode = Control.FOCUS_ALL
    btn.custom_minimum_size = Vector2(0, 30)
    btn.add_theme_stylebox_override("normal", _flat(Color("1b1e28"), 6, 8, 5, Color(1, 1, 1, 0.18), 1))
    btn.add_theme_stylebox_override("hover", _flat(Color("222736"), 6, 8, 5, Color(1, 1, 1, 0.35), 1))
    btn.add_theme_stylebox_override("pressed", _flat(Color("1f4a66"), 6, 8, 5, COL_ACCENT, 1))
    btn.add_theme_stylebox_override("hover_pressed", _flat(Color("24587a"), 6, 8, 5, COL_ACCENT, 1))
    btn.add_theme_stylebox_override("focus", _flat(Color(0, 0, 0, 0), 6, 0, 0, COL_ACCENT, 2))
    btn.add_theme_font_size_override("font_size", 14)
    btn.add_theme_color_override("font_color", Color("cfd6e6"))
    btn.add_theme_color_override("font_hover_color", Color.WHITE)
    btn.add_theme_color_override("font_pressed_color", Color.WHITE)
    btn.add_theme_color_override("font_hover_pressed_color", Color.WHITE)
    btn.add_theme_color_override("font_focus_color", Color("cfd6e6"))


func _make_label(text: String, size: int, color: Color, font: Font = null) -> Label:
    var lbl := Label.new()
    lbl.text = text
    lbl.add_theme_font_size_override("font_size", size)
    lbl.add_theme_color_override("font_color", color)
    if font != null:
        lbl.add_theme_font_override("font", font)
    return lbl


func _add_divider(parent: VBoxContainer) -> void:
    var sep := ColorRect.new()
    sep.color = Color(1, 1, 1, 0.14)
    sep.custom_minimum_size = Vector2(0, 1)
    sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
    parent.add_child(sep)


func _add_slider_block(parent: VBoxContainer, title: String) -> Array:
    var block := VBoxContainer.new()
    block.add_theme_constant_override("separation", 3)
    parent.add_child(block)

    var head := HBoxContainer.new()
    block.add_child(head)
    var name_lbl := _make_label(title, 14, Color("c8cfdb"))
    head.add_child(name_lbl)
    var spacer := Control.new()
    spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
    head.add_child(spacer)
    var val_lbl := _make_label("0.000", 14, COL_ACCENT, mono_font)
    head.add_child(val_lbl)

    var slider := HSlider.new()
    slider.min_value = -2.0
    slider.max_value = 2.0
    slider.step = 0.001
    slider.value = 0.0
    slider.custom_minimum_size = Vector2(0, 22)
    slider.focus_mode = Control.FOCUS_ALL
    slider.add_theme_stylebox_override("slider", _flat(Color(1, 1, 1, 0.18), 3, 0, 2))
    slider.add_theme_stylebox_override("grabber_area", _flat(COL_ACCENT, 3, 0, 2))
    slider.add_theme_stylebox_override("grabber_area_highlight", _flat(Color("66bbff"), 3, 0, 2))
    block.add_child(slider)
    return [slider, val_lbl]


func _build_ui() -> void:
    _make_fonts()
    var ui_theme := Theme.new()
    ui_theme.default_font = ui_font
    ui_theme.default_font_size = 15
    theme = ui_theme

    var layout := HBoxContainer.new()
    layout.name = "Layout"
    layout.mouse_filter = Control.MOUSE_FILTER_IGNORE
    layout.add_theme_constant_override("separation", 0)
    add_child(layout)
    layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    # ---- 左侧固定栏：控制面板 + 实时参数 ----
    var panel := PanelContainer.new()
    panel.name = "Sidebar"
    panel.custom_minimum_size = Vector2(320, 0)
    panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
    var sidebar_sb := StyleBoxFlat.new()
    sidebar_sb.bg_color = Color("090d18")
    sidebar_sb.content_margin_left = 16
    sidebar_sb.content_margin_right = 16
    sidebar_sb.content_margin_top = 16
    sidebar_sb.content_margin_bottom = 16
    sidebar_sb.border_width_right = 1
    sidebar_sb.border_color = Color("1e2638")
    panel.add_theme_stylebox_override("panel", sidebar_sb)
    layout.add_child(panel)

    # ---- 右侧分形画布 ----
    bg = ColorRect.new()
    bg.name = "Bg"
    bg.color = Color.WHITE
    bg.mouse_filter = Control.MOUSE_FILTER_STOP
    bg.focus_mode = Control.FOCUS_CLICK
    bg.mouse_default_cursor_shape = Control.CURSOR_CROSS
    bg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    bg.size_flags_vertical = Control.SIZE_EXPAND_FILL
    layout.add_child(bg)

    bg_material = ShaderMaterial.new()
    bg_material.shader = SHADER
    bg.material = bg_material
    bg.gui_input.connect(_on_bg_gui_input)
    bg.resized.connect(_on_bg_resized)

    var box := VBoxContainer.new()
    box.size_flags_vertical = Control.SIZE_EXPAND_FILL
    box.add_theme_constant_override("separation", 7)
    panel.add_child(box)

    var title := _make_label("朱利亚集合 Julia Set", 24, COL_ACCENT, bold_font)
    box.add_child(title)

    drag_hint_label = _make_label("拖动画面：实时调整参数 c", 13, Color("c8cfdb"))
    box.add_child(drag_hint_label)
    box.add_child(_make_label("滚轮：缩放视图 · 空格：重置视图", 13, Color("c8cfdb")))
    box.add_child(_make_label("R：恢复默认 c", 13, Color("c8cfdb")))

    var mode_group := ButtonGroup.new()
    var mode_row := HBoxContainer.new()
    mode_row.add_theme_constant_override("separation", 8)
    box.add_child(mode_row)

    mode_c_btn = Button.new()
    mode_c_btn.text = "拖动调 c"
    mode_c_btn.toggle_mode = true
    mode_c_btn.button_group = mode_group
    mode_c_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    _style_mode_button(mode_c_btn)
    mode_c_btn.pressed.connect(func() -> void: _set_drag_mode("c"))
    mode_row.add_child(mode_c_btn)

    mode_pan_btn = Button.new()
    mode_pan_btn.text = "拖动移动视图"
    mode_pan_btn.toggle_mode = true
    mode_pan_btn.button_group = mode_group
    mode_pan_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    _style_mode_button(mode_pan_btn)
    mode_pan_btn.pressed.connect(func() -> void: _set_drag_mode("pan"))
    mode_row.add_child(mode_pan_btn)

    _add_divider(box)

    var preset_row := HBoxContainer.new()
    preset_row.add_theme_constant_override("separation", 8)
    box.add_child(preset_row)
    var preset_label := _make_label("预设 c", 14, Color("c8cfdb"))
    preset_row.add_child(preset_label)

    preset_btn = OptionButton.new()
    preset_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    preset_btn.custom_minimum_size = Vector2(0, 30)
    preset_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
    for p in PRESETS:
        preset_btn.add_item(String(p["name"]))
    preset_btn.add_item("自定义")
    preset_btn.set_item_disabled(CUSTOM_PRESET_INDEX, true)
    _style_small_button(preset_btn)
    preset_btn.item_selected.connect(_on_preset_selected)
    preset_row.add_child(preset_btn)

    random_btn = Button.new()
    random_btn.text = "随机"
    _style_small_button(random_btn)
    random_btn.pressed.connect(_random_c)
    preset_row.add_child(random_btn)

    var re_block: Array = _add_slider_block(box, "实部 Re(c)")
    re_slider = re_block[0] as HSlider
    re_val_label = re_block[1] as Label
    re_slider.value_changed.connect(func(v: float) -> void:
        _apply_c(Vector2(v, _c.y))
    )

    var im_block: Array = _add_slider_block(box, "虚部 Im(c)")
    im_slider = im_block[0] as HSlider
    im_val_label = im_block[1] as Label
    im_slider.value_changed.connect(func(v: float) -> void:
        _apply_c(Vector2(_c.x, v))
    )

    var btn_row := HBoxContainer.new()
    btn_row.add_theme_constant_override("separation", 8)
    box.add_child(btn_row)

    zoom_in_btn = Button.new()
    zoom_in_btn.text = "放大"
    zoom_in_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    _style_small_button(zoom_in_btn)
    zoom_in_btn.pressed.connect(_zoom_in)
    btn_row.add_child(zoom_in_btn)

    zoom_out_btn = Button.new()
    zoom_out_btn.text = "缩小"
    zoom_out_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    _style_small_button(zoom_out_btn)
    zoom_out_btn.pressed.connect(_zoom_out)
    btn_row.add_child(zoom_out_btn)

    reset_view_btn = Button.new()
    reset_view_btn.text = "重置视图"
    reset_view_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    _style_small_button(reset_view_btn)
    reset_view_btn.pressed.connect(_reset_view)
    btn_row.add_child(reset_view_btn)

    # ---- 左侧栏底部实时参数 ----
    var spacer := Control.new()
    spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
    spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
    box.add_child(spacer)

    _add_divider(box)

    var stats_header := _make_label("实时参数", 14, COL_ACCENT, bold_font)
    box.add_child(stats_header)

    stats_label = _make_label("", 13, COL_TEXT, mono_font)
    stats_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    box.add_child(stats_label)
