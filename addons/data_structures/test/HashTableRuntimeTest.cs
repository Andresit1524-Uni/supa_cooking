using System;
using System.Diagnostics;
using System.IO;
using Godot;

/// <summary>
/// Prueba de tiempos de ejecución para tabla hash implementada en GDScript.
/// </summary>
namespace DataStructures.Test
{
    public class HashTableRuntimeTest
    {
        private const string HashTableScriptPath = "res://addons/data_structures/hash_table.gd";
        private static readonly string outputPath = Path.Combine("test_results", "hash_table_benchmarks.csv");
        private static readonly int[] dataSizes = [1, 10, 100, 1000, 10000, 100000];
        private static readonly GDScript hashTableScript = GD.Load<GDScript>(HashTableScriptPath);

        public static void RunBenchmarks()
        {
            TestSetValue(10);
            TestGetValue(10);
            TestHas(10);
            TestRemove(10);

            Directory.CreateDirectory(Path.GetDirectoryName(outputPath)!);

            using (StreamWriter writer = new(outputPath))
            {
                writer.WriteLine("N; SetValue (ns); GetValue (ns); Has (ns); Remove (ns)");
                GD.Print("Iniciando pruebas para HashTable...");

                foreach (int n in dataSizes)
                {
                    double setValueTime = TestSetValue(n);
                    double getValueTime = TestGetValue(n);
                    double hasTime = TestHas(n);
                    double removeTime = TestRemove(n);

                    writer.WriteLine($"{n}; {setValueTime:F0}; {getValueTime:F0}; {hasTime:F0}; {removeTime:F0}");
                    GD.Print($"[HashTable] Completado N = {n}");
                }
            }

            GD.Print($"Resultados de HashTable guardados en: {outputPath}");
        }

        private static double TestSetValue(int n)
        {
            GodotObject hashTable = CreateHashTable();

            Stopwatch stopwatch = Stopwatch.StartNew();
            for (int i = 0; i < n; i++)
            {
                hashTable.Call("set_value", i, i);
            }

            stopwatch.Stop();
            return stopwatch.Elapsed.TotalNanoseconds / n;
        }

        private static double TestGetValue(int n)
        {
            GodotObject hashTable = CreateHashTable();
            Populate(hashTable, n);

            Stopwatch stopwatch = Stopwatch.StartNew();
            for (int i = 0; i < n; i++)
            {
                hashTable.Call("get_value", i);
            }

            stopwatch.Stop();
            return stopwatch.Elapsed.TotalNanoseconds / n;
        }

        private static double TestHas(int n)
        {
            GodotObject hashTable = CreateHashTable();
            Populate(hashTable, n);

            Stopwatch stopwatch = Stopwatch.StartNew();
            for (int i = 0; i < n; i++)
            {
                hashTable.Call("has", i);
            }

            stopwatch.Stop();
            return stopwatch.Elapsed.TotalNanoseconds / n;
        }

        private static double TestRemove(int n)
        {
            GodotObject hashTable = CreateHashTable();
            Populate(hashTable, n);

            Stopwatch stopwatch = Stopwatch.StartNew();
            for (int i = 0; i < n; i++)
            {
                hashTable.Call("remove", i);
            }

            stopwatch.Stop();
            return stopwatch.Elapsed.TotalNanoseconds / n;
        }

        private static void Populate(GodotObject hashTable, int n)
        {
            for (int i = 0; i < n; i++)
            {
                hashTable.Call("set_value", i, i);
            }
        }

        private static GodotObject CreateHashTable()
        {
            if (hashTableScript == null)
            {
                throw new InvalidOperationException($"No se pudo cargar el script de HashTable: {HashTableScriptPath}");
            }

            return (GodotObject)hashTableScript.New();
        }
    }
}
