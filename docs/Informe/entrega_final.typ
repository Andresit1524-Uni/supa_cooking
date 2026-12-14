#import "utils.typ": *
#show: style

#align(center)[
  #title()
  *Integrantes:* Hayran Andrés López, Daniel Alejandro Durán, Andrés Eduardo Sierra, Jeison Steven Guio, David Santiago Muñoz.

  #divider()
]

= Descripción del problema

#emph[La descripción detallada del problema se encuentra en la segunda entrega [6]; aquí resumimos lo esencial.]

*Supa Cooking* es un juego de cocina por turnos en el que varios flujos de información deben coordinarse sin degradar el rendimiento, aprovechando lo aprendido en estructuras de datos. Las funciones a implementar son:

+ *Atención a clientes:* las solicitudes ingresan secuencialmente y se atienden en el mismo orden en que llegan, cada una con su propio tiempo de espera.
+ *Armado de platillos:* construcción paso a paso de los alimentos por capas, donde el último ingrediente colocado es el primero que se puede retirar si hay un error.
+ *Control de inventario:* cada inventario (jugador, bodega, alacena) guarda un conteo de ingredientes asociado por clave, con un espacio limitado que obliga a viajes estratégicos a la bodega.
+ *Búsqueda de recetas:* comprobación rápida de si una secuencia de ingredientes corresponde a una receta válida.
+ *Máquina de estados del juego:* las pantallas, menús y fases de la partida forman un conjunto de estados con transiciones válidas entre ellos.
+ *Módulo de lavado de vajilla:* en una sala aparte, los platos sucios se apilan y se lavan contra reloj.

Cada una de estas funciones impone un patrón de acceso distinto (FIFO, LIFO, acceso por clave, transiciones entre nodos), y elegir la estructura de datos adecuada para cada caso es justamente el reto central del proyecto.

= Entornos de desarrollo y ejecución

#emph[Detallados en la segunda entrega [6].] Resumen:

- *GDScript:* lógica del juego y tabla hash (su `hash` nativo acepta cualquier tipo de dato).
- *C\#:* estructuras de datos genéricas del plugin `addons/data_structures` (GDScript no permite genéricos).
- *Typst:* redacción de los informes.
- *Visual Studio Code* para programar y *Godot Engine `.NET` v4.7.2* con *`.NET 10`* como motor.
- Las mediciones de tiempos se ejecutan en las escenas de prueba (`addons/data_structures/test/entry`) y se exportan a CSV en `test_results/`.

= Descripción general del MVP

El MVP (producto mínimo viable) de *Supa Cooking* es un prototipo jugable de un juego de cocina en el que:

- El jugador recibe pedidos de clientes y toma uno a uno del frente de la cola de pedidos.
- Va a la bodega por ingredientes, los guarda en un inventario limitado y los traslada a la alacena.
- Arma cada platillo apilando los ingredientes en el orden correcto, y puede retirar el último si se equivoca.
- Entrega el plato en el mostrador y repite hasta vaciar la cola de pedidos.
- Navega entre las distintas pantallas y fases del juego a través de una máquina de estados (grafo).

El módulo de lavado de vajilla se diseñó pero *no llegó a implementarse* en esta entrega; queda planteado como mejora futura.

Las estructuras de datos están implementadas *manualmente, sin usar las colecciones de la librería estándar*, y viven en el plugin `addons/data_structures`. Sin embargo, de ellas *solo el grafo y la tabla hash quedaron integrados dentro del juego*. Las estructuras escritas en C\# que heredan del arreglo dinámico (pila y cola) no pudieron usarse desde la lógica del juego por limitaciones de interoperabilidad entre C\# y GDScript, así que en esas mecánicas se reemplazaron por estructuras nativas de GDScript.

= Diseño e implementación

Las estructuras de datos, todas implementadas manualmente (sin librerías), son las siguientes. En cada caso indicamos la estructura, el lenguaje, la mecánica que soporta y si quedó *integrada* en el juego o solo existe como estructura medida en el plugin. El grafo y la tabla hash son las únicas que se integraron; las estructuras en C\# que heredan del arreglo dinámico (pila y cola) se implementaron y midieron, pero no se pudieron usar desde la lógica del juego, así que en el juego se reemplazaron por estructuras nativas de GDScript.

