using Godot;
using Godot.Collections;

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
	public Dictionary<Variant, Array> adyacencyList = [];

	// Asigna la lista de adyacencia
	public void SetAdyacencyList(Dictionary<Variant, Array> adyacencyList)
	{
		this.adyacencyList = adyacencyList;
	}

	// Valida si existe la arista/transición dada
	public bool IsEdge(Variant start, Variant end)
	{
		return adyacencyList.ContainsKey(start) && adyacencyList[start].Contains(end);
	}

	// Lista todas las aristas
	public Array<Edge> GetAllEdges()
	{
		var edges = new Array<Edge>();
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
	public Array GetNeighbors(Variant start)
	{
		var neighbors = new Array();
		foreach (Variant end in adyacencyList[start])
		{
			neighbors.Add(end);
		}

		return neighbors;
	}
}
