## Script para recibir las señales del raycast a la hora de colisionar con las areas 2D.
## Por Daniel Duran
class_name KitchenInteract extends Node2D


# Le da el jugador al Script para poder acceder a sus funciones y señales
@onready var player: Character = %Character

@onready var inventorybar: TileBar = %InventoryBar
@onready var store1_bar: TileBar = %store1Bar
@onready var store2_bar: TileBar = %store2Bar
@onready var fridge_bar: TileBar = %fridgeBar
@onready var fcupboard_bar: TileBar = %fcupboardBar


@onready var is_cooking: bool = false
@onready var is_interacting: bool = false
@onready var inventory: Dictionary
var actual_dish: int
signal npc_out
# Le da las areas2d de la escena para compararlas con lo que colisione
# el raycast
@onready var fcupboard: Area2D = %food_cupboard
@onready var oven: Area2D = %oven
@onready var microwave: Area2D = %microwave
@onready var stove: Area2D = %stove
@onready var queue: Area2D = %queue
@onready var npcqueue: NPCQueue = %NpcQueue
@onready var store1: Area2D = %store1
@onready var store2: Area2D = %store2
@onready var fridge: Area2D = %fridge
@onready var kitchen: Kitchen = $".."


func _ready() -> void:
	# Conecta la señal de interaccion del jugador
	player.object_interact.connect(_on_object_interact)

	# Cambia la visibilidad de los objetos para evitar errores
	oven.visible = false
	microwave.visible = false
	stove.visible = false
	
	fcupboard_bar.change_transparency(true)
	
	

# Maneja la interacción con los objetos de la cocina
func _on_object_interact(object: CollisionObject2D) -> void:
	inventory = inventorybar.get_tilebar_objects()
	var steak_count = inventory.get(Food.Items.RAW_STEAK, null)
	var tomato_count = inventory.get(Food.Items.TOMATO, null)
	var sausage_count = inventory.get(Food.Items.SAUSAGE, null)
	var bread_count = inventory.get(Food.Items.BREAD, null)
	var chesse_count = inventory.get(Food.Items.CHEDDAR, null)
	match object:
		store1:
			store1_bar.visible = true
			is_interacting = true
			activate_transfer(inventorybar, store1_bar)
		store2:
			store2_bar.visible = true
			is_interacting = true
			activate_transfer(inventorybar, store2_bar)
		fridge:
			fridge_bar.visible = true
			is_interacting = true
			activate_transfer(inventorybar, fridge_bar)
		fcupboard:
			is_interacting = true
			activate_transfer(inventorybar, fcupboard_bar)
		oven:
			if (steak_count != null and tomato_count != null):
				if inventorybar.update_bar(Food.Items.STEAK, 1): 
					inventorybar.update_bar(Food.Items.RAW_STEAK, -1)
					inventorybar.update_bar(Food.Items.TOMATO, -1)
					cooking_sphere(oven)
					return
			await get_tree().create_timer(0,5).timeout
			player.stop_interact()
		microwave:
			if (chesse_count != null and bread_count != null and tomato_count != null
			and steak_count != null):
				if inventorybar.update_bar(Food.Items.SANDWICH, 1):
					inventorybar.update_bar(Food.Items.BREAD, -1)
					inventorybar.update_bar(Food.Items.TOMATO, -1)
					inventorybar.update_bar(Food.Items.CHEDDAR, -1)
					inventorybar.update_bar(Food.Items.RAW_STEAK, -1)
					cooking_sphere(microwave)
					return
			await get_tree().create_timer(0,5).timeout
			player.stop_interact()
		stove:
			if (sausage_count != null and bread_count != null):
				if inventorybar.update_bar(Food.Items.HOTDOG, 1): 
					inventorybar.update_bar(Food.Items.SAUSAGE, -1)
					inventorybar.update_bar(Food.Items.BREAD, -1)
					cooking_sphere(stove)
					return
			await get_tree().create_timer(0,5).timeout
			player.stop_interact()
		queue:
			actual_dish = kitchen.actual_dish
			if inventory.has(actual_dish):
				npcqueue.pop_npc()
				npc_out.emit()
				inventorybar.update_bar(actual_dish, -1)
				await get_tree().create_timer(0,5).timeout
				player.stop_interact()
				return
			await get_tree().create_timer(0,5).timeout
			player.stop_interact()
	return


# Hace la animación cuando se está cocinando
func cooking_sphere(object: Node2D):
	is_cooking = true
	object.visible = true
	object.modulate = Color.WHITE

	var tween: Tween = create_tween()
	tween.tween_property(object, "modulate", Color.RED, 2.5)
	await get_tree().create_timer(2.5).timeout

	player.stop_interact()
	object.visible = false
	is_cooking = false


func activate_transfer(tile1: TileBar, tile2: TileBar):
	tile1.objective = tile2
	tile2.objective = tile1


func desactivate_transfer(tile1: TileBar, tile2: TileBar):
	tile1.objective = null
	tile2.objective = null


func _unhandled_input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("cancel"):
		if not is_cooking and is_interacting:
			player.stop_interact()
			if not inventorybar.objective == fcupboard_bar :
				inventorybar.objective.visible = false
			desactivate_transfer(inventorybar, inventorybar.objective)
			is_interacting = false
