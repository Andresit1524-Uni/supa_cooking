# Diccionarios para inventarios
Los inventarios usaron Stacks (que en realidad eran contadores) con nefastas consecuencias para la calidad del programa. Por ello, los sustituiremos por **diccionarios**, los cuales crearemos con base en los arreglos dinámicos implementados.

```mermaid
classDiagram
direction LR

class Inventory
class FoodStacks
class SCDictionary~K, V~
class DynamicArray~T~
namespace Food {
	class Items {<<enum>>}
}

Inventory ..> FoodStacks
FoodStacks --|> SCDictionary: K = Food.Items \n V = int
FoodStacks ..> Items
SCDictionary ..> DynamicArray: Implementación
``` 

`FoodStacks` es una clase en C# que implementa el diccionario con tipos específicos, pues GDScript no soporta genéricos. Cualquier otro caso de uso del diccionario se explicará en su momento.

La clase diccionario se le coloca un prefijo `SC` porque `Dictionary` ya es clase base de Godot.

## Unificación de items
De [FoodData (anterior)](deprecated/old_food_data.mmd) sabemos que tenemos dos enumeradores que contienen los ingredientes y los platos. Ahora los unificaremos en el enumerador `Food.Items`. Más detalles [aquí](food_data.md).
