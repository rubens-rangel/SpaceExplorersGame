extends Control
## Cena do interior da nave - visualização completa com tripulação e salas

@onready var ship_interior_view = $ShipInteriorView
@onready var rooms_node = $ShipInteriorView/Rooms
@onready var corridors_node = $ShipInteriorView/Corridors
@onready var crew_members_node = $ShipInteriorView/CrewMembers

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

# Crew Management (old panel - hidden)
@onready var old_crew_panel = $UIOverlay/CrewManagementPanel

# Crew Menu (new)
@onready var crew_menu_button = $UIOverlay/CrewMenuButton
@onready var crew_menu = $UIOverlay/CrewMenu
@onready var crew_list = $UIOverlay/CrewMenu/ScrollContainer/CrewList
# close_crew_button removido - não será mais usado

# Upgrades Menu
@onready var upgrades_menu_button = $UIOverlay/UpgradesMenuButton
@onready var upgrades_menu = $UIOverlay/UpgradesMenu
@onready var upgrades_list = $UIOverlay/UpgradesMenu/ScrollContainer/UpgradesList
@onready var close_upgrades_button = $UIOverlay/UpgradesMenu/CloseButton

# Buttons
@onready var repair_button = $UIOverlay/ActionsPanel/RepairButton
@onready var back_button = $UIOverlay/ActionsPanel/BackButton

# New panels (will be created dynamically)
var research_panel: Panel
var discoveries_panel: Panel
var info_panel: Panel
var esc_menu: Panel = null  # Referência ao menu ESC

var game_manager: GameManager
var crew_sprites: Dictionary = {}  # Dictionary mapping CrewMember to their sprite
var room_sprites: Dictionary = {}  # Dictionary mapping rooms to their sprites
var materials_container: VBoxContainer = null  # Container para materiais individuais

func _ready():
	game_manager = GameManager
	
	# Inicializa ícones do HUD
	_setup_hud_icons()
	
	# Conecta sinais
	game_manager.resources_changed.connect(_update_ui)
	game_manager.crew_changed.connect(_update_crew_visuals)
	game_manager.ship_integrity_changed.connect(_update_ui)
	
	# Cria visualização do interior
	_create_ship_interior()
	_create_crew_visuals()
	
	_update_ui()
	_update_crew_management_panel()
	_update_upgrades_panel()
	
	# Inicializa menus como fechados
	upgrades_menu.visible = false
	crew_menu.visible = false
	old_crew_panel.visible = false
	
	# Remove botão Close do crew menu (usuário fecha clicando no botão novamente)
	var close_btn = $UIOverlay/CrewMenu.get_node_or_null("CloseButton")
	if close_btn:
		close_btn.visible = false
	
	# Adiciona botões para abrir painéis (cria painéis unificados)
	_add_menu_buttons()
	
	# Cria menu ESC
	_create_esc_menu()
	
	# Estiliza botões e move Repair/Return para canto direito
	_style_buttons()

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


func _create_ship_interior():
	"""Cria a visualização das salas e corredores da nave"""
	var viewport_size = get_viewport_rect().size
	
	# Cria todas as salas
	for room_type in ShipInterior.ShipRoom.values():
		_create_room(room_type, viewport_size)
	
	# Cria corredores conectando as salas
	_create_corridors(viewport_size)

func _create_room(room_type: ShipInterior.ShipRoom, viewport_size: Vector2):
	"""Cria uma sala visual"""
	var room_pos = ShipInterior.get_room_position(room_type, viewport_size)
	var room_color = ShipInterior.get_room_color(room_type)
	
	# Container da sala
	var room_container = Node2D.new()
	room_container.position = room_pos
	
	# Fundo da sala (retângulo)
	var room_bg = ColorRect.new()
	room_bg.size = Vector2(120, 80)
	room_bg.position = Vector2(-60, -40)
	room_bg.color = room_color
	room_bg.color.a = 0.6
	
	# Borda da sala
	var room_border = ColorRect.new()
	room_border.size = Vector2(124, 84)
	room_border.position = Vector2(-62, -42)
	room_border.color = Color(room_color.r * 0.7, room_color.g * 0.7, room_color.b * 0.7)
	
	# Label com nome da sala
	var room_label = Label.new()
	room_label.text = ShipInterior.get_room_name(room_type)
	room_label.position = Vector2(-50, -35)
	room_label.add_theme_color_override("font_color", Color.WHITE)
	room_label.add_theme_font_size_override("font_size", 10)
	
	room_container.add_child(room_border)
	room_container.add_child(room_bg)
	room_container.add_child(room_label)
	
	rooms_node.add_child(room_container)
	room_sprites[room_type] = room_container

