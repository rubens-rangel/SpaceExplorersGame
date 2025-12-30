extends Control
## Cena principal do espaço - navegação e exploração com HUD visual

@onready var space_view = $SpaceView
@onready var stars_node = $SpaceView/Stars
@onready var ship_node = $SpaceView/Ship
@onready var planets_node = $SpaceView/Planets
@onready var star_systems_node = $SpaceView/StarSystems
@onready var current_planet_node = $SpaceView/Planets/CurrentPlanet
@onready var sector_map_node = $SpaceView/SectorMap

# HUD Elements
@onready var fuel_icon = $UIOverlay/HUD/ResourcesContainer/FuelRow/FuelIcon
@onready var fuel_label = $UIOverlay/HUD/ResourcesContainer/FuelRow/FuelLabel
@onready var oxygen_icon = $UIOverlay/HUD/ResourcesContainer/OxygenRow/OxygenIcon
@onready var oxygen_label = $UIOverlay/HUD/ResourcesContainer/OxygenRow/OxygenLabel
@onready var materials_icon = $UIOverlay/HUD/ResourcesContainer/MaterialsRow/MaterialsIcon
@onready var materials_label = $UIOverlay/HUD/ResourcesContainer/MaterialsRow/MaterialsLabel
@onready var integrity_icon = $UIOverlay/HUD/ResourcesContainer/IntegrityRow/IntegrityIcon
@onready var integrity_label = $UIOverlay/HUD/ResourcesContainer/IntegrityRow/IntegrityLabel
@onready var crew_icon = $UIOverlay/HUD/ResourcesContainer/CrewRow/CrewIcon
@onready var crew_label = $UIOverlay/HUD/ResourcesContainer/CrewRow/CrewLabel

# Info Panels
@onready var sector_label = $UIOverlay/SectorInfo
@onready var planet_name_label = $UIOverlay/PlanetInfoPanel/PlanetName
@onready var planet_type_label = $UIOverlay/PlanetInfoPanel/PlanetType
@onready var risk_label = $UIOverlay/PlanetInfoPanel/RiskLabel
@onready var resources_info = $UIOverlay/PlanetInfoPanel/ResourcesInfo

# Buttons
@onready var explore_button = $UIOverlay/ActionsPanel/ExplorePlanetButton
@onready var menu_button = $UIOverlay/ActionsPanel/MenuButton
@onready var game_over_label = $UIOverlay/GameOverLabel

var game_manager: GameManager
var planet_generator: PlanetGenerator
var current_system: StarSystem = null  # Sistema atual onde a nave está
var available_systems: Array[StarSystem] = []  # Sistemas disponíveis para escolha no nível atual
var path_taken: Array[StarSystem] = []  # Caminho que o jogador escolheu (linear)
var root_systems: Array[StarSystem] = []  # Sistemas raiz iniciais
var hovered_system: StarSystem = null
var next_system_id: int = 0  # Próximo ID disponível para novos sistemas

func _ready():
	# Obtém GameManager (AutoLoad)
	game_manager = GameManager
	planet_generator = PlanetGenerator.new()
	
	# Inicializa ícones do HUD
	_setup_hud_icons()
	
	# Cria estrelas de fundo
	_create_stars()
	
	# Cria visualização da nave
	_create_ship_visual()
	
	# Conecta sinais
	game_manager.resources_changed.connect(_update_ui)
	game_manager.crew_changed.connect(_update_ui)
	game_manager.ship_integrity_changed.connect(_update_ui)
	game_manager.game_over.connect(_on_game_over)
	
	# Gera estrutura hierárquica de sistemas estelares
	_build_star_system_hierarchy()
	
	# Inicializa com os sistemas raiz disponíveis
	available_systems = root_systems.duplicate()
	
	# Garante que o SpaceView pode receber input (mesmo sendo Node2D, os Area2D dentro devem funcionar)
	# Mas vamos adicionar um método alternativo de detecção de clique
	set_process_input(true)
	
	_update_ui()

func _setup_hud_icons():
	"""Configura os ícones do HUD"""
	fuel_icon.texture = IconGenerator.create_fuel_icon()
	fuel_icon.custom_minimum_size = Vector2(24, 24)
	
	oxygen_icon.texture = IconGenerator.create_oxygen_icon()
	oxygen_icon.custom_minimum_size = Vector2(24, 24)
	
	materials_icon.texture = IconGenerator.create_materials_icon()
	materials_icon.custom_minimum_size = Vector2(24, 24)
	
	integrity_icon.texture = IconGenerator.create_integrity_icon()
	integrity_icon.custom_minimum_size = Vector2(24, 24)
	
	crew_icon.texture = IconGenerator.create_crew_icon()
	crew_icon.custom_minimum_size = Vector2(24, 24)

