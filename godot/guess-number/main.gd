extends Control

const MAX_TURNS := 10
const BEST_PATH := "user://guess_number_best.cfg"

const COL_TEXT := Color("e8ecf5")
const COL_MUTED := Color("8f9bb3")
const COL_GOLD := Color("ffd700")
const COL_CYAN := Color("4dd0e1")
const COL_RED := Color("ff7b7b")
const COL_GREEN := Color("6ee7a0")
const COL_DIM := Color("6b7690")
const COL_DARK := Color("16213e")

var ui_font: SystemFont
var bold_font: SystemFont
var mono_font: SystemFont
var input_font: FontVariation

var secret := ""
var candidates: Array = []
var turns := 0
var finished := false
var start_ms := 0

var input: LineEdit
var submit_btn: Button
var auto_btn: Button
var msg_label: Label
var history_box: VBoxContainer
var history_scroll: ScrollContainer
var left_label: Label
var timer_label: Label
var best_label: Label


func _ready() -> void:
    randomize()
    _build_ui()
    _reset_game()


# ---------- 纯逻辑（同时供 test_logic.gd 调用） ----------

static func new_secret() -> String:
    var digits := ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9"]
    for i in range(9, 0, -1):
        var j := randi() % (i + 1)
        var tmp: String = digits[i]
        digits[i] = digits[j]
        digits[j] = tmp
    return digits[0] + digits[1] + digits[2] + digits[3]


static func calc_feedback(secret_digits: String, guess: String) -> Vector2i:
    var a := 0
    var secret_rest := {}
    var guess_rest := {}
    for i in 4:
        if secret_digits[i] == guess[i]:
            a += 1
        else:
            var sc := secret_digits[i]
            var gc := guess[i]
            secret_rest[sc] = secret_rest.get(sc, 0) + 1
            guess_rest[gc] = guess_rest.get(gc, 0) + 1
    var b := 0
    for d in guess_rest:
        b += mini(guess_rest[d], secret_rest.get(d, 0))
    return Vector2i(a, b)


static func is_four_digits(s: String) -> bool:
    if s.length() != 4:
        return false
    for c in s:
        if c < "0" or c > "9":
            return false
    return true


static func has_unique_digits(s: String) -> bool:
    var seen := {}
    for c in s:
        if seen.has(c):
            return false
        seen[c] = true
    return true


static func all_secrets() -> Array:
    var out := []
    for n in 10000:
        var s := str(n).pad_zeros(4)
        if has_unique_digits(s):
            out.append(s)
    return out


static func format_ms(ms: int) -> String:
    var s := ms / 1000.0
    if s < 60.0:
        return "%.1fs" % s
    return "%dm%ds" % [int(s / 60.0), roundi(fmod(s, 60.0))]


static func load_best() -> Dictionary:
    var cfg := ConfigFile.new()
    if cfg.load(BEST_PATH) != OK:
        return {}
    var out := {}
    var t := int(cfg.get_value("best", "turns", 0))
    var ms := int(cfg.get_value("best", "ms", 0))
    if t > 0:
        out["turns"] = t
    if ms > 0:
        out["ms"] = ms
    return out


static func update_best(used_turns: int, used_ms: int) -> Dictionary:
    var best := load_best()
    var record := false
    if not best.has("turns") or used_turns < int(best["turns"]):
        best["turns"] = used_turns
        record = true
    if not best.has("ms") or used_ms < int(best["ms"]):
        best["ms"] = used_ms
        record = true
    if record:
        var cfg := ConfigFile.new()
        cfg.set_value("best", "turns", int(best.get("turns", 0)))
        cfg.set_value("best", "ms", int(best.get("ms", 0)))
        cfg.save(BEST_PATH)
    best["record"] = record
    return best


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
    input_font = FontVariation.new()
    input_font.base_font = mono_font
    input_font.spacing_glyph = 16


func _flat(bg: Color, radius: int, pad_h: int = 0, pad_v: int = 0, border_color: Color = Color.TRANSPARENT, border_width: int = 0) -> StyleBoxFlat:
    var sb := StyleBoxFlat.new()
    sb.bg_color = bg
    sb.set_corner_radius_all(radius)
    sb.content_margin_left = pad_h
    sb.content_margin_right = pad_h
    sb.content_margin_top = pad_v
    sb.content_margin_bottom = pad_v
    if border_width > 0:
        sb.set_border_width_all(border_width)
        sb.border_color = border_color
    return sb


