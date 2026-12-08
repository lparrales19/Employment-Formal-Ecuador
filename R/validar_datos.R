# ==============================================================================
#                     FUNCIONES DE VALIDACIÓN DE DATOS
# ==============================================================================#

# ------------------------------------------------------------------------------
# Función:
#   verificar_archivo()
#
# Descripción:
#   Comprueba que el archivo exista en la ruta especificada.
#
# Parámetros:
#   ruta_archivo : Ruta completa del archivo.
#
# Valor de retorno:
#   TRUE si el archivo existe.
#   Detiene la ejecución si el archivo no existe.
# ------------------------------------------------------------------------------
verificar_archivo <- function(ruta_archivo){
  
  return(file.exists(ruta_archivo))
  
}

# ------------------------------------------------------------------------------
# Función:
#   validar_datos_vacios()
#
# Descripción:
#   Verifica que el conjunto de datos contenga registros y variables.
#
# Parámetros:
#   datos : Base de datos a validar.
#
# Valor de retorno:
#   TRUE si la base contiene información válida.
# ------------------------------------------------------------------------------
validar_datos_vacios <- function(datos){
  
  if(is.null(datos)){
    return(FALSE)
  }
  
  if(!is.data.frame(datos)){
    return(FALSE)
  }
  
  if(nrow(datos) == 0){
    return(FALSE)
  }
  
  return(TRUE)
  
}

# ------------------------------------------------------------------------------
# Función:
#   validar_columnas()
#
# Descripción:
#   Comprueba que las columnas requeridas estén presentes en la base de datos.
#
# Parámetros:
#   datos                : Base de datos a validar.
#   columnas_requeridas  : Vector con los nombres de las columnas esperadas.
#
# Valor de retorno:
#   TRUE si todas las columnas existen.
# ------------------------------------------------------------------------------
validar_columnas <- function(datos, columnas_esperadas){
  
  columnas_faltantes <- setdiff(
    columnas_esperadas,
    names(datos)
  )
  
  return(length(columnas_faltantes) == 0)
  
}

# ------------------------------------------------------------------------------
# Función:
#   validar_tipos()
#
# Descripción:
#   Comprueba que las variables tengan el tipo de dato esperado.
#
# Parámetros:
#   datos            : Base de datos a validar.
#   tipos_esperados  : Lista o vector con los tipos esperados.
#
# Valor de retorno:
#   TRUE si los tipos de datos son correctos.
# ------------------------------------------------------------------------------
validar_tipos <- function(datos, tipos_esperados){
  
  tipos_reales <- sapply(
    names(tipos_esperados),
    function(columna){
      class(datos[[columna]])[1]
    }
  )
  
  return(all(tipos_reales == tipos_esperados))
  
}
# ------------------------------------------------------------------------------
# Función:
#   validar_duplicados()
#
# Descripción: 
#   Verifica la existencia de registros duplicados.
#
# Parámetros:
#   datos : Base de datos a validar.
#
# Valor de retorno:
#   TRUE si no existen registros duplicados.
# ------------------------------------------------------------------------------
validar_duplicados <- function(datos){
  
  duplicados <- duplicated(datos)
  
  return(!any(duplicados))
  
} 

# ------------------------------------------------------------------------------
# Función:
#   validar_datos()
#
# Descripción:
#   Ejecuta de forma conjunta las validaciones estructurales
#   de un conjunto de datos.
# ------------------------------------------------------------------------------
validar_datos <- function(datos,
                          columnas_esperadas,
                          tipos_esperados){
  
  if(!validar_datos_vacios(datos)){
    stop("Los datos están vacíos o no tienen un formato válido.")
  }
  
  if(!validar_columnas(datos, columnas_esperadas)){
    stop("La estructura de columnas no coincide con la esperada.")
  }
  
  if(!validar_tipos(datos, tipos_esperados)){
    stop("Los tipos de datos no coinciden con los esperados.")
  }
  
  if(!validar_duplicados(datos)){
    stop("Se encontraron filas duplicadas en los datos.")
  }
  
  return(TRUE)
  
}