func _create_stars():
	"""Cria estrelas animadas no fundo"""
	var viewport_size = get_viewport_rect().size
	for i in range(200):
		var star = ColorRect.new()
		star.size = Vector2(randf_range(1, 2), randf_range(1, 2))
		star.color = Color(1, 1, 1, randf_range(0.4, 0.9))
		star.position = Vector2(
			randf() * viewport_size.x,
			randf() * viewport_size.y
		)
		stars_node.add_child(star)
		
		# Adiciona animação de brilho
		var tween = create_tween()
		tween.set_loops()
		tween.tween_property(star, "modulate:a", 0.2, randf_range(0.8, 2.5))
		tween.tween_property(star, "modulate:a", 0.9, randf_range(0.8, 2.5))

func _create_ship_visual():
	"""Cria visualização da nave no espaço"""
	# Remove nave anterior se existir
	for child in ship_node.get_children():
		child.queue_free()
	
	var ship_sprite = Node2D.new()
	ship_sprite.position = Vector2(150, get_viewport_rect().size.y / 2)
	
	# Corpo da nave (triângulo)
	var ship_body = Polygon2D.new()
	var points = PackedVector2Array([
		Vector2(0, -20),  # Topo
		Vector2(-15, 20),  # Esquerda
		Vector2(15, 20)   # Direita
	])
	ship_body.polygon = points
	ship_body.color = Color(0.6, 0.7, 0.9)
	
	# Detalhes da nave
	var detail1 = Polygon2D.new()
	var detail_points = PackedVector2Array([
		Vector2(-8, 0),
		Vector2(8, 0),
		Vector2(0, 15)
	])
	detail1.polygon = detail_points
	detail1.color = Color(0.4, 0.5, 0.7)
	
	# Propulsores
	var thruster1 = ColorRect.new()
	thruster1.size = Vector2(4, 8)
	thruster1.position = Vector2(-10, 20)
	thruster1.color = Color(1.0, 0.6, 0.2)
	
	var thruster2 = ColorRect.new()
	thruster2.size = Vector2(4, 8)
	thruster2.position = Vector2(6, 20)
	thruster2.color = Color(1.0, 0.6, 0.2)
	
	ship_sprite.add_child(ship_body)
	ship_sprite.add_child(detail1)
	ship_sprite.add_child(thruster1)
	ship_sprite.add_child(thruster2)
	
	# Animação de propulsores
	var tween1 = create_tween()
	tween1.set_loops()
	tween1.tween_property(thruster1, "modulate:a", 0.3, 0.3)
	tween1.tween_property(thruster1, "modulate:a", 1.0, 0.3)
	
	var tween2 = create_tween()
	tween2.set_loops()
	tween2.tween_property(thruster2, "modulate:a", 0.3, 0.3)
	tween2.tween_property(thruster2, "modulate:a", 1.0, 0.3)
	
	ship_node.add_child(ship_sprite)

func _build_star_system_hierarchy():
	"""Constrói a estrutura hierárquica: múltiplos sistemas -> alguns têm subsistemas"""
	# Limpa sistemas anteriores
	root_systems.clear()
	for child in star_systems_node.get_children():
		child.queue_free()
	
	var viewport_size = get_viewport_rect().size
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	
	# Inicializa contador de IDs
	next_system_id = 0
	
	# Gera 6 sistemas raiz (nível 1) - mais sistemas na tela
	var num_root_systems = 6
	for i in range(num_root_systems):
		var x_pos = viewport_size.x * (0.15 + (i % 3) * 0.35)  # 2 linhas de 3
		var y_pos = viewport_size.y * (0.3 + (i / 3) * 0.4)  # Distribui em 2 linhas
		var system = StarSystem.new(next_system_id, Vector2(x_pos, y_pos))
		_generate_system_resources(system, game_manager.current_sector + i)
		root_systems.append(system)
		next_system_id += 1
	
	# O terceiro sistema (índice 2) tem 2 subsistemas (nível 2)
	var system_with_subsystems = root_systems[2]
	
	for j in range(2):
		var sub_x = system_with_subsystems.position.x + (j - 0.5) * 120.0
		var sub_y = system_with_subsystems.position.y + 120.0
		var subsystem = StarSystem.new(next_system_id, Vector2(sub_x, sub_y))
		_generate_system_resources(subsystem, game_manager.current_sector + 10 + j)
		system_with_subsystems.add_subsystem(subsystem)
		next_system_id += 1
		
		# Cada subsistema tem 1 sistema filho (nível 3)
		var subsub_x = subsystem.position.x
		var subsub_y = subsystem.position.y + 100.0
		var subsubsystem = StarSystem.new(next_system_id, Vector2(subsub_x, subsub_y))
		_generate_system_resources(subsubsystem, game_manager.current_sector + 20 + j)
		subsystem.add_subsystem(subsubsystem)
		next_system_id += 1
	
	# Renderiza todos os sistemas
	for system in root_systems:
		_render_system_tree(system, 0)

