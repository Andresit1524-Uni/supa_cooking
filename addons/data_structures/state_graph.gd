## Estructura de datos de grafo abstracto que almacena estados de juego para verificar transiciones.
class_name StateGraph extends RefCounted


## Clase auxiliar para representar una arista
class Edge:
	var start: Script
	var end: Script

	func _init(new_start: Script, new_end: Script) -> void:
		start = new_start
		end = new_end


## Lista de adyacencia
var adyacency_list: Dictionary[Script, Array]


## Lista todas las aristas
func get_all_edges() -> Array[Edge]:
	var edges: Array[Edge]
	for start: Script in adyacency_list.keys():
		for end: Script in adyacency_list[start]:
			edges.append(Edge.new(start, end))

	return edges


## Verifica que una arista exista
func is_edge(start: Script, end: Script) -> bool:
	return start in adyacency_list.keys() and end in adyacency_list[start]


## Lista todos los vecinos de un nodo de manera ingenua (para evaluar su complejidad)
func get_neighbors(start: Script) -> Array[Script]:
	var neighbors: Array[Script]
	for end: Script in adyacency_list[start]:
		neighbors.append(end)

	return neighbors
