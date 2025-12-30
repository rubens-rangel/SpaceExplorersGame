extends RefCounted
class_name Ship
## Representa a nave espacial do jogador
## Gerencia recursos, tripulação e integridade

signal resources_changed
signal crew_changed
signal integrity_changed
signal game_over

# Recursos
var fuel: float = 100.0
var oxygen: float = 100.0

# Materiais específicos
var materials: Dictionary = {}  # Dictionary de MaterialType -> amount

# Capacidades máximas (podem ser upgradadas)
var max_fuel: float = 100.0
var max_oxygen: float = 100.0
var max_materials: float = 50.0  # Capacidade total de materiais

# Integridade estrutural (0-100)
var integrity: float = 100.0
var max_integrity: float = 100.0

# Tripulação
var crew: Array = []
var max_crew: int = 3

# Consumo por unidade de tempo
var fuel_consumption_rate: float = 1.0
var oxygen_consumption_rate: float = 2.0  # Consumo base por tripulante

# Upgrades (podem ser expandidos)
var fuel_efficiency: float = 1.0  # Multiplicador de eficiência
var oxygen_efficiency: float = 1.0

# Salas da nave com upgrades
var rooms: Dictionary = {}  # Dictionary de ShipRoom por tipo

# Sistema de moral da tripulação
var average_morale: float = 100.0  # Média da moral da tripulação

# Sistema de recrutamento
var recruitment_cost: Dictionary = {}  # Custo em materiais para recrutar

var rng: RandomNumberGenerator

func initialize_default():
	"""Inicializa a nave com valores padrão"""
	rng = RandomNumberGenerator.new()
	rng.randomize()
	
	fuel = max_fuel
	oxygen = max_oxygen
	integrity = max_integrity
	
	# Inicializa custo de recrutamento
	recruitment_cost = {MaterialType.Type.IRON: 20, MaterialType.Type.ALUMINUM: 15}
	
	# Inicializa salas
	_initialize_rooms()
	
	# Adiciona tripulação inicial
	var roles = [CrewMember.CrewRole.PILOT, CrewMember.CrewRole.ENGINEER, CrewMember.CrewRole.MEDIC]
	for i in range(3):
		var member = CrewMember.new()
		member.name = "Crew Member " + str(i + 1)
		member.role = roles[i] if i < roles.size() else CrewMember.CrewRole.PILOT
		crew.append(member)
	
	crew_changed.emit()

func _initialize_rooms():
	"""Inicializa todas as salas da nave"""
	for room_type in ShipInterior.ShipRoom.values():
		var room = ShipRoom.new(room_type)
		rooms[room_type] = room
		room.apply_upgrade_benefits(self)

func upgrade_room(room_type: ShipInterior.ShipRoom) -> bool:
	"""Faz upgrade de uma sala. Retorna true se sucesso"""
	if not room_type in rooms:
		return false
	
	var room = rooms[room_type]
	if not room.can_upgrade():
		return false
	
	var cost = room.get_upgrade_cost()
	if materials < cost:
		return false
	
	materials -= cost
	room.level += 1
	room.apply_upgrade_benefits(self)
	resources_changed.emit()
	
	# Registra upgrade no GameManager
	if GameManager:
		GameManager.record_upgrade()
	
	return true

func consume_fuel(amount: float) -> bool:
	"""Consome combustível. Retorna true se houver combustível suficiente"""
	var actual_amount = amount / fuel_efficiency
	if fuel >= actual_amount:
		fuel -= actual_amount
		fuel = max(0, fuel)
		resources_changed.emit()
		return true
	return false

func consume_oxygen(amount: float):
	"""Consome oxigênio"""
	oxygen -= amount
	oxygen = max(0, oxygen)
	
	# Se oxigênio acabar, tripulação morre
	if oxygen <= 0:
		kill_all_crew()
	
	resources_changed.emit()

func add_fuel(amount: float):
	"""Adiciona combustível (até o máximo)"""
	fuel = min(fuel + amount, max_fuel)
	resources_changed.emit()

func add_oxygen(amount: float):
	"""Adiciona oxigênio (até o máximo)"""
	oxygen = min(oxygen + amount, max_oxygen)
	resources_changed.emit()

func add_materials(amount: float):
	"""Adiciona materiais (método genérico - deprecated, use add_material)"""
	# Mantido para compatibilidade, mas não deve ser usado
	pass

func add_material(material_type: int, amount: float):
	"""Adiciona um tipo específico de material"""
	if not material_type in materials:
		materials[material_type] = 0.0
	
	var current_total = get_total_materials()
	var available_space = max_materials - current_total
	var amount_to_add = min(amount, available_space)
	
	materials[material_type] += amount_to_add
	resources_changed.emit()

func get_material(material_type: int) -> float:
	"""Retorna a quantidade de um material específico"""
	if material_type in materials:
		return materials[material_type]
	return 0.0

func get_total_materials() -> float:
	"""Retorna o total de materiais (soma de todos os tipos)"""
	var total = 0.0
	for amount in materials.values():
		total += amount
	return total

func consume_material(material_type: int, amount: float) -> bool:
	"""Consome um tipo específico de material. Retorna true se tiver quantidade suficiente"""
	if not material_type in materials:
		return false
	
	if materials[material_type] >= amount:
		materials[material_type] -= amount
		resources_changed.emit()
		return true
	return false

