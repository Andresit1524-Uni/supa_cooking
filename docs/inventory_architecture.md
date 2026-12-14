# Inventario
El sistema de inventario de Supa Cooking combina casillas interactivas (`Tile`) agrupadas en barras (`TileBar`). Toda la lógica de almacenamiento, capacidad y transferencia vive dentro de `TileBar`, coordinada por `KitchenInteract` al interactuar en la cocina.

<!-- TODO:
- Reemplazar el diccionario nativo de TileBar por nuestra tabla hash propia (HashTable).
- Retirar SignalBus de la configuración del proyecto si no se usará en ningún sistema.
-->

```mermaid
classDiagram
direction LR

namespace Interfaz {
    class Tile {
        <<Button>>
        +Food.Items ingredient
        +int count
    }
    class TileBar {
        <<GridContainer>>
        +int capacity
        +TileBar objective
        +Dictionary bar_objects
    }
}

class KitchenInteract

TileBar *-- Tile: 1..*
Tile ..> TileBar: Presionado
TileBar --> TileBar: Transfiere 1 ítem hacia objective
KitchenInteract ..> TileBar: Enlaza objective al interactuar
```

> El almacenamiento interno migrará a nuestra tabla hash propia. Más detalles en [Diccionarios](./inventory_by_dictionaries.md).

## Funcionamiento
- Cada `TileBar` guarda sus ítems en un diccionario nativo de Godot y los reparte visualmente en sus `Tile` en bloques de hasta 10 unidades.
- Cada `Tile` muestra tanto ingredientes como platos gracias al recurso unificado `FoodSprites`.
- Al interactuar con las tiendas, la nevera o la alacena, `KitchenInteract` enlaza la barra del jugador con la barra destino mediante la propiedad `objective`, y las desvincula al cancelar.
- Al presionar un `Tile`, `TileBar` transfiere 1 unidad de ese ítem hacia su `objective`.
- `SignalBus` continúa registrado como autoload, aunque su señal está comentada y sin uso.
