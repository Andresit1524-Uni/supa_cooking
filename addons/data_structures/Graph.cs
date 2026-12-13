using System.Collections.Generic;
using Godot;

namespace DataStructures;

/// <summary>
/// Grafo de estados que se usa para almacenar las transiciones de estados de manera analizable.
/// </summary>
/// <remarks>
/// Creado por Andrés López.
/// </remarks>
[GlobalClass]
public partial class Graph : RefCounted
{
	// Lista de adyacencia
	public Dictionary<Variant, List<Variant>> adyacencyList = [];

	// Valida si existe la arista/transición dada
	bool IsEdge(Variant start, Variant end)
	{
		return adyacencyList.ContainsKey(start) && adyacencyList[start].Contains(end);
	}

	// Lista todas las aristas
	Godot.Collections.Array<Edge> GetAllEdges()
	{
		var edges = new Godot.Collections.Array<Edge>();
		foreach (Variant start in adyacencyList.Keys)
		{
			foreach (Variant end in adyacencyList[start])
			{
				edges.Add(new Edge(start, end));
			}
		}

		return edges;
	}

	// Obtiene todos los nodos vecinos de un nodo dado (de manera ingenua para evaluar complejidad)
	Godot.Collections.Array GetNeighbors(Variant start)
	{
		var neighbors = new Godot.Collections.Array();
		foreach (Variant end in adyacencyList[start])
		{
			neighbors.Add(end);
		}

		return neighbors;
	}
}