func _create_corridors(viewport_size: Vector2):
	"""Cria corredores conectando as salas (visual)"""
	var center_x = viewport_size.x / 2.0
	var center_y = viewport_size.y / 2.0
	
	# Corredor horizontal central (visual)
	var corridor_h = ColorRect.new()
	corridor_h.size = Vector2(500, 30)
	corridor_h.position = Vector2(center_x - 250, center_y - 15)
	corridor_h.color = Color(0.25, 0.25, 0.3, 0.6)
	corridors_node.add_child(corridor_h)
	
	# Corredor vertical central (visual)
	var corridor_v = ColorRect.new()
	corridor_v.size = Vector2(30, 400)
	corridor_v.position = Vector2(center_x - 15, center_y - 200)
	corridor_v.color = Color(0.25, 0.25, 0.3, 0.6)
	corridors_node.add_child(corridor_v)

func _create_crew_visuals():
	"""Cria sprites visuais para cada membro da tripulação"""
	# Remove sprites antigos
	for child in crew_members_node.get_children():
		child.queue_free()
	crew_sprites.clear()
	
	if not game_manager or not game_manager.ship:
		return
	
	var viewport_size = get_viewport_rect().size
	
	for i in range(game_manager.ship.crew.size()):
		var member = game_manager.ship.crew[i]
		if not member.is_alive:
			continue
		
		var crew_sprite = _create_crew_sprite(member, i, viewport_size)
		crew_members_node.add_child(crew_sprite)
		crew_sprites[member] = crew_sprite

func _create_crew_sprite(member: CrewMember, index: int, viewport_size: Vector2) -> Node2D:
	"""Cria um sprite visual para um membro da tripulação"""
	var container = Node2D.new()
	
	# Posição inicial baseada no índice
	var start_pos = ShipInterior.get_room_position(ShipInterior.ShipRoom.BRIDGE, viewport_size)
	start_pos += Vector2((index - 1) * 30, 0)
	container.position = start_pos
	member.target_position = start_pos
	
	# Corpo do tripulante (círculo)
	var body = Polygon2D.new()
	var points = PackedVector2Array()
	var segments = 16
	var radius = 8.0
	for i in range(segments + 1):
		var angle = (i * TAU) / segments
		points.append(Vector2(cos(angle), sin(angle)) * radius)
	body.polygon = points
	body.color = member.get_role_color()
	
	# Borda do tripulante
	var border = Polygon2D.new()
	var border_points = PackedVector2Array()
	for i in range(segments + 1):
		var angle = (i * TAU) / segments
		border_points.append(Vector2(cos(angle), sin(angle)) * (radius + 2))
	border.polygon = border_points
	border.color = Color(member.get_role_color().r * 0.7, member.get_role_color().g * 0.7, member.get_role_color().b * 0.7)
	
	# Label com inicial do nome
	var name_label = Label.new()
	name_label.text = member.name.substr(0, 1)
	name_label.position = Vector2(-4, -6)
	name_label.add_theme_color_override("font_color", Color.WHITE)
	name_label.add_theme_font_size_override("font_size", 10)
	
	container.add_child(border)
	container.add_child(body)
	container.add_child(name_label)
	
	# Adiciona movimento aleatório
	_move_crew_to_random_room(member)
	
	return container

func _move_crew_to_random_room(member: CrewMember):
	"""Move tripulante para uma sala aleatória usando pathfinding"""
	if not member.is_alive:
		return
	
	var viewport_size = get_viewport_rect().size
	var rooms = ShipInterior.ShipRoom.values()
	var random_room = rooms[randi() % rooms.size()]
	member.current_room = ShipInterior.get_room_name(random_room)
	
	var target_pos = ShipInterior.get_room_position(random_room, viewport_size) + Vector2(randf_range(-30, 30), randf_range(-20, 20))
	member.target_position = target_pos

