defmodule TheaterManager do
  @moduledoc """
  Punto 2: Sistema de gestión de reservas de asientos para un cine.
  """

  defstruct [:name, capacity: 0, available: 0]

  
  @doc """
  Inicializa el mapa de salas con al menos tres salas de cine.
  """
  def inicializar_salas do
    %{
      "Sala1" => %TheaterManager{name: "Sala1", capacity: 100, available: 50},
      "Sala2" => %TheaterManager{name: "Sala2", capacity: 80, available: 30},
      "Sala3" => %TheaterManager{name: "Sala3", capacity: 120, available: 75},
      "Sala4" => %TheaterManager{name: "Sala4", capacity: 60, available: 15},
      "Sala5" => %TheaterManager{name: "Sala5", capacity: 90, available: 90}
    }
  end

  @doc """
  Función principal que recibe el mapa de salas, el nombre de la sala y la cantidad de asientos a reservar.
  
  Retorna el mapa actualizado o un mensaje de error.
  """
  def reservar_asientos(salas_map, nombre_sala, asientos_solicitados) do
    with {:ok, sala} <- buscar_sala(salas_map, nombre_sala),
         {:ok, sala_validada} <- validar_asientos_disponibles(sala, asientos_solicitados),
         sala_actualizada <- actualizar_asientos(sala_validada, asientos_solicitados) do
      
      {:ok, Map.put(salas_map, nombre_sala, sala_actualizada)}
    else
      {:error, mensaje} -> {:error, mensaje}
    end
  end

  # Busca la sala en el mapa
  defp buscar_sala(salas_map, nombre_sala) do
    case Map.fetch(salas_map, nombre_sala) do
      {:ok, sala} -> {:ok, sala}
      :error -> {:error, "Sala no encontrada"}
    end
  end

  # Valida que haya suficientes asientos disponibles
  defp validar_asientos_disponibles(sala, asientos_solicitados) do
    cond do
      asientos_solicitados <= 0 -> 
        {:error, "La cantidad de asientos debe ser mayor a cero"}
      
      asientos_solicitados > sala.available -> 
        {:error, "No hay suficientes asientos disponibles"}
      
      true -> 
        {:ok, sala}
    end
  end

  # Actualiza la cantidad de asientos disponibles
  defp actualizar_asientos(sala, asientos_solicitados) do
    %{sala | available: sala.available - asientos_solicitados}
  end

  @doc """
  Muestra el estado actual de todas las salas
  """
  def mostrar_estado_salas(salas_map) do
    IO.puts("\n🎬 ESTADO DE SALAS DE CINE")
    IO.puts("=" <> String.duplicate("=", 50))
    
    salas_map
    |> Map.values()
    |> Enum.each(fn sala ->
      IO.puts("📽️  #{sala.name}:")
      IO.puts("   Capacidad: #{sala.capacity} asientos")
      IO.puts("   Disponibles: #{sala.available} asientos")
      IO.puts("   Ocupados: #{sala.capacity - sala.available} asientos")
      IO.puts(String.duplicate("-", 30))
    end)
  end

  @doc """
  Función auxiliar para realizar múltiples reservas y mostrar resultados
  """
  def demostrar_reservas do
    salas = inicializar_salas()
    
    IO.puts("=== DEMOSTRACIÓN DE RESERVAS ===")
    mostrar_estado_salas(salas)
    
    # Ejemplos de reservas
    ejemplos = [
      {"Sala1", 10},
      {"Sala2", 40},  # Esto debería fallar
      {"Sala3", 20},
      {"Sala10", 5},  # Sala inexistente
      {"Sala4", -2}   # Cantidad inválida
    ]
    
    Enum.reduce(ejemplos, salas, fn {sala, asientos}, salas_actual ->
      IO.puts("\n🔹 Intentando reservar #{asientos} asientos en #{sala}")
      
      case reservar_asientos(salas_actual, sala, asientos) do
        {:ok, nuevas_salas} ->
          IO.puts("✅ Reserva exitosa en #{sala}")
          nuevas_salas
        
        {:error, mensaje} ->
          IO.puts("❌ Error: #{mensaje}")
          salas_actual
      end
    end)
    
    |> mostrar_estado_salas()
  end
end

# Ejecutar demostración
TheaterManager.demostrar_reservas()

# También se puede usar individualmente:
salas = TheaterManager.inicializar_salas()

# Reserva exitosa
case TheaterManager.reservar_asientos(salas, "Sala1", 5) do
  {:ok, salas_actualizadas} -> 
    IO.puts("Reserva exitosa!")
    TheaterManager.mostrar_estado_salas(salas_actualizadas)
  
  {:error, mensaje} -> 
    IO.puts("Error: #{mensaje}")
end

# Reserva fallida (sala no existe)
case TheaterManager.reservar_asientos(salas, "Sala10", 5) do
  {:ok, salas_actualizadas} -> 
    IO.puts("Reserva exitosa!")
  
  {:error, mensaje} -> 
    IO.puts("Error: #{mensaje}")  # "Sala no encontrada"
end

# Reserva fallida (no hay suficientes asientos)
case TheaterManager.reservar_asientos(salas, "Sala4", 20) do
  {:ok, salas_actualizadas} -> 
    IO.puts("Reserva exitosa!")
  
  {:error, mensaje} -> 
    IO.puts("Error: #{mensaje}")  # "No hay suficientes asientos disponibles"
end


