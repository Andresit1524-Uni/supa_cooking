## Estructura de los datos

### Ingredientes y recetas
Primeramente, usaremos un enum para almacenar una lista directa de los ingredientes y de los platos. `FoodSprites` los relaciona usando recetas:

```mermaid
classDiagram
direction LR

%% Autoload de datos
namespace Food {
    class Items { <<Enum>> }
}

%% Sprites
class FoodSprites {
    <<Resource>>
    +Dictionary~Ingredients, Texture2D~ ingredient_sprites
    +Dictionary~Dishes, Texture2D~ dish_sprites
}

%% Recetas
class FoodRecipes {
    +Dictionary~Dishes, Array~Ingredients~~ recipes_ingredients
}

FoodSprites --o Items
FoodRecipes --o Items
```

Se implementarán en GDScript debido a que C# no permite exportar genéricos, los cuales eran necesarios para usar nuestro `DynamicArray`.

> [!Warning]
>
> Godot no soporta tipado anidado:
> 
> ```gdscript
> # -> assets/data/food_recipes.gd
> # Error: tipos anidados no soportados
> var recipes_ingredientes: Dictionary[Dishes, Array[Food.Items]]
> ```
>
> Por lo que usaremos un arreglo genérico de Godot en su lugar. C# si permite este anidamiento.
> 
> ```gdscript
> var recipes_ingredientes: Dictionary[Dishes, Array]
> ```
