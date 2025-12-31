extends Node
class_name AudioManager
## Gerenciador de áudio básico

var music_player: AudioStreamPlayer
var sfx_player: AudioStreamPlayer

func _ready():
	music_player = AudioStreamPlayer.new()
	add_child(music_player)
	
	sfx_player = AudioStreamPlayer.new()
	add_child(sfx_player)
	
	# Configura volumes padrão
	music_player.volume_db = -10.0
	sfx_player.volume_db = -5.0

func play_sound(sound_path: String, is_music: bool = false):
	"""Reproduz um som (cria stream simples se não existir)"""
	# Por enquanto, apenas estrutura básica
	# Em produção, carregaria AudioStream de arquivos
	pass

func play_ui_click():
	"""Som de clique na UI"""
	# Placeholder - em produção usaria AudioStreamPlayer com sample
	pass

func play_collect_sound():
	"""Som de coleta de recursos"""
	pass

func play_upgrade_sound():
	"""Som de upgrade"""
	pass

func set_music_volume(volume: float):
	"""Define volume da música (0-1)"""
	music_player.volume_db = linear_to_db(volume)

func set_sfx_volume(volume: float):
	"""Define volume dos efeitos (0-1)"""
	sfx_player.volume_db = linear_to_db(volume)