func _generate_system_resources(system: StarSystem, sector: int):
	"""Gera recursos para um sistema baseado no setor"""
	var rng = RandomNumberGenerator.new()
	rng.seed = hash(str(sector))
	
	var fuel = rng.randf_range(20, 50)
	var oxygen = rng.randf_range(15, 40)
	var materials: Dictionary = {}
	
	# Gera alguns materiais aleatórios
	var num_materials = rng.randi_range(2, 4)
	for i in range(num_materials):
		var mat_type = rng.randi() % 5  # 0-4 tipos de material
		var amount = rng.randf_range(10, 30)
		materials[mat_type] = amount
	
	var risk = rng.randi_range(1, 5)
	system.set_resources(fuel, oxygen, materials)
	system.risk_level = risk

func _render_system_tree(system: StarSystem, depth: int):
	"""Renderiza recursivamente uma árvore de sistemas"""
	_create_star_system_visual(system, depth)
	
	# Desenha linhas conectando aos subsistemas
	for subsystem in system.subsystems:
		_draw_connection_line(system, subsystem)
		_render_system_tree(subsystem, depth + 1)

func _draw_connection_line(parent: StarSystem, child: StarSystem):
	"""Desenha uma linha conectando um sistema pai ao filho"""
	# Remove linha anterior se existir
	var existing_line = star_systems_node.get_node_or_null("Connection_" + str(parent.id) + "_to_" + str(child.id))
	if existing_line:
		existing_line.queue_free()
	
	var line = Line2D.new()
	# Linha em coordenadas globais (adiciona ao StarSystems node, não ao container individual)
	line.add_point(parent.position)
	line.add_point(child.position)
	line.width = 2.5  # Linha mais grossa
	line.default_color = Color(0.6, 0.8, 1.0, 0.6)  # Azul claro mais visível
	
	# Adiciona ao nó de sistemas (coordenadas globais)
	line.name = "Connection_" + str(parent.id) + "_to_" + str(child.id)
	line.z_index = -1  # Atrás dos sistemas
	star_systems_node.add_child(line)

func _create_star_system_visual(system: StarSystem, depth: int):
	"""Cria a visualização de um sistema estelar (estático, clicável)"""
	var system_container = Area2D.new()
	system_container.position = system.position
	system_container.name = "StarSystem_" + str(system.id)
	
	# IMPORTANTE: Configura o Area2D para receber input
	system_container.input_pickable = true
	system_container.monitorable = true
	system_container.monitoring = false
	
	# Adiciona CollisionShape2D PRIMEIRO (área clicável)
	var collision = CollisionShape2D.new()
	var shape = CircleShape2D.new()
	var clickable_radius = 18.0  # Área clicável fixa e maior que o sol
	shape.radius = clickable_radius
	collision.shape = shape
	system_container.add_child(collision)
	
	# Cria o sol visual (menor)
	var sun = _create_clickable_sun_sprite(system, depth)
	system_container.add_child(sun)
	
	# Adiciona label com ID do sistema (melhor visibilidade)
	var label = Label.new()
	label.text = "S" + str(system.id)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.position = Vector2(-12, 18)  # Abaixo do sol
	# Texto com contorno para melhor legibilidade
	label.add_theme_color_override("font_color", Color.WHITE)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 2)
	label.add_theme_font_size_override("font_size", 12)  # Fonte maior
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE  # Não bloqueia input
	system_container.add_child(label)
	
	# Conecta sinais
	system_container.input_event.connect(_on_system_input.bind(system))
	system_container.mouse_entered.connect(_on_system_hover.bind(system))
	system_container.mouse_exited.connect(_on_system_unhover)
	
	star_systems_node.add_child(system_container)

