## Proceso de cocinado
1. Tomas un plato de la cola de pedidos. Solo puedes sacar uno, como post-it
2. La alacena permite guardar ingredientes, los cuales se almacenan en _stacks_
3. Toma los ingredientes que necesitas de la alacena y lo mandas a la máquina y/o lo emplatas dependiendo del caso
4. Cada plato exige un orden para sus ingredientes, y no puedes poner los ingredientes incorrectos o en otro orden
5. Solo puedes llevar un stack a la vez si quieres cocinar, pero máximo más (definir cuantos) para moverte hacia y desde la bodega
6. Deberás ir al bodega por ingredientes, los cuales guardas en un inventario y los pasas a la alacena
7. Puedes devolver elementos de la alacena a la bodega para evitar quedarte sin espacio
8. Los stacks y el inventario serán limitados para exigir viajes más estratégicos a la bodega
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
