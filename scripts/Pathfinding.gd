extends RefCounted
class_name Pathfinding
## Sistema de pathfinding para tripulação andar apenas por corredores

static func find_path(start: Vector2, end: Vector2, floor_rects: Array) -> Array:
	"""Encontra caminho de start para end usando apenas áreas de piso/corredor"""
	# Implementação simples: A* básico
	var open_set = [start]
	var came_from = {}
	var g_score = {start: 0}
	var f_score = {start: start.distance_to(end)}
	
	while open_set.size() > 0:
		# Encontra nó com menor f_score
		var current = open_set[0]
		var current_index = 0
		for i in range(open_set.size()):
			if f_score.get(open_set[i], INF) < f_score.get(current, INF):
				current = open_set[i]
				current_index = i
		
		open_set.remove_at(current_index)
		
		# Se chegou ao destino
		if current.distance_to(end) < 20.0:
			return _reconstruct_path(came_from, current)
		
		# Explora vizinhos
		var neighbors = _get_neighbors(current, floor_rects)
		for neighbor in neighbors:
			var tentative_g = g_score.get(current, INF) + current.distance_to(neighbor)
			
			if tentative_g < g_score.get(neighbor, INF):
				came_from[neighbor] = current
				g_score[neighbor] = tentative_g
				f_score[neighbor] = tentative_g + neighbor.distance_to(end)
				
				if not neighbor in open_set:
					open_set.append(neighbor)
	
	# Não encontrou caminho, retorna caminho direto simplificado
	return [start, end]

static func _get_neighbors(pos: Vector2, floor_rects: Array) -> Array:
	"""Retorna vizinhos válidos (dentro de áreas de piso)"""
	var neighbors = []
	var step = 20.0
	var directions = [
		Vector2(step, 0),
		Vector2(-step, 0),
		Vector2(0, step),
		Vector2(0, -step),
		Vector2(step, step),
		Vector2(-step, -step),
		Vector2(step, -step),
		Vector2(-step, step)
	]
	
	for dir in directions:
		var neighbor = pos + dir
		if _is_in_floor_area(neighbor, floor_rects):
			neighbors.append(neighbor)
	
	return neighbors

static func _is_in_floor_area(pos: Vector2, floor_rects: Array) -> bool:
	"""Verifica se posição está dentro de alguma área de piso"""
	for rect in floor_rects:
		if rect.has_point(pos):
			return true
	return false

static func _reconstruct_path(came_from: Dictionary, current: Vector2) -> Array:
	"""Reconstrói o caminho do destino até o início"""
	var path = [current]
	while current in came_from:
		current = came_from[current]
		path.insert(0, current)
	return path


