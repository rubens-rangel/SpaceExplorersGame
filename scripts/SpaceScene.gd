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
var esc_menu: Panel = null  # Referência ao menu ESC
var path_taken: Array[StarSystem] = []  # Caminho que o jogador escolheu (linear)
var root_systems: Array[StarSystem] = []  # Sistemas raiz iniciais
var hovered_system: StarSystem = null
var next_system_id: int = 0  # Próximo ID disponível para novos sistemas
var is_navigating: bool = false  # Flag para animação de navegação
var base_zoom: float = 1.0  # Zoom base do SpaceView
var is_dragging: bool = false  # Flag para arrasto do mapa
var drag_start_position: Vector2 = Vector2.ZERO  # Posição inicial do arrasto
var materials_container: VBoxContainer = null  # Container para materiais individuais
var min_zoom: float = 0.2  # Zoom mínimo (mais afastado)
var max_zoom: float = 3.0  # Zoom máximo (mais próximo)
var zoom_speed: float = 0.1  # Velocidade do zoom
var is_dragging_left: bool = false  # Flag para arrasto com botão esquerdo (quando não clica em sistema)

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
	
	# Inicializa zoom e posição do SpaceView
	space_view.scale = Vector2(1.0, 1.0)
	space_view.position = Vector2.ZERO
	base_zoom = 1.0
	
	# Ajusta posição e transparência do painel de informações do sistema
	_adjust_system_info_panel()
	
	# Inicializa visualização de navegação
	_update_ui()
	_update_selection_visual()
	
	# Cria menu ESC
	_create_esc_menu()
	
	# Remove botão Main Menu da interface
	if menu_button:
		menu_button.visible = false

