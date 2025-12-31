# Arquitetura do Jogo - Space Explorer

## Visão Geral da Arquitetura

O jogo foi projetado com uma arquitetura modular e extensível, facilitando adicionar novas funcionalidades no futuro.

## Estrutura de Componentes

### 1. GameManager (Singleton/AutoLoad)
**Localização**: `scripts/GameManager.gd`

**Responsabilidades**:
- Gerenciar estado global do jogo
- Manter referência à nave (Ship)
- Controlar setor atual e histórico de setores visitados
- Propagar sinais de mudanças de estado

**Sinais**:
- `resources_changed`: Quando recursos da nave mudam
- `crew_changed`: Quando tripulação muda
- `ship_integrity_changed`: Quando integridade muda
- `game_over`: Quando condições de game over são atingidas

**Como usar**:
```gdscript
# Em qualquer script, acesse diretamente:
GameManager.ship.add_fuel(10.0)
GameManager.travel_to_sector(5)
```

### 2. Ship (Sistema de Nave)
**Localização**: `scripts/Ship.gd`

**Responsabilidades**:
- Gerenciar todos os recursos (combustível, oxigênio, materiais)
- Controlar integridade estrutural
- Gerenciar tripulação (array de CrewMember)
- Calcular consumo de recursos ao longo do tempo
- Aplicar upgrades (futuro)

**Recursos Principais**:
- `fuel`: Combustível atual (0-max_fuel)
- `oxygen`: Oxigênio atual (0-max_oxygen) - **CRÍTICO**
- `materials`: Materiais coletados (0-max_materials)
- `integrity`: Integridade do casco (0-max_integrity)

**Métodos Importantes**:
- `consume_fuel(amount)`: Consome combustível
- `consume_oxygen(amount)`: Consome oxigênio (mata tripulação se chegar a 0)
- `pass_time(hours)`: Simula passagem de tempo
- `damage_integrity(amount)`: Causa dano à nave
- `repair_integrity(amount)`: Repara a nave (requer tripulação)

### 3. Planet (Dados do Planeta)
**Localização**: `scripts/Planet.gd`

**Estrutura**:
- `name`: Nome gerado proceduralmente
- `type`: Tipo do planeta (enum PlanetType)
- `sector`: Setor onde o planeta está localizado
- `fuel_deposits`, `oxygen_deposits`, `material_deposits`: Recursos disponíveis
- `risk_level`: Nível de risco (1-5)
- `has_special_event`: Se possui evento especial
- `special_event_type`: Tipo de evento (se houver)

**Tipos de Planetas**:
- ROCKY: Balanceado em recursos
- ICE: Rico em oxigênio
- GAS: Rico em combustível
- TOXIC: Rico em materiais, sem oxigênio
- DESERT: Balanceado, mas mais arriscado
- OCEAN: Rico em oxigênio e materiais
- VOLCANIC: Rico em materiais e combustível, muito arriscado

### 4. PlanetGenerator (Geração Procedural)
**Localização**: `scripts/PlanetGenerator.gd`

**Como Funciona**:
- Usa o número do setor como seed para consistência
- Gera planeta único para cada setor
- Distribui recursos baseado no tipo
- Calcula risco baseado no setor (setores mais distantes = mais perigosos)
- 20% de chance de evento especial

**Método Principal**:
```gdscript
var planet = planet_generator.generate_planet(sector_number)
```

### 5. EventSystem (Sistema de Eventos)
**Localização**: `scripts/EventSystem.gd`

**Tipos de Eventos**:
1. **alien_civilization**: Encontro com civilização pacífica
   - Oferece recursos em troca de materiais
   
2. **abandoned_ship**: Nave abandonada
   - Permite saque de recursos e reparos
   
3. **wreckage**: Destroços
   - Recursos limitados, mas com risco de dano
   
4. **unknown_signal**: Sinal desconhecido
   - Leva a cache escondido com recursos

**Como Usar**:
```gdscript
var event_result = event_system.trigger_event(
    planet.special_event_type,
    planet,
    ship
)
```

### 6. CrewMember (Tripulação)
**Localização**: `scripts/CrewMember.gd`

**Propriedades**:
- `name`: Nome do tripulante
- `is_alive`: Status de vida
- `skill_repair`: Habilidade de reparo (0-2)
- `skill_exploration`: Habilidade de exploração (0-2)

**Uso Futuro**: Pode ser expandido para habilidades específicas, níveis, etc.

## Fluxo de Dados

```
GameManager (Singleton)
    ↓
Ship (Recursos, Tripulação, Integridade)
    ↓
SpaceScene / ShipInteriorScene (UI)
    ↓
PlanetGenerator → Planet
    ↓
EventSystem (quando aplicável)
```

## Sistema de Sinais

O jogo usa sinais do Godot para comunicação desacoplada:

1. **Ship emite** → `resources_changed`, `crew_changed`, `integrity_changed`, `game_over`
2. **GameManager propaga** → Mesmos sinais para cenas
3. **Cenas escutam** → Atualizam UI automaticamente

## Como Expandir

### Adicionar Novo Tipo de Planeta
1. Adicione ao enum `PlanetType` em `Planet.gd`
2. Adicione lógica de recursos em `PlanetGenerator._generate_resources()`
3. Adicione nome em `Planet.get_type_name()`

### Adicionar Novo Evento
1. Adicione tipo em `PlanetGenerator._generate_event_type()`
2. Crie método `_handle_novo_evento()` em `EventSystem.gd`
3. Adicione case no `EventSystem.trigger_event()`

### Adicionar Upgrade de Nave
1. Adicione propriedade em `Ship.gd` (ex: `fuel_efficiency`)
2. Crie sistema de upgrades (pode ser um novo script `UpgradeSystem.gd`)
3. Aplique modificadores nas funções de consumo

### Adicionar Sistema de Salvamento
1. Crie `SaveSystem.gd`
2. Serialize estado do `GameManager` e `Ship`
3. Salve em arquivo JSON ou binário do Godot

### Adicionar Combate (Futuro)
1. Crie `CombatSystem.gd`
2. Adicione propriedades de combate em `Ship` (armas, escudos)
3. Crie eventos de combate no `EventSystem`
4. Adicione UI de combate em nova cena

## Boas Práticas Implementadas

1. **Separação de Responsabilidades**: Cada classe tem uma responsabilidade clara
2. **Sinais para Comunicação**: Evita acoplamento direto
3. **Singleton Pattern**: GameManager acessível globalmente
4. **Geração Procedural**: Planetas únicos mas consistentes
5. **Modularidade**: Fácil adicionar novos sistemas sem quebrar existentes

## Dependências

- **Godot 4.2+**: Engine principal
- **GDScript**: Linguagem de script
- **Nenhuma dependência externa**: Tudo implementado nativamente

## Performance

- Geração procedural é O(1) por planeta
- Sinais são eficientes no Godot
- Sem loops pesados ou cálculos complexos
- Escalável para milhares de setores


