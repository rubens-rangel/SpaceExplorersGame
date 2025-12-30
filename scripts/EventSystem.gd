extends RefCounted
class_name EventSystem
## Sistema de eventos e encontros especiais

var rng: RandomNumberGenerator

func _init():
	rng = RandomNumberGenerator.new()
	rng.randomize()

func trigger_event(event_type: String, planet: Planet, ship: Ship) -> Dictionary:
	"""Processa um evento e retorna resultado"""
	var result = {
		"type": event_type,
		"message": "",
		"rewards": {},
		"consequences": {}
	}
	
	match event_type:
		"alien_civilization":
			result = _handle_alien_civilization(planet, ship)
		
		"abandoned_ship":
			result = _handle_abandoned_ship(planet, ship)
		
		"wreckage":
			result = _handle_wreckage(planet, ship)
		
		"unknown_signal":
			result = _handle_unknown_signal(planet, ship)
		
		"spatial_anomaly":
			result = _handle_spatial_anomaly(planet, ship)
		
		"rescue_mission":
			result = _handle_rescue_mission(planet, ship)
		
		"abandoned_station":
			result = _handle_abandoned_station(planet, ship)
		
		"black_hole":
			result = _handle_black_hole(planet, ship)
		
		"nebula":
			result = _handle_nebula(planet, ship)
		
		"space_storm":
			result = _handle_space_storm(planet, ship)
		
		"comet":
			result = _handle_comet(planet, ship)
		
		"portal":
			result = _handle_portal(planet, ship)
		
		"mother_ship":
			result = _handle_mother_ship(planet, ship)
	
	return result

func _handle_alien_civilization(planet: Planet, ship: Ship) -> Dictionary:
	var result = {
		"type": "alien_civilization",
		"message": "You encounter a peaceful alien civilization. They offer resources in exchange for materials.",
		"rewards": {
			"fuel": 30.0,
			"oxygen": 20.0
		},
		"consequences": {
			"materials_cost": 15.0
		}
	}
	
	# Aplica recompensas se tiver materiais suficientes
	var trade_cost: Dictionary = {2: 15.0}  # ALUMINUM: 15.0
	if ship.has_materials(trade_cost):
		ship.add_fuel(result.rewards.fuel)
		ship.add_oxygen(result.rewards.oxygen)
		ship.consume_materials(trade_cost)
		result.message += " Trade successful!"
	else:
		result.message += " You don't have enough materials to trade."
	
	return result

func _handle_abandoned_ship(planet: Planet, ship: Ship) -> Dictionary:
	var result = {
		"type": "abandoned_ship",
		"message": "You discover an abandoned ship. Salvaging operations yield resources.",
		"rewards": {
			"fuel": rng.randf_range(20, 40),
			"materials": rng.randf_range(10, 25),
			"integrity_repair": rng.randf_range(5, 15)
		},
		"consequences": {}
	}
	
	ship.add_fuel(result.rewards.fuel)
	# Adiciona materiais aleatórios
	var mat_types = [0, 2, 1]  # IRON, ALUMINUM, URANIUM
	for i in range(2):
		var mat_type = mat_types[rng.randi() % mat_types.size()]
		ship.add_material(mat_type, result.rewards.materials / 2.0)
	ship.repair_integrity(result.rewards.integrity_repair)
	
	return result

func _handle_wreckage(planet: Planet, ship: Ship) -> Dictionary:
	var result = {
		"type": "wreckage",
		"message": "You find wreckage from a destroyed vessel. Limited salvage possible.",
		"rewards": {
			"materials": rng.randf_range(5, 15),
			"fuel": rng.randf_range(5, 15)
		},
		"consequences": {
			"integrity_damage": rng.randf_range(2, 5)  # Risco ao coletar
		}
	}
	
	# Chance de dano ao coletar
	if rng.randf() < 0.3:
		ship.damage_integrity(result.consequences.integrity_damage)
		result.message += " Collection was dangerous - ship took minor damage."
	
	# Adiciona materiais aleatórios
	var mat_types = [0, 2]  # IRON, ALUMINUM
	for i in range(2):
		var mat_type = mat_types[rng.randi() % mat_types.size()]
		ship.add_material(mat_type, result.rewards.materials / 2.0)
	ship.add_fuel(result.rewards.fuel)
	
	return result

func _handle_unknown_signal(planet: Planet, ship: Ship) -> Dictionary:
	var result = {
		"type": "unknown_signal",
		"message": "You investigate the mysterious signal. It leads to a hidden cache.",
		"rewards": {
			"oxygen": rng.randf_range(15, 30),
			"materials": rng.randf_range(10, 20)
		},
		"consequences": {}
	}
	
	ship.add_oxygen(result.rewards.oxygen)
	# Adiciona materiais aleatórios
	var mat_types = [2, 0]  # ALUMINUM, IRON
	for i in range(2):
		var mat_type = mat_types[rng.randi() % mat_types.size()]
		ship.add_material(mat_type, result.rewards.materials / 2.0)
	
	return result

