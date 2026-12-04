class_name Card
extends Area2D
## Carta individual del memorama.
## Se dibuja por codigo con _draw() para no depender de imagenes externas.
## Cuando el jugador hace clic sobre ella emite la senal "card_clicked".

signal card_clicked(card: Card)

const SIZE := Vector2(90, 120)
const FLIP_TIME := 0.12

## Nombre y color de cada simbolo. El indice del arreglo es el card_id.
const SYMBOLS := [
	{"name": "Hoguera", "color": Color(1.0, 0.55, 0.15)},
	{"name": "Espada", "color": Color(0.75, 0.78, 0.82)},
	{"name": "Escudo", "color": Color(0.45, 0.32, 0.20)},
	{"name": "Frasco", "color": Color(0.95, 0.60, 0.20)},
	{"name": "Calavera", "color": Color(0.90, 0.88, 0.80)},
	{"name": "Anillo", "color": Color(0.85, 0.70, 0.30)},
	{"name": "Sol", "color": Color(1.0, 0.85, 0.30)},
	{"name": "Luna", "color": Color(0.65, 0.75, 0.95)},
]

const COLOR_BACK := Color(0.13, 0.11, 0.12)
const COLOR_FACE := Color(0.20, 0.18, 0.16)
const COLOR_BORDER := Color(0.45, 0.38, 0.28)
const COLOR_MATCHED := Color(0.95, 0.78, 0.35)
const COLOR_TEXT := Color(0.85, 0.80, 0.70)

var card_id := 0          ## Que simbolo tiene la carta (indice de SYMBOLS).
var is_face_up := false   ## Estado logico: la carta esta (o se esta volteando) boca arriba.
var is_matched := false   ## Ya se encontro su pareja.
var _showing_face := false  ## Lo que se dibuja en pantalla (cambia a mitad de la animacion).


## Conectada en card.tscn a la senal input_event del propio Area2D.
func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if not is_face_up and not is_matched:
			card_clicked.emit(self)


## Voltea la carta con una animacion: se "aplasta" en X, cambia de lado y vuelve.
func flip(face_up: bool) -> void:
	if face_up == is_face_up:
		return
	is_face_up = face_up
	var tween := create_tween()
	tween.tween_property(self, "scale:x", 0.0, FLIP_TIME)
	tween.tween_callback(_swap_side)
	tween.tween_property(self, "scale:x", 1.0, FLIP_TIME)


func _swap_side() -> void:
	_showing_face = is_face_up
	queue_redraw()


## Marca la carta como encontrada y hace un pequeno destello dorado.
func set_matched() -> void:
	is_matched = true
	queue_redraw()
	var tween := create_tween()
	tween.tween_interval(FLIP_TIME * 2)
	tween.tween_property(self, "modulate", Color(1.5, 1.3, 0.9), 0.15)
	tween.tween_property(self, "modulate", Color.WHITE, 0.35)


# ---------------------------------------------------------------- Dibujo

func _draw() -> void:
	var rect := Rect2(-SIZE / 2, SIZE)
	if _showing_face:
		_draw_face(rect)
	else:
		_draw_back(rect)


func _draw_back(rect: Rect2) -> void:
	draw_rect(rect, COLOR_BACK)
	draw_rect(rect, COLOR_BORDER, false, 3.0)
	draw_rect(rect.grow(-7), COLOR_BORDER.darkened(0.4), false, 1.0)
	# Emblema sencillo: un rombo con una brasa en el centro.
	var emblem := PackedVector2Array([
		Vector2(0, -22), Vector2(15, 0), Vector2(0, 22), Vector2(-15, 0), Vector2(0, -22)])
	draw_polyline(emblem, COLOR_BORDER, 2.0, true)
	draw_circle(Vector2.ZERO, 4.0, Color(0.9, 0.45, 0.1))


func _draw_face(rect: Rect2) -> void:
	draw_rect(rect, COLOR_FACE)
	if is_matched:
		draw_rect(rect, COLOR_MATCHED, false, 4.0)
	else:
		draw_rect(rect, COLOR_BORDER, false, 3.0)

	var data: Dictionary = SYMBOLS[card_id]
	var center := Vector2(0, -12)
	match card_id:
		0: _icon_bonfire(center, data.color)
		1: _icon_sword(center, data.color)
		2: _icon_shield(center, data.color)
		3: _icon_flask(center, data.color)
		4: _icon_skull(center, data.color)
		5: _icon_ring(center, data.color)
		6: _icon_sun(center, data.color)
		7: _icon_moon(center, data.color)

	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(-SIZE.x / 2, SIZE.y / 2 - 12), data.name,
			HORIZONTAL_ALIGNMENT_CENTER, SIZE.x, 14, COLOR_TEXT)