func _adjust_system_info_panel():
	"""Ajusta o painel de informações do sistema para canto superior direito com mais transparência"""
	var planet_info_panel = $UIOverlay/PlanetInfoPanel
	if planet_info_panel:
		# Move para canto superior direito - define anchors e offsets diretamente
		planet_info_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT, true)
		planet_info_panel.offset_left = -350
		planet_info_panel.offset_top = 20
		planet_info_panel.offset_right = -20
		planet_info_panel.offset_bottom = 300
		
		
		# Aumenta transparência do painel (modifica o modulate)
		planet_info_panel.modulate = Color(1.0, 1.0, 1.0, 0.7)  # 70% de opacidade
		
		# Tenta encontrar ou criar background para ajustar transparência
		var bg = planet_info_panel.get_node_or_null("Background")
		if not bg:
			# Cria background se não existir
			bg = ColorRect.new()
			bg.name = "Background"
			bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			planet_info_panel.add_child(bg)
			planet_info_panel.move_child(bg, 0)  # Move para primeiro (atrás)
		
		# Ajusta cor com mais transparência
		if bg is ColorRect:
			bg.color = Color(0.1, 0.1, 0.15, 0.5)  # Mais transparente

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
	"""Cria estrelas animadas no fundo (mais estrelas para sensação de espaço)"""
	var viewport_size = get_viewport_rect().size
	# Mais estrelas para dar sensação de espaço vasto
	for i in range(400):  # Aumentado de 200 para 400
		var star = ColorRect.new()
		star.size = Vector2(randf_range(1, 2), randf_range(1, 2))
		star.color = Color(1, 1, 1, randf_range(0.3, 0.8))
		# Distribui em área maior para dar sensação de espaço infinito
		star.position = Vector2(
			randf() * viewport_size.x * 3 - viewport_size.x,  # Área 3x maior
			randf() * viewport_size.y * 3 - viewport_size.y
		)
		star.name = "BackgroundStar_" + str(i)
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
	# NÃO define posição inicial - será controlada por _update_ship_position()
	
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

	# Nave inicialmente invisível até que um sistema seja selecionado
	ship_node.visible = false
	ship_node.position = Vector2.ZERO
	ship_node.z_index = 10  # Nave fica por cima dos sistemas/planetas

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
	
	# Gera 6 sistemas raiz (nível 1) - posições aleatórias para sensação de espaço natural
	var num_root_systems = 6
	for i in range(num_root_systems):
		# Posições aleatórias dentro de área maior para dar sensação de espaço natural
		var x_pos = viewport_size.x * 0.1 + rng.randf() * viewport_size.x * 0.8  # Distribuição aleatória
		var y_pos = viewport_size.y * 0.1 + rng.randf() * viewport_size.y * 0.8  # Distribuição aleatória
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
	"""Gera recursos para um sistema baseado no setor (incluindo novos materiais e raridade)"""
	var rng = RandomNumberGenerator.new()
	rng.seed = hash(str(sector))
	
	var fuel = rng.randf_range(20, 50)
	var oxygen = rng.randf_range(15, 40)
	var materials: Dictionary = {}
	
	# Probabilidades baseadas em raridade
	# Comum (70% chance por material)
	# Especial (25% chance)
	# Raro (10% chance)
	# Épico (3% chance)
	# Lendário (0.5% chance)
	
	var num_materials = rng.randi_range(3, 6)  # Mais materiais
	var materials_added = 0
	
	# Primeiro, garante alguns materiais comuns
	var common_materials = [MaterialType.Type.IRON, MaterialType.Type.URANIUM, MaterialType.Type.ALUMINUM, MaterialType.Type.COPPER]
	for i in range(min(2, num_materials)):
		if materials_added >= num_materials:
			break
		var mat_type = common_materials[rng.randi() % common_materials.size()]
		if not mat_type in materials:
			var amount = rng.randf_range(10, 30)
			materials[mat_type] = amount
			materials_added += 1
	
	# Depois, tenta adicionar materiais baseados em raridade
	for mat_type in range(MaterialType.Type.size()):
		if materials_added >= num_materials:
			break
		
		if mat_type in materials:  # Já foi adicionado
			continue
		
		var rarity = MaterialType.get_rarity(mat_type)
		var chance = 0.0
		match rarity:
			MaterialType.Rarity.COMMON:
				chance = 0.7
			MaterialType.Rarity.SPECIAL:
				chance = 0.25
			MaterialType.Rarity.RARE:
				chance = 0.10
			MaterialType.Rarity.EPIC:
				chance = 0.03
			MaterialType.Rarity.LEGENDARY:
				chance = 0.005
		
		# Aumenta chance de materiais raros em setores distantes
		if rarity >= MaterialType.Rarity.RARE:
			chance *= (1.0 + sector / 50.0)  # Aumenta até 2x em setores distantes
		
		if rng.randf() < chance:
			# Quantidade baseada na raridade
			var base_amount = rng.randf_range(10, 30)
			match rarity:
				MaterialType.Rarity.COMMON:
					base_amount = rng.randf_range(10, 30)
				MaterialType.Rarity.SPECIAL:
					base_amount = rng.randf_range(5, 20)
				MaterialType.Rarity.RARE:
					base_amount = rng.randf_range(3, 15)
				MaterialType.Rarity.EPIC:
					base_amount = rng.randf_range(1, 10)
				MaterialType.Rarity.LEGENDARY:
					base_amount = rng.randf_range(0.5, 5)
			materials[mat_type] = base_amount
			materials_added += 1
	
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
	
	# Cor e espessura baseadas no estado do caminho
	var is_in_path = parent in path_taken and child in path_taken
	var is_available = child in available_systems
	
	if is_in_path:
		# Caminho percorrido - verde mais escuro
		line.width = 2.0
		line.default_color = Color(0.3, 0.7, 0.3, 0.8)  # Verde para caminho percorrido
	elif is_available:
		# Caminho disponível - azul brilhante
		line.width = 2.5
		line.default_color = Color(0.4, 0.8, 1.0, 0.7)  # Azul brilhante para disponível
	else:
		# Caminho futuro - azul claro translúcido
		line.width = 1.5
		line.default_color = Color(0.6, 0.8, 1.0, 0.4)  # Azul claro translúcido
	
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
	"""Captura input global para detectar cliques em sistemas, arrasto, zoom e ESC"""
	# Detecta ESC para menu
	if event.is_action_pressed("ui_cancel"):  # ESC key
		if esc_menu:
			esc_menu.visible = not esc_menu.visible
			get_tree().paused = esc_menu.visible
		return
	
	# Bloqueia input durante navegação
	if is_navigating:
		return
	
	# Sistema de zoom com scroll do mouse
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_zoom_in(event.global_position)
			return
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_zoom_out(event.global_position)
			return
		elif event.button_index == MOUSE_BUTTON_RIGHT:  # Botão direito para arrastar
			if event.pressed:
				is_dragging = true
				drag_start_position = get_global_mouse_position()
			else:
				is_dragging = false
		elif event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				# Inicia possível arrasto com botão esquerdo (se não clicar em sistema)
				is_dragging_left = true
				drag_start_position = get_global_mouse_position()
			else:
				# Quando solta, verifica se foi clique ou arrasto
				if is_dragging_left:
					var drag_distance = get_global_mouse_position().distance_to(drag_start_position)
					if drag_distance < 5.0:  # Foi um clique, não arrasto
						var mouse_pos = get_global_mouse_position()
						# Converte para coordenadas do SpaceView (considerando scale e position)
						var local_mouse = space_view.get_global_transform().affine_inverse() * mouse_pos
						
						# Verifica se clicou em algum sistema disponível
						for system in available_systems:
							var system_container = star_systems_node.get_node_or_null("StarSystem_" + str(system.id))
							if system_container:
								var distance = local_mouse.distance_to(system.position)
								var clickable_radius = 25.0 / space_view.scale.x  # Ajusta para zoom
								if distance <= clickable_radius:
									_select_system(system)
									is_dragging_left = false
									return
					is_dragging_left = false
	
	# Movimento do mouse durante arrasto (botão direito ou esquerdo)
	if (is_dragging or is_dragging_left) and event is InputEventMouseMotion:
		var current_pos = get_global_mouse_position()
		var delta = current_pos - drag_start_position
		space_view.position += delta
		drag_start_position = current_pos

