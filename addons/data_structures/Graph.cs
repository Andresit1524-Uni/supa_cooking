using System.Collections.Generic;
using Godot;

namespace DataStructures;

/// <summary>
/// Grafo genérico para Godot. Será utilizado como un grafo de estados.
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
	public bool IsEdge(Variant start, Variant end)
	{
		return adyacencyList.ContainsKey(start) && adyacencyList[start].Contains(end);
	}

	// Lista todas las aristas
	public Godot.Collections.Array<Edge> GetAllEdges()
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
	public Godot.Collections.Array GetNeighbors(Variant start)
	{
		var neighbors = new Godot.Collections.Array();
		foreach (Variant end in adyacencyList[start])
		{
			neighbors.Add(end);
		}

		return neighbors;
	}
}
