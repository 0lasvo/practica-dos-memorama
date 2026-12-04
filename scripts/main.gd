extends Node2D
## Escena principal del memorama.
## Crea el tablero instanciando la escena Card, escucha sus senales
## y controla las reglas: parejas, intentos, victoria y derrota.

const CardScene := preload("res://scenes/card.tscn")

const COLUMNS := 4
const PAIRS := 8                      ## 8 parejas = 16 cartas (tablero 4x4)
const SPACING := Vector2(104, 134)    ## Distancia entre centros de cartas
const MAX_FAILS := 12                 ## Errores permitidos antes de "HAS MUERTO"

const COLOR_VICTORY := Color(0.95, 0.80, 0.40)
const COLOR_DEATH := Color(0.70, 0.08, 0.08)

@onready var board: Node2D = $Board
@onready var flip_back_timer: Timer = $FlipBackTimer
@onready var attempts_label: Label = $HUD/AttemptsLabel
@onready var pairs_label: Label = $HUD/PairsLabel
@onready var fails_label: Label = $HUD/FailsLabel
@onready var message_label: Label = $HUD/MessageLabel

var first_card: Card = null
var second_card: Card = null
var attempts := 0
var pairs_found := 0
var fails := 0
var game_over := false


func _ready() -> void:
	start_game()


## Limpia el tablero y reparte las cartas mezcladas.
func start_game() -> void:
	for child in board.get_children():
		board.remove_child(child)
		child.queue_free()

	first_card = null
	second_card = null
	attempts = 0
	pairs_found = 0
	fails = 0
	game_over = false
	flip_back_timer.stop()
	message_label.hide()

	# Dos cartas de cada simbolo, en orden aleatorio.
	var ids: Array[int] = []
	for i in PAIRS:
		ids.append(i)
		ids.append(i)
	ids.shuffle()

	var rows := ceili(ids.size() / float(COLUMNS))
	var origin := -Vector2((COLUMNS - 1) * SPACING.x, (rows - 1) * SPACING.y) / 2.0
	for i in ids.size():
		var card: Card = CardScene.instantiate()
		card.name = "Card%02d" % i
		card.card_id = ids[i]
		card.position = origin + Vector2(i % COLUMNS, floori(i / float(COLUMNS))) * SPACING
		# Senal personalizada de la carta -> metodo de la escena principal.
		card.card_clicked.connect(_on_card_clicked)
		board.add_child(card)

	_update_hud()


func _on_card_clicked(card: Card) -> void:
	# Ignorar clics si el juego termino o si hay dos cartas esperando voltearse.
	if game_over or second_card != null:
		return

	card.flip(true)

	if first_card == null:
		first_card = card
		return

	second_card = card
	attempts += 1

	if first_card.card_id == second_card.card_id:
		first_card.set_matched()
		second_card.set_matched()
		pairs_found += 1
		first_card = null
		second_card = null
		if pairs_found == PAIRS:
			_end_game("VICTORIA CONSEGUIDA", COLOR_VICTORY)
	else:
		fails += 1
		flip_back_timer.start()   # Al terminar se llama a _on_flip_back_timer_timeout

	_update_hud()


## Conectada en main.tscn a la senal timeout del Timer.
func _on_flip_back_timer_timeout() -> void:
	first_card.flip(false)
	second_card.flip(false)
	first_card = null
	second_card = null

	if fails >= MAX_FAILS:
		# Se revelan todas las cartas al morir.
		for card: Card in board.get_children():
			card.flip(true)
		_end_game("HAS MUERTO", COLOR_DEATH)


## Conectada en main.tscn a la senal pressed del boton.
func _on_restart_button_pressed() -> void:
	start_game()


func _end_game(text: String, color: Color) -> void:
	game_over = true
	message_label.text = text
	message_label.add_theme_color_override("font_color", color)
	message_label.modulate.a = 0.0
	message_label.show()
	create_tween().tween_property(message_label, "modulate:a", 1.0, 1.2)


func _update_hud() -> void:
	attempts_label.text = "Intentos: %d" % attempts
	pairs_label.text = "Parejas: %d / %d" % [pairs_found, PAIRS]
	fails_label.text = "Vidas: %d" % (MAX_FAILS - fails)
