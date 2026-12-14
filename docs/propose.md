# Diseño
Supa Cooking supone ser un juego donde se expresa el uso de estructuras de datos enseñadas en el curso, con el propósito de resolver los problemas típicos del desarrollo de videojuegos.

El diseño de Supa Cooking está detallado acá:

```mermaid
mindmap
    root((Proyecto))
        Desarrollo
            Godot Engine
            GDScript
            C# / .NET
        Lógica
            Escenas y nodos
            Estructuras de datos
                Arreglo dinámico
                Pilas
                Colas
                Grafos
                Hashmaps
            Puntaje y objetivos
                Entrega de platos
                Atención al cliente
                Eficiencia
                Precios
        Interfaz
            Botones
            Entrada de teclado y mouse
        Gráficos
            Personajes
            Escenario
            Artículos
```

> [!NOTE]
>
> **Estado actual:** ya cuentan con implementación las estructuras de datos base (arreglos dinámicos, pilas, colas circulares, grafos y tabla hash), la máquina de estados del personaje, el menú de inicio, el flujo principal de la cocina (tiendas, alacena, electrodomésticos y cola de clientes) y la escena visual del lavaplatos.

<!-- TODO:
- Integrar la tabla hash en los inventarios y conectar las pilas y colas al armado de platos, el lavado y la fila de clientes.
- Completar la lógica del lavaplatos y el sistema de puntaje, eficiencia y precios.
-->
