extends RefCounted
class_name PlanetGenerator
## Gera planetas proceduralmente usando seed baseada no setor

var rng: RandomNumberGenerator

func _init():
	rng = RandomNumberGenerator.new()
	rng.randomize()

func generate_planet(sector: int) -> Planet:
	"""Gera um planeta único para o setor"""
	var planet = Planet.new()
	
	# Usa o setor como seed para consistência
	rng.seed = hash(str(sector))
	
	# Gera nome
	planet.name = _generate_planet_name()
	planet.sector = sector
	
	# Gera tipo (setores mais distantes têm mais tipos raros)
	var base_types = 7  # Tipos originais
	var rare_chance = min(sector / 20.0, 0.4)  # Até 40% de chance de tipo raro
	
	if rng.randf() < rare_chance:
		# Tipo raro
		var rare_types = [
			Planet.PlanetType.EXOTIC,
			Planet.PlanetType.HABITATED,
			Planet.PlanetType.DEAD,
			Planet.PlanetType.ASTEROID,
			Planet.PlanetType.CRYSTAL
		]
		planet.type = rare_types[rng.randi() % rare_types.size()]
	else:
		# Tipo comum
		var common_types = [
			Planet.PlanetType.ROCKY,
			Planet.PlanetType.ICE,
			Planet.PlanetType.GAS,
			Planet.PlanetType.TOXIC,
			Planet.PlanetType.DESERT,
			Planet.PlanetType.OCEAN,
			Planet.PlanetType.VOLCANIC
		]
		planet.type = common_types[rng.randi() % common_types.size()]
	
	# Gera recursos baseado no tipo
	_generate_resources(planet)
	
	# Gera nível de risco (aumenta com setor)
	planet.risk_level = min(1 + (sector / 10), 5)
	planet.risk_level = rng.randi_range(1, planet.risk_level)
	
	# Chance de evento especial (aumenta com setor)
	var event_chance = 0.2 + min(sector / 50.0, 0.2)  # 20% a 40%
	planet.has_special_event = rng.randf() < event_chance
	if planet.has_special_event:
		planet.special_event_type = _generate_event_type()
	
	# Gera características complexas para planetas
	_generate_planet_complexity(planet, sector)
	
	# Gera descrição
	planet.description = _generate_description(planet)
	
	return planet

func _generate_planet_name() -> String:
	var prefixes = ["Alpha", "Beta", "Gamma", "Delta", "Epsilon", "Zeta", "Eta", "Theta"]
	var suffixes = ["Prime", "Secundus", "Tertius", "Quartus", "Major", "Minor", "Nova", "Void"]
	
	rng.randomize()
	var prefix = prefixes[rng.randi() % prefixes.size()]
	var suffix = suffixes[rng.randi() % suffixes.size()]
	var number = rng.randi_range(1, 999)
	
	return prefix + " " + suffix + " " + str(number)

