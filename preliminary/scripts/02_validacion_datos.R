# Validación estadística de las series de empleo y plazas registradas

# 1. Cargar configuración -----------------------------------------------------

source(
  "preliminary/scripts/00_configuracion.R",
  encoding = "UTF-8"
)


# 2. Cargar los datos procesados -----------------------------------------------

ruta_serie_rds <- file.path(
  ruta_datos_procesados,
  "serie_laboral_historica.rds"
)

if (!file.exists(ruta_serie_rds)) {
  stop("No se encontró la serie laboral histórica procesada.")
}

serie_laboral <- readRDS(ruta_serie_rds)

# 3. Coherencia entre empleo y plazas -----------------------------------------

serie_validada <- serie_laboral |>
  mutate(
    diferencia_plazas = plazas - empleo,
    razon_plazas_empleo = plazas / empleo,
    excedente_porcentual = (diferencia_plazas / empleo) * 100
  )

# Identificar posibles inconsistencias

inconsistencias <- serie_validada |>
  filter(plazas < empleo)

if (nrow(inconsistencias) > 0) {
  warning("Se encontraron meses con menos plazas que empleo registrado.")
}

# 4. Evaluación descriptiva de la comparabilidad histórica --------------------

resumen_anual <- serie_validada |>
  mutate(
    anio = lubridate::year(fecha)
  ) |>
  group_by(anio) |>
  summarise(
    meses = n(),
    
    empleo_promedio = mean(empleo),
    empleo_minimo = min(empleo),
    empleo_maximo = max(empleo),
    
    plazas_promedio = mean(plazas),
    plazas_minimo = min(plazas),
    plazas_maximo = max(plazas),
    
    diferencia_promedio = mean(diferencia_plazas),
    
    excedente_promedio = mean(excedente_porcentual),
    excedente_minimo = min(excedente_porcentual),
    excedente_maximo = max(excedente_porcentual),
    
    .groups = "drop"
  ) |>
  mutate(
    periodo_completo = meses == frecuencia_temporal
  )

# 5. Indicadores de variación anual -------------------------------------------

resumen_anual <- resumen_anual |>
  arrange(anio) |>
  mutate(
    variacion_anual_empleo = if_else(
      periodo_completo & lag(periodo_completo, default = FALSE),
      (empleo_promedio / lag(empleo_promedio) - 1) * 100,
      NA_real_
    ),
    
    variacion_anual_plazas = if_else(
      periodo_completo & lag(periodo_completo, default = FALSE),
      (plazas_promedio / lag(plazas_promedio) - 1) * 100,
      NA_real_
    ),
    
    variacion_excedente_pp = if_else(
      periodo_completo & lag(periodo_completo, default = FALSE),
      excedente_promedio - lag(excedente_promedio),
      NA_real_
    )
  )

# 6. Preparación de los períodos de análisis ----------------------------------

# Serie histórica completa

serie_historica <- serie_validada |>
  filter(
    fecha >= fecha_inicio_historico,
    fecha <= fecha_fin_analisis
  )

# Serie principal del análisis temporal preliminar

serie_principal <- serie_validada |>
  filter(
    fecha >= fecha_inicio_analisis,
    fecha <= fecha_fin_analisis
  )

# Validar la correspondencia con los calendarios esperados

calendario_historico <- seq(
  from = fecha_inicio_historico,
  to = fecha_fin_analisis,
  by = "month"
)

calendario_principal <- seq(
  from = fecha_inicio_analisis,
  to = fecha_fin_analisis,
  by = "month"
)

if (!identical(serie_historica$fecha, calendario_historico)) {
  stop("La serie histórica no coincide con el calendario esperado.")
}

if (!identical(serie_principal$fecha, calendario_principal)) {
  stop("La serie principal no coincide con el calendario esperado.")
}

# 7. Almacenamiento de los datos validados ------------------------------------

ruta_historica_validada <- file.path(
  ruta_datos_procesados,
  "serie_historica_validada"
)

ruta_principal_validada <- file.path(
  ruta_datos_procesados,
  "serie_principal_validada"
)

ruta_resumen_anual <- file.path(
  ruta_datos_procesados,
  "resumen_anual"
)

# Función de almacenamiento y verificación

guardar_datos_validados <- function(datos, ruta_base) {
  
  ruta_rds <- paste0(ruta_base, ".rds")
  ruta_csv <- paste0(ruta_base, ".csv")
  
  saveRDS(
    object = datos,
    file = ruta_rds
  )
  
  readr::write_csv(
    x = datos,
    file = ruta_csv
  )
  
  if (!all(file.exists(c(ruta_rds, ruta_csv)))) {
    stop(paste("Error de almacenamiento:", ruta_base))
  }
  
  if (!identical(datos, readRDS(ruta_rds))) {
    stop(paste("Error de integridad del archivo RDS:", ruta_base))
  }
  
  return(TRUE)
}

guardar_datos_validados(
  datos = serie_historica,
  ruta_base = ruta_historica_validada
)

guardar_datos_validados(
  datos = serie_principal,
  ruta_base = ruta_principal_validada
)

guardar_datos_validados(
  datos = resumen_anual,
  ruta_base = ruta_resumen_anual
)

# 8. Resumen de validación ----------------------------------------------------

cat("\n")
cat("============================================\n")
cat("      RESUMEN DE VALIDACIÓN ESTADÍSTICA\n")
cat("============================================\n")

cat("\nSerie histórica:\n")
cat("Fecha inicial:", format(min(serie_historica$fecha)), "\n")
cat("Fecha final:", format(max(serie_historica$fecha)), "\n")
cat("Observaciones:", nrow(serie_historica), "\n")

cat("\nSerie principal:\n")
cat("Fecha inicial:", format(min(serie_principal$fecha)), "\n")
cat("Fecha final:", format(max(serie_principal$fecha)), "\n")
cat("Observaciones:", nrow(serie_principal), "\n")

cat("\nCoherencia de los indicadores:\n")
cat("Inconsistencias detectadas:", nrow(inconsistencias), "\n")

cat("\nResumen anual:\n")
cat("Años disponibles:", nrow(resumen_anual), "\n")
cat("Años completos:", sum(resumen_anual$periodo_completo), "\n")
cat("Años incompletos:", sum(!resumen_anual$periodo_completo), "\n")

cat("\nArchivos generados: 6\n")
cat("============================================\n")
