## Clase que almacena recetas por medio de diccionarios. Usamos diccionarios de Godot por
## simplicidad y soporte para @export
class_name FoodRecipes


## Recetas para cada plato (plato -> lista de ingredientes requeridos)
@export var recipes: Dictionary[Food.Items, Array] = {
	Food.Items.HOTDOG: [
		Food.Items.BREAD,
		Food.Items.SAUSAGE,
	],
	Food.Items.SANDWICH: [
		Food.Items.BREAD,
		Food.Items.CHEDDAR,
		Food.Items.RAW_STEAK,
		Food.Items.TOMATO,
	],
	Food.Items.STEAK: [
		Food.Items.RAW_STEAK,
		Food.Items.TOMATO,
	]
}
