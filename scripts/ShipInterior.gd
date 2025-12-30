extends RefCounted
class_name ShipInterior
## Define a estrutura do interior da nave

enum ShipRoom {
	BRIDGE,      # Cabina/Ponte
	ENGINE,      # Motor
	MEDICAL,     # Ala Médica
	MESS_HALL,   # Refeitório
	QUARTERS,    # Quartos
	LAB,         # Laboratório
	CARGO        # Carga
}

static func get_room_name(room) -> String:
	match room:
		ShipRoom.BRIDGE:
			return "Bridge"
		ShipRoom.ENGINE:
			return "Engine Room"
		ShipRoom.MEDICAL:
			return "Medical Bay"
		ShipRoom.MESS_HALL:
			return "Mess Hall"
		ShipRoom.QUARTERS:
			return "Quarters"
		ShipRoom.LAB:
			return "Laboratory"
		ShipRoom.CARGO:
			return "Cargo Bay"
		_:
			return "Unknown"

static func get_room_color(room) -> Color:
	match room:
		ShipRoom.BRIDGE:
			return Color(0.3, 0.5, 0.8)  # Azul
		ShipRoom.ENGINE:
			return Color(0.8, 0.4, 0.2)  # Laranja
		ShipRoom.MEDICAL:
			return Color(0.8, 0.2, 0.2)  # Vermelho
		ShipRoom.MESS_HALL:
			return Color(0.6, 0.8, 0.4)  # Verde claro
		ShipRoom.QUARTERS:
			return Color(0.5, 0.5, 0.7)  # Cinza azulado
		ShipRoom.LAB:
			return Color(0.7, 0.3, 0.8)  # Roxo
		ShipRoom.CARGO:
			return Color(0.6, 0.6, 0.6)  # Cinza
		_:
			return Color.WHITE

static func get_room_position(room, viewport_size: Vector2) -> Vector2:
	"""Retorna a posição central de cada sala no layout da nave"""
	var center_x = viewport_size.x / 2.0
	var center_y = viewport_size.y / 2.0
	
	match room:
		ShipRoom.BRIDGE:
			return Vector2(center_x, center_y - 200)  # Topo
		ShipRoom.ENGINE:
			return Vector2(center_x, center_y + 200)  # Fundo
		ShipRoom.MEDICAL:
			return Vector2(center_x - 250, center_y)  # Esquerda
		ShipRoom.MESS_HALL:
			return Vector2(center_x + 250, center_y)  # Direita
		ShipRoom.QUARTERS:
			return Vector2(center_x - 150, center_y - 100)  # Esquerda superior
		ShipRoom.LAB:
			return Vector2(center_x + 150, center_y - 100)  # Direita superior
		ShipRoom.CARGO:
			return Vector2(center_x, center_y + 50)  # Centro inferior
		_:
			return Vector2(center_x, center_y)
