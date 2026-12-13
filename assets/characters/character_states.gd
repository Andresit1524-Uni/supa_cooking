## Wrapper de la máquina de estados que incluye utilidades de [StateGraph]
class_name CharacterStates extends StateMachine


## Estados permitidos para las transiciones
@export var states_trans: Dictionary


## Grafo de estados
var states_graph := Graph.new()


func _ready() -> void:
	states_graph.SetAdyacencyList(states_trans)
	super()


## Sobrescribe el cambio de estados para usar el grafo en una verificación
func change_to_state(next_state: Script) -> void:
	var current_state_script: Script = current_state.get_script()
	if not states_graph.IsEdge(current_state_script, next_state):
		push_error(
			"[CharacterStates] Transición no válida: %s -> %s"
			% [current_state_script.get_global_name(), next_state.get_global_name()]
		)
		return

	print(
		"[CharacterStates] Transición aprobada: %s -> %s"
		% [current_state_script.get_global_name(), next_state.get_global_name()]
	)
	super(next_state)
