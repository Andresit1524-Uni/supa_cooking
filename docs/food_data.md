## Estructura de los datos

### Ingredientes y recetas
Primeramente, usamos un enum unificado (`Food.Items`) para almacenar la lista de ingredientes y platos. `FoodSprites` los relaciona con sus texturas y `FoodRecipes` define las recetas de cada plato:

```mermaid
classDiagram
direction LR

%% Datos unificados
class Food {
    <<RefCounted>>
}

namespace Food {
    class Items { <<Enum>> }
}

%% Sprites
class FoodSprites {
    <<Resource>>
    +Dictionary~Food.Items, Texture2D~ food_sprites
}

%% Recetas
class FoodRecipes {
    +Dictionary~Food.Items, Array~ recipes
}

FoodSprites --o Items
FoodRecipes --o Items
```

`FoodRecipes` (`assets/data/food_recipes.gd`) y `FoodSprites` (`assets/data/food_sprites.gd`) se implementaron en GDScript por simplicidad y soporte para `@export`, ya que C# no permite exportar tipos genéricos como `DynamicArray`.

> [!NOTE]
>
> `Food.Items` (`assets/data/food.gd`) define actualmente `NONE`, cinco ingredientes (`BREAD`, `CHEDDAR`, `SAUSAGE`, `RAW_STEAK`, `TOMATO`) y tres platos (`HOTDOG`, `SANDWICH`, `STEAK`).

> [!Warning]
>
> Godot no soporta tipado anidado:
> 
> ```gdscript
> # -> assets/data/food_recipes.gd
> # Error: tipos anidados no soportados
> @export var recipes: Dictionary[Food.Items, Array[Food.Items]]
> ```
>
> Por lo que usaremos un arreglo genérico de Godot en su lugar. C# si permite este anidamiento.
> 
> ```gdscript
> @export var recipes: Dictionary[Food.Items, Array]
> ```

<!-- TODO:
- FoodRecipes todavía no hereda de Resource ni se consulta en kitchen_interact.gd (las recetas en oven, microwave y stove están codificadas manualmente).
-->
