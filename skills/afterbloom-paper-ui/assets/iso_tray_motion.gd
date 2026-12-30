extends RefCounted

## Transition clock follows UI time even with a paused city.
## Reverse from the displayed pose when a second click interrupts the first.
var amount := 0.0
var _tween: Tween

func stop() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = null
	amount = 0.0

func play(host: Node, opening: bool, apply: Callable) -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	var end := 1.0 if opening else 0.0
	var distance := absf(end - amount)
	if distance <= 0.0001:
		_set_amount(end, apply)
		return
	_tween = host.create_tween()
	_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_tween.set_trans(Tween.TRANS_CUBIC if opening else Tween.TRANS_QUAD)
	_tween.set_ease(Tween.EASE_OUT if opening else Tween.EASE_IN_OUT)
	var duration := (0.23 if opening else 0.15) * sqrt(distance)
	_tween.tween_method(_set_amount.bind(apply), amount, end, duration)
	apply.call(amount)

func _set_amount(value: float, apply: Callable) -> void:
	amount = clampf(value, 0.0, 1.0)
	apply.call(amount)