func _process(_delta):
	"""Atualiza movimento da tripulação usando pathfinding"""
	if not game_manager or not game_manager.ship:
		return
	
	for member in crew_sprites.keys():
		if not member.is_alive:
			continue
		
		var sprite = crew_sprites[member]
		if sprite:
			# Movimento direto para o destino
			var speed = 30.0
			var direction = (member.target_position - sprite.position).normalized()
			var distance = sprite.position.distance_to(member.target_position)
			
			if distance > 5.0:
				sprite.position += direction * speed * _delta
			else:
				# Chegou ao destino, escolhe novo destino
				if randf() < 0.01:
					_move_crew_to_random_room(member)

func _update_ui():
	"""Atualiza toda a UI"""
	if not game_manager or not game_manager.ship:
		return
	
	var ship = game_manager.ship
	
	# Atualiza HUD
	fuel_label.text = str(int(ship.fuel)) + "/" + str(int(ship.max_fuel))
	oxygen_label.text = str(int(ship.oxygen)) + "/" + str(int(ship.max_oxygen))
	
	# Mostra total de materiais
	var total_materials = ship.get_total_materials()
	materials_label.text = str(int(total_materials)) + "/" + str(int(ship.max_materials))
	
	# Atualiza display de materiais individuais
	_update_materials_display()
	
	integrity_label.text = str(int(ship.integrity)) + "/" + str(int(ship.max_integrity))
	crew_label.text = str(ship.get_alive_crew_count())  # Não mostra max_crew (crescimento natural)
	
	# Cores de alerta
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
	
	# Atualiza botão de reparo
	var alive_crew = ship.get_alive_crew_count()
	repair_button.disabled = (alive_crew == 0) or (ship.integrity >= ship.max_integrity)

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

func _update_crew_visuals():
	"""Atualiza visualização da tripulação"""
	_create_crew_visuals()

# Painéis antigos removidos - agora usamos _add_menu_buttons() que cria painel unificado

func _update_research_panel():
	"""Atualiza painel de pesquisa"""
	if not research_panel or not research_panel.visible:
		return
	
	if not game_manager or not game_manager.technology_tree:
		return
	
	var tab_container = research_panel.get_node_or_null("TabContainer")
	if not tab_container:
		return
	
	var research_tab = tab_container.get_tab_control(0)
	var current_label = research_tab.get_node_or_null("CurrentResearch")
	var tech_list = research_tab.get_node_or_null("ScrollContainer/TechList")
	
	if not current_label or not tech_list:
		return
	
	# Limpa lista
	for child in tech_list.get_children():
		child.queue_free()
	
	# Mostra pesquisa atual
	if game_manager.technology_tree.current_research != "":
		var progress_text = game_manager.technology_tree.get_research_progress_text()
		current_label.text = "Researching: " + progress_text
	else:
		current_label.text = "No active research"
	
	# Lista tecnologias pesquisáveis
	var researchable = game_manager.technology_tree.get_researchable_techs()
	for tech in researchable:
		var container = Panel.new()
		container.custom_minimum_size = Vector2(0, 80)
		
		var hbox = HBoxContainer.new()
		hbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		hbox.offset_left = 5
		hbox.offset_top = 5
		hbox.offset_right = -5
		hbox.offset_bottom = -5
		container.add_child(hbox)
		
		var vbox_info = VBoxContainer.new()
		vbox_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		
		var name_label = Label.new()
		name_label.text = tech.name
		name_label.add_theme_font_size_override("font_size", 14)
		vbox_info.add_child(name_label)
		
		var desc_label = Label.new()
		desc_label.text = tech.description
		desc_label.add_theme_font_size_override("font_size", 11)
		desc_label.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8))
		vbox_info.add_child(desc_label)
		
		# Mostra custo de pesquisa
		var cost_str = "Cost: "
		var cost_parts = []
		for mat_type in tech.research_cost:
			var mat_name = MaterialType.get_type_name(int(mat_type))
			cost_parts.append(mat_name + ": " + str(int(tech.research_cost[mat_type])))
		cost_str += ", ".join(cost_parts)
		
		var cost_label = Label.new()
		cost_label.text = cost_str
		cost_label.add_theme_color_override("font_color", Color(1.0, 0.8, 0.4))
		cost_label.add_theme_font_size_override("font_size", 10)
		vbox_info.add_child(cost_label)
		
		hbox.add_child(vbox_info)
		
		var research_btn = Button.new()
		research_btn.text = "Research"
		if not game_manager.ship.has_materials(tech.research_cost):
			research_btn.disabled = true
		research_btn.pressed.connect(func(): _start_research(tech.id))
		hbox.add_child(research_btn)
		
		tech_list.add_child(container)