func _zoom_in(zoom_center: Vector2):
	"""Faz zoom in no ponto especificado (zoom em direção ao ponto do mouse)"""
	var old_zoom = space_view.scale.x
	var new_zoom = min(old_zoom + zoom_speed, max_zoom)
	_apply_zoom(new_zoom, zoom_center)

func _zoom_out(zoom_center: Vector2):
	"""Faz zoom out no ponto especificado (zoom para longe do ponto do mouse)"""
	var old_zoom = space_view.scale.x
	var new_zoom = max(old_zoom - zoom_speed, min_zoom)
	_apply_zoom(new_zoom, zoom_center)

func _apply_zoom(new_zoom: float, zoom_center: Vector2):
	"""Aplica zoom mantendo o ponto central fixo"""
	var old_zoom = space_view.scale.x
	if new_zoom == old_zoom:
		return
	
	# Converte posição do mouse para coordenadas do mundo antes do zoom
	var viewport_size = get_viewport_rect().size
	var viewport_center = viewport_size / 2.0
	var mouse_local_before = (zoom_center - viewport_center - space_view.position) / old_zoom
	
	# Aplica novo zoom
	space_view.scale = Vector2(new_zoom, new_zoom)
	
	# Calcula nova posição para manter o ponto do mouse fixo
	var mouse_local_after = mouse_local_before * new_zoom
	space_view.position = zoom_center - viewport_center - mouse_local_after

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
	
	# Se já está navegando, não permite nova navegação
	if is_navigating:
		return
	
	# Inicia animação de navegação espacial
	_navigate_to_system(system)

