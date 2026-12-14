# Diccionarios para inventarios
Los inventarios usaron Stacks (que en realidad eran contadores) con nefastas consecuencias para la calidad del programa. Por ello, los sustituiremos por **diccionarios**, los cuales crearemos con base en los arreglos dinámicos implementados.

```mermaid
classDiagram
direction LR

class Inventory
class FoodStacks
class HashTable~K, V~
class DynamicArray~T~
namespace Food {
	class Items {<<enum>>}
}

Inventory ..> FoodStacks
FoodStacks --|> HashTable: K = Food.Items \n V = int
FoodStacks ..> Items
HashTable ..> DynamicArray: Implementación
``` 

`FoodStacks` es una clase en C# que implementa el diccionario con tipos específicos, pues GDScript no soporta genéricos. Cualquier otro caso de uso del diccionario se explicará en su momento.

La clase diccionario se le coloca un prefijo `SC` porque `Dictionary` ya es clase base de Godot.

## Unificación de items
De [FoodData (anterior)](deprecated/old_food_data.mmd) sabemos que tenemos dos enumeradores que contienen los ingredientes y los platos. Ahora los unificaremos en el enumerador `Food.Items`. Más detalles [aquí](food_data.md).

> [!NOTE]
>
> **Estado actual:**
> - Los ítems y sprites ya están unificados bajo `Food.Items` y `FoodSprites`.
> - `HashTable` (implementada en GDScript con encadenamiento y redimensionamiento automático) ya cuenta con pruebas de rendimiento.
> - Por ahora, `TileBar` sigue usando un diccionario nativo de Godot de forma temporal, y `FoodStacks` e `Inventory` aún no han sido implementados.

<!-- TODO:
- Integrar HashTable en TileBar (o envolverla en FoodStacks e Inventory según el diseño final).
-->