#figure(
  caption: [Estructuras implementadas y su uso dentro del juego.],
)[
  #table(
    columns: 5,
    align: left,
    [*Estructura*], [*Archivo*], [*Lenguaje*], [*Uso en el juego*], [*Integrada*],
    `DynamicArray<T>`, `DynamicArray.cs`, `C#`, [Base del resto de estructuras], [No],
    `Stack<T>`, `Stack.cs`, `C#`, [Armado de platillos], [No],
    `Queue<T>`, `Queque.cs`, `C#`, [Cola de pedidos], [No],
    `Graph`, `Graph.cs`, `C#`, [Máquina de estados], [Sí],
    `HashTable`, `hash_table.gd`, `GDScript`, [Búsqueda por clave], [Sí],
  )
]

== Arreglo dinámico, pila y cola circular

Ya se detallaron en la segunda entrega [6]: el `DynamicArray<T>` duplica su capacidad al llenarse y es la base de la pila (`Stack<T>`, LIFO) y la cola (`Queue<T>`, FIFO, implementada como cola circular con dos índices cíclicos). Las tres están escritas en C\# pero *no se integraron en el juego* por el problema de interoperabilidad; las mecánicas de armado de platillos y cola de pedidos se resolvieron con estructuras nativas de GDScript.

== Grafo (`Graph`) #emph[(nuevo)]

Implementa un grafo dirigido mediante *lista de adyacencia* (un diccionario donde cada nodo apunta al arreglo de sus vecinos). Expone `IsEdge`, `GetAllEdges` y `GetNeighbors`.

- *Máquina de estados:* cada estado del juego (menú, cocina, pausa, etc.) es un nodo y cada transición válida es una arista dirigida. `IsEdge` responde si una transición está permitida. Esta es una de las dos estructuras que *sí quedaron integradas* en el juego.
- *Implementación de transiciones:* el grafo no se usó solo para la máquina de estados. También modela las transiciones válidas entre pantallas y fases del juego en general, de modo que el flujo de navegación (qué pantalla puede llevar a cuál) se valida con `IsEdge` y se recorre con `GetNeighbors`.

== Tabla hash (`HashTable`) #emph[(nueva)]

Tabla hash con *encadenamiento* (cada cubeta es un arreglo de pares clave-valor) escrita en GDScript. Usa la función `hash` nativa de Godot ajustada al tamaño de la tabla con `posmod`, de modo que acepta cualquier tipo de clave. Cuando el factor de carga supera `0.75` duplica la capacidad y redistribuye las entradas (`_resize`). Expone `set_value`, `get_value`, `has` y `remove`.

- *Búsqueda por clave:* respalda la consulta de datos indexados por clave (ítems y recetas) en tiempo promedio constante. Es la otra estructura que *sí quedó integrada*, aprovechando que está escrita en GDScript y evita el problema de interoperabilidad.

= Análisis de complejidad

La complejidad de la pila, la cola circular y el arreglo dinámico se analizó en la segunda entrega [6] (operaciones al final e índice en $O(1)$; inserción/borrado intermedio en $O(n)$). Aquí analizamos las dos estructuras nuevas.

En el grafo con lista de adyacencia, `IsEdge` y `GetNeighbors` dependen del grado del nodo consultado, no del total de nodos, por lo que se mantienen prácticamente constantes. En cambio, `GetAllEdges` debe recorrer todos los nodos y todas sus aristas, así que es $O(V + E)$.

En la tabla hash con encadenamiento y buen factor de carga, `set_value`, `get_value`, `has` y `remove` son $O(1)$ en promedio; en el peor caso (muchas colisiones en una misma cubeta) degradan a $O(n)$.

