extends SceneTree

const Julia = preload("res://main.gd")

var failed := 0


func check(cond: bool, name: String) -> void:
    if not cond:
        failed += 1
        printerr("FAIL: " + name)


func near(a: float, b: float, eps: float = 1e-5) -> bool:
    return absf(a - b) <= eps


func _initialize() -> void:
    check(Julia.PRESETS.size() == 7, "7 presets")
    check(Julia.CUSTOM_PRESET_INDEX == Julia.PRESETS.size(), "custom preset index")
    check(Julia.DEFAULT_C == Vector2(-0.8, 0.156), "default c")
    check(Julia.preset_index_for(Julia.DEFAULT_C) == 0, "default c is preset 0")
    check(Julia.preset_index_for(Vector2(0.355, 0.355)) == 6, "last preset lookup")
    check(Julia.preset_index_for(Vector2(0.123, 0.456)) == -1, "custom c lookup")

    check(near(Julia.round3(0.1564), 0.156), "round3 down")
    check(near(Julia.round3(-0.7269), -0.727), "round3 up")
    check(Julia.clamp_zoom(1000.0) == Julia.MAX_ZOOM, "zoom max clamp")
    check(Julia.clamp_zoom(0.01) == Julia.MIN_ZOOM, "zoom min clamp")
    check(Julia.clamp_zoom(2.5) == 2.5, "zoom unchanged")

    var size := Vector2(960, 640)
    check(Julia.c_from_canvas(Vector2.ZERO, size) == Vector2(-2, 2), "c top-left")
    check(Julia.c_from_canvas(size, size) == Vector2(2, -2), "c bottom-right")
    check(Julia.c_from_canvas(size * 0.5, size) == Vector2.ZERO, "c center")
    check(Julia.c_from_canvas(Vector2(240, 160), size) == Vector2(-1, 1), "c quarter")
    check(Julia.c_from_canvas(Vector2(2000, -100), size) == Vector2(2, 2), "c clamped")

    var pos := Vector2(700, 200)
    var factor := 1.2
    var res: Dictionary = Julia.zoom_at(Vector2.ZERO, 1.0, pos, size, factor)
    check(near(float(res["zoom"]), 1.2), "zoom factor applied")
    var half := size * 0.5
    var scale_before := size.y * 1.0 / Julia.BASE_SPAN
    var scale_after := size.y * 1.2 / Julia.BASE_SPAN
    var point_before := (pos - half) / scale_before
    var c: Vector2 = res["center"]
    var point_after := c + (pos - half) / scale_after
    check((point_before - point_after).length() < 1e-4, "zoom keeps cursor point")
    check(not c.is_zero_approx(), "off-center zoom shifts center")

    var res_max: Dictionary = Julia.zoom_at(Vector2.ZERO, 300.0, pos, size, 1.2)
    check(near(float(res_max["zoom"]), 300.0), "zoom_in clamped at max")
    var res_min: Dictionary = Julia.zoom_at(Vector2.ZERO, 0.4, pos, size, 0.5)
    check(near(float(res_min["zoom"]), 0.4), "zoom_out clamped at min")

    var panned: Vector2 = Julia.pan_center(Vector2(0.1, -0.2), Vector2(80, 40), 2.0, 640.0)
    check(near(panned.x, -0.1) and near(panned.y, -0.3), "pan center formula")
    var zero_pan: Vector2 = Julia.pan_center(Vector2(0.5, 0.25), Vector2.ZERO, 1.0, 640.0)
    check(zero_pan == Vector2(0.5, 0.25), "zero pan delta")

    check(Julia.iter_for_zoom(1.0) == 128, "iter at zoom 1")
    check(Julia.iter_for_zoom(300.0) > Julia.iter_for_zoom(1.0), "iter increases with zoom")
    check(Julia.iter_for_zoom(1000000.0) == Julia.MAX_ITER, "iter capped")
    check(near(Julia.aspect_for_size(size), 1.5), "aspect ratio")
    check(Julia.aspect_for_size(Vector2.ZERO) == 0.0, "zero size aspect safe")

    if failed > 0:
        printerr("%d checks failed" % failed)
        quit(1)
    else:
        print("all ok")
        quit(0)
