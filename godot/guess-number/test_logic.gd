extends SceneTree

const Game = preload("res://main.gd")

var failed := 0


func check(cond: bool, name: String) -> void:
    if not cond:
        failed += 1
        printerr("FAIL: " + name)


func fb(s: String, g: String) -> String:
    var r: Vector2i = Game.calc_feedback(s, g)
    return "%dA%dB" % [r.x, r.y]


func _initialize() -> void:
    check(fb("0271", "1234") == "1A1B", "classic 1A1B")
    check(fb("0271", "0271") == "4A0B", "exact match")
    check(fb("0271", "1027") == "0A4B", "all misplaced")
    check(fb("0271", "5555") == "0A0B", "no match")
    check(fb("0123", "0491") == "1A1B", "partial")
    check(Game.is_four_digits("0123"), "four digits")
    check(not Game.is_four_digits("123"), "too short")
    check(not Game.is_four_digits("12345"), "too long")
    check(not Game.is_four_digits("12a4"), "non digit")
    check(Game.has_unique_digits("0271"), "unique")
    check(not Game.has_unique_digits("1123"), "duplicate")
    check(Game.format_ms(12345) == "12.3s", "format seconds")
    check(Game.format_ms(65000) == "1m5s", "format minutes")

    var all: Array = Game.all_secrets()
    check(all.size() == 5040, "5040 candidates")

    for i in 5000:
        var s: String = Game.new_secret()
        if not Game.is_four_digits(s) or not Game.has_unique_digits(s):
            check(false, "new_secret invalid: " + s)
            break
        if fb(s, s) != "4A0B":
            check(false, "self feedback failed: " + s)
            break

    # 自动猜策略：按反馈过滤候选，保证候选始终含真答案，且 10 步内命中
    for i in 300:
        var secret: String = Game.new_secret()
        var cands: Array = all.duplicate()
        var steps := 0
        while true:
            steps += 1
            var g: String = cands[randi() % cands.size()]
            var r := Game.calc_feedback(secret, g)
            if r.x == 4:
                break
            var next := []
            for c in cands:
                if Game.calc_feedback(c, g) == r:
                    next.append(c)
            cands = next
            if not cands.has(secret) or steps > 10:
                check(false, "auto guess lost secret at step %d" % steps)
                break

    if failed > 0:
        printerr("%d checks failed" % failed)
        quit(1)
    else:
        print("all ok")
        quit(0)
