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
	Variant start;
	Variant end;

	public Edge(Variant start, Variant end)
	{
		this.start = start;
		this.end = end;
	}
}