func _navigate_to_system(system: StarSystem):
	"""Anima a navegação para um novo sistema com efeito de espaço aberto (otimizado e fluido)"""
	is_navigating = true
	
	var previous_system = current_system
	var target_position = system.position
	var viewport_size = get_viewport_rect().size
	
	# Calcula distância e custos
	var distance = 0.0
	if previous_system:
		distance = previous_system.position.distance_to(system.position)
	else:
		# Primeira viagem - distância base
		distance = 100.0
	
	# Custo de combustível baseado na distância (1 unidade por 10 pixels de distância)
	var fuel_cost = distance / 10.0
	# Custo mínimo
	if fuel_cost < 5.0:
		fuel_cost = 5.0
	
	# Aplica eficiência de combustível da nave
	fuel_cost = fuel_cost / game_manager.ship.fuel_efficiency
	
	# Gasto de integridade (pequeno, baseado na distância)
	var integrity_cost = distance / 1000.0  # 1 de integridade a cada 1000 pixels
	if integrity_cost < 0.5:
		integrity_cost = 0.5
	if integrity_cost > 5.0:
		integrity_cost = 5.0  # Máximo de 5 por viagem
	
	# Verifica se tem combustível suficiente
	if game_manager.ship.fuel < fuel_cost:
		game_over_label.text = "Not enough fuel! Need " + str(int(fuel_cost)) + " fuel."
		is_navigating = false
		return
	
	# Consome recursos
	game_manager.ship.consume_fuel(fuel_cost)
	game_manager.ship.damage_integrity(integrity_cost)
	
	# Registra viagem para pesquisa
	if game_manager.discovery_system:
		game_manager.discovery_system.record_travel()
	
	# Adiciona pontos de pesquisa (engenheiros × viagens)
	var engineers = game_manager.ship.get_engineer_count()
	if engineers > 0 and game_manager.technology_tree:
		game_manager.technology_tree.add_research_points(engineers)
	
	# Atualiza estado imediatamente para feedback visual rápido
	path_taken.append(system)
	current_system = system
	
	# Tenta nascer um novo tripulante (baseado em casais na tripulação)
	if game_manager and game_manager.ship:
		var new_born = game_manager.ship.try_birth_new_crew()
		if new_born:
			print("A new crew member was born!")
	
	# Atualiza sistemas disponíveis
	available_systems = system.subsystems.duplicate()
	if available_systems.is_empty():
		_generate_new_systems_for_path(system)
	
	# Cria efeito de warp (mais sutil e rápido)
	_create_warp_effect()
	
	# Calcula offset final para centralizar o novo sistema
	var final_offset = Vector2(viewport_size.x / 2, viewport_size.y / 2) - target_position
	
	# Animação combinada mais fluida e rápida (fase 1: zoom out + movimento)
	var main_tween = create_tween()
	main_tween.set_parallel(true)
	
	# Zoom out mais rápido e menos extremo (reduzido de 0.4 para 0.7)
	var zoom_out = 0.7  # Menos zoom para transição mais suave
	main_tween.tween_property(space_view, "scale", Vector2(zoom_out, zoom_out), 0.5).set_ease(Tween.EASE_OUT)
	
	# Move suavemente para o novo sistema
	if previous_system:
		var start_offset = Vector2(viewport_size.x / 2, viewport_size.y / 2) - previous_system.position
		space_view.position = start_offset
	main_tween.tween_property(space_view, "position", final_offset, 0.5).set_ease(Tween.EASE_IN_OUT)
	
	await main_tween.finished
	
	# Fase 2: Zoom in de volta (mais rápido)
	var final_tween = create_tween()
	final_tween.set_parallel(true)
	final_tween.tween_property(space_view, "position", Vector2.ZERO, 0.4).set_ease(Tween.EASE_IN_OUT)
	final_tween.tween_property(space_view, "scale", Vector2(1.0, 1.0), 0.4).set_ease(Tween.EASE_IN)
	
	await final_tween.finished
	
	# Remove efeito de warp
	_remove_warp_effect()
	
	# Garante posição final correta
	space_view.position = Vector2.ZERO
	space_view.scale = Vector2(1.0, 1.0)
	
	# Atualiza UI e visualização
	if available_systems.is_empty():
		game_over_label.text = "System " + str(system.id) + " selected!"
	else:
		game_over_label.text = "System " + str(system.id) + " selected! " + str(available_systems.size()) + " new systems available."
	
	explore_button.disabled = false
	_update_ui()
	_update_selection_visual()
	
	is_navigating = false

func _create_warp_effect():
	"""Cria efeito visual de warp speed (otimizado e mais sutil)"""
	var viewport_size = get_viewport_rect().size
	# Menos estrelas para melhor performance
	for i in range(50):
		var star = ColorRect.new()
		star.size = Vector2(randf_range(1, 2), randf_range(1, 2))
		star.color = Color(1, 1, 1, randf_range(0.5, 0.8))
		star.position = Vector2(
			randf() * viewport_size.x * 2 - viewport_size.x,
			randf() * viewport_size.y * 2 - viewport_size.y
		)
		star.name = "WarpStar_" + str(i)
		stars_node.add_child(star)
		
		# Animação mais rápida para sincronizar com navegação
		var tween = create_tween()
		var direction = Vector2(
			randf_range(-1, 1),
			randf_range(-1, 1)
		).normalized()
		var end_pos = star.position + direction * randf_range(300, 600)
		tween.tween_property(star, "position", end_pos, 1.1)  # Duração alinhada com navegação
		tween.tween_callback(star.queue_free)

