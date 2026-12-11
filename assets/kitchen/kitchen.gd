## Escena de la cocina
class_name Kitchen extends Node2D


@onready var inventory_bar: TileBar = %InventoryBar
@onready var inventory_bar_2: TileBar = %InventoryBar2


func _ready() -> void:
	inventory_bar.objective = inventory_bar_2
	inventory_bar_2.objective = inventory_bar
	inventory_bar_2.update_bar(Food.Items.BREAD, 50)
