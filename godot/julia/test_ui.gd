extends SceneTree

const Julia = preload("res://main.gd")

var failed := 0


func check(cond: bool, name: String) -> void:
    if not cond:
        failed += 1
        printerr("FAIL: " + name)


func near(a: float, b: float, eps: float = 1e-4) -> bool:
    return absf(a - b) <= eps


func _initialize() -> void:
    call_deferred("_run")


func _push_button(pos: Vector2, button: int, pressed: bool) -> void:
    var ev := InputEventMouseButton.new()
    ev.button_index = button
    ev.pressed = pressed
    ev.position = pos
    root.push_input(ev, true)


func _push_motion(pos: Vector2, mask: int = 0) -> void:
    var ev := InputEventMouseMotion.new()
    ev.position = pos
    ev.button_mask = mask
    root.push_input(ev, true)


func _click(pos: Vector2) -> void:
    _push_button(pos, MOUSE_BUTTON_LEFT, true)
    _push_button(pos, MOUSE_BUTTON_LEFT, false)


func _click_control(ctrl: Control) -> void:
    _click(ctrl.get_global_rect().get_center())


func _run() -> void:
    var scene: Control = load("res://main.tscn").instantiate()
    root.add_child(scene)
    await process_frame
    await process_frame
    await process_frame

    var layout: Control = scene.get_node("Layout")
    var sidebar: Control = scene.get_node("Layout/Sidebar")
    var bg: Control = scene.bg
    var mat := bg.material as ShaderMaterial

    # 布局
    check(near(sidebar.size.x, 320.0), "sidebar width 320")
    check(near(sidebar.size.y, layout.size.y), "sidebar full height")
    check(bg.global_position.x >= sidebar.size.x - 0.5, "canvas right of sidebar")
    check(near(bg.global_position.x + bg.size.x, layout.global_position.x + layout.size.x), "canvas fills remaining width")
    check(near(bg.size.y, layout.size.y), "canvas full height")
    check(sidebar.is_ancestor_of(scene.stats_label), "stats in sidebar")
    check(near(float(mat.get_shader_parameter("u_aspect")), bg.size.x / bg.size.y), "shader aspect synced")

    # 初始状态
    check(scene._c == Julia.DEFAULT_C, "default c")
    check(scene._drag_mode == "c", "default drag mode")
    check(scene.preset_btn.selected == 0, "default preset")
    check(scene.stats_label.text.contains("Zoom: 1.00x"), "stats initial zoom")

    # 可聚焦性
    check(scene.mode_c_btn.focus_mode != Control.FOCUS_NONE, "mode button focusable")
    check(scene.preset_btn.focus_mode != Control.FOCUS_NONE, "preset focusable")
    check(scene.re_slider.focus_mode != Control.FOCUS_NONE, "slider focusable")
    check(scene.zoom_in_btn.focus_mode != Control.FOCUS_NONE, "zoom button focusable")
    check(bg.focus_mode == Control.FOCUS_CLICK, "canvas click focus")

    var bg_origin: Vector2 = bg.get_global_rect().position
    var bg_size: Vector2 = bg.size

    # 真实 GUI 点击模式按钮
    _click_control(scene.mode_pan_btn)
    await process_frame
    check(scene._drag_mode == "pan", "click pan mode button")
    check(scene.mode_pan_btn.button_pressed and not scene.mode_c_btn.button_pressed, "pan toggle state")
    check(scene.drag_hint_label.text.contains("移动视图"), "pan hint")
    _click_control(scene.mode_c_btn)
    await process_frame
    check(scene._drag_mode == "c", "click c mode button")
    check(scene.drag_hint_label.text.contains("参数 c"), "c hint")

    # 点击画布：坐标必须是画布局部坐标（不能重复减去侧栏偏移）
    var local1 := bg_size * Vector2(0.45, 0.3)
    _push_button(bg_origin + local1, MOUSE_BUTTON_LEFT, true)
    await process_frame
    check(scene._dragging, "press starts drag")
    var expected_c1: Vector2 = Julia.c_from_canvas(local1, bg_size)
    check(scene._c == expected_c1, "click c uses local coords: got %s expected %s" % [scene._c, expected_c1])
    check(scene._center == Vector2.ZERO, "click c does not pan")

    var local2 := bg_size * Vector2(0.65, 0.55)
    _push_motion(bg_origin + local2, MOUSE_BUTTON_MASK_LEFT)
    await process_frame
    var expected_c2: Vector2 = Julia.c_from_canvas(local2, bg_size)
    check(scene._c == expected_c2, "drag motion updates c from local coords")
    _push_button(bg_origin + local2, MOUSE_BUTTON_LEFT, false)
    await process_frame
    check(not scene._dragging, "release ends drag")

    # 拖动结束后侧栏按钮仍能点击（松开事件不能被吞掉导致 GUI mouse_focus 卡在画布）
    _click_control(scene.zoom_in_btn)
    await process_frame
    check(near(scene._zoom, 1.5), "button clickable after drag")
    _click_control(scene.reset_view_btn)
    await process_frame
    check(scene._zoom == 1.0 and scene._center == Vector2.ZERO, "reset view after drag")

    # 丢失松开事件：无左键的 mouse motion 自动结束拖动
    var local3 := bg_size * Vector2(0.3, 0.4)
    _push_button(bg_origin + local3, MOUSE_BUTTON_LEFT, true)
    await process_frame
    check(scene._dragging, "press before lost-release test")
    var c_at_press: Vector2 = scene._c
    _push_motion(bg_origin + bg_size * Vector2(0.7, 0.6), 0)
    await process_frame
    check(not scene._dragging, "motion without left button ends drag")
    check(scene._c == c_at_press, "motion without left button leaves c unchanged")

    # 窗口失焦结束拖动
    _push_button(bg_origin + local3, MOUSE_BUTTON_LEFT, true)
    await process_frame
    check(scene._dragging, "press before focus-out test")
    scene.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
    check(not scene._dragging, "focus out ends drag")
    _push_button(bg_origin + local3, MOUSE_BUTTON_LEFT, false)
    await process_frame

    # 滚轮缩放锚点
    scene._reset_view()
    scene._apply_c(Julia.DEFAULT_C)
    await process_frame
    var wheel_local := bg_size * Vector2(0.7, 0.3)
    var scale_before: float = bg_size.y * scene._zoom / Julia.BASE_SPAN
    var point_before: Vector2 = scene._center + (wheel_local - bg_size * 0.5) / scale_before
    _push_button(bg_origin + wheel_local, MOUSE_BUTTON_WHEEL_UP, true)
    _push_button(bg_origin + wheel_local, MOUSE_BUTTON_WHEEL_UP, false)
    await process_frame
    check(near(scene._zoom, 1.2), "wheel zoom factor")
    var scale_after: float = bg_size.y * scene._zoom / Julia.BASE_SPAN
    var point_after: Vector2 = scene._center + (wheel_local - bg_size * 0.5) / scale_after
    check((point_before - point_after).length() < 1e-4, "wheel zoom keeps cursor point")

    # 平移模式拖动
    _click_control(scene.mode_pan_btn)
    await process_frame
    scene._reset_view()
    check(scene._drag_mode == "pan", "pan mode for drag test")
    var c_before: Vector2 = scene._c
    var pan_local1 := bg_size * Vector2(0.4, 0.5)
    var pan_local2 := pan_local1 + Vector2(80, 40)
    _push_button(bg_origin + pan_local1, MOUSE_BUTTON_LEFT, true)
    await process_frame
    check(scene._dragging, "pan press starts drag")
    check(scene._center == Vector2.ZERO, "pan press does not jump")
    _push_motion(bg_origin + pan_local2, MOUSE_BUTTON_MASK_LEFT)
    await process_frame
    var expected_center: Vector2 = Julia.pan_center(Vector2.ZERO, Vector2(80, 40), scene._zoom, bg_size.y)
    check((scene._center - expected_center).length() < 1e-4, "pan drag center exact: got %s expected %s" % [scene._center, expected_center])
    check(scene._c == c_before, "pan drag keeps c")
    _push_button(bg_origin + pan_local2, MOUSE_BUTTON_LEFT, false)
    await process_frame
    check(not scene._dragging, "pan release ends drag")

    # 缩放按钮与重置视图
    _click_control(scene.zoom_in_btn)
    await process_frame
    check(near(scene._zoom, 1.5), "zoom in button click")
    _click_control(scene.zoom_out_btn)
    await process_frame
    check(near(scene._zoom, 1.0), "zoom out button click")
    _click_control(scene.reset_view_btn)
    await process_frame
    check(scene._zoom == 1.0 and scene._center == Vector2.ZERO, "reset view button click")

    # 滑条、预设、随机与快捷键
    scene.re_slider.value = 0.285
    scene.im_slider.value = 0.01
    check(scene._c == Vector2(0.285, 0.01), "slider updates c")
    check(scene.preset_btn.selected == 2, "slider syncs preset")
    scene.preset_btn.select(1)
    scene.preset_btn.item_selected.emit(1)
    check(scene._c == Vector2(-0.4, 0.6), "preset select updates c")
    scene.random_btn.pressed.emit()
    var rc: Vector2 = scene._c
    check(rc.x >= -1.6 and rc.x <= 1.6 and rc.y >= -1.2 and rc.y <= 1.2, "random c in range")
    scene._apply_c(Vector2(0.123, 0.456))
    check(scene.preset_btn.selected == Julia.CUSTOM_PRESET_INDEX, "custom preset selected")
    check(scene.preset_btn.get_item_text(scene.preset_btn.selected) == "自定义", "custom preset text")

    var key_r := InputEventKey.new()
    key_r.keycode = KEY_R
    key_r.pressed = true
    scene._unhandled_key_input(key_r)
    check(scene._c == Julia.DEFAULT_C, "R resets c")
    check(scene.preset_btn.selected == 0, "R syncs preset")
    scene._zoom = 2.0
    scene._center = Vector2(0.3, 0.2)
    scene._update_shader()
    scene._update_stats()
    var key_space := InputEventKey.new()
    key_space.keycode = KEY_SPACE
    key_space.pressed = true
    scene._unhandled_key_input(key_space)
    check(scene._zoom == 1.0 and scene._center == Vector2.ZERO, "Space resets view")

    if failed > 0:
        printerr("%d UI checks failed" % failed)
        quit(1)
    else:
        print("ui all ok")
        quit(0)
