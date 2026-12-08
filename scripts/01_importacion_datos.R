# ==============================================================================
#              ESTRUCTURA DEL EMPLEO FORMAL EN ECUADOR (2019–2025)
# ==============================================================================
#
# Archivo:
#   01_importacion_datos.R
#
# Autor:
#   Levi Otoniel Parrales Choez
#
# Descripción:
#   Ejecuta el proceso de importación y validación de las bases de datos
#   oficiales del INEC utilizadas en el proyecto.
#
# ==============================================================================

# ==============================================================================
#                    CONFIGURACIÓN DEL PROYECTO
# ==============================================================================

source(file.path("config", "00_configuracion.R"))

source(file.path("R", "utilidades.R"))
source(file.path("R", "importar_datos.R"))
source(file.path("R", "validar_datos.R"))
source(file.path("R", "guardar_datos.R"))

# ==============================================================================
#                    PARÁMETROS DE IMPORTACIÓN
# ==============================================================================

anio <- 2024

archivos_periodo <- buscar_archivos_periodo(
  anio = anio,
  ruta_datos_crudos = ruta_datos_crudos
)

# ==============================================================================
#                    GUARDADO DE LOS DATOS
# ==============================================================================

nombre_rds <- paste0("empleo_formal_", anio, ".rds")

nombre_csv <- paste0("empleo_formal_", anio, ".csv")

ruta_rds <- file.path(
  ruta_datos_procesados,
  nombre_rds
)

ruta_csv <- file.path(
  ruta_datos_procesados,
  nombre_csv
)

guardar_datos <- function(datos){
  
  guardar_rds(
    datos = datos,
    ruta_archivo = ruta_rds
  )
  
  guardar_csv(
    datos = datos,
    ruta_archivo = ruta_csv
  )
  
  return(TRUE)
  
}

# ==============================================================================
#                           RESUMEN
# ==============================================================================

mostrar_resumen <- function(datos){
  
  meses <- sort(unique(datos$mes))
  meses <- sprintf("%02d", meses)
  
  cat("\n")
  cat("============================================\n")
  cat("       RESUMEN DE IMPORTACIÓN\n")
  cat("============================================\n")
  cat("Año: ", anio, "\n", sep = "")
  cat("Meses importados: ", paste(meses, collapse = ", "), "\n", sep = "")
  cat("Filas: ", nrow(datos), "\n", sep = "")
  cat("Columnas: ", ncol(datos), "\n", sep = "")
  cat("============================================\n")
}

# ==============================================================================
#                         EJECUCIÓN DEL PROCESO
# ==============================================================================

if(length(archivos_periodo) == 0){
  stop(
    paste("No se encontraron archivos para el año:", anio)
  )
}

archivos_validos <- vapply(
  archivos_periodo,
  verificar_archivo,
  logical(1)
)

if(!all(archivos_validos)){
  stop("Uno o más archivos del período no existen.")
}

datos <- importar_periodo(
  vector_archivos = archivos_periodo,
  tipos_esperados = tipos_esperados
)

validar_datos(
  datos = datos,
  columnas_esperadas = columnas_esperadas,
  tipos_esperados = tipos_esperados
)

crear_directorio(ruta_datos_procesados)

guardar_datos(datos)

mostrar_resumen(datos)