func _handle_spatial_anomaly(planet: Planet, ship: Ship) -> Dictionary:
	"""Anomalia espacial - fenômeno perigoso mas recompensador"""
	var result = {
		"type": "spatial_anomaly",
		"message": "You detect a spatial anomaly. High energy readings detected.",
		"rewards": {},
		"consequences": {}
	}
	
	if rng.randf() < 0.5:
		# Resultado positivo
		var mat_amount = rng.randf_range(30, 50)
		result.rewards["fuel"] = rng.randf_range(20, 40)
		# Adiciona materiais raros
		ship.add_material(1, mat_amount * 0.4)  # URANIUM
		ship.add_material(0, mat_amount * 0.3)  # IRON
		if rng.randf() < 0.3:
			ship.add_material(3, mat_amount * 0.3)  # CRYSTAL
		ship.add_fuel(result.rewards.fuel)
		result.message += " The anomaly yields rare materials!"
	else:
		# Resultado negativo
		result.consequences["integrity_damage"] = rng.randf_range(5, 15)
		ship.damage_integrity(result.consequences.integrity_damage)
		result.message += " The anomaly damages your ship!"
	
	return result

func _handle_rescue_mission(planet: Planet, ship: Ship) -> Dictionary:
	"""Missão de resgate - salvar tripulantes"""
	var result = {
		"type": "rescue_mission",
		"message": "You find a distress signal. A ship needs help.",
		"rewards": {
			"fuel": rng.randf_range(15, 30),
			"materials": rng.randf_range(10, 20)
		},
		"consequences": {}
	}
	
	ship.add_fuel(result.rewards.fuel)
	# Adiciona materiais aleatórios
	var mat_types = [2, 0]  # ALUMINUM, IRON
	for i in range(2):
		var mat_type = mat_types[rng.randi() % mat_types.size()]
		ship.add_material(mat_type, result.rewards.materials / 2.0)
	result.message += " Rescue successful! You receive supplies as thanks."
	
	return result

func _handle_abandoned_station(planet: Planet, ship: Ship) -> Dictionary:
	"""Estação abandonada - exploração maior"""
	var result = {
		"type": "abandoned_station",
		"message": "An abandoned space station orbits the planet. Extensive exploration possible.",
		"rewards": {
			"fuel": rng.randf_range(40, 60),
			"materials": rng.randf_range(30, 50),
			"oxygen": rng.randf_range(20, 40),
			"integrity_repair": rng.randf_range(10, 20)
		},
		"consequences": {
			"time_cost": 1.0  # Consome mais tempo
		}
	}
	
	ship.add_fuel(result.rewards.fuel)
	# Adiciona vários tipos de materiais
	ship.add_material(0, result.rewards.materials * 0.3)  # IRON
	ship.add_material(2, result.rewards.materials * 0.3)  # ALUMINUM
	ship.add_material(1, result.rewards.materials * 0.2)  # URANIUM
	if rng.randf() < 0.5:
		ship.add_material(4, result.rewards.materials * 0.1)  # TITANIUM
	ship.add_oxygen(result.rewards.oxygen)
	ship.repair_integrity(result.rewards.integrity_repair)
	ship.pass_time(result.consequences.time_cost)
	
	return result

func _handle_black_hole(planet: Planet, ship: Ship) -> Dictionary:
	"""Buraco negro - navegação perigosa"""
	var result = {
		"type": "black_hole",
		"message": "A black hole distorts space nearby. Dangerous but potentially rewarding.",
		"rewards": {
			"materials": rng.randf_range(50, 80),
			"sector_jump": rng.randi_range(3, 7)  # Pula setores
		},
		"consequences": {
			"integrity_damage": rng.randf_range(10, 25),
			"fuel_cost": rng.randf_range(20, 40)
		}
	}
	
	if ship.fuel >= result.consequences.fuel_cost and ship.integrity > 30:
		ship.damage_integrity(result.consequences.integrity_damage)
		ship.consume_fuel(result.consequences.fuel_cost)
		# Adiciona materiais raros
		ship.add_material(1, result.rewards.materials * 0.5)  # URANIUM
		ship.add_material(4, result.rewards.materials * 0.3)  # TITANIUM
		if rng.randf() < 0.4:
			ship.add_material(3, result.rewards.materials * 0.2)  # CRYSTAL
		result.message += " You navigate safely and gain rare materials!"
		result.rewards["sector_jump"] = 0  # Não aplica se não usar
	else:
		result.message += " Too dangerous! You avoid the black hole."
		result.rewards = {}
		result.consequences = {}
	
	return result

