defmodule PasswordValidator do
  @moduledoc """
  Punto 3: Sistema de validación de contraseñas con reglas específicas.
  """

  @doc """
  Valida una contraseña según las reglas especificadas.

  ## Reglas:
  1. Al menos 8 caracteres
  2. Al menos una letra mayúscula
  3. Al menos un número
  4. No debe contener espacios

  ## Retorna:
  - {:ok, "Contraseña válida"} si cumple todas las condiciones
  - {:error, mensaje} indicando qué reglas faltaron
  """
  def validar_contraseña(contraseña) when is_binary(contraseña) do
    errores = []
    errores = verificar_longitud(contraseña, errores)
    errores = verificar_mayuscula(contraseña, errores)
    errores = verificar_numero(contraseña, errores)
    errores = verificar_espacios(contraseña, errores)

    case errores do
      [] ->
        {:ok, "Contraseña válida"}

      _ ->
        mensaje_error =
          errores
          |> Enum.reverse()
          |> Enum.join(". ")
          |> (&"Revisión de error: #{&1}").()

        {:error, mensaje_error}
    end
  end

  def validar_contraseña(_) do
    {:error, "La contraseña debe ser una cadena de texto"}
  end

  # Regla 1: Al menos 8 caracteres
  defp verificar_longitud(contraseña, errores) do
    if String.length(contraseña) >= 8 do
      errores
    else
      ["Debe tener al menos 8 caracteres" | errores]
    end
  end

  # Regla 2: Al menos una letra mayúscula
  defp verificar_mayuscula(contraseña, errores) do
    if String.match?(contraseña, ~r/[A-Z]/) do
      errores
    else
      ["Debe tener al menos una letra mayúscula" | errores]
    end
  end

  # Regla 3: Al menos un número
  defp verificar_numero(contraseña, errores) do
    if String.match?(contraseña, ~r/\d/) do
      errores
    else
      ["Debe tener al menos un número" | errores]
    end
  end

  # Regla 4: No debe contener espacios
  defp verificar_espacios(contraseña, errores) do
    if String.match?(contraseña, ~r/\s/) do
      ["No debe contener espacios" | errores]
    else
      errores
    end
  end

  @doc """
  Función auxiliar para mostrar el resultado de la validación de forma descriptiva
  """
  def mostrar_validacion(contraseña) do
    case validar_contraseña(contraseña) do
      {:ok, mensaje} ->
        """
        🔒 VALIDACIÓN DE CONTRASEÑA
        Contraseña: #{String.duplicate("*", String.length(contraseña))}
        Resultado: ✅ #{mensaje}
        """

      {:error, mensaje} ->
        """
        🔒 VALIDACIÓN DE CONTRASEÑA  
        Contraseña: #{String.duplicate("*", String.length(contraseña))}
        Resultado: ❌ #{mensaje}
        """
    end
  end

  @doc """
  Ejecuta ejemplos de prueba con diferentes contraseñas
  """
  def ejecutar_pruebas do
    contraseñas_ejemplo = [
      # Válida
      "Segura123",
      # Muy corta
      "pass",
      # Sin mayúscula ni número
      "password",
      # Sin número
      "PASSWORD",
      # Con espacio
      "Password 123",
      # Sin mayúscula
      "12345678",
      # Válida
      "ABCdef123",
      # Vacía
      ""
    ]

    IO.puts("=== PRUEBAS DE VALIDACIÓN DE CONTRASEÑAS ===")
    IO.puts("=" <> String.duplicate("=", 50))

    Enum.each(contraseñas_ejemplo, fn contraseña ->
      IO.puts(mostrar_validacion(contraseña))
      IO.puts(String.duplicate("-", 40))
    end)
  end

  @doc """
  Versión interactiva para probar contraseñas manualmente
  """
  def modo_interactivo do
    IO.puts("🔐 MODO INTERACTIVO - VALIDADOR DE CONTRASEÑAS")
    IO.puts("Escribe 'salir' para terminar")
    IO.puts(String.duplicate("=", 50))

    loop_validacion()
  end

  defp loop_validacion do
    contraseña = IO.gets("Ingresa una contraseña: ") |> String.trim()

    case contraseña do
      "salir" ->
        IO.puts("👋 ¡Hasta luego!")

      "" ->
        IO.puts("⚠️  Por favor ingresa una contraseña")
        loop_validacion()

      _ ->
        IO.puts(mostrar_validacion(contraseña))
        loop_validacion()
    end
  end
end

# Ejecutar pruebas automáticas
PasswordValidator.ejecutar_pruebas()

# Ejemplos individuales de uso:
IO.puts("\n" <> String.duplicate("⭐", 50))

# Contraseña válida
case PasswordValidator.validar_contraseña("Secure123") do
  {:ok, mensaje} -> IO.puts("✅ #{mensaje}")
  {:error, error} -> IO.puts("❌ #{error}")
end

# Contraseña inválida (falta mayúscula)
case PasswordValidator.validar_contraseña("password123") do
  {:ok, mensaje} -> IO.puts("✅ #{mensaje}")
  {:error, error} -> IO.puts("❌ #{error}")
end

# Contraseña inválida (múltiples errores)
case PasswordValidator.validar_contraseña("pass") do
  {:ok, mensaje} -> IO.puts("✅ #{mensaje}")
  {:error, error} -> IO.puts("❌ #{error}")
end

# Para modo interactivo (descomentar si se quiere usar):
# PasswordValidator.modo_interactivo()
