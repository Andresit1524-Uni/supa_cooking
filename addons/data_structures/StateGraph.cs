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
public partial class StateGraph : RefCounted
{
	// Lista de adyacencia
	Dictionary<Script, List<Script>> adyacencyList;

	// Lista todas las aristas
	Godot.Collections.Array<Edge> GetAllEdges()
	{
		var edges = new Godot.Collections.Array<Edge>();
		foreach (Script start in adyacencyList.Keys)
		{
			foreach (Script end in adyacencyList[start])
			{
				edges.Add(new Edge(start, end));
			}
		}

		return edges;
	}

	bool IsEdge(Script start, Script end)
	{
		return adyacencyList.ContainsKey(start) && adyacencyList[start].Contains(end);
	}

	Godot.Collections.Array<Script> GetNeighbors(Script start)
	{
		var neighbors = new Godot.Collections.Array<Script>();
		foreach (Script end in adyacencyList[start])
		{
			neighbors.Add(end);
		}

		return neighbors;
	}
}