func _style_primary_button(btn: Button) -> void:
    btn.add_theme_stylebox_override("normal", _flat(COL_GOLD, 10, 28, 18))
    btn.add_theme_stylebox_override("hover", _flat(Color("ffe14d"), 10, 28, 18))
    btn.add_theme_stylebox_override("pressed", _flat(Color("e0bd00"), 10, 28, 18))
    btn.add_theme_stylebox_override("disabled", _flat(Color(COL_GOLD, 0.35), 10, 28, 18))
    btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
    btn.add_theme_font_override("font", bold_font)
    btn.add_theme_font_size_override("font_size", 26)
    btn.add_theme_color_override("font_color", COL_DARK)
    btn.add_theme_color_override("font_hover_color", COL_DARK)
    btn.add_theme_color_override("font_pressed_color", COL_DARK)
    btn.add_theme_color_override("font_focus_color", COL_DARK)
    btn.add_theme_color_override("font_disabled_color", Color(COL_DARK, 0.55))


func _style_ghost_button(btn: Button) -> void:
    btn.add_theme_stylebox_override("normal", _flat(Color(0, 0, 0, 0), 10, 24, 16, Color(1, 1, 1, 0.25), 1))
    btn.add_theme_stylebox_override("hover", _flat(Color(1, 1, 1, 0.08), 10, 24, 16, Color(1, 1, 1, 0.25), 1))
    btn.add_theme_stylebox_override("pressed", _flat(Color(1, 1, 1, 0.14), 10, 24, 16, Color(1, 1, 1, 0.25), 1))
    btn.add_theme_stylebox_override("disabled", _flat(Color(0, 0, 0, 0), 10, 24, 16, Color(1, 1, 1, 0.1), 1))
    btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
    btn.add_theme_font_size_override("font_size", 22)
    btn.add_theme_color_override("font_color", Color("cfd6e6"))
    btn.add_theme_color_override("font_hover_color", Color("ffffff"))
    btn.add_theme_color_override("font_pressed_color", Color("ffffff"))
    btn.add_theme_color_override("font_focus_color", Color("cfd6e6"))
    btn.add_theme_color_override("font_disabled_color", COL_MUTED)


func _add_stat(parent: Control, title: String, value: String) -> Label:
    var box := PanelContainer.new()
    box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    box.add_theme_stylebox_override("panel", _flat(Color(1, 1, 1, 0.04), 10, 12, 10))
    var v := VBoxContainer.new()
    v.add_theme_constant_override("separation", 4)
    var tl := Label.new()
    tl.text = title
    tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    tl.add_theme_font_size_override("font_size", 16)
    tl.add_theme_color_override("font_color", COL_MUTED)
    var vl := Label.new()
    vl.text = value
    vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    vl.add_theme_font_size_override("font_size", 24)
    vl.add_theme_color_override("font_color", COL_TEXT)
    v.add_child(tl)
    v.add_child(vl)
    box.add_child(v)
    parent.add_child(box)
    return vl


