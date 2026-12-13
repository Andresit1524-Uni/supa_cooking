## Escena de la cocina
class_name Kitchen extends Node2D


@onready var inventory_bar: TileBar = %InventoryBar
@onready var store1_bar: TileBar = %store1Bar
@onready var store2_bar: TileBar = %store2Bar
@onready var fridge_bar: TileBar = %fridgeBar



func _ready() -> void:
	store1_bar.update_bar(Food.Items.BREAD, 50)
	store1_bar.update_bar(Food.Items.TOMATO, 50)
	store2_bar.update_bar(Food.Items.TOMATO, 50)
	store2_bar.update_bar(Food.Items.BREAD, 50)
	fridge_bar.update_bar(Food.Items.CHEDDAR, 50)
	fridge_bar.update_bar(Food.Items.RAW_STEAK, 25)
	fridge_bar.update_bar(Food.Items.SAUSAGE, 30)
