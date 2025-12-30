extends RefCounted
class_name Planet
## Representa um planeta gerado proceduralmente

enum PlanetType {
	ROCKY,      # Rochoso
	ICE,        # Gélido
	GAS,        # Gasoso
	TOXIC,      # Tóxico
	DESERT,     # Deserto
	OCEAN,      # Oceânico
	VOLCANIC,   # Vulcânico
	EXOTIC,     # Exótico
	HABITATED,  # Habitado
	DEAD,       # Morto
	ASTEROID,   # Asteroide
	CRYSTAL     # Cristal
}

var name: String
var type: PlanetType
var sector: int

# Recursos disponíveis
var fuel_deposits: float = 0.0
var oxygen_deposits: float = 0.0

# Materiais disponíveis (Dictionary de MaterialType -> amount)
var material_deposits: Dictionary = {}

# Características
var risk_level: int = 1  # 1-5 (1 = seguro, 5 = extremamente perigoso)
var has_special_event: bool = false
var special_event_type: String = ""

# Planetas complexos
var zones: Array[String] = []  # Zonas exploráveis (ex: "Surface", "Underground", "Atmosphere")
var atmospheric_conditions: String = ""  # Condições atmosféricas
var has_ruins: bool = false  # Possui ruínas antigas
var special_resources: Array[String] = []  # Recursos especiais únicos

# Descrição gerada
var description: String = ""

func _init():
	pass

func get_type_name() -> String:
	match type:
		PlanetType.ROCKY:
			return "Rocky"
		PlanetType.ICE:
			return "Ice"
		PlanetType.GAS:
			return "Gas"
		PlanetType.TOXIC:
			return "Toxic"
		PlanetType.DESERT:
			return "Desert"
		PlanetType.OCEAN:
			return "Ocean"
		PlanetType.VOLCANIC:
			return "Volcanic"
		PlanetType.EXOTIC:
			return "Exotic"
		PlanetType.HABITATED:
			return "Habitated"
		PlanetType.DEAD:
			return "Dead"
		PlanetType.ASTEROID:
			return "Asteroid"
		PlanetType.CRYSTAL:
			return "Crystal"
		_:
			return "Unknown"

func get_risk_description() -> String:
	match risk_level:
		1:
			return "Safe"
		2:
			return "Low Risk"
		3:
			return "Moderate Risk"
		4:
			return "High Risk"
		5:
			return "Extreme Risk"
		_:
			return "Unknown"