func _remove_warp_effect():
	"""Remove estrelas de efeito warp"""
	for child in stars_node.get_children():
		if child.name.begins_with("WarpStar_"):
			child.queue_free()
	
func _generate_new_systems_for_path(parent_system: StarSystem):
	"""Gera novos sistemas quando o caminho termina (em área maior para sensação de espaço)"""
	var viewport_size = get_viewport_rect().size
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	
	# Gera 2-4 novos sistemas a partir do sistema atual (mais sistemas = mais opções)
	var num_new_systems = rng.randi_range(2, 4)
	var base_angle = rng.randf() * TAU  # Ângulo base aleatório
	
	for i in range(num_new_systems):
		# Posiciona os novos sistemas em um arco ao redor do sistema pai
		# Distância maior para dar sensação de espaço vasto
		var angle = base_angle + (i * TAU / num_new_systems) + rng.randf_range(-0.4, 0.4)
		var distance = 250.0 + rng.randf_range(-50, 100)  # Distância maior (era 150)
		
		var new_x = parent_system.position.x + cos(angle) * distance
		var new_y = parent_system.position.y + sin(angle) * distance
		
		# Permite sistemas fora da viewport inicial para sensação de espaço aberto
		# Mas mantém dentro de limites razoáveis
		var max_range = max(viewport_size.x, viewport_size.y) * 1.5
		new_x = clamp(new_x, -max_range, max_range)
		new_y = clamp(new_y, -max_range, max_range)
		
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
	_hide_travel_cost()

func _update_selection_visual():
	"""Atualiza indicador visual de seleção e navegação"""
	# Remove indicadores anteriores
	for system_container in star_systems_node.get_children():
		for child in system_container.get_children():
			if child.name.begins_with("SelectionIndicator") or child.name.begins_with("AvailableIndicator"):
				child.queue_free()
	
	# Atualiza posição da nave para o sistema atual
	_update_ship_position()
	
	# Adiciona indicador no sistema atual (onde a nave está)
	if current_system:
		var system_container = star_systems_node.get_node_or_null("StarSystem_" + str(current_system.id))
		if system_container:
			# Indicador de seleção (verde)
			var indicator = _create_selection_indicator()
			indicator.name = "SelectionIndicator"
			system_container.add_child(indicator)
			
			# NÃO adiciona indicador de nave aqui - a nave visual principal (ship_node) já indica a posição
	
	# Destaca sistemas disponíveis e atualiza visibilidade
	for system_container in star_systems_node.get_children():
		var system_id = int(system_container.name.split("_")[1])
		var system = _find_system_by_id(system_id)
		if system:
			var is_in_path = system in path_taken
			var is_available = system in available_systems
			var is_current = system == current_system
			
			# Mostra: sistemas no caminho, disponíveis ou atual
			var should_show = is_in_path or is_available or is_current
			system_container.visible = should_show
			
			# Adiciona indicador de disponível (azul brilhante)
			if is_available and not is_current:
				var available_indicator = _create_available_indicator()
				available_indicator.name = "AvailableIndicator"
				system_container.add_child(available_indicator)
			
			# Atualiza opacidade: disponíveis = brilhante, outros no caminho = escurecido
			if is_current:
				system_container.modulate = Color(1.0, 1.0, 1.0, 1.0)  # Totalmente visível
			elif is_available:
				system_container.modulate = Color(1.0, 1.0, 1.0, 1.0)  # Totalmente visível
			elif is_in_path:
				system_container.modulate = Color(0.6, 0.6, 0.6, 0.7)  # Escurecido (já visitado)
			else:
				system_container.modulate = Color(0.4, 0.4, 0.4, 0.3)  # Muito escurecido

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