func _start_research(tech_id: String):
	"""Inicia pesquisa de tecnologia"""
	if not game_manager or not game_manager.technology_tree:
		return
	
	if game_manager.technology_tree.start_research(tech_id):
		var tech = game_manager.technology_tree.technologies[tech_id]
		game_manager.ship.consume_materials(tech.research_cost)
		_update_research_panel()
		_update_ui()

func _update_discoveries_panel():
	"""Atualiza painel de descobertas"""
	if not discoveries_panel or not discoveries_panel.visible:
		return
	
	if not game_manager or not game_manager.discovery_system:
		return
	
	var tab_container = discoveries_panel.get_node_or_null("TabContainer")
	if not tab_container:
		return
	
	var discoveries_tab = tab_container.get_tab_control(1)
	var disc_list = discoveries_tab.get_node_or_null("ScrollContainer/DiscoveriesList")
	
	if not disc_list:
		return
	
	# Limpa lista
	for child in disc_list.get_children():
		child.queue_free()
	
	# Mostra descobertas recentes
	var discoveries = game_manager.discovery_system.get_recent_discoveries(20)
	for disc in discoveries:
		var container = Panel.new()
		container.custom_minimum_size = Vector2(0, 60)
		
		var vbox = VBoxContainer.new()
		vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		vbox.offset_left = 5
		vbox.offset_top = 5
		vbox.offset_right = -5
		vbox.offset_bottom = -5
		container.add_child(vbox)
		
		var name_label = Label.new()
		name_label.text = disc.name
		name_label.add_theme_font_size_override("font_size", 14)
		if disc.type == "achievement":
			name_label.add_theme_color_override("font_color", Color(1.0, 0.8, 0.2))
		vbox.add_child(name_label)
		
		var desc_label = Label.new()
		desc_label.text = disc.description
		desc_label.add_theme_font_size_override("font_size", 11)
		desc_label.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8))
		vbox.add_child(desc_label)
		
		disc_list.add_child(container)

func _update_info_panel():
	"""Atualiza painel de informações"""
	if not info_panel:
		return
	
	if not game_manager or not game_manager.discovery_system:
		return
	
	var tab_container = info_panel.get_node_or_null("TabContainer")
	if not tab_container:
		return
	
	# Acessa a aba Statistics (índice 2)
	var stats_tab = tab_container.get_child(2)
	if not stats_tab:
		return
	
	var stats_label = stats_tab.get_node_or_null("StatsLabel")
	if not stats_label:
		return
	
	var stats = game_manager.discovery_system.statistics
	
	var text = "STATISTICS\n\n"
	text += "Planets Explored: " + str(stats.planets_explored) + "\n"
	text += "Sectors Traveled: " + str(stats.sectors_traveled) + "\n"
	text += "Time Survived: " + str(int(stats.time_survived / 3600.0)) + " hours\n"
	text += "Upgrades Made: " + str(stats.upgrades_made) + "\n"
	text += "Crew Lost: " + str(stats.crew_lost) + "\n\n"
	
	text += "RESOURCES COLLECTED\n"
	text += "Fuel: " + str(int(stats.resources_collected.fuel)) + "\n"
	text += "Oxygen: " + str(int(stats.resources_collected.oxygen)) + "\n"
	text += "Materials: " + str(int(stats.resources_collected.materials)) + "\n\n"
	
	text += "PLANET TYPES FOUND\n"
	for type_name in stats.planet_types_found:
		text += type_name + ": " + str(stats.planet_types_found[type_name]) + "\n"
	
	stats_label.text = text