func _create_clickable_sun_sprite(system: StarSystem, depth: int) -> Node2D:
	"""Cria o sprite de uma estrela/sol (menor, estático)"""
	var container = Node2D.new()
	var color = system.star_color
	
	# Tamanho fixo (não diminui mais com profundidade para melhor visibilidade)
	var base_radius = 14.0  # Tamanho fixo e maior
	
	# Brilho externo (aura maior)
	var outer_glow = Polygon2D.new()
	var outer_points = PackedVector2Array()
	var segments = 32  # Mais segmentos para melhor qualidade
	for i in range(segments + 1):
		var angle = (i * TAU) / segments
		outer_points.append(Vector2(cos(angle), sin(angle)) * (base_radius + 6))
	outer_glow.polygon = outer_points
	outer_glow.color = Color(color.r, color.g, color.b, 0.2)
	container.add_child(outer_glow)
	
	# Brilho médio
	var glow = Polygon2D.new()
	var glow_points = PackedVector2Array()
	for i in range(segments + 1):
		var angle = (i * TAU) / segments
		glow_points.append(Vector2(cos(angle), sin(angle)) * (base_radius + 3))
	glow.polygon = glow_points
	glow.color = Color(color.r, color.g, color.b, 0.5)
	
	# Círculo principal do sol (mais vibrante)
	var sun_circle = Polygon2D.new()
	var points = PackedVector2Array()
	for i in range(segments + 1):
		var angle = (i * TAU) / segments
		points.append(Vector2(cos(angle), sin(angle)) * base_radius)
	sun_circle.polygon = points
	# Cor mais saturada e brilhante
	sun_circle.color = Color(color.r * 1.2, color.g * 1.2, color.b * 1.2).clamp()
	
	container.add_child(glow)
	container.add_child(sun_circle)
	
	# Adiciona indicador de risco (anel externo mais visível)
	if system.risk_level >= 4:
		var risk_indicator = Polygon2D.new()
		var risk_points = PackedVector2Array()
		var risk_radius = base_radius + 5
		for i in range(segments + 1):
			var angle = (i * TAU) / segments
			risk_points.append(Vector2(cos(angle), sin(angle)) * risk_radius)
		risk_indicator.polygon = risk_points
		risk_indicator.color = Color(1.0, 0.3, 0.3, 0.4)  # Vermelho mais visível
		container.add_child(risk_indicator)
	
	return container

func _input(event: InputEvent):
	"""Captura input global para detectar cliques em sistemas"""
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var mouse_pos = get_global_mouse_position()
		# Converte para coordenadas do SpaceView
		var space_pos = space_view.to_local(mouse_pos)
		
		# Verifica se clicou em algum sistema disponível
		for system in available_systems:
			var system_container = star_systems_node.get_node_or_null("StarSystem_" + str(system.id))
			if system_container:
				var distance = space_pos.distance_to(system.position)
				if distance <= 20.0:  # Raio de clique
					_select_system(system)
					return

func _on_system_input(_viewport: Node, event: InputEvent, _shape_idx: int, system: StarSystem):
	"""Chamado quando há input em um sistema (método alternativo)"""
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_select_system(system)

func _select_system(system: StarSystem):
	"""Seleciona um sistema para explorar"""
	# Só permite selecionar sistemas disponíveis
	if not system in available_systems:
		game_over_label.text = "System not available! Choose from available systems."
		return
	
	# Adiciona ao caminho
	path_taken.append(system)
	current_system = system
	
	# Atualiza sistemas disponíveis para os subsistemas do selecionado
	available_systems = system.subsystems.duplicate()
	
	# Se não houver subsistemas, gera novos sistemas dinamicamente
	if available_systems.is_empty():
		_generate_new_systems_for_path(system)
	
	if available_systems.is_empty():
		# Não deveria acontecer, mas caso aconteça
		game_over_label.text = "System " + str(system.id) + " selected!"
	else:
		game_over_label.text = "System " + str(system.id) + " selected! " + str(available_systems.size()) + " new systems available."
	
	explore_button.disabled = false
	_update_ui()
	_update_selection_visual()