func _show_travel_cost(system: StarSystem):
	"""Mostra o custo de viagem para o sistema especificado"""
	if not current_system or not game_manager:
		return
	
	# Calcula distância
	var distance = current_system.position.distance_to(system.position)
	
	# Calcula custo de combustível
	var fuel_cost = distance / 10.0
	if fuel_cost < 5.0:
		fuel_cost = 5.0
	fuel_cost = fuel_cost / game_manager.ship.fuel_efficiency
	
	# Calcula custo de integridade
	var integrity_cost = distance / 1000.0
	if integrity_cost < 0.5:
		integrity_cost = 0.5
	if integrity_cost > 5.0:
		integrity_cost = 5.0
	
	# Adiciona informação de custo no painel de informações
	var cost_separator = resources_info.get_node_or_null("CostSeparator")
	if not cost_separator:
		cost_separator = Label.new()
		cost_separator.name = "CostSeparator"
		cost_separator.text = "---"
		cost_separator.add_theme_font_size_override("font_size", 11)
		resources_info.add_child(cost_separator)
	
	var travel_cost_label = resources_info.get_node_or_null("TravelCost")
	if not travel_cost_label:
		travel_cost_label = Label.new()
		travel_cost_label.name = "TravelCost"
		resources_info.add_child(travel_cost_label)
	
	var cost_text = "Travel Cost: "
	cost_text += "Fuel: " + str(int(fuel_cost))
	cost_text += ", Integrity: " + str(int(integrity_cost * 10) / 10.0)
	travel_cost_label.text = cost_text
	travel_cost_label.add_theme_font_size_override("font_size", 11)
	travel_cost_label.add_theme_color_override("font_color", Color(1.0, 0.8, 0.4))  # Cor laranja/amarelo

func _hide_travel_cost():
	"""Remove a exibição de custo de viagem"""
	var travel_cost_label = resources_info.get_node_or_null("TravelCost")
	if travel_cost_label:
		travel_cost_label.queue_free()
	
	var cost_separator = resources_info.get_node_or_null("CostSeparator")
	if cost_separator:
		cost_separator.queue_free()

func _update_ship_position():
	"""Atualiza a posição visual da nave para o sistema atual"""
	if current_system:
		# Animação suave da nave para nova posição
		var tween = create_tween()
		tween.tween_property(ship_node, "position", current_system.position, 0.3).set_ease(Tween.EASE_OUT)
		ship_node.visible = true
	else:
		ship_node.visible = false

func _create_ship_indicator() -> Node2D:
	"""Cria um pequeno ícone de nave para indicar onde a nave está"""
	var container = Node2D.new()
	
	# Pequena nave estilizada
	var ship_icon = Polygon2D.new()
	ship_icon.polygon = PackedVector2Array([
		Vector2(0, -8),
		Vector2(6, 0),
		Vector2(0, 8),
		Vector2(-6, 0)
	])
	ship_icon.color = Color(0.5, 0.8, 1.0)  # Azul claro
	container.add_child(ship_icon)
	
	# Brilho ao redor
	var glow = Line2D.new()
	var points = PackedVector2Array()
	var segments = 16
	var radius = 10.0
	for i in range(segments + 1):
		var angle = (i * TAU) / segments
		points.append(Vector2(cos(angle), sin(angle)) * radius)
	glow.points = points
	glow.width = 1.5
	glow.default_color = Color(0.3, 0.7, 1.0, 0.8)  # Azul brilhante
	container.add_child(glow)
	
	return container

func _create_available_indicator() -> Node2D:
	"""Cria um indicador para sistemas disponíveis para navegação"""
	var container = Node2D.new()
	
	# Anel externo pulsante (azul)
	var outer_ring = Line2D.new()
	var points = PackedVector2Array()
	var segments = 32
	var radius = 22.0
	for i in range(segments + 1):
		var angle = (i * TAU) / segments
		points.append(Vector2(cos(angle), sin(angle)) * radius)
	outer_ring.points = points
	outer_ring.width = 2.0
	outer_ring.default_color = Color(0.3, 0.7, 1.0, 0.8)  # Azul brilhante
	container.add_child(outer_ring)
	
	# Anel interno sólido
	var inner_ring = Line2D.new()
	var inner_points = PackedVector2Array()
	for i in range(segments + 1):
		var angle = (i * TAU) / segments
		inner_points.append(Vector2(cos(angle), sin(angle)) * (radius - 2))
	inner_ring.points = inner_points
	inner_ring.width = 1.5
	inner_ring.default_color = Color(0.4, 0.8, 1.0, 1.0)  # Azul sólido
	container.add_child(inner_ring)
	
	# Animação de pulso
	var tween = create_tween()
	tween.set_loops()
	tween.tween_property(outer_ring, "default_color:a", 0.4, 1.0)
	tween.tween_property(outer_ring, "default_color:a", 0.9, 1.0)
	
	return container