func _build_ui() -> void:
    _make_fonts()
    var ui_theme := Theme.new()
    ui_theme.default_font = ui_font
    ui_theme.default_font_size = 16
    theme = ui_theme

    var grad := Gradient.new()
    grad.set_color(0, Color("1a1a2e"))
    grad.set_color(1, Color("16213e"))
    var grad_tex := GradientTexture2D.new()
    grad_tex.gradient = grad
    grad_tex.fill_from = Vector2(0, 0)
    grad_tex.fill_to = Vector2(1, 1)
    grad_tex.width = 64
    grad_tex.height = 64
    var bg := TextureRect.new()
    bg.texture = grad_tex
    bg.stretch_mode = TextureRect.STRETCH_SCALE
    add_child(bg)
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    var center := CenterContainer.new()
    add_child(center)
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    var card := PanelContainer.new()
    card.custom_minimum_size = Vector2(640, 0)
    card.add_theme_stylebox_override("panel", _flat(Color(1, 1, 1, 0.05), 16, 0, 0, Color(1, 1, 1, 0.1), 1))
    center.add_child(card)

    var margin := MarginContainer.new()
    margin.add_theme_constant_override("margin_left", 30)
    margin.add_theme_constant_override("margin_right", 30)
    margin.add_theme_constant_override("margin_top", 30)
    margin.add_theme_constant_override("margin_bottom", 28)
    card.add_child(margin)

    var vbox := VBoxContainer.new()
    vbox.add_theme_constant_override("separation", 14)
    margin.add_child(vbox)

    var title := Label.new()
    title.text = "猜数字"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_override("font", bold_font)
    title.add_theme_font_size_override("font_size", 48)
    title.add_theme_color_override("font_color", COL_TEXT)
    vbox.add_child(title)

    var subtitle := Label.new()
    subtitle.text = "谜底和猜的数字都是 4 位互不重复的数字（可含 0），10 次机会猜中它"
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    subtitle.add_theme_font_size_override("font_size", 17)
    subtitle.add_theme_color_override("font_color", COL_MUTED)
    vbox.add_child(subtitle)

    var stats := HBoxContainer.new()
    stats.add_theme_constant_override("separation", 12)
    vbox.add_child(stats)
    left_label = _add_stat(stats, "剩余机会", str(MAX_TURNS))
    timer_label = _add_stat(stats, "用时", "0.0s")
    best_label = _add_stat(stats, "最佳", "—")

    var input_row := HBoxContainer.new()
    input_row.add_theme_constant_override("separation", 10)
    vbox.add_child(input_row)

    input = LineEdit.new()
    input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    input.max_length = 4
    input.alignment = HORIZONTAL_ALIGNMENT_CENTER
    input.placeholder_text = "____"
    input.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
    input.keep_editing_on_text_submit = true
    input.add_theme_font_override("font", input_font)
    input.add_theme_font_size_override("font_size", 48)
    input.add_theme_color_override("font_color", COL_GOLD)
    input.add_theme_color_override("font_placeholder_color", Color(1, 1, 1, 0.2))
    input.add_theme_color_override("caret_color", COL_GOLD)
    input.add_theme_stylebox_override("normal", _flat(Color(0, 0, 0, 0.35), 10, 16, 14, Color(1, 1, 1, 0.15), 1))
    input.add_theme_stylebox_override("focus", _flat(Color(0, 0, 0, 0.35), 10, 16, 14, COL_GOLD, 1))
    input.add_theme_stylebox_override("read_only", _flat(Color(0, 0, 0, 0.2), 10, 16, 14, Color(1, 1, 1, 0.08), 1))
    input.text_submitted.connect(func(_text: String) -> void:
        _submit()
    )
    input.focus_exited.connect(func() -> void:
        _refocus_input.call_deferred()
    )
    input_row.add_child(input)

    submit_btn = Button.new()
    submit_btn.text = "猜"
    submit_btn.focus_mode = Control.FOCUS_NONE
    _style_primary_button(submit_btn)
    submit_btn.pressed.connect(_submit)
    input_row.add_child(submit_btn)

    msg_label = Label.new()
    msg_label.custom_minimum_size = Vector2(0, 52)
    msg_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    msg_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    msg_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    msg_label.add_theme_font_size_override("font_size", 19)
    msg_label.add_theme_color_override("font_color", COL_RED)
    vbox.add_child(msg_label)

    history_scroll = ScrollContainer.new()
    history_scroll.custom_minimum_size = Vector2(0, 320)
    history_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    history_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    vbox.add_child(history_scroll)

    history_box = VBoxContainer.new()
    history_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    history_box.add_theme_constant_override("separation", 12)
    history_scroll.add_child(history_box)

    var actions := HBoxContainer.new()
    actions.add_theme_constant_override("separation", 10)
    vbox.add_child(actions)

    auto_btn = Button.new()
    auto_btn.text = "自动猜一次"
    auto_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    auto_btn.focus_mode = Control.FOCUS_NONE
    _style_ghost_button(auto_btn)
    auto_btn.pressed.connect(_auto_guess)
    actions.add_child(auto_btn)

    var restart_btn := Button.new()
    restart_btn.text = "重新开始"
    restart_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    restart_btn.focus_mode = Control.FOCUS_NONE
    _style_ghost_button(restart_btn)
    restart_btn.pressed.connect(_reset_game)
    actions.add_child(restart_btn)


# ---------- 游戏流程 ----------

func _process(_delta: float) -> void:
    if not finished:
        timer_label.text = format_ms(Time.get_ticks_msec() - start_ms)