func _generate_new_systems_for_path(parent_system: StarSystem):
	"""Gera novos sistemas quando o caminho termina"""
	var viewport_size = get_viewport_rect().size
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	
	# Gera 2-3 novos sistemas a partir do sistema atual
	var num_new_systems = rng.randi_range(2, 3)
	var base_angle = rng.randf() * TAU  # Ângulo base aleatório
	
	for i in range(num_new_systems):
		# Posiciona os novos sistemas em um arco ao redor do sistema pai
		var angle = base_angle + (i * TAU / num_new_systems) + rng.randf_range(-0.3, 0.3)
		var distance = 150.0 + rng.randf_range(-30, 30)  # Distância do sistema pai
		
		var new_x = parent_system.position.x + cos(angle) * distance
		var new_y = parent_system.position.y + sin(angle) * distance
		
		# Garante que está dentro da viewport
		new_x = clamp(new_x, viewport_size.x * 0.1, viewport_size.x * 0.9)
		new_y = clamp(new_y, viewport_size.y * 0.1, viewport_size.y * 0.9)
		
		var new_system = StarSystem.new(next_system_id, Vector2(new_x, new_y))
		_generate_system_resources(new_system, game_manager.current_sector + path_taken.size() * 10 + i)
		parent_system.add_subsystem(new_system)
		available_systems.append(new_system)
		
		# Renderiza o novo sistema
		_create_star_system_visual(new_system, path_taken.size())
		_draw_connection_line(parent_system, new_system)
		
		next_system_id += 1

func _on_system_hover(system: StarSystem):
	"""Chamado quando o mouse passa sobre um sistema"""
	if system in available_systems:
		hovered_system = system
		_update_hover_visual()

func _on_system_unhover():
	"""Chamado quando o mouse sai de um sistema"""
	hovered_system = null
	_update_hover_visual()

func _update_selection_visual():
	"""Atualiza indicador visual de seleção"""
	# Remove seleções anteriores
	for system_container in star_systems_node.get_children():
		for child in system_container.get_children():
			if child.name.begins_with("SelectionIndicator"):
				child.queue_free()
	
	# Adiciona indicador no sistema atual
	if current_system:
		var system_container = star_systems_node.get_node_or_null("StarSystem_" + str(current_system.id))
		if system_container:
			var indicator = _create_selection_indicator()
			indicator.name = "SelectionIndicator"
			system_container.add_child(indicator)
	
	# Esconde sistemas que não estão disponíveis
	for system_container in star_systems_node.get_children():
		var system_id = int(system_container.name.split("_")[1])
		var system = _find_system_by_id(system_id)
		if system:
			# Se não está no caminho e não está disponível, esconde
			var is_in_path = system in path_taken
			var is_available = system in available_systems
			var should_show = is_in_path or is_available
			
			system_container.visible = should_show

func _find_system_by_id(id: int) -> StarSystem:
	"""Encontra um sistema pelo ID na hierarquia"""
	for system in root_systems:
		var found = _find_system_recursive(system, id)
		if found:
			return found
	return null

func _find_system_recursive(system: StarSystem, id: int) -> StarSystem:
	"""Busca recursiva de sistema"""
	if system.id == id:
		return system
	for subsystem in system.subsystems:
		var found = _find_system_recursive(subsystem, id)
		if found:
			return found
	return null

func _update_hover_visual():
	"""Atualiza indicador visual de hover"""
	# Remove hovers anteriores
	for system_container in star_systems_node.get_children():
		for child in system_container.get_children():
			if child.name.begins_with("HoverIndicator"):
				child.queue_free()
	
	# Adiciona indicador no hover atual (se disponível e não selecionado)
	if hovered_system and hovered_system != current_system and hovered_system in available_systems:
		var system_container = star_systems_node.get_node_or_null("StarSystem_" + str(hovered_system.id))
		if system_container:
			var indicator = _create_hover_indicator()
			indicator.name = "HoverIndicator"
			system_container.add_child(indicator)

func _create_selection_indicator() -> Node2D:
	"""Cria um indicador de seleção ao redor do sistema"""
	var container = Node2D.new()
	
	# Círculo externo pulsante
	var outer_circle = Line2D.new()
	var points = PackedVector2Array()
	var segments = 32
	var radius = 20.0  # Maior para melhor visibilidade
	for i in range(segments + 1):
		var angle = (i * TAU) / segments
		points.append(Vector2(cos(angle), sin(angle)) * radius)
	outer_circle.points = points
	outer_circle.width = 3.0
	outer_circle.default_color = Color(0.2, 1.0, 0.2, 0.6)  # Verde translúcido
	container.add_child(outer_circle)
	
	# Círculo interno sólido
	var inner_circle = Line2D.new()
	var inner_points = PackedVector2Array()
	for i in range(segments + 1):
		var angle = (i * TAU) / segments
		inner_points.append(Vector2(cos(angle), sin(angle)) * (radius - 3))
	inner_circle.points = inner_points
	inner_circle.width = 2.5
	inner_circle.default_color = Color(0.3, 1.0, 0.3, 1.0)  # Verde brilhante sólido
	container.add_child(inner_circle)
	
	return container