func _add_menu_buttons():
	"""Adiciona botões para abrir os novos painéis - agora em uma janela única com abas"""
	# Cria um painel único com TabContainer
	var unified_panel = Panel.new()
	unified_panel.name = "UnifiedInfoPanel"
	unified_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	unified_panel.offset_left = 20
	unified_panel.offset_top = 20
	unified_panel.offset_right = -20
	unified_panel.offset_bottom = -20
	unified_panel.visible = false
	
	var bg = ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.15, 0.15, 0.2, 0.95)
	unified_panel.add_child(bg)
	
	# TabContainer para alternar entre as abas
	var tab_container = TabContainer.new()
	tab_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tab_container.offset_left = 10
	tab_container.offset_top = 10
	tab_container.offset_right = -10
	tab_container.offset_bottom = -50
	unified_panel.add_child(tab_container)
	
	# Aba Research
	var research_tab = VBoxContainer.new()
	research_tab.name = "ResearchTab"
	var research_title = Label.new()
	research_title.text = "Technology Research"
	research_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	research_title.add_theme_font_size_override("font_size", 20)
	research_tab.add_child(research_title)
	
	var current_research_label = Label.new()
	current_research_label.name = "CurrentResearch"
	current_research_label.text = "No active research"
	research_tab.add_child(current_research_label)
	
	var research_scroll = ScrollContainer.new()
	research_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	research_tab.add_child(research_scroll)
	
	var tech_list = VBoxContainer.new()
	tech_list.name = "TechList"
	tech_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	research_scroll.add_child(tech_list)
	
	tab_container.add_child(research_tab)
	tab_container.set_tab_title(0, "Research")
	
	# Aba Discoveries
	var discoveries_tab = VBoxContainer.new()
	discoveries_tab.name = "DiscoveriesTab"
	var discoveries_title = Label.new()
	discoveries_title.text = "Discoveries & Achievements"
	discoveries_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	discoveries_title.add_theme_font_size_override("font_size", 20)
	discoveries_tab.add_child(discoveries_title)
	
	var discoveries_scroll = ScrollContainer.new()
	discoveries_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	discoveries_tab.add_child(discoveries_scroll)
	
	var disc_list = VBoxContainer.new()
	disc_list.name = "DiscoveriesList"
	disc_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	discoveries_scroll.add_child(disc_list)
	
	tab_container.add_child(discoveries_tab)
	tab_container.set_tab_title(1, "Discoveries")
	
	# Aba Statistics
	var stats_tab = VBoxContainer.new()
	stats_tab.name = "StatsTab"
	var stats_title = Label.new()
	stats_title.text = "Statistics & Information"
	stats_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stats_title.add_theme_font_size_override("font_size", 20)
	stats_tab.add_child(stats_title)
	
	var stats_label = Label.new()
	stats_label.name = "StatsLabel"
	stats_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stats_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stats_tab.add_child(stats_label)
	
	tab_container.add_child(stats_tab)
	tab_container.set_tab_title(2, "Statistics")
	
	# Botão de fechar
	var close_btn = Button.new()
	close_btn.text = "Close"
	close_btn.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	close_btn.offset_left = -110
	close_btn.offset_top = -40
	close_btn.offset_right = -10
	close_btn.offset_bottom = -10
	close_btn.pressed.connect(func(): unified_panel.visible = false)
	unified_panel.add_child(close_btn)
	
	# Atualiza referências dos painéis para usar o novo painel unificado
	research_panel = unified_panel
	discoveries_panel = unified_panel
	info_panel = unified_panel
	
	# Botão para abrir o painel unificado (adicionado ANTES do painel para ficar atrás)
	var open_btn = Button.new()
	open_btn.name = "InfoButton"
	open_btn.text = "Info"
	open_btn.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	open_btn.offset_left = 20  # Mais à esquerda
	open_btn.offset_top = 20
	open_btn.offset_right = 120
	open_btn.offset_bottom = 60
	open_btn.pressed.connect(func(): 
		unified_panel.visible = true
		_update_research_panel()
		_update_discoveries_panel()
		_update_info_panel()
	)
	$UIOverlay.add_child(open_btn)  # Adiciona botão PRIMEIRO (fica atrás)
	
	# Adiciona painel DEPOIS do botão (fica por cima)
	$UIOverlay.add_child(unified_panel)

func _update_crew_management_panel():
	"""Atualiza painel de gerenciamento de tripulação"""
	# Remove itens antigos
	for child in crew_list.get_children():
		child.queue_free()
	
	if not game_manager or not game_manager.ship:
		return
	
	# Cria item para cada membro
	for i in range(game_manager.ship.crew.size()):
		var member = game_manager.ship.crew[i]
		var crew_item = _create_crew_item(member, i)
		crew_list.add_child(crew_item)
	
	# Sistema de recrutamento removido - tripulação cresce naturalmente através de nascimentos

