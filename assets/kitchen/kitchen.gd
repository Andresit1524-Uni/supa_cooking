## Escena de la cocina
class_name Kitchen extends Node2D


# Barras de los inventarios dentro del juego
@onready var inventory_bar: TileBar = %InventoryBar
@onready var store1_bar: TileBar = %store1Bar
@onready var store2_bar: TileBar = %store2Bar
@onready var fridge_bar: TileBar = %fridgeBar
#Etiquetas de la interfaz
@onready var actual_dish_label: Label = %actual_dish_label
@onready var timer_label: Label = %Timer_label

## Temporizador para que el cliente se vaya si se agota el tiempo
@onready var timer: Timer = %Timer
## Recetas del nivel 
@onready var level_recipes: Array = [Food.Items.HOTDOG, Food.Items.SANDWICH, Food.Items.STEAK]
## Cola de npc
@onready var npc_queue: NPCQueue = %NpcQueue
@onready var interactuables: KitchenInteract = $interactuables
## Es el plato que se debe dar al cliente en el momento
var actual_dish: int:
	set(value):
		actual_dish = value
		if actual_dish_label:
			actual_dish_label.text = ("Plato actual: " + str(Food.Items.find_key(actual_dish)))
## Cantidad de NPC's en el nivel para saber si ya acabó
var npc_count: int


func _ready() -> void:
	store1_bar.update_bar(Food.Items.BREAD, 50)
	store1_bar.update_bar(Food.Items.TOMATO, 50)
	store2_bar.update_bar(Food.Items.TOMATO, 50)
	store2_bar.update_bar(Food.Items.BREAD, 50)
	fridge_bar.update_bar(Food.Items.CHEDDAR, 50)
	fridge_bar.update_bar(Food.Items.RAW_STEAK, 25)
	fridge_bar.update_bar(Food.Items.SAUSAGE, 30)
	interactuables.npc_out.connect(_on_npc_out.bind())
	actual_dish = level_recipes.pick_random()
	npc_count = npc_queue.npc_count


func _process(_delta: float) -> void:
	# Actualiza la etiqueta del tiempo restante
	if not timer.is_stopped():
		timer_label.text = "Tiempo restante: " + "%d" % timer.time_left
	#Si ya no quedan NPC en la cola, termina el juego
	if npc_count == 0:
		timer.stop()
		timer_label.text = "Clientes atendidos"
		actual_dish_label.text = "Juego completado"


## Señal de que se acabó el tiempo y el cliente debe irse
func _on_timer_timeout() -> void:
	actual_dish = level_recipes.pick_random()
	npc_queue.pop_npc()
	npc_count -= 1
	timer.start(randi_range(20, 40))


## Señal que se recibe cuando un npc recibe su comida y sale de la cola
func _on_npc_out():
	npc_count -= 1
	actual_dish = level_recipes.pick_random()
	timer.start(randi_range(20, 30))
	return
