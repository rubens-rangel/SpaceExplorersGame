extends RefCounted
class_name ShipRoom
## Representa uma sala da nave com upgrades

var room_type: ShipInterior.ShipRoom
var level: int = 1  # Nível do upgrade (1-5)
var max_level: int = 5

func _init(type: ShipInterior.ShipRoom):
	room_type = type

func get_room_name() -> String:
	return ShipInterior.get_room_name(room_type)

func get_upgrade_cost() -> Dictionary:
	"""Retorna custo em materiais para upgrade (Dictionary de MaterialType -> amount)"""
	var cost: Dictionary = {}
	var base_cost = level * 3 + (level - 1) * 2
	
	# Material types: 0=IRON, 1=URANIUM, 2=ALUMINUM, 3=CRYSTAL, 4=TITANIUM
	# Custo baseado no tipo de sala
	match room_type:
		ShipInterior.ShipRoom.ENGINE:
			# Motor precisa de Ferro e Alumínio
			cost[0] = base_cost * 2  # IRON
			cost[2] = base_cost  # ALUMINUM
		ShipInterior.ShipRoom.MEDICAL:
			# Médico precisa de Alumínio e Urânio (para equipamentos)
			cost[2] = base_cost * 1.5  # ALUMINUM
			cost[1] = base_cost * 0.5  # URANIUM
		ShipInterior.ShipRoom.LAB:
			# Laboratório precisa de Urânio e Cristal
			cost[1] = base_cost  # URANIUM
			if level >= 3:
				cost[3] = base_cost * 0.5  # CRYSTAL
			else:
				cost[2] = base_cost  # ALUMINUM
		ShipInterior.ShipRoom.CARGO:
			# Carga precisa de Ferro e Alumínio
			cost[0] = base_cost * 1.5  # IRON
			cost[2] = base_cost * 1.5  # ALUMINUM
		ShipInterior.ShipRoom.QUARTERS:
			# Quartos precisam de Alumínio
			cost[2] = base_cost * 2  # ALUMINUM
		ShipInterior.ShipRoom.MESS_HALL:
			# Refeitório precisa de Alumínio e Ferro
			cost[2] = base_cost * 1.5  # ALUMINUM
			cost[0] = base_cost  # IRON
		ShipInterior.ShipRoom.BRIDGE:
			# Ponte precisa de Alumínio e Titânio (níveis altos)
			cost[2] = base_cost * 1.5  # ALUMINUM
			if level >= 4:
				cost[4] = base_cost * 0.5  # TITANIUM
			else:
				cost[0] = base_cost  # IRON
	
	return cost

func get_upgrade_benefit() -> String:
	"""Retorna descrição do benefício do upgrade"""
	match room_type:
		ShipInterior.ShipRoom.CARGO:
			return "Capacity: +" + str(level * 10) + "%"
		ShipInterior.ShipRoom.ENGINE:
			return "Fuel Efficiency: +" + str(level * 5) + "%"
		ShipInterior.ShipRoom.MEDICAL:
			return "Crew Recovery: +" + str(level * 10) + "%"
		ShipInterior.ShipRoom.MESS_HALL:
			return "Oxygen Efficiency: +" + str(level * 5) + "%"
		ShipInterior.ShipRoom.QUARTERS:
			return "Crew Capacity: +" + str(level)
		ShipInterior.ShipRoom.LAB:
			return "Research Speed: +" + str(level * 10) + "%"
		ShipInterior.ShipRoom.BRIDGE:
			return "Navigation Speed: +" + str(level * 5) + "%"
		_:
			return ""

func get_upgrade_cost_string() -> String:
	"""Retorna string descritiva do custo de upgrade"""
	var cost = get_upgrade_cost()
	var cost_strings = []
	for mat_type in cost:
		var mat_name = MaterialType.get_type_name(int(mat_type))
		cost_strings.append(mat_name + ": " + str(int(cost[mat_type])))
	return ", ".join(cost_strings)

func apply_upgrade_benefits(ship: Ship):
	"""Aplica os benefícios do upgrade à nave"""
	match room_type:
		ShipInterior.ShipRoom.CARGO:
			ship.max_materials = 200.0 + (level - 1) * 50.0
		ShipInterior.ShipRoom.ENGINE:
			ship.fuel_efficiency = 1.0 + (level - 1) * 0.05
		ShipInterior.ShipRoom.MEDICAL:
			# Benefício aplicado quando tripulação é curada
			pass
		ShipInterior.ShipRoom.MESS_HALL:
			ship.oxygen_efficiency = 1.0 + (level - 1) * 0.05
		ShipInterior.ShipRoom.QUARTERS:
			# QUARTERS não mais aumenta max_crew (crescimento natural)
			# Pode ser usado para outros benefícios no futuro
			pass
		ShipInterior.ShipRoom.LAB:
			# Benefício aplicado em pesquisas futuras
			pass
		ShipInterior.ShipRoom.BRIDGE:
			# Benefício aplicado em navegação
			pass

func can_upgrade() -> bool:
	"""Verifica se pode fazer upgrade"""
	return level < max_level