func _create_hover_indicator() -> Node2D:
	"""Cria um indicador de hover ao redor do sistema"""
	var container = Node2D.new()
	
	var circle = Line2D.new()
	var points = PackedVector2Array()
	var segments = 32
	var radius = 19.0  # Maior para melhor visibilidade
	for i in range(segments + 1):
		var angle = (i * TAU) / segments
		points.append(Vector2(cos(angle), sin(angle)) * radius)
	circle.points = points
	circle.width = 2.5
	circle.default_color = Color(1.0, 0.9, 0.3, 0.9)  # Amarelo dourado mais visível
	
	container.add_child(circle)
	return container

func _create_planet_sprite(planet: Planet) -> Node2D:
	"""Cria um sprite visual para o planeta baseado no tipo"""
	var container = Node2D.new()
	var viewport_size = get_viewport_rect().size
	container.position = Vector2(viewport_size.x * 0.7, viewport_size.y / 2.0)
	
	# Cria círculo base do planeta
	var planet_circle = _create_circle_sprite(planet)
	container.add_child(planet_circle)
	
	# Adiciona detalhes baseado no tipo
	_add_planet_details(container, planet)
	
	return container

func _create_circle_sprite(planet: Planet) -> Node2D:
	"""Cria um círculo colorido representando o planeta"""
	var size = 100.0 + (planet.risk_level * 8)
	
	# Cria círculo usando Polygon2D
	var polygon = Polygon2D.new()
	var points = PackedVector2Array()
	var segments = 32
	for i in range(segments + 1):
		var angle = (i * TAU) / segments
		points.append(Vector2(cos(angle), sin(angle)) * size)
	polygon.polygon = points
	
	# Define cor baseado no tipo de planeta
	var color = _get_planet_color(planet.type)
	polygon.color = color
	
	# Adiciona borda
	var outline = Polygon2D.new()
	var outline_points = PackedVector2Array()
	for i in range(segments + 1):
		var angle = (i * TAU) / segments
		outline_points.append(Vector2(cos(angle), sin(angle)) * (size + 3))
	outline.polygon = outline_points
	outline.color = Color(color.r * 0.7, color.g * 0.7, color.b * 0.7, 1.0)
	
	var container = Node2D.new()
	container.add_child(outline)
	container.add_child(polygon)
	
	return container

func _get_planet_color(type: Planet.PlanetType) -> Color:
	"""Retorna cor baseada no tipo de planeta"""
	match type:
		Planet.PlanetType.ROCKY:
			return Color(0.6, 0.5, 0.4)
		Planet.PlanetType.ICE:
			return Color(0.8, 0.9, 1.0)
		Planet.PlanetType.GAS:
			return Color(0.4, 0.6, 0.9)
		Planet.PlanetType.TOXIC:
			return Color(0.5, 0.8, 0.3)
		Planet.PlanetType.DESERT:
			return Color(0.9, 0.7, 0.4)
		Planet.PlanetType.OCEAN:
			return Color(0.2, 0.4, 0.8)
		Planet.PlanetType.VOLCANIC:
			return Color(0.8, 0.3, 0.2)
		Planet.PlanetType.EXOTIC:
			return Color(0.8, 0.2, 0.8)
		Planet.PlanetType.HABITATED:
			return Color(0.3, 0.8, 0.5)
		Planet.PlanetType.DEAD:
			return Color(0.3, 0.3, 0.3)
		Planet.PlanetType.ASTEROID:
			return Color(0.7, 0.6, 0.5)
		Planet.PlanetType.CRYSTAL:
			return Color(0.6, 0.8, 1.0)
		_:
			return Color(0.5, 0.5, 0.5)