func _create_crew_item(member: CrewMember, index: int) -> Control:
	"""Cria um item de UI para gerenciar um membro da tripulação"""
	# Container principal com fundo (estilo card)
	var main_container = Panel.new()
	main_container.custom_minimum_size = Vector2(0, 140)
	main_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	
	var container = VBoxContainer.new()
	container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	container.offset_left = 8
	container.offset_top = 5
	container.offset_right = -8
	container.offset_bottom = -5
	
	var top_row = HBoxContainer.new()
	top_row.custom_minimum_size = Vector2(0, 30)
	
	# Nome com gênero
	var gender_symbol = "♂" if member.gender == CrewMember.Gender.MALE else "♀"
	var name_label = Label.new()
	name_label.text = member.name + " " + gender_symbol
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.add_theme_font_size_override("font_size", 14)
	if not member.is_alive:
		name_label.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5))
	top_row.add_child(name_label)
	
	# Status
	var status_label = Label.new()
	status_label.text = "ALIVE" if member.is_alive else "DECEASED"
	status_label.custom_minimum_size = Vector2(80, 0)
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_color_override("font_color", Color.GREEN if member.is_alive else Color.RED)
	status_label.add_theme_font_size_override("font_size", 12)
	top_row.add_child(status_label)
	
	# Role selector (apenas se vivo)
	if member.is_alive:
		var role_option = OptionButton.new()
		role_option.add_item("Pilot")
		role_option.add_item("Engineer")
		role_option.add_item("Medic")
		role_option.add_item("Scientist")
		role_option.add_item("Cook")
		role_option.add_item("Security")
		role_option.selected = member.role
		role_option.custom_minimum_size = Vector2(120, 0)
		role_option.item_selected.connect(func(idx): _on_role_changed(member, idx))
		top_row.add_child(role_option)
	
	container.add_child(top_row)
	
	# Informações adicionais (se vivo)
	if member.is_alive:
		var info_row = HBoxContainer.new()
		info_row.custom_minimum_size = Vector2(0, 25)
		
		# Moral
		var morale_label = Label.new()
		morale_label.text = "Morale: " + str(int(member.morale)) + "%"
		var morale_color = Color.GREEN
		if member.morale < 50:
			morale_color = Color.RED
		elif member.morale < 75:
			morale_color = Color.YELLOW
		morale_label.add_theme_color_override("font_color", morale_color)
		morale_label.add_theme_font_size_override("font_size", 11)
		info_row.add_child(morale_label)
		
		# Saúde
		var health_label = Label.new()
		health_label.text = "Health: " + str(int(member.health)) + "%"
		if member.is_sick:
			health_label.text += " (SICK)"
			health_label.add_theme_color_override("font_color", Color.RED)
		else:
			health_label.add_theme_color_override("font_color", Color.GREEN)
		health_label.add_theme_font_size_override("font_size", 11)
		info_row.add_child(health_label)
		
		# Botão de tratamento (se doente)
		if member.is_sick:
			var treat_btn = Button.new()
			treat_btn.text = "Treat"
			treat_btn.custom_minimum_size = Vector2(80, 0)
			treat_btn.pressed.connect(func(): _on_treat_crew(member))
			info_row.add_child(treat_btn)
		
		container.add_child(info_row)
		
		# Habilidades
		var skills_row = HBoxContainer.new()
		skills_row.custom_minimum_size = Vector2(0, 20)
		
		var skills_label = Label.new()
		skills_label.text = "Main Skill: "
		skills_label.add_theme_font_size_override("font_size", 10)
		skills_row.add_child(skills_label)
		
		# Mostra habilidade principal baseada no role
		var skill_type: CrewSkill.SkillType
		match member.role:
			CrewMember.CrewRole.PILOT:
				skill_type = CrewSkill.SkillType.PILOTING
			CrewMember.CrewRole.ENGINEER:
				skill_type = CrewSkill.SkillType.ENGINEERING
			CrewMember.CrewRole.MEDIC:
				skill_type = CrewSkill.SkillType.MEDICAL
			CrewMember.CrewRole.SCIENTIST:
				skill_type = CrewSkill.SkillType.RESEARCH
			CrewMember.CrewRole.SECURITY:
				skill_type = CrewSkill.SkillType.EXPLORATION
			_:
				skill_type = CrewSkill.SkillType.REPAIR
		
		var main_skill = member.get_skill(skill_type)
		if main_skill:
			var skill_text = main_skill.get_skill_name() + " Lv." + str(main_skill.level)
			var skill_label = Label.new()
			skill_label.text = skill_text
			skill_label.add_theme_font_size_override("font_size", 10)
			skill_label.add_theme_color_override("font_color", Color(0.8, 0.8, 1.0))
			skills_row.add_child(skill_label)
		
		container.add_child(skills_row)
	
	main_container.add_child(container)
	
	return main_container

