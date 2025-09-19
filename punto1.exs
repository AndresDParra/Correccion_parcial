defmodule ShippingCalculator do
  @moduledoc """
  Punto 1: Sistema de cálculo de costos de envío con descuentos y recargos.
  """

  # Tarifa base por peso (kg)
  @base_rates %{
    {0, 5} => 8000,      # 0-5 kg (exclusive): $8,000
    {5, 10} => 12000,    # 5-10 kg: $12,000
    {10, :infinity} => 20000  # Máximo 5 kg?: $20,000 (el texto dice "Max de 5 kg" pero probablemente sea >10 kg)
  }

  # Descuentos por tipo de cliente
  @client_discounts %{
    corporativo: 0.10,   # 10% descuento
    restaurante: 0.10,   # 10% descuento  
    regular: 0.0         # 0% descuento
  }

  # Recargos por tipo de servicio
  @service_surcharges %{
    express: 0.20,       # 20% recargo
    standard: 0.0        # 0% recargo
  }

  @doc """
  Calcula el costo total de envío aplicando descuentos y recargos.

  ## Parámetros:
  - peso: Peso en kg (debe ser positivo)
  - tipo_cliente: :corporativo, :restaurante, o :regular
  - tipo_servicio: :express o :standard

  ## Retorna:
  - {:ok, costo_total} si los datos son válidos
  - {:error, mensaje} si hay errores en los datos
  """
  def calcular_costo_envio(peso, tipo_cliente, tipo_servicio) do
    with {:ok, _} <- validar_peso(peso),
         {:ok, _} <- validar_tipo_cliente(tipo_cliente),
         {:ok, _} <- validar_tipo_servicio(tipo_servicio) do
      
      tarifa_base = calcular_tarifa_base(peso)
      descuento = calcular_descuento_cliente(tarifa_base, tipo_cliente)
      recargo = calcular_recargo_servicio(tarifa_base, tipo_servicio)
      
      costo_total = tarifa_base - descuento + recargo
      {:ok, costo_total}
    end
  end

  # Validación de entrada
  defp validar_peso(peso) when is_number(peso) and peso > 0, do: {:ok, peso}
  defp validar_peso(_), do: {:error, "El peso debe ser un número positivo"}

  defp validar_tipo_cliente(tipo) when tipo in [:corporativo, :restaurante, :regular], 
    do: {:ok, tipo}
  defp validar_tipo_cliente(_), 
    do: {:error, "Tipo de cliente inválido. Use: :corporativo, :restaurante, o :regular"}

  defp validar_tipo_servicio(tipo) when tipo in [:express, :standard], 
    do: {:ok, tipo}
  defp validar_tipo_servicio(_), 
    do: {:error, "Tipo de servicio inválido. Use: :express o :standard"}

  # Cálculo de tarifa base según peso
  defp calcular_tarifa_base(peso) when peso <= 1, do: 8000
  defp calcular_tarifa_base(peso) when peso <= 5, do: 12000
  defp calcular_tarifa_base(peso) when peso > 5, do: 20000

  # Cálculo de descuentos por tipo de cliente
  defp calcular_descuento_cliente(tarifa_base, tipo_cliente) do
    descuento_porcentaje = @client_discounts[tipo_cliente]
    tarifa_base * descuento_porcentaje
  end

  # Cálculo de recargos por tipo de servicio
  defp calcular_recargo_servicio(tarifa_base, tipo_servicio) do
    recargo_porcentaje = @service_surcharges[tipo_servicio]
    tarifa_base * recargo_porcentaje
  end

  @doc """
  Función auxiliar para mostrar el desglose completo del cálculo
  """
  def mostrar_desglose(peso, tipo_cliente, tipo_servicio) do
    case calcular_costo_envio(peso, tipo_cliente, tipo_servicio) do
      {:ok, costo_total} ->
        tarifa_base = calcular_tarifa_base(peso)
        descuento = calcular_descuento_cliente(tarifa_base, tipo_cliente)
        recargo = calcular_recargo_servicio(tarifa_base, tipo_servicio)
        
        """
        DESGLOSE DE COSTOS:
        Peso: #{peso} kg
        Tipo cliente: #{tipo_cliente}
        Tipo servicio: #{tipo_servicio}
        
        Tarifa base: $#{tarifa_base}
        Descuento (#{@client_discounts[tipo_cliente] * 100}%): -$#{descuento}
        Recargo (#{@service_surcharges[tipo_servicio] * 100}%): +$#{recargo}
        TOTAL: $#{costo_total}
        """
        
      {:error, mensaje} ->
        "Error: #{mensaje}"
    end
  end
end

# Ejemplos de uso:
IO.puts("=== EJEMPLOS ===")

IO.puts(ShippingCalculator.mostrar_desglose(3, :corporativo, :express))
IO.puts(ShippingCalculator.mostrar_desglose(7, :restaurante, :standard))
IO.puts(ShippingCalculator.mostrar_desglose(12, :regular, :express))

# También se puede usar directamente:
case ShippingCalculator.calcular_costo_envio(4, :corporativo, :express) do
  {:ok, costo} -> IO.puts("Costo total: $#{costo}")
  {:error, reason} -> IO.puts("Error: #{reason}")
end
