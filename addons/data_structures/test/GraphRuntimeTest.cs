using System;
using System.Collections.Generic;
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
        static readonly int repetitions = 100;
        static readonly double density = 0.5; // Proporción de aristas respecto al los nodos (densidad lineal)
        static readonly Random random = new(42); // Semilla fija para reproducibilidad


        public static async void RunBenchmarks()
        {
            // Calentamiento
            TestIsEdge(100);
            TestGetAllEdges(100);
            TestGetNeighbors(100);

            Directory.CreateDirectory(Path.GetDirectoryName(outputPath));

            using (StreamWriter writer = new(outputPath))
            {
                writer.WriteLine("Nodos; Aristas; IsEdge (ns); GetAllEdges (ns); GetNeighbors (ns)");
                GD.Print("Iniciando pruebas para Graph...");

                foreach (int n in dataSizes)
                {
                    // 1. Prueba IsEdge - O(deg)
                    double isEdgeTime = TestIsEdge(n);
                    // 2. Prueba GetAllEdges - O(V + E)
                    double getAllEdgesTime = TestGetAllEdges(n);
                    // 3. Prueba GetNeighbors - O(deg)
                    double getNeighborsTime = TestGetNeighbors(n);

                    writer.WriteLine($"{n}; {(int)(n * density)}; {isEdgeTime:F0}; {getAllEdgesTime:F0}; {getNeighborsTime:F0}");
                    GD.Print($"[Graph] Completado N = {n}");
                }

                GD.Print($"Resultados de Graph guardados en: {outputPath}");
            }
        }

        private static double TestIsEdge(int n)
        {
            Graph graph = NewPopulate(n);

            // Pares a consultar, generados fuera del cronómetro
            int[] starts = new int[repetitions];
            int[] ends = new int[repetitions];
            for (int i = 0; i < repetitions; i++)
            {
                starts[i] = random.Next(0, n);
                ends[i] = random.Next(0, n);
            }

            var sw = Stopwatch.StartNew();
            for (int i = 0; i < repetitions; i++)
            {
                _ = graph.IsEdge(starts[i], ends[i]);
            }

            sw.Stop();
            return sw.Elapsed.TotalNanoseconds / repetitions;
        }

        private static double TestGetAllEdges(int n)
        {
            Graph graph = NewPopulate(n);

            var sw = Stopwatch.StartNew();
            for (int i = 0; i < repetitions; i++)
            {
                _ = graph.GetAllEdges();
            }

            sw.Stop();
            return sw.Elapsed.TotalNanoseconds / repetitions;
        }

        private static double TestGetNeighbors(int n)
        {
            Graph graph = NewPopulate(n);

            // Nodos a consultar, generados fuera del cronómetro
            int[] nodes = new int[repetitions];
            for (int i = 0; i < repetitions; i++)
            {
                nodes[i] = random.Next(0, n);
            }

            var sw = Stopwatch.StartNew();
            for (int i = 0; i < repetitions; i++)
            {
                _ = graph.GetNeighbors(nodes[i]);
            }

            sw.Stop();
            return sw.Elapsed.TotalNanoseconds / repetitions;
        }

        // Auxiliar: obtiene un grafo de estado llenado de manera aleatoria
        private static Graph NewPopulate(int n)
        {
            long edges = (long)(n * density);
            if (edges > (long)n * n) edges = n * n; // Evita bucles infinitos

            Graph graph = new();

            // Nodos
            for (int i = 0; i < n; i++)
            {
                graph.adyacencyList.Add(i, []);
            }

            // Aristas al azar
            var used = new HashSet<long>();
            while (used.Count < edges)
            {
                int a = random.Next(0, n);
                int b = random.Next(0, n);

                // Usa un ID lineal (an + b) para identificar duplicados
                if (used.Add((long)a * n + b))
                    graph.adyacencyList[a].Add(b);
            }

            return graph;
        }
    }
}
