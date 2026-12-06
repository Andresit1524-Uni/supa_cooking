extends Node2D

@onready var inventory_bar: TileBar = $CanvasLayer/UI/InventoryBar
@onready var inventory_bar_2: TileBar = $CanvasLayer/UI/InventoryBar2






func _ready() -> void:
	inventory_bar.objetive = inventory_bar_2
	inventory_bar_2.objetive = inventory_bar
	inventory_bar_2.update_bar(FoodData.Ingredients.BREAD, 50)

func _process(_delta: float) -> void:
	pass