func has_materials(required: Dictionary) -> bool:
	"""Verifica se tem todos os materiais necessários. required é Dictionary de MaterialType -> amount"""
	for mat_type in required:
		if get_material(mat_type) < required[mat_type]:
			return false
	return true

func consume_materials(required: Dictionary) -> bool:
	"""Consome múltiplos materiais. Retorna true se todos foram consumidos com sucesso"""
	if not has_materials(required):
		return false
	
	for mat_type in required:
		consume_material(mat_type, required[mat_type])
	
	return true

func damage_integrity(amount: float):
	"""Causa dano à integridade da nave"""
	integrity -= amount
	integrity = max(0, integrity)
	integrity_changed.emit()
	
	if integrity <= 0:
		game_over.emit()

func repair_integrity(amount: float):
	"""Repara a integridade (requer tripulação)"""
	if crew.size() > 0:
		integrity = min(integrity + amount, max_integrity)
		integrity_changed.emit()

func pass_time(hours: float):
	"""Simula passagem de tempo - consome recursos"""
	# Consome combustível (mesmo parado, sistemas básicos)
	var fuel_used = fuel_consumption_rate * hours * 0.1
	consume_fuel(fuel_used)
	
	# Consome oxigênio baseado no número de tripulantes
	var oxygen_used = oxygen_consumption_rate * hours * crew.size() / oxygen_efficiency
	consume_oxygen(oxygen_used)
	
	# Degradação natural da integridade (muito lenta)
	if integrity < max_integrity:
		var degradation = 0.01 * hours
		damage_integrity(degradation)
	
	# Atualiza moral e saúde da tripulação
	_update_crew_status(hours)

func _update_crew_status(hours: float):
	"""Atualiza status da tripulação (moral, doenças)"""
	var total_morale = 0.0
	var alive_count = 0
	
	for member in crew:
		if not member.is_alive:
			continue
		
		alive_count += 1
		
		# Moral diminui com o tempo (mais rápido se recursos baixos)
		var morale_loss = 0.5 * hours
		if fuel < max_fuel * 0.3:
			morale_loss += 1.0 * hours
		if oxygen < max_oxygen * 0.3:
			morale_loss += 1.5 * hours
		if integrity < max_integrity * 0.5:
			morale_loss += 1.0 * hours
		
		# Quartos melhorados aumentam moral
		var quarters_level = 1
		if ShipInterior.ShipRoom.QUARTERS in rooms:
			quarters_level = rooms[ShipInterior.ShipRoom.QUARTERS].level
		morale_loss -= (quarters_level - 1) * 0.2 * hours
		
		member.morale = max(0, member.morale - morale_loss)
		total_morale += member.morale
		
		# Doenças podem ocorrer
		if member.health < 50.0 and rng.randf() < 0.1 * hours:
			member.is_sick = true
		
		# Doenças pioram com o tempo
		if member.is_sick:
			member.health -= 5.0 * hours
			if member.health <= 0:
				member.is_alive = false
				crew_changed.emit()
		
		# Recuperação natural (mais lenta se doente)
		if not member.is_sick and member.health < member.max_health:
			var recovery = 2.0 * hours
			if ShipInterior.ShipRoom.MEDICAL in rooms:
				var med_level = rooms[ShipInterior.ShipRoom.MEDICAL].level
				recovery *= (1.0 + (med_level - 1) * 0.2)
			member.health = min(member.max_health, member.health + recovery)
	
	if alive_count > 0:
		average_morale = total_morale / alive_count
	else:
		average_morale = 0.0

func recruit_crew() -> bool:
	"""Recruta um novo tripulante. Retorna true se sucesso"""
	if crew.size() >= max_crew:
		return false
	
	if not has_materials(recruitment_cost):
		return false
	
	if not consume_materials(recruitment_cost):
		return false
	
	var member = CrewMember.new()
	member.name = "New Crew " + str(crew.size() + 1)
	member.role = CrewMember.CrewRole.values()[randi() % CrewMember.CrewRole.size()]
	crew.append(member)
	crew_changed.emit()
	return true

func treat_crew_member(member: CrewMember) -> bool:
	"""Trata um tripulante doente. Retorna true se sucesso"""
	if not member.is_sick:
		return false
	
	# Requer ala médica
	if not ShipInterior.ShipRoom.MEDICAL in rooms:
		return false
	
	var med_level = rooms[ShipInterior.ShipRoom.MEDICAL].level
	var cost: Dictionary = {
		2: 5 * med_level,  # ALUMINUM
		1: 2 * med_level   # URANIUM
	}
	
	if not has_materials(cost):
		return false
	
	if not consume_materials(cost):
		return false
	
	member.is_sick = false
	member.health = min(member.max_health, member.health + 30.0)
	resources_changed.emit()
	return true

func get_average_morale() -> float:
	"""Retorna a moral média da tripulação"""
	return average_morale

func kill_all_crew():
	"""Mata toda a tripulação (oxigênio acabou)"""
	for member in crew:
		member.is_alive = false
	crew_changed.emit()
	game_over.emit()

func get_alive_crew_count() -> int:
	"""Retorna número de tripulantes vivos"""
	var count = 0
	for member in crew:
		if member.is_alive:
			count += 1
	return count
