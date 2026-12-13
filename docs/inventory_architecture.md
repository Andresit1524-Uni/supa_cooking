# Inventario
El inventario en Supa Cooking se estructura con las siguientes clases. Usaremos anotaciones para autoloads o clases de Godot que heredan. Si no tienen anotaciones, heredan de `Node` o `RefCounted`.

<!-- TODO: pendiente la integración real entre TileBars e inventarios -->

```mermaid
classDiagram
direction LR

namespace Interfaz {
    class Tile {<<Button>>}
    class TileBar {<<GridContainer>>}
}

class InventoryManager {
    <<Autoload>>
    TileBar player_tilebar
    TileBar interaction_tilebar
    transfer(from: TileBar, inventory: Inventory)
}

class Inventory

%% Interfaz y TileBars
Tile --* TileBar: 1..*
TileBar o-- Inventory: 1
TileBar --> InventoryManager: Se registra (jugador o externo)
Tile ..> InventoryManager: Emite transferencia al clic
InventoryManager ..> Inventory: Actualiza inventarios
Inventory ..> TileBar: Actualiza la vista
```

> `Inventory` estará implementado sobre una clase custom de diccionarios. Más detalles en [Diccionarios](./inventory_by_dictionaries.md)

El orden de las interacciones es el siguiente:

```mermaid
sequenceDiagram

actor Jugador
participant Tile
participant TileBar
participant Inventory
participant InventoryManager

# Emisión
Jugador -->> Tile: El jugador presiona una casilla
Tile -->> TileBar: Notifica a su TileBar
TileBar -->> Inventory: El TileBar accede a su inventario
TileBar -->> InventoryManager: Envía su referencia y su inventario

# Recepción
InventoryManager -->> TileBar: Accede al TileBar de destino
TileBar -->> Inventory: Accede al inventario de destino
InventoryManager -->> Inventory: Actualiza los dos inventarios implicados

# Interfaz
Inventory -->> TileBar: Cada inventario manda a actualizar su TileBar
TileBar -->> Tile: Actualiza los sprites y cantidades de cada casilla
```

## Orden de la transferencia
El `TileBar` de destino puede ser el jugador (porque elegimos una casilla de la bodega, por ejemplo) o la casilla externa (ej. si estamos en la mesa, la mesa es el destino), donde el jugador es el emisor. Como solo existen dos órdenes posibles (jugador a externo y viceversa), podemos simplificar el proceso enormemente.

El enviar la referencia propia en la señal, el `InventoryManager` determina cuál caso es al clic usando referencias registradas por señales:

```mermaid
flowchart LR

R([TileBar se registra]) --> J{¿El nodo padre es el jugador?}
J -->|Sí| IJ[Es inventario de jugador]
J -->|No| IE[Es inventario externo]

IJ & IE --> I[Registra como el inventario del tipo correspondiente]
```
El TileBar del jugador se registra al arrancar y los demás al interactuar. Luego se quitan del registro cuando acaba la interacción.

```mermaid
flowchart LR

C([Clic en un TileBar]) --> V[Se envía la referencia del TileBar de origen al InventoryManager]
V --> J{¿Es el TileBar del jugador?}
J -->|Sí| EE[Envía al TileBar externo]
J -->|No| EJ[Envía al TileBar del jugador]
```

Bajo este nuevo esquema **`SignalBus` desaparece**.