# ---------------------------------------------------------------- Iconos

func _pts(c: Vector2, points: Array) -> PackedVector2Array:
	var result := PackedVector2Array()
	for p in points:
		result.append(c + p)
	return result


func _icon_bonfire(c: Vector2, col: Color) -> void:
	var wood := Color(0.40, 0.25, 0.12)
	draw_line(c + Vector2(-22, 24), c + Vector2(22, 12), wood, 6.0)
	draw_line(c + Vector2(22, 24), c + Vector2(-22, 12), wood, 6.0)
	# Espada clavada en la hoguera
	var steel := Color(0.65, 0.65, 0.70)
	draw_line(c + Vector2(0, -32), c + Vector2(0, 14), steel, 3.0)
	draw_line(c + Vector2(-7, -24), c + Vector2(7, -24), steel, 3.0)
	# Llama
	draw_colored_polygon(_pts(c, [Vector2(-16, 16), Vector2(-12, -4), Vector2(-4, 4),
			Vector2(0, -18), Vector2(6, 2), Vector2(12, -6), Vector2(16, 16)]), col)
	draw_colored_polygon(_pts(c, [Vector2(-8, 16), Vector2(0, -4), Vector2(8, 16)]),
			Color(1.0, 0.9, 0.45))


func _icon_sword(c: Vector2, col: Color) -> void:
	draw_colored_polygon(_pts(c, [Vector2(0, -34), Vector2(5, -27), Vector2(5, 10),
			Vector2(-5, 10), Vector2(-5, -27)]), col)
	draw_rect(Rect2(c + Vector2(-16, 10), Vector2(32, 5)), Color(0.55, 0.45, 0.25))
	draw_line(c + Vector2(0, 15), c + Vector2(0, 27), Color(0.35, 0.22, 0.12), 5.0)
	draw_circle(c + Vector2(0, 30), 4.0, Color(0.85, 0.70, 0.30))


func _icon_shield(c: Vector2, col: Color) -> void:
	var shape := _pts(c, [Vector2(-20, -24), Vector2(20, -24), Vector2(20, 0),
			Vector2(0, 26), Vector2(-20, 0)])
	draw_colored_polygon(shape, col)
	shape.append(shape[0])
	draw_polyline(shape, Color(0.70, 0.70, 0.72), 3.0, true)
	var cross := Color(0.85, 0.78, 0.55)
	draw_line(c + Vector2(0, -20), c + Vector2(0, 18), cross, 4.0)
	draw_line(c + Vector2(-16, -6), c + Vector2(16, -6), cross, 4.0)


func _icon_flask(c: Vector2, col: Color) -> void:
	var glass := Color(0.55, 0.60, 0.60)
	draw_rect(Rect2(c + Vector2(-5, -20), Vector2(10, 14)), glass)
	draw_rect(Rect2(c + Vector2(-6, -27), Vector2(12, 7)), Color(0.45, 0.30, 0.15))
	draw_circle(c + Vector2(0, 8), 18.0, glass)
	draw_circle(c + Vector2(0, 8), 15.0, col)
	draw_circle(c + Vector2(-6, 2), 3.0, Color(1, 1, 1, 0.6))


func _icon_skull(c: Vector2, col: Color) -> void:
	draw_circle(c + Vector2(0, -4), 18.0, col)
	draw_rect(Rect2(c + Vector2(-10, 8), Vector2(20, 13)), col)
	var dark := COLOR_FACE
	draw_circle(c + Vector2(-7, -4), 5.0, dark)
	draw_circle(c + Vector2(7, -4), 5.0, dark)
	draw_colored_polygon(_pts(c, [Vector2(0, 3), Vector2(3, 9), Vector2(-3, 9)]), dark)
	for x in [-5, 0, 5]:
		draw_line(c + Vector2(x, 14), c + Vector2(x, 21), dark, 1.5)


func _icon_ring(c: Vector2, col: Color) -> void:
	draw_arc(c + Vector2(0, 6), 16.0, 0.0, TAU, 40, col, 5.0, true)
	draw_circle(c + Vector2(0, -12), 6.0, Color(0.80, 0.15, 0.15))
	draw_circle(c + Vector2(-2, -14), 1.5, Color(1, 1, 1, 0.7))


func _icon_sun(c: Vector2, col: Color) -> void:
	for i in 12:
		var dir := Vector2.from_angle(TAU * i / 12.0)
		draw_line(c + dir * 19.0, c + dir * 29.0, col, 3.0)
	draw_circle(c, 15.0, col)


func _icon_moon(c: Vector2, col: Color) -> void:
	draw_circle(c, 21.0, col)
	draw_circle(c + Vector2(9, -6), 18.0, COLOR_FACE)
