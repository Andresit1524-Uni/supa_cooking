using Godot;

/// <summary>
/// Clase auxiliar para representar aristas.
/// </summary>
/// <remarks>
/// Creado por Andrés López
/// </remarks>
[GlobalClass]
public partial class Edge : RefCounted
{
	Script start;
	Script end;

	public Edge(Script start, Script end)
	{
		this.start = start;
		this.end = end;
	}
}
