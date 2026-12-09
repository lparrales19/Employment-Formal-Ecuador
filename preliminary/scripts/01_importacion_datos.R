# Importación y transformación de los tabulados oficiales del REESS

# 1. Cargar configuración -----------------------------------------------------

source(
  "preliminary/scripts/00_configuracion.R",
  encoding = "UTF-8"
)


# 2. Inspeccionar las fuentes de información ----------------------------------

hojas_empleo <- readxl::excel_sheets(archivo_empleo)

hojas_plazas <- readxl::excel_sheets(archivo_plazas)

# 3. Funciones de transformación ---------------------------------------------

# Convertir los encabezados mensuales del INEC a fechas de R

convertir_fecha_inec <- function(fechas) {
  
  meses <- c(
    "ene" = 1,
    "feb" = 2,
    "mar" = 3,
    "abr" = 4,
    "may" = 5,
    "jun" = 6,
    "jul" = 7,
    "ago" = 8,
    "sep" = 9,
    "oct" = 10,
    "nov" = 11,
    "dic" = 12
  )
  
  fechas <- tolower(trimws(fechas))
  
  mes_texto <- substr(fechas, 1, 3)
  
  mes <- unname(meses[mes_texto])
  
  anio <- 2000 + as.integer(
    sub("^.*-", "", fechas)
  )
  
  if (anyNA(mes) || anyNA(anio)) {
    stop("Se encontraron encabezados temporales no reconocidos.")
  }
  
  fechas_convertidas <- as.Date(
    sprintf("%04d-%02d-01", anio, mes)
  )
  
  return(fechas_convertidas)
}

# 4. Funciones de importación -------------------------------------------------

# Extraer una serie temporal de los tabulados oficiales del INEC

importar_serie_inec <- function(
    ruta_archivo,
    hoja,
    indicador,
    nombre_variable
) {

  # Leer el cuadro estadístico
  datos <- readxl::read_excel(
    path = ruta_archivo,
    sheet = hoja,
    range = cell_limits(
      ul = c(6, 1),
      lr = c(NA, NA)
    ),
    col_names = FALSE,
    col_types = "text",
    .name_repair = "minimal"
  )
  
  # Identificar la fila correspondiente al indicador
  fila_indicador <- which(
    trimws(datos[[2]]) == indicador
  )

  if (length(fila_indicador) != 1) {
    stop(
      paste("No se identificó de forma única el indicador:", indicador)
    )
  }

  # Extraer los encabezados temporales
  encabezados <- unlist(
    datos[1, -(1:2)],
    use.names = FALSE
  )

  # Identificar las columnas con encabezados
  columnas_validas <- !is.na(encabezados) &
    nzchar(trimws(encabezados))

  # Convertir los encabezados a fechas
  fechas <- convertir_fecha_inec(
    encabezados[columnas_validas]
  )

  # Extraer los valores del indicador
  valores <- unlist(
    datos[fila_indicador, -(1:2)],
    use.names = FALSE
  )

  valores <- as.numeric(
    valores[columnas_validas]
  )

  # Construir la serie temporal en formato longitudinal
  serie <- tibble(
    fecha = fechas,
    valor = valores
  )

  names(serie)[2] <- nombre_variable

  return(serie)
}

# 5. Funciones de validación --------------------------------------------------

# Validar la estructura y continuidad de una serie temporal

validar_serie_inec <- function(
    serie,
    nombre_variable,
    fechas_esperadas
) {
  
  columnas_esperadas <- c("fecha", nombre_variable)
  
  if (!identical(names(serie), columnas_esperadas)) {
    stop("La estructura de columnas no es correcta.")
  }
  
  if (!inherits(serie$fecha, "Date")) {
    stop("La columna fecha no es de tipo Date.")
  }
  
  if (!is.numeric(serie[[nombre_variable]])) {
    stop("Los valores de la serie no son numéricos.")
  }
  
  if (anyNA(serie)) {
    stop("La serie contiene valores faltantes.")
  }
  
  if (anyDuplicated(serie$fecha) > 0) {
    stop("La serie contiene fechas duplicadas.")
  }
  
  if (!identical(serie$fecha, fechas_esperadas)) {
    stop("La serie no coincide con el calendario esperado.")
  }
  
  valores <- serie[[nombre_variable]]
  
  if (!all(is.finite(valores))) {
    stop("La serie contiene valores no finitos.")
  }
  
  if (any(valores <= 0)) {
    stop("La serie contiene valores no positivos.")
  }
  
  if (any(valores %% 1 != 0)) {
    stop("La serie contiene valores no enteros.")
  }
  
  return(TRUE)
}