func _set_msg(text: String, win: bool) -> void:
    msg_label.text = text
    msg_label.add_theme_color_override("font_color", COL_GREEN if win else COL_RED)
    msg_label.add_theme_font_override("font", bold_font if win else ui_font)
    msg_label.add_theme_font_size_override("font_size", 22 if win else 19)


func _render_best(best: Dictionary) -> void:
    var parts := []
    if best.has("turns"):
        parts.append("%d 步" % int(best["turns"]))
    if best.has("ms"):
        parts.append(format_ms(int(best["ms"])))
    best_label.text = " · ".join(PackedStringArray(parts)) if not parts.is_empty() else "—"


func _reset_game() -> void:
    secret = new_secret()
    candidates = all_secrets()
    turns = 0
    finished = false
    start_ms = Time.get_ticks_msec()
    for child in history_box.get_children():
        history_box.remove_child(child)
        child.queue_free()
    left_label.text = str(MAX_TURNS)
    timer_label.text = "0.0s"
    _set_msg("", false)
    input.text = ""
    input.editable = true
    input.focus_mode = Control.FOCUS_ALL
    submit_btn.disabled = false
    auto_btn.disabled = false
    _render_best(load_best())
    input.grab_focus()


func _refocus_input() -> void:
    if not finished:
        input.grab_focus()


func _end_game() -> void:
    finished = true
    input.editable = false
    input.focus_mode = Control.FOCUS_NONE
    submit_btn.disabled = true
    auto_btn.disabled = true


func _add_history_row(guess: String, fb: Vector2i) -> void:
    var row := PanelContainer.new()
    row.add_theme_stylebox_override("panel", _flat(Color(1, 1, 1, 0.05), 10, 20, 16))
    var h := HBoxContainer.new()
    h.add_theme_constant_override("separation", 6)
    row.add_child(h)

    var num := Label.new()
    num.text = "%d. %s" % [turns, guess]
    num.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    num.add_theme_font_override("font", mono_font)
    num.add_theme_font_size_override("font_size", 34)
    num.add_theme_color_override("font_color", COL_TEXT)
    h.add_child(num)

    var a_lbl := Label.new()
    a_lbl.text = "%dA" % fb.x
    a_lbl.add_theme_font_override("font", bold_font)
    a_lbl.add_theme_font_size_override("font_size", 28)
    a_lbl.add_theme_color_override("font_color", COL_GOLD if fb.x > 0 else COL_DIM)
    h.add_child(a_lbl)

    var b_lbl := Label.new()
    b_lbl.text = "%dB" % fb.y
    b_lbl.add_theme_font_override("font", bold_font)
    b_lbl.add_theme_font_size_override("font_size", 28)
    b_lbl.add_theme_color_override("font_color", COL_CYAN if fb.y > 0 else COL_DIM)
    h.add_child(b_lbl)

    history_box.add_child(row)
    history_box.move_child(row, 0)
    history_scroll.scroll_vertical = 0


func _filter_candidates(guess: String, fb: Vector2i) -> void:
    var next := []
    for s in candidates:
        if calc_feedback(s, guess) == fb:
            next.append(s)
    candidates = next


func _submit() -> void:
    if finished:
        return
    var guess := input.text.strip_edges()
    if not is_four_digits(guess):
        _set_msg("请输入 4 位数字", false)
        return
    if not has_unique_digits(guess):
        _set_msg("4 位数字不能重复", false)
        return
    _set_msg("", false)
    turns += 1
    left_label.text = str(MAX_TURNS - turns)
    var fb := calc_feedback(secret, guess)
    _add_history_row(guess, fb)
    _filter_candidates(guess, fb)
    input.text = ""
    input.grab_focus()

    if fb.x == 4:
        var elapsed := Time.get_ticks_msec() - start_ms
        timer_label.text = format_ms(elapsed)
        var best := update_best(turns, elapsed)
        _render_best(best)
        _end_game()
        var text := "猜中了！答案就是 %s，用了 %d 次 / %s" % [secret, turns, format_ms(elapsed)]
        if best.get("record", false):
            text += "  🏆 新纪录"
        _set_msg(text, true)
    elif turns >= MAX_TURNS:
        var elapsed := Time.get_ticks_msec() - start_ms
        timer_label.text = format_ms(elapsed)
        _end_game()
        _set_msg("机会用完了，答案是 %s，再来一局吧" % secret, false)


func _auto_guess() -> void:
    if finished or candidates.is_empty():
        return
    input.text = candidates[randi() % candidates.size()]
    _submit()