func _generate_resources(planet: Planet):
	"""Gera recursos baseado no tipo de planeta"""
	planet.material_deposits = {}
	
	match planet.type:
		Planet.PlanetType.ROCKY:
			# Planetas rochosos têm principalmente Ferro e Alumínio
			planet.material_deposits[MaterialType.Type.IRON] = rng.randf_range(15, 35)
			planet.material_deposits[MaterialType.Type.ALUMINUM] = rng.randf_range(10, 25)
			if rng.randf() < 0.3:  # 30% chance de Urânio
				planet.material_deposits[MaterialType.Type.URANIUM] = rng.randf_range(5, 15)
			planet.fuel_deposits = rng.randf_range(10, 30)
			planet.oxygen_deposits = rng.randf_range(5, 15)
		
		Planet.PlanetType.ICE:
			# Planetas gelados têm pouco material, principalmente Alumínio
			planet.material_deposits[MaterialType.Type.ALUMINUM] = rng.randf_range(5, 15)
			if rng.randf() < 0.2:  # 20% chance de Ferro
				planet.material_deposits[MaterialType.Type.IRON] = rng.randf_range(3, 10)
			planet.oxygen_deposits = rng.randf_range(30, 60)
			planet.fuel_deposits = rng.randf_range(5, 15)
		
		Planet.PlanetType.GAS:
			# Planetas gasosos têm pouco material
			if rng.randf() < 0.3:  # 30% chance de Alumínio
				planet.material_deposits[MaterialType.Type.ALUMINUM] = rng.randf_range(3, 10)
			planet.fuel_deposits = rng.randf_range(40, 80)
			planet.oxygen_deposits = rng.randf_range(0, 5)
		
		Planet.PlanetType.TOXIC:
			# Planetas tóxicos têm Urânio e Ferro
			planet.material_deposits[MaterialType.Type.URANIUM] = rng.randf_range(20, 40)
			planet.material_deposits[MaterialType.Type.IRON] = rng.randf_range(10, 25)
			if rng.randf() < 0.2:  # 20% chance de Titânio
				planet.material_deposits[MaterialType.Type.TITANIUM] = rng.randf_range(5, 15)
			planet.fuel_deposits = rng.randf_range(15, 35)
			planet.oxygen_deposits = 0  # Sem oxigênio utilizável
		
		Planet.PlanetType.DESERT:
			# Desertos têm Ferro e Alumínio
			planet.material_deposits[MaterialType.Type.IRON] = rng.randf_range(10, 30)
			planet.material_deposits[MaterialType.Type.ALUMINUM] = rng.randf_range(8, 20)
			planet.fuel_deposits = rng.randf_range(20, 40)
			planet.oxygen_deposits = rng.randf_range(0, 10)
		
		Planet.PlanetType.OCEAN:
			# Oceanos têm Alumínio e pouco Ferro
			planet.material_deposits[MaterialType.Type.ALUMINUM] = rng.randf_range(15, 30)
			if rng.randf() < 0.4:  # 40% chance de Ferro
				planet.material_deposits[MaterialType.Type.IRON] = rng.randf_range(5, 15)
			planet.oxygen_deposits = rng.randf_range(25, 50)
			planet.fuel_deposits = rng.randf_range(10, 25)
		
		Planet.PlanetType.VOLCANIC:
			# Vulcânicos têm muito Ferro e Urânio
			planet.material_deposits[MaterialType.Type.IRON] = rng.randf_range(30, 50)
			planet.material_deposits[MaterialType.Type.URANIUM] = rng.randf_range(15, 30)
			if rng.randf() < 0.3:  # 30% chance de Titânio
				planet.material_deposits[MaterialType.Type.TITANIUM] = rng.randf_range(5, 15)
			planet.fuel_deposits = rng.randf_range(25, 50)
			planet.oxygen_deposits = rng.randf_range(0, 5)
		
		Planet.PlanetType.EXOTIC:
			# Exóticos têm todos os tipos, incluindo raros
			planet.material_deposits[MaterialType.Type.IRON] = rng.randf_range(20, 40)
			planet.material_deposits[MaterialType.Type.ALUMINUM] = rng.randf_range(15, 30)
			planet.material_deposits[MaterialType.Type.URANIUM] = rng.randf_range(10, 25)
			if rng.randf() < 0.5:  # 50% chance de Cristal
				planet.material_deposits[MaterialType.Type.CRYSTAL] = rng.randf_range(5, 20)
			if rng.randf() < 0.3:  # 30% chance de Titânio
				planet.material_deposits[MaterialType.Type.TITANIUM] = rng.randf_range(5, 15)
			planet.fuel_deposits = rng.randf_range(20, 40)
			planet.oxygen_deposits = rng.randf_range(10, 30)
		
		Planet.PlanetType.HABITATED:
			# Habitados têm materiais processados
			planet.material_deposits[MaterialType.Type.ALUMINUM] = rng.randf_range(20, 40)
			planet.material_deposits[MaterialType.Type.IRON] = rng.randf_range(15, 30)
			planet.fuel_deposits = rng.randf_range(40, 70)
			planet.oxygen_deposits = rng.randf_range(50, 80)
		
		Planet.PlanetType.DEAD:
			# Mortos têm pouco material
			if rng.randf() < 0.5:  # 50% chance de Ferro
				planet.material_deposits[MaterialType.Type.IRON] = rng.randf_range(5, 15)
			planet.fuel_deposits = rng.randf_range(5, 20)
			planet.oxygen_deposits = 0
		
		Planet.PlanetType.ASTEROID:
			# Asteroides têm muito Ferro e Alumínio
			planet.material_deposits[MaterialType.Type.IRON] = rng.randf_range(40, 70)
			planet.material_deposits[MaterialType.Type.ALUMINUM] = rng.randf_range(20, 40)
			if rng.randf() < 0.4:  # 40% chance de Urânio
				planet.material_deposits[MaterialType.Type.URANIUM] = rng.randf_range(10, 25)
			planet.fuel_deposits = rng.randf_range(10, 25)
			planet.oxygen_deposits = rng.randf_range(0, 10)
		
		Planet.PlanetType.CRYSTAL:
			# Cristalinos têm muito Cristal e outros materiais
			planet.material_deposits[MaterialType.Type.CRYSTAL] = rng.randf_range(30, 60)
			planet.material_deposits[MaterialType.Type.ALUMINUM] = rng.randf_range(15, 30)
			if rng.randf() < 0.5:  # 50% chance de Titânio
				planet.material_deposits[MaterialType.Type.TITANIUM] = rng.randf_range(10, 25)
			planet.fuel_deposits = rng.randf_range(15, 35)
			planet.oxygen_deposits = rng.randf_range(5, 20)

