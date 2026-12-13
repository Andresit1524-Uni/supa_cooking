using System;
using System.Diagnostics;
using System.IO;
using Godot;

/// <summary>
/// Prueba de tiempos de ejecución para arreglo dinámico genérico.
/// </summary>
/// <remarks>
/// Creado por Andres Sierra. Corregido por Andrés López
/// </remarks>
namespace DataStructures.Test
{
    public class DynamicArrayRuntimeTest
    {
        static readonly string outputPath = Path.Combine("test_results", "dynamic_array_benchmarks.csv");
        static readonly int[] dataSizes = [1, 10, 100, 1000, 10000, 100000];
        static readonly int repetitions = 500;
        static readonly Random random = new(42); // Semilla fija para reproducibilidad

        public static async void RunBenchmarks()
        {
            // Calentamiento
            TestAddLast(100);
            TestAddFirst(100);
            TestRemoveLast(100);
            TestSearch(100);

            Directory.CreateDirectory(Path.GetDirectoryName(outputPath));

            using (StreamWriter writer = new(outputPath))
            {
                writer.WriteLine("N; AddLast (ns); AddFirst (ns); RemoveLast (ns); Search (ns)");
                GD.Print("Iniciando pruebas para DynamicArray...");

                foreach (int n in dataSizes)
                {
                    // 1. Prueba AddLast - O(1) amortizado
                    double addLastTime = TestAddLast(n);
                    // 4. Prueba AddFirst - O(n) desplazando elementos con el N exacto
                    double addFirstTime = TestAddFirst(n);
                    // 3. Prueba RemoveLast - O(1)
                    double removeLastTime = TestRemoveLast(n);
                    // 2. Prueba Search - Caso promedio con valores aleatorios
                    double searchTime = TestSearch(n);

                    writer.WriteLine($"{n}; {addLastTime:F0}; {addFirstTime:F0}; {removeLastTime:F0}; {searchTime:F0}");
                    GD.Print($"[DynamicArray] Completado N = {n}");
                }
            }

            GD.Print($"Resultados de DynamicArray guardados en: {outputPath}");
        }

        private static double TestAddLast(int n)
        {
            DynamicArray<int> array = NewPopulate(n);

            var sw = Stopwatch.StartNew();
            for (int i = 0; i < repetitions; i++)
            {
                array.AddLast(i);
            }

            sw.Stop();
            return sw.Elapsed.TotalNanoseconds / repetitions;
        }

        private static double TestSearch(int n)
        {
            DynamicArray<int> array = NewPopulate(n);

            // Índices a buscar, fuera del cronómetro
            int[] ids = new int[repetitions];
            for (int i = 0; i < repetitions; i++)
            {
                ids[i] = random.Next(0, n);
            }

            var sw = Stopwatch.StartNew();
            for (int i = 0; i < repetitions; i++)
            {
                _ = array.Search(ids[i]);
            }

            sw.Stop();
            return sw.Elapsed.TotalNanoseconds / repetitions;
        }

        private static double TestRemoveLast(int n)
        {
            DynamicArray<int> array = NewPopulate(n);
            int r = Math.Min(n, repetitions); // Evita underflow

            var sw = Stopwatch.StartNew();
            for (int i = 0; i < r; i++)
            {
                _ = array.RemoveLast();
            }

            sw.Stop();
            return sw.Elapsed.TotalNanoseconds / r;
        }

        private static double TestAddFirst(int n)
        {
            DynamicArray<int> array = NewPopulate(n);

            Stopwatch sw = Stopwatch.StartNew();
            for (int i = 0; i < repetitions; i++)
            {
                array.AddFirst(i);
            }

            sw.Stop();
            return sw.Elapsed.TotalNanoseconds / repetitions;
        }

        // Auxiliar: obtiene un arreglo dinámico llenado de manera aleatoria
        private static DynamicArray<int> NewPopulate(int n)
        {
            DynamicArray<int> array = [];

            // Llena el arreglo
            for (int i = 0; i < n; i++)
            {
                array.AddLast(random.Next(0, n));
            }

            return array;
        }
    }
}
