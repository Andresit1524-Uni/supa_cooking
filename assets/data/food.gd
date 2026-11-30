## Clase utilitaria para almacenar los ingredientes y platos del juego de manera unificada
class_name Food extends RefCounted


## Lista de ingredientes disponibles
enum Items {
	# Ingredientes
	NONE,
	BREAD,
	CHEDDAR,
	SAUSAGE,
	RAW_STEAK,
	TOMATO,

	# Platos
	HOTDOG,
	SANDWICH,
	STEAK,
}