func _handle_nebula(planet: Planet, ship: Ship) -> Dictionary:
	"""Nebulosa - área especial com efeitos"""
	var result = {
		"type": "nebula",
		"message": "A beautiful nebula surrounds this area. Strange readings detected.",
		"rewards": {
			"oxygen": rng.randf_range(25, 45),
			"materials": rng.randf_range(15, 30)
		},
		"consequences": {}
	}
	
	ship.add_oxygen(result.rewards.oxygen)
	# Adiciona materiais aleatórios
	var mat_types = [2, 0]  # ALUMINUM, IRON
	for i in range(2):
		var mat_type = mat_types[rng.randi() % mat_types.size()]
		ship.add_material(mat_type, result.rewards.materials / 2.0)
	result.message += " The nebula's gases are harvestable!"
	
	return result

func _handle_space_storm(planet: Planet, ship: Ship) -> Dictionary:
	"""Tempestade espacial - evento perigoso"""
	var result = {
		"type": "space_storm",
		"message": "A space storm approaches! Take shelter or risk damage.",
		"rewards": {},
		"consequences": {
			"integrity_damage": rng.randf_range(8, 20)
		}
	}
	
	# Chance de evitar dano
	if rng.randf() < 0.4:
		result.message += " You find shelter in time!"
		result.consequences = {}
	else:
		ship.damage_integrity(result.consequences.integrity_damage)
		result.message += " The storm damages your ship!"
	
	return result

func _handle_comet(planet: Planet, ship: Ship) -> Dictionary:
	"""Cometa - recursos raros mas temporários"""
	var result = {
		"type": "comet",
		"message": "A comet passes nearby. Rare ice and materials detected.",
		"rewards": {
			"oxygen": rng.randf_range(40, 60),
			"materials": rng.randf_range(20, 35),
			"fuel": rng.randf_range(15, 25)
		},
		"consequences": {}
	}
	
	ship.add_oxygen(result.rewards.oxygen)
	# Adiciona materiais aleatórios
	var mat_types = [0, 2]  # IRON, ALUMINUM
	for i in range(2):
		var mat_type = mat_types[rng.randi() % mat_types.size()]
		ship.add_material(mat_type, result.rewards.materials / 2.0)
	ship.add_fuel(result.rewards.fuel)
	result.message += " Comet tail harvested successfully!"
	
	return result

func _handle_portal(planet: Planet, ship: Ship) -> Dictionary:
	"""Portal - teletransporte para setores distantes"""
	var result = {
		"type": "portal",
		"message": "An ancient portal activates. It could transport you far away.",
		"rewards": {
			"sector_jump": rng.randi_range(5, 15)
		},
		"consequences": {
			"fuel_cost": 30.0,
			"integrity_damage": rng.randf_range(5, 10)
		}
	}
	
	if ship.fuel >= result.consequences.fuel_cost:
		ship.consume_fuel(result.consequences.fuel_cost)
		ship.damage_integrity(result.consequences.integrity_damage)
		result.message += " Portal activated! You jump " + str(result.rewards.sector_jump) + " sectors ahead!"
	else:
		result.message += " Not enough fuel to activate the portal."
		result.rewards = {}
		result.consequences = {}
	
	return result

func _handle_mother_ship(planet: Planet, ship: Ship) -> Dictionary:
	"""Nave mãe - estrutura gigante explorável"""
	var result = {
		"type": "mother_ship",
		"message": "A massive derelict mother ship drifts in space. Extensive exploration possible.",
		"rewards": {
			"fuel": rng.randf_range(60, 100),
			"materials": rng.randf_range(50, 80),
			"oxygen": rng.randf_range(40, 60),
			"integrity_repair": rng.randf_range(20, 35),
			"blueprint": true  # Chance de encontrar blueprint
		},
		"consequences": {
			"time_cost": 2.0
		}
	}
	
	ship.add_fuel(result.rewards.fuel)
	# Adiciona vários tipos de materiais
	ship.add_material(0, result.rewards.materials * 0.3)  # IRON
	ship.add_material(2, result.rewards.materials * 0.3)  # ALUMINUM
	ship.add_material(1, result.rewards.materials * 0.2)  # URANIUM
	if rng.randf() < 0.5:
		ship.add_material(4, result.rewards.materials * 0.1)  # TITANIUM
	ship.add_oxygen(result.rewards.oxygen)
	ship.repair_integrity(result.rewards.integrity_repair)
	ship.pass_time(result.consequences.time_cost)
	
	if rng.randf() < 0.3:
		result.message += " You find a rare technology blueprint!"
	else:
		result.rewards.erase("blueprint")
	
	return result

