extends RefCounted
class_name IconGenerator
## Gera ícones simples usando recursos nativos do Godot

static func create_fuel_icon() -> Texture2D:
	"""Cria ícone de combustível"""
	return _create_circle_icon(Color(1.0, 0.8, 0.0), 16)

static func create_oxygen_icon() -> Texture2D:
	"""Cria ícone de oxigênio"""
	return _create_circle_icon(Color(0.2, 0.6, 1.0), 16)

static func create_materials_icon() -> Texture2D:
	"""Cria ícone de materiais"""
	return _create_diamond_icon(Color(0.7, 0.7, 0.7), 16)

static func create_integrity_icon() -> Texture2D:
	"""Cria ícone de integridade"""
	return _create_shield_icon(Color(0.2, 0.8, 0.2), 16)

static func create_crew_icon() -> Texture2D:
	"""Cria ícone de tripulação"""
	return _create_person_icon(Color(0.9, 0.9, 0.9), 16)

static func create_ship_icon() -> Texture2D:
	"""Cria ícone de nave"""
	return _create_ship_shape_icon(Color(0.6, 0.6, 0.8), 24)

static func _create_circle_icon(color: Color, size: int) -> Texture2D:
	"""Cria um ícone circular"""
	var image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	var center = Vector2(size / 2.0, size / 2.0)
	var radius = size / 2.0 - 2
	
	for x in range(size):
		for y in range(size):
			var pos = Vector2(x, y)
			var dist = pos.distance_to(center)
			if dist <= radius:
				image.set_pixel(x, y, color)
	
	var texture = ImageTexture.create_from_image(image)
	return texture

static func _create_diamond_icon(color: Color, size: int) -> Texture2D:
	"""Cria um ícone de diamante"""
	var image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	var center = Vector2(size / 2.0, size / 2.0)
	var half_size = size / 2.0 - 2
	
	for x in range(size):
		for y in range(size):
			var pos = Vector2(x, y)
			var rel_pos = pos - center
			var abs_x = abs(rel_pos.x)
			var abs_y = abs(rel_pos.y)
			
			if abs_x + abs_y <= half_size:
				image.set_pixel(x, y, color)
	
	var texture = ImageTexture.create_from_image(image)
	return texture

static func _create_shield_icon(color: Color, size: int) -> Texture2D:
	"""Cria um ícone de escudo"""
	var image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	var center = Vector2(size / 2.0, size / 2.0)
	var radius = size / 2.0 - 2
	
	for x in range(size):
		for y in range(size):
			var pos = Vector2(x, y)
			var dist = pos.distance_to(center)
			var angle = atan2(pos.y - center.y, pos.x - center.x)
			
			# Forma de escudo (semicírculo superior)
			if dist <= radius and angle >= -PI/2 and angle <= PI/2:
				image.set_pixel(x, y, color)
	
	var texture = ImageTexture.create_from_image(image)
	return texture

static func _create_person_icon(color: Color, size: int) -> Texture2D:
	"""Cria um ícone de pessoa"""
	var image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	var center = Vector2(size / 2.0, size / 2.0)
	
	# Cabeça (círculo pequeno)
	var head_radius = size / 6.0
	for x in range(size):
		for y in range(size):
			var pos = Vector2(x, y)
			var head_center = center + Vector2(0, -size/4)
			if pos.distance_to(head_center) <= head_radius:
				image.set_pixel(x, y, color)
	
	# Corpo (retângulo)
	var body_top = center.y - size/8
	var body_bottom = center.y + size/3
	var body_width = size / 4.0
	for x in range(size):
		for y in range(size):
			if abs(x - center.x) <= body_width and y >= body_top and y <= body_bottom:
				image.set_pixel(x, y, color)
	
	var texture = ImageTexture.create_from_image(image)
	return texture

static func _create_ship_shape_icon(color: Color, size: int) -> Texture2D:
	"""Cria um ícone de nave espacial"""
	var image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	var center = Vector2(size / 2.0, size / 2.0)
	
	# Corpo da nave (triângulo)
	var points = [
		center + Vector2(0, -size/3),  # Topo
		center + Vector2(-size/3, size/3),  # Esquerda
		center + Vector2(size/3, size/3)  # Direita
	]
	
	for x in range(size):
		for y in range(size):
			var pos = Vector2(x, y)
			if _point_in_triangle(pos, points[0], points[1], points[2]):
				image.set_pixel(x, y, color)
	
	var texture = ImageTexture.create_from_image(image)
	return texture

static func _point_in_triangle(p: Vector2, a: Vector2, b: Vector2, c: Vector2) -> bool:
	"""Verifica se ponto está dentro do triângulo"""
	var v0 = c - a
	var v1 = b - a
	var v2 = p - a
	
	var dot00 = v0.dot(v0)
	var dot01 = v0.dot(v1)
	var dot02 = v0.dot(v2)
	var dot11 = v1.dot(v1)
	var dot12 = v1.dot(v2)
	
	var inv_denom = 1.0 / (dot00 * dot11 - dot01 * dot01)
	var u = (dot11 * dot02 - dot01 * dot12) * inv_denom
	var v = (dot00 * dot12 - dot01 * dot02) * inv_denom
	
	return (u >= 0) and (v >= 0) and (u + v < 1)

