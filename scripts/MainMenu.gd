extends Control
## Menu principal do jogo

@onready var start_button = $VBoxContainer/StartButton
@onready var quit_button = $VBoxContainer/QuitButton
@onready var stars = $Background/Stars

func _ready():
	# Cria estrelas de fundo animadas
	_create_stars()

func _create_stars():
	"""Cria estrelas animadas no fundo"""
	for i in range(100):
		var star = ColorRect.new()
		star.size = Vector2(2, 2)
		star.color = Color.WHITE
		star.position = Vector2(
			randf() * get_viewport_rect().size.x,
			randf() * get_viewport_rect().size.y
		)
		stars.add_child(star)
		
		# Adiciona animação de brilho
		var tween = create_tween()
		tween.set_loops()
		tween.tween_property(star, "modulate:a", 0.3, randf_range(0.5, 2.0))
		tween.tween_property(star, "modulate:a", 1.0, randf_range(0.5, 2.0))

func _on_start_button_pressed():
	"""Inicia o jogo"""
	get_tree().change_scene_to_file("res://scenes/SpaceScene.tscn")

func _on_quit_button_pressed():
	"""Sai do jogo"""
	get_tree().quit()