func _create_selection_indicator() -> Node2D:
	"""Cria um indicador de seleção ao redor do sistema (onde a nave está)"""
	var container = Node2D.new()
	
	# Círculo externo pulsante (verde)
	var outer_circle = Line2D.new()
	var points = PackedVector2Array()
	var segments = 32
	var radius = 22.0  # Maior para melhor visibilidade
	for i in range(segments + 1):
		var angle = (i * TAU) / segments
		points.append(Vector2(cos(angle), sin(angle)) * radius)
	outer_circle.points = points
	outer_circle.width = 3.5
	outer_circle.default_color = Color(0.2, 1.0, 0.2, 0.7)  # Verde translúcido
	container.add_child(outer_circle)
	
	# Círculo interno sólido
	var inner_circle = Line2D.new()
	var inner_points = PackedVector2Array()
	for i in range(segments + 1):
		var angle = (i * TAU) / segments
		inner_points.append(Vector2(cos(angle), sin(angle)) * (radius - 3))
	inner_circle.points = inner_points
	inner_circle.width = 3.0
	inner_circle.default_color = Color(0.3, 1.0, 0.3, 1.0)  # Verde brilhante sólido
	container.add_child(inner_circle)
	
	# Animação de pulso
	var tween = create_tween()
	tween.set_loops()
	tween.tween_property(outer_circle, "default_color:a", 0.4, 1.0)
	tween.tween_property(outer_circle, "default_color:a", 0.8, 1.0)
	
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
	crew_label.text = str(ship.get_alive_crew_count())  # Não mostra max_crew (crescimento natural)
	
	# Atualiza display de materiais individuais
	_update_materials_display()
	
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
	
	# Remove/oculta label de setor (não tem uso)
	sector_label.visible = false
	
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

func _update_materials_display():
	"""Atualiza o display de materiais individuais no HUD"""
	if not game_manager or not game_manager.ship:
		return
	
	var ship = game_manager.ship
	
	# Cria container de materiais se não existir
	if not materials_container:
		materials_container = VBoxContainer.new()
		materials_container.name = "MaterialsList"
		materials_container.add_theme_constant_override("separation", 4)
		
		# Adiciona após a linha de materiais
		var materials_row = materials_icon.get_parent()
		var parent_container = materials_row.get_parent()
		var materials_row_index = materials_row.get_index()
		parent_container.add_child(materials_container)
		parent_container.move_child(materials_container, materials_row_index + 1)
	
	# Remove labels anteriores
	for child in materials_container.get_children():
		child.queue_free()
	
	# Adiciona materiais individuais
	if ship.materials and ship.materials.size() > 0:
		for material_type in ship.materials:
			var amount = ship.materials[material_type]
			if amount > 0:  # Só mostra materiais com quantidade > 0
				var mat_label = Label.new()
				var mat_name = MaterialType.get_type_name(int(material_type))
				mat_label.text = "  • " + mat_name + ": " + str(int(amount))
				mat_label.add_theme_color_override("font_color", MaterialType.get_type_color(int(material_type)))
				mat_label.add_theme_font_size_override("font_size", 10)
				materials_container.add_child(mat_label)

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

func _update_travel_cost_display():
	"""Atualiza exibição de custo de viagem para sistemas disponíveis (mostra no hover ou info)"""
	# Esta função pode ser expandida para mostrar custos quando hover em sistemas disponíveis
	# Por enquanto, o custo será mostrado apenas quando necessário
	pass

