#import "utils.typ": *

// Documento solo-gráficas para exportar a PNG.
//
// Cada gráfica queda en su propia página, con el tamaño ajustado al
// contenido (sin márgenes de hoja), para obtener un PNG recortado por
// gráfica. Exportar con, por ejemplo:
//
//   typst compile --root <raiz-del-repo> --format png \
//     docs/Informe/graficas.typ docs/Informe/grafica-{n}.png
//
// Typst genera un PNG por página: grafica-1.png, grafica-2.png, ...

#set page(width: auto, height: auto, margin: 12pt, fill: none)
#set text(lang: "es", font: "Ancizar Sans")
#show raw: set text(font: "Google Sans Code NF")
#show math.equation: set text(font: "Erewhon Math")

#benchmark-plot(
  "../../test_results/graph_benchmarks.csv",
  title: [Grafo],
  value-start: 2,
  xlabel: [Número de nodos],
)

#pagebreak()

#benchmark-plot(
  "../../test_results/hash_table_benchmarks.csv",
  title: [Tabla hash],
)