# 6. Importación de las series temporales -------------------------------------

serie_empleo <- importar_serie_inec(
  ruta_archivo = archivo_empleo,
  hoja = "1_1_5",
  indicador = "Total Empleo registrado",
  nombre_variable = "empleo"
)

serie_plazas <- importar_serie_inec(
  ruta_archivo = archivo_plazas,
  hoja = "1_1_5",
  indicador = "Total Plazas de empleo registrado",
  nombre_variable = "plazas"
)

# 7. Validación de las series temporales --------------------------------------

fechas_esperadas <- seq(
  from = fecha_inicio_historico,
  to = fecha_fin_analisis,
  by = "month"
)

validar_serie_inec(
  serie = serie_empleo,
  nombre_variable = "empleo",
  fechas_esperadas = fechas_esperadas
)

validar_serie_inec(
  serie = serie_plazas,
  nombre_variable = "plazas",
  fechas_esperadas = fechas_esperadas
)

# 8. Integración de las series temporales -------------------------------------

serie_laboral <- dplyr::inner_join(
  x = serie_empleo,
  y = serie_plazas,
  by = "fecha",
  relationship = "one-to-one"
) |>
  arrange(fecha)

# Verificar la integridad de la tabla integrada

if (nrow(serie_laboral) != length(fechas_esperadas)) {
  stop("La integración modificó la cantidad esperada de observaciones.")
}

if (!identical(serie_laboral$fecha, fechas_esperadas)) {
  stop("Las fechas de la tabla integrada no son correctas.")
}

if (anyNA(serie_laboral)) {
  stop("La tabla integrada contiene valores faltantes.")
}

if (!identical(serie_laboral$empleo, serie_empleo$empleo) ||
    !identical(serie_laboral$plazas, serie_plazas$plazas)) {
  stop("La integración modificó los valores originales.")
}

# 9. Almacenamiento de datos procesados --------------------------------------

ruta_serie_rds <- file.path(
  ruta_datos_procesados,
  "serie_laboral_historica.rds"
)

ruta_serie_csv <- file.path(
  ruta_datos_procesados,
  "serie_laboral_historica.csv"
)

# Guardar los datos en formato RDS
saveRDS(
  object = serie_laboral,
  file = ruta_serie_rds
)

# Guardar los datos en formato CSV
readr::write_csv(
  x = serie_laboral,
  file = ruta_serie_csv
)

# Verificar la existencia de los archivos
if (!all(file.exists(c(ruta_serie_rds, ruta_serie_csv)))) {
  stop("No se generaron correctamente los archivos procesados.")
}

# 10. Resumen de importación ------------------------------------------------

cat("\n")
cat("============================================\n")
cat("    RESUMEN DE IMPORTACIÓN PRELIMINAR\n")
cat("============================================\n")

cat("Fecha inicial:", format(min(serie_laboral$fecha)), "\n")
cat("Fecha final:", format(max(serie_laboral$fecha)), "\n")
cat("Observaciones:", nrow(serie_laboral), "\n")
cat("Variables:", ncol(serie_laboral), "\n")
cat("Valores faltantes:", sum(is.na(serie_laboral)), "\n")
cat("Fechas duplicadas:", sum(duplicated(serie_laboral$fecha)), "\n")

cat("Archivos generados:\n")
cat(" -", basename(ruta_serie_rds), "\n")
cat(" -", basename(ruta_serie_csv), "\n")

cat("============================================\n")