func _on_explore_planet_button_pressed():
	"""Coleta recursos do sistema atual (permite múltiplas explorações)"""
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
	
	# Marca sistema como explorado (reduz recursos para próxima vez)
	current_system.on_explored()
	
	var risk_multiplier = 1.0 - (current_system.risk_level * 0.1)
	var fuel_collected = current_system.resources.fuel * risk_multiplier
	var oxygen_collected = current_system.resources.oxygen * risk_multiplier
	
	ship.add_fuel(fuel_collected)
	ship.add_oxygen(oxygen_collected)
	
	# Coleta materiais específicos
	if current_system.resources.has("materials"):
		for material_type in current_system.resources.materials:
			var amount = current_system.resources.materials[material_type] * risk_multiplier
			if amount > 0.01:  # Só coleta se houver quantidade significativa
				ship.add_material(material_type, amount)
				game_manager.discovery_system.record_resource_collected("materials", amount)
	
	# Registra recursos coletados
	game_manager.discovery_system.record_resource_collected("fuel", fuel_collected)
	game_manager.discovery_system.record_resource_collected("oxygen", oxygen_collected)
	
	var exploration_msg = ""
	if current_system.exploration_count > 1:
		exploration_msg = " (Exploration #" + str(current_system.exploration_count) + " - Resources depleted)"
	
	if current_system.risk_level >= 3:
		var damage_chance = (current_system.risk_level - 2) * 0.15
		if randf() < damage_chance:
			var damage = current_system.risk_level * 2
			ship.damage_integrity(damage)
			game_over_label.text = "Exploration was dangerous! Ship took " + str(int(damage)) + " damage." + exploration_msg
		else:
			game_over_label.text = "Resources collected successfully!" + exploration_msg
	else:
		game_over_label.text = "Resources collected successfully!" + exploration_msg
	
	_update_ui()
	_update_system_resources_display()

func _on_enter_ship_button_pressed():
	"""Muda para a cena do interior da nave"""
	get_tree().change_scene_to_file("res://scenes/ShipInteriorScene.tscn")

func _on_menu_button_pressed():
	"""Volta para o menu principal"""
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

func _create_esc_menu():
	"""Cria menu que aparece ao pressionar ESC"""
	esc_menu = Panel.new()
	esc_menu.name = "ESCMenu"
	esc_menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	esc_menu.visible = false
	esc_menu.z_index = 100  # Fica acima de tudo
	
	var bg = ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0, 0, 0, 0.7)  # Fundo escuro semi-transparente
	esc_menu.add_child(bg)
	
	var menu_container = VBoxContainer.new()
	menu_container.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	menu_container.offset_left = -150
	menu_container.offset_top = -150
	menu_container.offset_right = 150
	menu_container.offset_bottom = 150
	menu_container.add_theme_constant_override("separation", 10)
	esc_menu.add_child(menu_container)
	
	var title = Label.new()
	title.text = "MENU"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 24)
	menu_container.add_child(title)
	
	var save_btn = Button.new()
	save_btn.text = "Save Game"
	save_btn.custom_minimum_size = Vector2(200, 40)
	save_btn.disabled = true  # Bloqueado temporariamente
	menu_container.add_child(save_btn)
	
	var load_btn = Button.new()
	load_btn.text = "Load Game"
	load_btn.custom_minimum_size = Vector2(200, 40)
	load_btn.disabled = true  # Bloqueado temporariamente
	menu_container.add_child(load_btn)
	
	var resume_btn = Button.new()
	resume_btn.text = "Resume"
	resume_btn.custom_minimum_size = Vector2(200, 40)
	resume_btn.pressed.connect(_on_resume_pressed)
	menu_container.add_child(resume_btn)
	
	var main_menu_btn = Button.new()
	main_menu_btn.text = "Main Menu"
	main_menu_btn.custom_minimum_size = Vector2(200, 40)
	main_menu_btn.pressed.connect(_on_main_menu_pressed)
	menu_container.add_child(main_menu_btn)
	
	var quit_btn = Button.new()
	quit_btn.text = "Quit Game"
	quit_btn.custom_minimum_size = Vector2(200, 40)
	quit_btn.pressed.connect(_on_quit_pressed)
	menu_container.add_child(quit_btn)
	
	$UIOverlay.add_child(esc_menu)

func _on_resume_pressed():
	"""Retoma o jogo"""
	if esc_menu:
		esc_menu.visible = false
		get_tree().paused = false

func _on_main_menu_pressed():
	"""Volta para o menu principal"""
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

func _on_quit_pressed():
	"""Fecha o jogo"""
	get_tree().quit()

# Funções _on_save_game e _on_load_game removidas - botões estão desabilitados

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