func _add_planet_details(container: Node2D, planet: Planet):
	"""Adiciona detalhes visuais ao planeta"""
	# Adiciona pontos de luz (estrelas próximas)
	for i in range(3):
		var star = ColorRect.new()
		star.size = Vector2(2, 2)
		star.color = Color(1, 1, 1, 0.8)
		var angle = (i * TAU) / 3
		var distance = 70.0
		star.position = Vector2(cos(angle), sin(angle)) * distance - Vector2(1, 1)
		container.add_child(star)
	
	# Adiciona indicador de risco (aura colorida)
	if planet.risk_level >= 4:
		var risk_aura = Polygon2D.new()
		var points = PackedVector2Array()
		var segments = 16
		var radius = 60.0
		for i in range(segments + 1):
			var angle = (i * TAU) / segments
			points.append(Vector2(cos(angle), sin(angle)) * radius)
		risk_aura.polygon = points
		risk_aura.color = Color(1.0, 0.2, 0.2, 0.3)
		container.add_child(risk_aura)
		
		# Animação pulsante para risco alto
		var tween = create_tween()
		tween.set_loops()
		tween.tween_property(risk_aura, "modulate:a", 0.1, 1.0)
		tween.tween_property(risk_aura, "modulate:a", 0.4, 1.0)

func _update_sector_map():
	"""Atualiza o mapa de setores disponíveis"""
	# Remove setores anteriores
	for child in sector_map_node.get_children():
		child.queue_free()
	
	var viewport_size = get_viewport_rect().size
	var current_sector = game_manager.current_sector
	
	# Mostra setor atual e próximos 3 setores
	for i in range(4):
		var sector_num = current_sector + i
		var sector_marker = _create_sector_marker(sector_num, i)
		sector_marker.position = Vector2(
			viewport_size.x * 0.1 + (i * 60),
			viewport_size.y * 0.15
		)
		sector_map_node.add_child(sector_marker)

func _create_sector_marker(sector_num: int, offset: int) -> Node2D:
	"""Cria um marcador de setor no mapa"""
	var container = Node2D.new()
	
	# Círculo do setor
	var circle = Polygon2D.new()
	var points = PackedVector2Array()
	var segments = 16
	var radius = 15.0
	for i in range(segments + 1):
		var angle = (i * TAU) / segments
		points.append(Vector2(cos(angle), sin(angle)) * radius)
	circle.polygon = points
	
	if offset == 0:
		circle.color = Color(0.2, 0.8, 0.2)  # Setor atual - verde
	else:
		circle.color = Color(0.5, 0.5, 0.5)  # Setores futuros - cinza
	
	container.add_child(circle)
	
	# Número do setor
	var label = Label.new()
	label.text = str(sector_num)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.position = Vector2(-10, -8)
	label.add_theme_color_override("font_color", Color.WHITE)
	label.add_theme_font_size_override("font_size", 12)
	container.add_child(label)
	
	return container

func _update_ui():
	"""Atualiza toda a UI"""
	if not game_manager or not game_manager.ship:
		return
	
	var ship = game_manager.ship
	
	# Atualiza HUD com ícones
	fuel_label.text = str(int(ship.fuel)) + "/" + str(int(ship.max_fuel))
	oxygen_label.text = str(int(ship.oxygen)) + "/" + str(int(ship.max_oxygen))
	var total_materials = ship.get_total_materials()
	materials_label.text = str(int(total_materials)) + "/" + str(int(ship.max_materials))
	integrity_label.text = str(int(ship.integrity)) + "/" + str(int(ship.max_integrity))
	crew_label.text = str(ship.get_alive_crew_count()) + "/" + str(ship.max_crew)
	
	# Cores de alerta para recursos baixos
	if ship.fuel < ship.max_fuel * 0.3:
		fuel_label.add_theme_color_override("font_color", Color(1, 0.3, 0.3))
	else:
		fuel_label.add_theme_color_override("font_color", Color.WHITE)
	
	if ship.oxygen < ship.max_oxygen * 0.3:
		oxygen_label.add_theme_color_override("font_color", Color(1, 0.3, 0.3))
	else:
		oxygen_label.add_theme_color_override("font_color", Color.WHITE)
	
	if ship.integrity < ship.max_integrity * 0.3:
		integrity_label.add_theme_color_override("font_color", Color(1, 0.3, 0.3))
	else:
		integrity_label.add_theme_color_override("font_color", Color.WHITE)
	
	# Atualiza setor
	sector_label.text = "Sector: " + str(game_manager.current_sector)
	
	# Atualiza informações do sistema atual
	if current_system:
		planet_name_label.text = "System " + str(current_system.id)
		planet_type_label.text = "Star System"
		
		var risk_color = Color.WHITE
		match current_system.risk_level:
			1, 2:
				risk_color = Color(0.3, 1.0, 0.3)
			3:
				risk_color = Color(1.0, 1.0, 0.3)
			4, 5:
				risk_color = Color(1.0, 0.3, 0.3)
		
		risk_label.text = "Risk: " + str(current_system.risk_level)
		risk_label.add_theme_color_override("font_color", risk_color)
		
		# Atualiza recursos do sistema
		_update_system_resources_display()
	else:
		planet_name_label.text = "Select a System"
		planet_type_label.text = "Click on an available system"
		risk_label.text = ""
	
	# Desabilita botões se recursos críticos acabaram
	if ship.fuel <= 0 or ship.oxygen <= 0:
		explore_button.disabled = true
	else:
		if current_system:
			explore_button.disabled = false
		else:
			explore_button.disabled = true

