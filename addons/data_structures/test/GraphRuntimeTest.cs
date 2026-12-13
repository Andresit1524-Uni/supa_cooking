using System;
using System.Diagnostics;
using System.IO;
using Godot;

/// <summary>
/// Prueba de tiempos de ejecución para el grafo genérico, que en este caso probaremos con enteros.
/// </summary>
/// <remarks>
/// Creado por Andrés López
/// </remarks>
namespace DataStructures.Test
{
    public class GraphRuntimeTest
    {
        static readonly string outputPath = Path.Combine("test_results", "graph_benchmarks.csv");
        static readonly int[] dataSizes = [1, 10, 100, 1000, 10000, 100000]; // Tamaños de grafo (solo en nodos)
        static readonly double density = 0.5; // Proporción de aristas respecto al total (densidad)
                                              // TODO: evaluar si este enfoque de densidad es adecuado
        static readonly Random random = new(42); // Semilla fija para reproducibilidad


        public static async void RunBenchmarks()
        {
            // Calentamiento
            TestIsEdge(10);
            TestGetAllEdges(10);
            TestGetNeighbors(10);

            Directory.CreateDirectory(Path.GetDirectoryName(outputPath));

            using (StreamWriter writer = new(outputPath))
            {
                writer.WriteLine("Nodos; Aristas; IsEdge (ns); GetAllEdges (ns); GetNeighbors (ns)");
                GD.Print("Iniciando pruebas para Graph...");

                foreach (int n in dataSizes)
                {
                    // 1. Prueba IsEdge - O(E)
                    double isEdgeTime = TestIsEdge(n);
                    // 2. Prueba GetAllEdges - O(E)
                    double getAllEdgesTime = TestGetAllEdges(n);
                    // 3. Prueba GetNeighbors - O(deg)
                    double getNeighborsTime = TestGetNeighbors(n);

                    writer.WriteLine($"{n}; {n * n * density}; {isEdgeTime:F0}; {getAllEdgesTime:F0}; {getNeighborsTime:F0}");
                    GD.Print($"[Graph] Completado N = {n}");
                }

                GD.Print($"Resultados de Graph guardados en: {outputPath}");
            }
        }

        private static double TestIsEdge(int n)
        {
            Graph graph = NewPopulate(n);

            var sw = Stopwatch.StartNew();
            for (int i = 0; i < n; i++)
            {
                int a = random.Next(0, n);
                int b = random.Next(0, n);

                _ = graph.IsEdge(a, b);
            }

            sw.Stop();
            return sw.Elapsed.TotalNanoseconds / n;
        }

        private static double TestGetAllEdges(int n)
        {
            // TODO: validar que esta estructura de test es adecuada
            double total = 0;
            for (int i = 0; i < n; i++)
            {
                Graph graph = NewPopulate(n);

                var sw = Stopwatch.StartNew();
                _ = graph.GetAllEdges();
                sw.Stop();

                total += sw.Elapsed.TotalNanoseconds;
            }

            return total / n; // Promedio
        }

        private static double TestGetNeighbors(int n)
        {
            Graph graph = NewPopulate(n);

            var sw = Stopwatch.StartNew();
            for (int i = 0; i < n; i++)
            {
                _ = graph.GetNeighbors(random.Next(0, n));
            }

            sw.Stop();
            return sw.Elapsed.TotalNanoseconds / n; // Promedio
        }

        // Auxiliar: obtiene un grafo de estado llenado de manera aleatoria
        private static Graph NewPopulate(int n)
        {
            Graph graph = new();

            // Nodos
            for (int i = 0; i < n; i++)
            {
                graph.adyacencyList.Add(i, []);
            }

            // Aristas al azar
            for (int i = 0; i < n * density; i++)
            {
                int a = random.Next(0, n);
                int b = random.Next(0, n);

                // Se devuelve si la arista ya está
                if (graph.adyacencyList[a].Contains(b))
                {
                    i--;
                    continue;
                }

                graph.adyacencyList[a].Add(b);
            }

            return graph;
        }
    }
}
