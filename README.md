# Space Explorer - Jogo de Exploração Espacial Infinito

## Visão Geral

Jogo de exploração espacial infinito com foco em sobrevivência, decisões estratégicas e exploração procedural. O jogador navega entre setores do espaço, explora planetas gerados proceduralmente, gerencia recursos críticos e mantém sua nave e tripulação vivos.

## Arquitetura do Jogo

### Estrutura Principal

```
GameManager (Singleton)
├── Ship (Recursos, Integridade, Tripulação)
├── PlanetGenerator (Geração Procedural)
├── EventSystem (Encontros Especiais)
└── Cenas
    ├── SpaceScene (Navegação e Exploração)
    └── ShipInteriorScene (Gerenciamento Interno)
```

### Entidades Principais

1. **Ship** - Nave espacial
   - Recursos: Combustível, Oxigênio, Materiais
   - Integridade estrutural
   - Tripulação (CrewMember)
   - Consumo de recursos ao longo do tempo

2. **Planet** - Planeta procedural
   - Tipo (Rocky, Ice, Gas, Toxic, Desert, Ocean, Volcanic)
   - Recursos disponíveis
   - Nível de risco (1-5)
   - Eventos especiais opcionais

3. **CrewMember** - Membro da tripulação
   - Status (vivo/morto)
   - Habilidades (reparo, exploração)

4. **EventSystem** - Sistema de eventos
   - Civilizações alienígenas
   - Naves abandonadas
   - Destroços
   - Sinais desconhecidos

## Loop de Gameplay

1. **Navegação**: Jogador viaja para próximo setor (consome combustível)
2. **Descoberta**: Planeta é gerado proceduralmente para o setor
3. **Decisão**: Explorar planeta ou continuar navegando
4. **Exploração**: Coleta recursos (com risco baseado no tipo de planeta)
5. **Eventos**: Chance de encontrar eventos especiais
6. **Gerenciamento**: Entrar na nave para reparar, verificar tripulação
7. **Sobrevivência**: Monitorar oxigênio, combustível e integridade
8. **Repetição**: Loop infinito até morte ou vitória (não há fim fixo)

## Mecânicas de Sobrevivência

- **Oxigênio**: Consumido continuamente pela tripulação. Se acabar, todos morrem (permadeath)
- **Combustível**: Necessário para viajar e explorar
- **Integridade**: Degrada naturalmente e pode ser danificada em explorações perigosas
- **Tripulação**: Pode reparar a nave, mas morre se oxigênio acabar

## Como Jogar

1. Use "Travel to Next Sector" para navegar
2. Use "Explore Planet" para coletar recursos do planeta atual
3. Use "Enter Ship Interior" para gerenciar tripulação e reparos
4. Monitore recursos críticos (oxigênio especialmente!)
5. Planeje explorações baseado no nível de risco dos planetas

## Estrutura de Arquivos

```
mygame2/
├── project.godot          # Configuração do projeto
├── scenes/
│   ├── SpaceScene.tscn    # Cena do espaço
│   └── ShipInteriorScene.tscn  # Cena do interior
├── scripts/
│   ├── GameManager.gd     # Gerenciador principal
│   ├── Ship.gd            # Sistema da nave
│   ├── Planet.gd           # Dados do planeta
│   ├── PlanetGenerator.gd # Geração procedural
│   ├── CrewMember.gd      # Tripulação
│   ├── EventSystem.gd     # Sistema de eventos
│   ├── SpaceScene.gd      # Lógica da cena espacial
│   └── ShipInteriorScene.gd  # Lógica do interior
└── README.md
```

## Expansões Futuras

Veja `IMPROVEMENTS.md` para uma lista completa de melhorias sugeridas, incluindo:
- Sistema de missões e objetivos
- Sistema de pesquisa/tecnologia
- Sistema de comércio
- Mais tipos de eventos e planetas
- Sistema de combate (quando solicitado)
- Sistema de salvamento
- Melhorias de áudio e visual
- Sistema de reputação e facções

## Tecnologias

- **Engine**: Godot 4.2
- **Linguagem**: GDScript
- **Estilo**: CLI/UI básica (MVP)