#figure(
  caption: [Complejidad teórica de grafo (lista de adyacencia) y tabla hash.],
)[
  #table(
    columns: 3,
    align: left,
    [*Estructura*], [*Operación*], [*Complejidad*],
    `Graph`, `IsEdge`, $O(d)$,
    `Graph`, `GetNeighbors`, $O(d)$,
    `Graph`, `GetAllEdges`, $O(V + E)$,
    `HashTable`, `set_value`, [$O(1)$ prom.],
    `HashTable`, `get_value`, [$O(1)$ prom.],
    `HashTable`, `has`, [$O(1)$ prom.],
    `HashTable`, `remove`, [$O(1)$ prom.],
  )
]

donde $d$ es el grado del nodo, $V$ el número de nodos y $E$ el número de aristas.

= Reporte de pruebas y resultados empíricos

Para analizar el comportamiento real de estos métodos utilizamos medidas de tiempo de alta precisión. El esquema de medición es el siguiente:

- Medimos el rendimiento con 10, 100, 1000, ..., hasta $10^5$ operaciones (en el grafo, nodos).
- La medición es por cada método de cada estructura, promediando varios intentos.
- Para cada estructura reportamos una tabla de tiempos y una gráfica.
- Las gráficas están en escala logarítmica para evidenciar todas las escalas adecuadamente.
- Los tiempos se reportan en *nanosegundos*.

Los datos están registrados en archivos CSV independientes dentro de `test_results/`. Para cada estructura se muestra su tabla de tiempos junto a la gráfica correspondiente. Estas mismas gráficas también se generan por separado en el documento `graficas.typ` (exportable a PNG con fondo transparente) para reutilizarlas en otros materiales.

El arreglo dinámico, la pila y la cola ya se reportaron en la segunda entrega [6], así que aquí nos centramos en las dos estructuras nuevas: el grafo y la tabla hash.

== Grafos
`IsEdge` y `GetNeighbors` se mantienen planos al crecer el número de nodos, porque solo consultan la lista de adyacencia del nodo pedido. `GetAllEdges` crece de forma clara con el tamaño del grafo, pues recorre todos los nodos y aristas.

#benchmark-table-plot("../../test_results/graph_benchmarks.csv", value-start: 2, xlabel: [Número de nodos])

== Tablas hash
Las cuatro operaciones (`SetValue`, `GetValue`, `Has`, `Remove`) se mantienen aproximadamente constantes al crecer $n$, confirmando el comportamiento $O(1)$ promedio. `SetValue` es la más costosa porque, al superar el factor de carga, dispara el redimensionamiento y la redistribución de las entradas.

#benchmark-table-plot("../../test_results/hash_table_benchmarks.csv")

= Discusión y análisis comparativo

Centrándonos en las estructuras nuevas, los resultados empíricos coinciden con la complejidad teórica:

- El grafo separa claramente las consultas locales (`IsEdge`, `GetNeighbors`, planas) de la enumeración global `GetAllEdges` (creciente, $O(V+E)$). Por eso conviene para modelar transiciones entre estados, donde las consultas son locales.
- La tabla hash conserva tiempos casi constantes gracias al encadenamiento y al control del factor de carga, ideal para asociar y consultar por clave (recetas e ítems).

El rendimiento es más que suficiente para el juego, que no maneja grandes volúmenes de datos.

= Video demostrativo

Gameplay del prototipo funcional, con una duración máxima de 4 minutos:

#link("https://drive.google.com/drive/folders/1dk3Zabcnik24zqPfpqZDfB66fjQZSRdd?usp=drive_link")[Ver gameplay]

= Integrantes, roles y actividades

#figure(
  caption: [Integrantes, roles y actividades realizadas por cada miembro.],
)[
  #table(
    columns: 3,
    align: left,
    [*Integrante*], [*Rol*], [*Actividades realizadas*],
    [Hayran Andrés López], [Líder técnico], [Grafo; arreglo dinámico; animaciones, movimiento, NPCs y documentación en Markdown; coordinación del repositorio],
    [David Santiago Muñoz], [Desarrollador], [Tabla hash, pila y cola; arreglo dinámico; redacción de los informes],
    [Daniel Alejandro Durán], [Coordinador], [Lógica del juego, cocina, escenario e inventario; assets],
    [Andrés Eduardo Sierra], [Desarrollador], [Arreglo dinámico y pruebas de las estructuras],
    [Jeison Steven Guio], [Desarrollador], [Módulo de lavado de vajilla (rama `Jeison-lavadero`, sin integrar)],
  )
]