func _generate_event_type() -> String:
	var common_events = [
		"alien_civilization",
		"abandoned_ship",
		"wreckage",
		"unknown_signal"
	]
	
	var rare_events = [
		"spatial_anomaly",
		"rescue_mission",
		"abandoned_station",
		"black_hole",
		"nebula",
		"space_storm",
		"comet",
		"portal",
		"mother_ship"
	]
	
	# 70% eventos comuns, 30% raros
	if rng.randf() < 0.7:
		return common_events[rng.randi() % common_events.size()]
	else:
		return rare_events[rng.randi() % rare_events.size()]

func _generate_planet_complexity(planet: Planet, sector: int):
	"""Gera características complexas para planetas"""
	# Zonas exploráveis (chance aumenta com setor)
	if rng.randf() < 0.3 + (sector / 100.0):
		var zones_list = ["Surface", "Underground", "Atmosphere", "Orbital"]
		var num_zones = rng.randi_range(1, 3)
		for i in range(num_zones):
			var zone = zones_list[rng.randi() % zones_list.size()]
			if not zone in planet.zones:
				planet.zones.append(zone)
	
	# Condições atmosféricas
	var conditions = ["Stable", "Turbulent", "Toxic", "Thin", "Dense", "Ionized"]
	if rng.randf() < 0.5:
		planet.atmospheric_conditions = conditions[rng.randi() % conditions.size()]
	
	# Ruínas antigas (mais comum em setores distantes)
	if rng.randf() < 0.1 + (sector / 200.0):
		planet.has_ruins = true
	
	# Recursos especiais
	if rng.randf() < 0.2:
		var special = ["Crystals", "Exotic Matter", "Ancient Artifacts", "Rare Minerals"]
		planet.special_resources.append(special[rng.randi() % special.size()])

func _generate_description(planet: Planet) -> String:
	var desc = "A " + planet.get_type_name().to_lower() + " planet"
	desc += " with " + planet.get_risk_description().to_lower() + " conditions."
	
	if planet.has_special_event:
		match planet.special_event_type:
			"alien_civilization":
				desc += " Sensors detect signs of intelligent life."
			"abandoned_ship":
				desc += " An abandoned vessel is detected in orbit."
			"wreckage":
				desc += " Debris field detected around the planet."
			"unknown_signal":
				desc += " Mysterious signals are emanating from the surface."
	
	return desc
