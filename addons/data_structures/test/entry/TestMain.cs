using System.Collections.Generic;
using System.Threading.Tasks;
using DataStructures.Test;
using Godot;

/// <summary>
/// Orquestador de las pruebas de tiempo de ejecución de las estructuras de datos.
/// </summary>
/// <remarks>
/// Creado por Andres Sierra y Andrés López.
/// </remarks>
public partial class TestMain : Node
{
    const string INITIAL_TITLE_TEXT = "Presiona el botón al lado para arrancar";
    bool isRunning = false;

    // Texto del título
    Label titleLabel;
    // Texto de estado
    Label statusLabel;
    // Botón de arrancar
    Button startButton;

    public override void _Ready()
    {
        titleLabel = GetNode<Label>("%Title");
        statusLabel = GetNode<Label>("%Status");
        startButton = GetNode<Button>("%Start");

        // Actualiza las instrucciones
        titleLabel.Text = INITIAL_TITLE_TEXT;
    }

    public async void RunAll()
    {
        if (isRunning) return;
        isRunning = true;

        // Ajusta la interfaz
        startButton.Disabled = true;
        titleLabel.Text = "Tests iniciados. Espera a que terminen";
        statusLabel.Text = "";

        // Lista de tareas con su nombre
        var tasks = new Dictionary<Task, string>
        {
            [Task.Run(DynamicArrayRuntimeTest.RunBenchmarks)] = "Arreglo dinámico",
            [Task.Run(QueueRuntimeTest.RunBenchmarks)] = "Cola",
            [Task.Run(StackRuntimeTest.RunBenchmarks)] = "Pila",
            [Task.Run(GraphRuntimeTest.RunBenchmarks)] = "Grafo",
        };

        var pending = new List<Task>(tasks.Keys);

        // Captura cada tarea cuando acaba y la imprime
        while (pending.Count > 0)
        {
            var finished = await Task.WhenAny(pending);
            pending.Remove(finished);

            statusLabel.Text += $"\n- {tasks[finished]} completado";
        }

        // Restablece la interfaz
        titleLabel.Text = INITIAL_TITLE_TEXT;
        statusLabel.Text += $"\n\nTareas finalizadas. Resultados en test_results/";
        startButton.Disabled = false;
        isRunning = false;
    }
}