func _update_system_resources_display():
	"""Atualiza a exibição de recursos do sistema"""
	# Remove labels anteriores
	for child in resources_info.get_children():
		child.queue_free()
	
	if not current_system or not current_system.resources.has("fuel"):
		return
	
	# Adiciona informações de recursos
	var fuel_info = Label.new()
	fuel_info.text = "Fuel: " + str(int(current_system.resources.fuel))
	resources_info.add_child(fuel_info)
	
	var oxygen_info = Label.new()
	oxygen_info.text = "Oxygen: " + str(int(current_system.resources.oxygen))
	resources_info.add_child(oxygen_info)
	
	# Mostra materiais específicos
	var materials_label = Label.new()
	materials_label.text = "Materials:"
	resources_info.add_child(materials_label)
	
	if current_system.resources.has("materials"):
		for material_type in current_system.resources.materials:
			var amount = current_system.resources.materials[material_type]
			var mat_name = MaterialType.get_type_name(int(material_type))
			var mat_info = Label.new()
			mat_info.text = "  " + mat_name + ": " + str(int(amount))
			mat_info.add_theme_color_override("font_color", MaterialType.get_type_color(int(material_type)))
			mat_info.add_theme_font_size_override("font_size", 11)
			resources_info.add_child(mat_info)

func _on_explore_planet_button_pressed():
	"""Coleta recursos do sistema atual"""
	if not current_system:
		return
	
	var ship = game_manager.ship
	
	if ship.fuel < 5:
		game_over_label.text = "Not enough fuel to explore!"
		return
	
	ship.consume_fuel(5)
	ship.pass_time(0.5)
	
	if not current_system.resources.has("fuel"):
		return
	
	var risk_multiplier = 1.0 - (current_system.risk_level * 0.1)
	var fuel_collected = current_system.resources.fuel * risk_multiplier
	var oxygen_collected = current_system.resources.oxygen * risk_multiplier
	
	ship.add_fuel(fuel_collected)
	ship.add_oxygen(oxygen_collected)
	
	# Coleta materiais específicos
	if current_system.resources.has("materials"):
		for material_type in current_system.resources.materials:
			var amount = current_system.resources.materials[material_type] * risk_multiplier
			ship.add_material(material_type, amount)
			game_manager.discovery_system.record_resource_collected("materials", amount)
	
	# Registra recursos coletados
	game_manager.discovery_system.record_resource_collected("fuel", fuel_collected)
	game_manager.discovery_system.record_resource_collected("oxygen", oxygen_collected)
	
	if current_system.risk_level >= 3:
		var damage_chance = (current_system.risk_level - 2) * 0.15
		if randf() < damage_chance:
			var damage = current_system.risk_level * 2
			ship.damage_integrity(damage)
			game_over_label.text = "Exploration was dangerous! Ship took " + str(int(damage)) + " damage."
		else:
			game_over_label.text = "Resources collected successfully!"
	else:
		game_over_label.text = "Resources collected successfully!"
	
	_update_ui()

func _on_enter_ship_button_pressed():
	"""Muda para a cena do interior da nave"""
	get_tree().change_scene_to_file("res://scenes/ShipInteriorScene.tscn")

func _on_menu_button_pressed():
	"""Volta para o menu principal"""
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

func _on_game_over():
	"""Chamado quando o jogo termina"""
	game_over_label.text = "GAME OVER\n"
	var ship = game_manager.ship
	
	if ship.oxygen <= 0:
		game_over_label.text += "Oxygen depleted. All crew members perished."
	elif ship.integrity <= 0:
		game_over_label.text += "Ship integrity critical. Hull breach."
	elif ship.fuel <= 0:
		game_over_label.text += "Fuel exhausted. Stranded in space."
	
		explore_button.disabled = true