func _on_treat_crew(member: CrewMember):
	"""Trata um tripulante doente"""
	if game_manager.ship.treat_crew_member(member):
		_update_crew_management_panel()
		_update_ui()

func _on_role_changed(member: CrewMember, role_index: int):
	"""Chamado quando o role de um membro é alterado"""
	member.role = role_index
	# Atualiza cor do sprite
	if member in crew_sprites:
		var sprite = crew_sprites[member]
		if sprite:
			var body = sprite.get_child(1)  # Body é o segundo filho
			if body is Polygon2D:
				body.color = member.get_role_color()
				var border = sprite.get_child(0)  # Border é o primeiro filho
				if border is Polygon2D:
					border.color = Color(member.get_role_color().r * 0.7, member.get_role_color().g * 0.7, member.get_role_color().b * 0.7)

func _on_repair_button_pressed():
	"""Repara a nave usando tripulação"""
	var ship = game_manager.ship
	
	if ship.get_alive_crew_count() == 0:
		return
	
	if ship.integrity >= ship.max_integrity:
		return
	
	# Repara baseado no número de tripulantes vivos
	var repair_amount = 10.0 * ship.get_alive_crew_count()
	ship.repair_integrity(repair_amount)
	
	# Passa tempo (consome recursos)
	ship.pass_time(0.5)
	
	_update_ui()

func _on_back_button_pressed():
	"""Volta para a cena do espaço"""
	get_tree().change_scene_to_file("res://scenes/SpaceScene.tscn")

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
	
	# Conecta ESC para abrir/fechar menu
	set_process_input(true)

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

func _input(event: InputEvent):
	"""Detecta ESC para abrir/fechar menu"""
	if event.is_action_pressed("ui_cancel"):  # ESC key
		if esc_menu:
			esc_menu.visible = not esc_menu.visible
			get_tree().paused = esc_menu.visible

# Funções _on_save_game e _on_load_game removidas - botões estão desabilitados

func _style_buttons():
	"""Estiliza botões e move Repair/Return para canto direito"""
	# Move ActionsPanel para canto direito
	var actions_panel = $UIOverlay/ActionsPanel
	if actions_panel:
		actions_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
		actions_panel.offset_left = -220
		actions_panel.offset_top = -120
		actions_panel.offset_right = -20
		actions_panel.offset_bottom = -20
		
		# Estiliza botões
		if repair_button:
			repair_button.custom_minimum_size = Vector2(180, 40)
			repair_button.add_theme_color_override("font_color", Color(0.9, 0.9, 1.0))
		
		if back_button:
			back_button.custom_minimum_size = Vector2(180, 40)
			back_button.add_theme_color_override("font_color", Color(0.9, 0.9, 1.0))
		
		# Remove MenuButton (não será mais exibido)
		var menu_button = actions_panel.get_node_or_null("MenuButton")
		if menu_button:
			menu_button.visible = false
	
	# Estiliza outros botões
	if upgrades_menu_button:
		upgrades_menu_button.custom_minimum_size = Vector2(150, 35)
		upgrades_menu_button.add_theme_color_override("font_color", Color(0.9, 0.9, 1.0))
	
	if crew_menu_button:
		crew_menu_button.custom_minimum_size = Vector2(150, 35)
		crew_menu_button.add_theme_color_override("font_color", Color(0.9, 0.9, 1.0))

func _update_upgrades_panel():
	"""Atualiza painel de upgrades das salas"""
	# Remove itens antigos
	for child in upgrades_list.get_children():
		child.queue_free()
	
	if not game_manager or not game_manager.ship:
		return
	
	# Cria item para cada sala
	for room_type in ShipInterior.ShipRoom.values():
		if room_type in game_manager.ship.rooms:
			var room = game_manager.ship.rooms[room_type]
			var upgrade_item = _create_upgrade_item(room)
			upgrades_list.add_child(upgrade_item)

