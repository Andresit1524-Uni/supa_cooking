## Clase que gestiona la barra del inventario
class_name TileBar extends GridContainer


## Capacidad del inventario
@export_range(0, 100) var capacity: int = 5:
	set(value):
		capacity = value
		if not is_node_ready(): await ready
		_set_capacity()

@export_group("Dependencias")
## Escena del [Tile] para las casillas
@export var tile_scene: PackedScene
## Recurso [FoodSprites] para acceder a los sprites
@export var food_sprites: FoodSprites
## Tilebar a la que se dirigirán los objetos que se transladen
@export var objective: TileBar
## HashMap que almacena los objetos que tiene la barra actual
var bar_objects: HashTable = HashTable.new()


func _ready() -> void:
	connect_pressed()
	for child: Tile in get_children():
		child.food_sprites = food_sprites


## Actualiza la capacidad de casillas y retorna si hubo cambios
func _set_capacity() -> bool:
	if not tile_scene: return false

	# Diferencia
	var diff := capacity - get_child_count()
	if diff == 0: return false

	# Añade los faltantes
	if diff > 0:
		for i in diff:
			var new_tile: Tile = tile_scene.instantiate()
			new_tile.food_sprites = food_sprites
			new_tile.pressed.connect(_on_child_pressed.bind(new_tile))
			add_child(new_tile)
		return true

	# Elimina los sobrantes
	for i in -diff:
		var child := get_child(get_child_count() - 1)
		remove_child(child)
		child.queue_free()

	return true


## Actualiza el HashMap de los objetos de la tilebar junto a la parte visual
func update_bar(key: Food.Items, value: int) -> bool:
	var original_amount = bar_objects.get_value(key)
	if original_amount == null:
		original_amount = 0
	var current_amount: int = original_amount + value

	if current_amount < 0:
		return false
	# Si se van a ingresar objetos a la nueva barra, primero se comprueba
	# si caben o no
	if value > 0:
		var req_tiles = _required_tiles(key, current_amount)
		if req_tiles > get_child_count():
			return false

	#Si una clave queda en 0, se borra, si no, se actualiza en el HashMap
	if current_amount <= 0:
		bar_objects.remove(key)
	else:
		bar_objects.set_value(key, current_amount)
	# Arreglo auxiliar para poder mostrar la parte visual de lo contenido
	var tiles: Array[Dictionary] = []
	# Se recorre el HashMap y se colocan los objetos en la interfaz visual
	for food in bar_objects.keys():
		var total: int = bar_objects.get_value(food)
		# Se divide la cantidad de objetos en el hashmap en montos de a 10
		while total > 0:
			var amount: int = mini(total, 10)
			tiles.append({"key": food, "amount": amount})
			total -= amount

	# Se actualizan los tiles para que muestren lo almacenado
	for i in get_child_count():
		var tile := get_child(i) as Tile
		if not tile: continue

		if i < tiles.size():
			tile.set_data(tiles[i].key, tiles[i].amount)
		else:
			tile.set_data(Food.Items.NONE, 0)

	return true


## Cambia la transparencia de las casillas
func change_transparency(transparent: bool) -> void:
	for child: Tile in get_children():
		child.flat = transparent


## Calcula la cantidad de tiles que se necesitan para poder hacer una operación de añadir
func _required_tiles(target_key: Food.Items, target_amount: int) -> int:
	var total_tiles: int = 0

	for food in bar_objects.keys():
		if food == target_key:
			continue
		else:
			total_tiles += ceili(float(bar_objects.get_value(food)) / 10)
	total_tiles += ceili(float(target_amount) / 10)

	return total_tiles


## Conecta las señales de cuando se presiona algún tile
func connect_pressed() -> void:
	for child: Tile in get_children():
		if not child.pressed.is_connected(_on_child_pressed.bind(child)):
			child.pressed.connect(_on_child_pressed.bind(child))


## Recibe la señal de cuando se presiona algún tile
func _on_child_pressed(child: Tile):
	if objective == null:
		return
	_transfer_data(child.ingredient, objective)


## Realiza la transferencia de objetos entre barras
func _transfer_data(ingredient: Food.Items, tilebar: TileBar) -> void:
	if tilebar == self:
		return
	if ingredient == Food.Items.NONE:
		return
	if tilebar.update_bar(ingredient, 1):
		update_bar(ingredient, -1)


func get_tilebar_objects():
	return bar_objects
