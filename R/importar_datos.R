# ==============================================================================#
#              ESTRUCTURA DEL EMPLEO FORMAL EN ECUADOR (2019–2025)              #
# ==============================================================================#
#
# Archivo:
#   importar_datos.R
#
# Autor:
#   Levi Otoniel Parrales Choez
#
# Descripción:
#   Contiene las funciones encargadas de importar archivos de datos
#   utilizados por el proyecto.
#
# ==============================================================================#

# ==============================================================================#
#                    IMPORTAR ARCHIVO CSV
# ==============================================================================#
 
importar_csv <- function(ruta_archivo,
                         tipos_esperados){
  
  datos <- data.table::fread(
    input = ruta_archivo,
    encoding = "UTF-8",
    colClasses = tipos_esperados
  )
  
  datos
  
}

# ==============================================================================
#                         BUSCAR ARCHIVOS
# ==============================================================================

buscar_archivos_periodo <- function(anio,
                                    ruta_datos_crudos) {
  
  patron <- paste0(
    "^empleo_formal_",
    anio,
    "_[0-9]{2}\\.csv$"
  )
  
  archivos <- list.files(
    path = ruta_datos_crudos,
    pattern = patron,
    full.names = TRUE
  )
  
  sort(archivos)
}

# ==============================================================================#
#                            IMPORTAR PERÍODO
# ==============================================================================#

importar_periodo <- function(vector_archivos,
                             tipos_esperados) {
  
  lista_datos <- lapply(
    vector_archivos,
    importar_csv,
    tipos_esperados = tipos_esperados
  )
  
  datos <- data.table::rbindlist(
    lista_datos,
    use.names = TRUE,
    fill = TRUE
  )
  
  datos
  
}