func _create_upgrade_item(room: ShipRoom) -> Control:
	"""Cria um item de UI para upgrade de uma sala"""
	# Container principal com fundo
	var main_container = Panel.new()
	main_container.custom_minimum_size = Vector2(0, 90)
	main_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	
	var container = VBoxContainer.new()
	container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	container.offset_left = 8
	container.offset_top = 5
	container.offset_right = -8
	container.offset_bottom = -5
	
	# Container superior com nome e nível
	var top_row = HBoxContainer.new()
	top_row.custom_minimum_size = Vector2(0, 25)
	
	# Nome da sala
	var name_label = Label.new()
	name_label.text = room.get_room_name()
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.add_theme_font_size_override("font_size", 14)
	top_row.add_child(name_label)
	
	# Nível atual
	var level_label = Label.new()
	level_label.text = "Level " + str(room.level) + "/5"
	level_label.custom_minimum_size = Vector2(80, 0)
	level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	level_label.add_theme_color_override("font_color", Color(0.8, 0.8, 1.0))
	top_row.add_child(level_label)
	
	container.add_child(top_row)
	
	# Benefício
	var benefit_label = Label.new()
	benefit_label.text = room.get_upgrade_benefit()
	benefit_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	benefit_label.add_theme_color_override("font_color", Color(0.7, 1.0, 0.7))
	benefit_label.add_theme_font_size_override("font_size", 11)
	container.add_child(benefit_label)
	
	# Container inferior com custo e botão
	var bottom_row = HBoxContainer.new()
	bottom_row.custom_minimum_size = Vector2(0, 30)
	
	# Custo (mostra materiais específicos)
	var cost_label = Label.new()
	var cost = room.get_upgrade_cost()
	cost_label.text = "Cost: " + room.get_upgrade_cost_string()
	cost_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cost_label.add_theme_color_override("font_color", Color(1.0, 0.8, 0.4))
	cost_label.add_theme_font_size_override("font_size", 10)
	cost_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bottom_row.add_child(cost_label)
	
	# Botão de upgrade
	var upgrade_button = Button.new()
	if room.can_upgrade():
		upgrade_button.text = "Upgrade"
		upgrade_button.pressed.connect(func(): _on_upgrade_room(room.room_type))
		# Verifica se tem materiais suficientes
		if not game_manager.ship.has_materials(cost):
			upgrade_button.disabled = true
			upgrade_button.modulate = Color(0.5, 0.5, 0.5)
	else:
		upgrade_button.text = "MAX LEVEL"
		upgrade_button.disabled = true
		upgrade_button.modulate = Color(0.7, 0.7, 0.7)
	upgrade_button.custom_minimum_size = Vector2(100, 0)
	bottom_row.add_child(upgrade_button)
	
	container.add_child(bottom_row)
	
	main_container.add_child(container)
	
	return main_container

func _on_upgrade_room(room_type: ShipInterior.ShipRoom):
	"""Faz upgrade de uma sala"""
	if game_manager.ship.upgrade_room(room_type):
		_update_upgrades_panel()
		_update_ui()

func _on_upgrades_menu_button_pressed():
	"""Abre/fecha o menu de upgrades (toggle)"""
	upgrades_menu.visible = not upgrades_menu.visible
	if upgrades_menu.visible:
		_update_upgrades_panel()
		# Fecha crew menu se estiver aberto
		crew_menu.visible = false

func _on_close_upgrades_menu_pressed():
	"""Fecha o menu de upgrades"""
	upgrades_menu.visible = false

func _on_crew_menu_button_pressed():
	"""Abre/fecha o menu de gerenciamento de tripulação (toggle)"""
	crew_menu.visible = not crew_menu.visible
	if crew_menu.visible:
		_update_crew_management_panel()
		# Fecha upgrades menu se estiver aberto
		upgrades_menu.visible = false

func _on_close_crew_menu_pressed():
	"""Fecha o menu de gerenciamento de tripulação"""
	# Função mantida para compatibilidade, mas o botão Close foi removido
	crew_menu.visible = false
