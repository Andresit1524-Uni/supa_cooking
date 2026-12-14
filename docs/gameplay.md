## Proceso de cocinado
1. Tomas un plato de la cola de pedidos. Solo puedes sacar uno, como post-it
2. La alacena permite guardar ingredientes, los cuales se almacenan en _HashMaps_ (una cuenta de stacks)
3. Toma los ingredientes que necesitas de la alacena y lo mandas a la máquina y/o lo emplatas dependiendo del caso
4. Cada plato exige un orden para sus ingredientes, y no puedes poner los ingredientes incorrectos o en otro orden
5. Solo puedes mover un stack a la vez si quieres cocinar, pero máximo 5 para cargar hacia y desde la bodega
6. Deberás ir al bodega por ingredientes, los cuales guardas en un inventario y los pasas a la alacena
7. Puedes devolver elementos de la alacena a la bodega para evitar quedarte sin espacio
8. El inventario está limitado para exigir viajes más estratégicos a la bodega
9. Una vez emplatado, entrega al mostrador el plato
10. Repite hasta dejar vacía la cola de pedidos

## Lavar los platos
1. Estarás en una sala aparte, con un lavabo y pilas de platos sucios a la izquierda
2. Deberás poner platos en un inventario, mandarlos al fregadero y ponerlos a la derecha
3. No hay que secar los platos.
4. Habrá un límite de tiempo para lavar los platos

## Flujo de funcionamiento
```mermaid
sequenceDiagram
    actor Jugador
    participant Mostrador
    participant Inventario
    participant Cocina
    participant Lavaplatos

    Jugador ->> Mostrador: Inicia la jornada
    Mostrador ->> Jugador: Debes atender clientes
    Jugador ->> Inventario: Gestiona el inventario con tus ingredientes
    Mostrador ->> Jugador: Se genera una orden y se inserta en la cola de pedidos
    Jugador ->> Mostrador: Se extrae el pedido al frente de la cola
    Jugador ->> Cocina: Se busca la receta en el árbol de recetas para comparar la secuencia
    Jugador ->> Cocina: Por cada ingrediente seleccionado, se añade a la pila de armado
    Jugador ->> Cocina: Cocina el plato con los ingredientes correctos
    Jugador ->> Mostrador: Entrega el plato
    Mostrador ->> Lavaplatos: El plato se añade solo al acabarse
    Jugador ->> Lavaplatos: Lava los platos al final del día
```

> [!NOTE]
>
> Este documento describe el flujo objetivo del juego. Actualmente ya están implementados:
> - **Inicio:** `StartMenu` con transición a cocina.
> - **Cocina:** 
>   - Selección aleatoria de plato
>   - Temporizador de paciencia por cliente
>   - Fin de nivel al llegar quedar sin NPCs
>   - Transferencia entre `InventoryBar` y los armarios e inventarios de la cocinas
>   - Cocinado con cada electrodoméstico
>   - Entrega en fila
> - **Lavaplatos:** escena visual base sin scripts conectados todavía.
>
> Además, las recetas en `FoodRecipes` usan un `Dictionary` (`FoodRecipes.recipes`) y aún no un árbol de recetas.

<!-- TODO:
- Reemplazar las recetas fijas de kitchen_interact.gd por consultas a FoodRecipes y añadir armado paso a paso por capas (DataStructures.Stack<T>).
- Conectar NPCQueue (actualmente Array[NPCCharacter]) con DataStructures.Queue<T> y asociar el pedido a cada NPC en la cola.
- Definir escenas/límites separados para bodega (5 stacks) vs cocina (1 stack), ya que hoy store1, store2 y fridge operan dentro de kitchen.tscn.
- Añadir transición hacia assets/laundry/laundry.tscn al finalizar la jornada, junto con la lógica de pilas (dirty_dishes / clean_dishes) y temporizador de lavado.
- Revisar los temporizadores create_timer(0,5) en kitchen_interact.gd (coma en lugar de 0.5).
-->