= Dificultades enfrentadas y lecciones aprendidas

#emph[Las dificultades de las entregas anteriores (genéricos en GDScript, cola circular, medición de tiempos) ya se documentaron [6]. Las propias de esta entrega son:]

- *Implementación de las estructuras:* en general, todas las estructuras de datos fueron difíciles de implementar manualmente, al tener que construir desde cero el manejo de memoria, los genéricos y las operaciones que una librería estándar daría resueltas.
- *Interoperabilidad C\# ↔ GDScript:* nuestra mayor dificultad fue integrar en el juego las estructuras escritas en C\# que heredan del arreglo dinámico (pila y cola). La interoperabilidad entre C\# y GDScript no fue suficiente para invocar esos métodos desde la lógica del juego, de modo que solo el grafo y la tabla hash quedaron realmente integrados; en el resto de mecánicas recurrimos a estructuras nativas de GDScript. La lección es evaluar temprano el límite de la interoperabilidad antes de comprometer un diseño que cruce ambos lenguajes.
- *Factor de carga en la tabla hash:* entendimos en la práctica por qué `set_value` es la operación más costosa (dispara el redimensionamiento) y por qué controlar el factor de carga mantiene las búsquedas constantes.

= Conclusiones

Implementamos manualmente las cinco estructuras de datos propuestas (arreglo dinámico, pila, cola circular, grafo y tabla hash) y medimos su rendimiento. Las pruebas empíricas confirman que cada una se comporta según su complejidad teórica. Sin embargo, *solo el grafo y la tabla hash se integraron dentro del juego*; la pila, la cola y el arreglo dinámico, escritos en C\#, no pudieron usarse desde GDScript por limitaciones de interoperabilidad, y en esas mecánicas se usaron estructuras nativas de GDScript.

El proyecto nos enseñó a escoger la estructura de datos correcta para cada patrón de acceso, a medir el rendimiento de forma rigurosa y a reconocer temprano los límites técnicos de combinar dos lenguajes en un mismo motor. Como *mejoras futuras* quedan: integrar el módulo de lavado de vajilla, lograr integrar las estructuras en C\# (o reimplementarlas en GDScript) para unificar el código, y optimizar la enumeración global del grafo (`GetAllEdges`).

= Referencias
#set enum(numbering: "[1]")

+ Godot Engine, "Godot Engine documentation (stable)," 2026. [En línea]. Disponible: #link("https://docs.godotengine.org/en/stable/").
+ Godot Engine, "C\# scripting," _Godot Engine documentation (4.x)_, 2026. [En línea]. Disponible: #link("https://docs.godotengine.org/es/4.x/tutorials/scripting/c_sharp/index.html").
+ Microsoft, "C\# documentation," 2026. [En línea]. Disponible: #link("https://learn.microsoft.com/en-us/dotnet/csharp/").
+ Typst, "Page setup guide," _Typst documentation_, 2026. [En línea]. Disponible: #link("https://typst.app/docs/guides/page-setup/").
+ T. H. Cormen, C. E. Leiserson, R. L. Rivest y C. Stein, _Introduction to Algorithms_, 3.ª ed. Cambridge, MA: MIT Press, 2009.
+ Equipo Supa Cooking, "Supa Cooking: segunda entrega," 2026. [En línea]. Disponible: #link("https://github.com/Andresit1524-Uni/supa_cooking/blob/main/docs/Informe/segunda_entrega.pdf").
+ Equipo Supa Cooking, "Supa Cooking (repositorio del proyecto)," 2026. [En línea]. Disponible: #link("https://github.com/Andresit1524-Uni/supa_cooking").
