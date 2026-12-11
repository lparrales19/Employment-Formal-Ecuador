# Análisis exploratorio temporal del empleo y plazas registradas

# 1. Cargar configuración -----------------------------------------------------

source(
  "preliminary/scripts/00_configuracion.R",
  encoding = "UTF-8"
)


# 2. Cargar los datos validados ------------------------------------------------

ruta_historica_validada <- file.path(
  ruta_datos_procesados,
  "serie_historica_validada.rds"
)

ruta_principal_validada <- file.path(
  ruta_datos_procesados,
  "serie_principal_validada.rds"
)

ruta_resumen_anual <- file.path(
  ruta_datos_procesados,
  "resumen_anual.rds"
)

# Verificar la disponibilidad de los archivos

archivos_requeridos <- c(
  ruta_historica_validada,
  ruta_principal_validada,
  ruta_resumen_anual
)

if (!all(file.exists(archivos_requeridos))) {
  stop("No se encontraron todos los archivos validados.")
}

# Cargar los conjuntos de datos

serie_historica <- readRDS(ruta_historica_validada)

serie_principal <- readRDS(ruta_principal_validada)

resumen_anual <- readRDS(ruta_resumen_anual)

# 3. Visualización de las series temporales -----------------------------------

grafico_empleo_historico <- ggplot(
  data = serie_historica,
  mapping = aes(x = fecha, y = empleo)
) +
  geom_line(
    color = "#21618C",
    linewidth = 0.8
  ) +
  scale_x_date(
    date_breaks = "2 years",
    date_labels = "%Y"
  ) +
  scale_y_continuous(
    labels = scales::label_number(
      scale = 1e-6,
      suffix = " M",
      decimal.mark = ","
    )
  ) +
  labs(
    title = "Evolución histórica del empleo registrado en Ecuador",
    subtitle = "Enero de 2009 - mayo de 2026",
    x = "Año",
    y = "Empleo registrado",
    caption = "Fuente: INEC - REESS. Elaboración propia."
  ) +
  theme_minimal(base_size = 12)

print(grafico_empleo_historico)

# Visualización conjunta de empleo y plazas registradas

serie_principal_larga <- serie_principal |>
  select(fecha, empleo, plazas) |>
  pivot_longer(
    cols = c(empleo, plazas),
    names_to = "indicador",
    values_to = "cantidad"
  ) |>
  mutate(
    indicador = recode(
      indicador,
      empleo = "Empleo registrado",
      plazas = "Plazas registradas"
    )
  )

grafico_series_principales <- ggplot(
  data = serie_principal_larga,
  mapping = aes(
    x = fecha,
    y = cantidad,
    color = indicador
  )
) +
  geom_line(
    linewidth = 0.8
  ) +
  scale_color_manual(
    values = c(
      "Empleo registrado" = "#21618C",
      "Plazas registradas" = "#148F77"
    )
  ) +
  scale_x_date(
    date_breaks = "1 year",
    date_labels = "%Y"
  ) +
  scale_y_continuous(
    labels = scales::label_number(
      scale = 1e-6,
      suffix = " M",
      decimal.mark = ","
    )
  ) +
  labs(
    title = "Evolución del empleo y las plazas registradas",
    subtitle = "Ecuador, enero de 2011 - mayo de 2026",
    x = "Año",
    y = "Cantidad registrada",
    color = NULL,
    caption = "Fuente: INEC - REESS. Elaboración propia."
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "top"
  )

print(grafico_series_principales)

# Visualización del período anterior y posterior a la pandemia

serie_reciente <- serie_principal |>
  filter(fecha >= as.Date("2019-01-01"))

serie_reciente_larga <- serie_principal_larga |>
  filter(fecha >= as.Date("2019-01-01"))

# Niveles de referencia anteriores a la pandemia

referencia_2019 <- serie_reciente_larga |>
  filter(lubridate::year(fecha) == 2019) |>
  group_by(indicador) |>
  summarise(
    nivel_referencia = mean(cantidad),
    .groups = "drop"
  )

grafico_series_recientes <- ggplot(
  data = serie_reciente_larga,
  mapping = aes(
    x = fecha,
    y = cantidad,
    color = indicador
  )
) +
  geom_line(
    linewidth = 0.8
  ) +
  geom_hline(
    data = referencia_2019,
    mapping = aes(
      yintercept = nivel_referencia,
      color = indicador
    ),
    linetype = "dashed",
    linewidth = 0.6,
    alpha = 0.7,
    show.legend = FALSE
  ) +
  scale_color_manual(
    values = c(
      "Empleo registrado" = "#21618C",
      "Plazas registradas" = "#148F77"
    )
  ) +
  scale_x_date(
    date_breaks = "6 months",
    date_labels = "%m/%Y"
  ) +
  scale_y_continuous(
    labels = scales::label_number(
      scale = 1e-6,
      suffix = " M",
      decimal.mark = ","
    )
  ) +
  labs(
    title = "Evolución reciente del empleo y las plazas registradas",
    subtitle = "Ecuador, enero de 2019 - mayo de 2026",
    x = "Período",
    y = "Cantidad registrada",
    color = NULL,
    caption = paste(
      "Líneas discontinuas: promedios mensuales de 2019.",
      "Fuente: INEC - REESS. Elaboración propia.",
      sep = "\n"
    )
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "top",
    axis.text.x = element_text(
      angle = 45,
      hjust = 1
    )
  )

print(grafico_series_recientes)

# 4. Estadísticos descriptivos por período ------------------------------------

serie_descriptiva <- serie_principal |>
  mutate(
    periodo = case_when(
      fecha < as.Date("2019-01-01") ~ "2011-2018",
      fecha < as.Date("2020-01-01") ~ "2019",
      fecha < as.Date("2022-01-01") ~ "2020-2021",
      fecha < as.Date("2024-01-01") ~ "2022-2023",
      TRUE ~ "2024-2026"
    )
  )

resumen_periodos <- serie_descriptiva |>
  group_by(periodo) |>
  summarise(
    observaciones = n(),
    media = mean(empleo),
    mediana = median(empleo),
    desviacion_estandar = sd(empleo),
    varianza = var(empleo),
    minimo = min(empleo),
    maximo = max(empleo),
    rango = max(empleo) - min(empleo),
    rango_intercuartilico = IQR(empleo),
    coeficiente_variacion = (sd(empleo) / mean(empleo)) * 100,
    .groups = "drop"
  )

# 5. Variaciones mensuales ----------------------------------------------------

serie_variaciones <- serie_principal |>
  arrange(fecha) |>
  mutate(
    variacion_mensual_empleo = (
      empleo / lag(empleo, n = 1) - 1
    ) * 100,
    
    variacion_mensual_plazas = (
      plazas / lag(plazas, n = 1) - 1
    ) * 100
  )

# Comportamiento de las variaciones mensuales del empleo

grafico_variacion_mensual <- ggplot(
  data = serie_variaciones,
  mapping = aes(
    x = fecha,
    y = variacion_mensual_empleo
  )
) +
  geom_hline(
    yintercept = 0,
    color = "gray50",
    linetype = "dashed"
  ) +
  geom_line(
    color = "#21618C",
    linewidth = 0.7,
    na.rm = TRUE
  ) +
  scale_x_date(
    date_breaks = "1 year",
    date_labels = "%Y"
  ) +
  scale_y_continuous(
    labels = scales::label_number(
      suffix = " %",
      decimal.mark = ","
    )
  ) +
  labs(
    title = "Variación mensual del empleo registrado",
    subtitle = "Ecuador, enero de 2011 - mayo de 2026",
    x = "Año",
    y = "Variación mensual",
    caption = "Fuente: INEC - REESS. Elaboración propia."
  ) +
  theme_minimal(base_size = 12)

print(grafico_variacion_mensual)

# Estadísticos de las variaciones mensuales por año

resumen_variaciones_mensuales <- serie_variaciones |>
  mutate(
    anio = lubridate::year(fecha)
  ) |>
  group_by(anio) |>
  summarise(
    observaciones = sum(!is.na(variacion_mensual_empleo)),
    
    media = mean(
      variacion_mensual_empleo,
      na.rm = TRUE
    ),
    
    mediana = median(
      variacion_mensual_empleo,
      na.rm = TRUE
    ),
    
    desviacion_estandar = sd(
      variacion_mensual_empleo,
      na.rm = TRUE
    ),
    
    minimo = min(
      variacion_mensual_empleo,
      na.rm = TRUE
    ),
    
    maximo = max(
      variacion_mensual_empleo,
      na.rm = TRUE
    ),
    
    rango_intercuartilico = IQR(
      variacion_mensual_empleo,
      na.rm = TRUE
    ),
    
    .groups = "drop"
  )

# 6. Variaciones interanuales ------------------------------------------------

serie_variaciones <- serie_variaciones |>
  arrange(fecha) |>
  mutate(
    variacion_interanual_empleo = (
      empleo / lag(empleo, n = frecuencia_temporal) - 1
    ) * 100,
    
    variacion_interanual_plazas = (
      plazas / lag(plazas, n = frecuencia_temporal) - 1
    ) * 100
  )
  
# Comportamiento de las variaciones interanuales del empleo

grafico_variacion_interanual <- ggplot(
  data = serie_variaciones,
  mapping = aes(
    x = fecha,
    y = variacion_interanual_empleo
  )
) +
  geom_hline(
    yintercept = 0,
    color = "gray50",
    linetype = "dashed"
  ) +
  geom_line(
    color = "#21618C",
    linewidth = 0.8,
    na.rm = TRUE
  ) +
  scale_x_date(
    date_breaks = "1 year",
    date_labels = "%Y"
  ) +
  scale_y_continuous(
    labels = scales::label_number(
      suffix = " %",
      decimal.mark = ","
    )
  ) +
  labs(
    title = "Variación interanual del empleo registrado",
    subtitle = "Ecuador, enero de 2012 - mayo de 2026",
    x = "Año",
    y = "Variación interanual",
    caption = "Fuente: INEC - REESS. Elaboración propia."
  ) +
  theme_minimal(base_size = 12)

print(grafico_variacion_interanual)

# Estadísticos de las variaciones interanuales por año

resumen_variaciones_interanuales <- serie_variaciones |>
  filter(!is.na(variacion_interanual_empleo)) |>
  mutate(
    anio = lubridate::year(fecha)
  ) |>
  group_by(anio) |>
  summarise(
    observaciones = n(),
    media = mean(variacion_interanual_empleo),
    mediana = median(variacion_interanual_empleo),
    desviacion_estandar = sd(variacion_interanual_empleo),
    minimo = min(variacion_interanual_empleo),
    maximo = max(variacion_interanual_empleo),
    rango_intercuartilico = IQR(variacion_interanual_empleo),
    .groups = "drop"
  )

# 7. Índice de recuperación base 2019 -----------------------------------------

serie_indices <- serie_reciente_larga |>
  left_join(
    referencia_2019,
    by = "indicador",
    relationship = "many-to-one"
  ) |>
  mutate(
    indice_recuperacion = (
      cantidad / nivel_referencia
    ) * 100,
    
    brecha_porcentual = indice_recuperacion - 100
  ) |>
  arrange(indicador, fecha)

# Visualización del índice de recuperación

grafico_indice_recuperacion <- ggplot(
  data = serie_indices,
  mapping = aes(
    x = fecha,
    y = indice_recuperacion,
    color = indicador
  )
) +
  geom_hline(
    yintercept = 100,
    linetype = "dashed",
    color = "gray40",
    linewidth = 0.6
  ) +
  geom_line(
    linewidth = 0.8
  ) +
  scale_color_manual(
    values = c(
      "Empleo registrado" = "#21618C",
      "Plazas registradas" = "#148F77"
    )
  ) +
  scale_x_date(
    date_breaks = "6 months",
    date_labels = "%m/%Y"
  ) +
  labs(
    title = "Índice de recuperación del empleo y las plazas registradas",
    subtitle = "Ecuador, enero de 2019 - mayo de 2026",
    x = "Período",
    y = "Índice (promedio 2019 = 100)",
    color = NULL,
    caption = "Fuente: INEC - REESS. Elaboración propia."
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "top",
    axis.text.x = element_text(
      angle = 45,
      hjust = 1
    )
  )

print(grafico_indice_recuperacion)

# Identificación de períodos consecutivos de recuperación

serie_persistencia <- serie_indices |>
  filter(fecha >= as.Date("2021-01-01")) |>
  group_by(indicador) |>
  arrange(fecha, .by_group = TRUE) |>
  mutate(
    nivel_recuperado = indice_recuperacion >= 100,
    
    cambio_estado = nivel_recuperado != lag(
      nivel_recuperado,
      default = FALSE
    ),
    
    bloque = cumsum(cambio_estado)
  ) |>
  ungroup()

# Duración de los períodos de recuperación

resumen_recuperacion <- serie_persistencia |>
  filter(nivel_recuperado) |>
  group_by(indicador, bloque) |>
  summarise(
    fecha_inicio = min(fecha),
    fecha_fin = max(fecha),
    meses_consecutivos = n(),
    indice_minimo = min(indice_recuperacion),
    indice_maximo = max(indice_recuperacion),
    indice_promedio = mean(indice_recuperacion),
    .groups = "drop"
  ) |>
  mutate(
    recuperacion_sostenida = (
      meses_consecutivos >= persistencia_minima
    )
  )

# 8. Comportamiento estacional -----------------------------------------------

serie_estacional <- serie_variaciones |>
  mutate(
    anio = lubridate::year(fecha),
    
    mes = factor(
      lubridate::month(fecha),
      levels = 1:12,
      labels = c(
        "Ene", "Feb", "Mar", "Abr",
        "May", "Jun", "Jul", "Ago",
        "Sep", "Oct", "Nov", "Dic"
      ),
      ordered = TRUE
    )
  )

# Comportamiento histórico de las variaciones por mes

resumen_estacional <- serie_estacional |>
  group_by(mes) |>
  summarise(
    observaciones = sum(!is.na(variacion_mensual_empleo)),
    
    media = mean(
      variacion_mensual_empleo,
      na.rm = TRUE
    ),
    
    mediana = median(
      variacion_mensual_empleo,
      na.rm = TRUE
    ),
    
    desviacion_estandar = sd(
      variacion_mensual_empleo,
      na.rm = TRUE
    ),
    
    minimo = min(
      variacion_mensual_empleo,
      na.rm = TRUE
    ),
    
    maximo = max(
      variacion_mensual_empleo,
      na.rm = TRUE
    ),
    
    rango_intercuartilico = IQR(
      variacion_mensual_empleo,
      na.rm = TRUE
    ),
    
    .groups = "drop"
  )

# Distribución de las variaciones mensuales por mes del año

grafico_estacional <- ggplot(
  data = serie_estacional,
  mapping = aes(
    x = mes,
    y = variacion_mensual_empleo
  )
) +
  geom_hline(
    yintercept = 0,
    color = "gray50",
    linetype = "dashed"
  ) +
  geom_boxplot(
    fill = "#21618C",
    color = "#21618C",
    alpha = 0.25,
    width = 0.6,
    outlier.alpha = 0.7,
    na.rm = TRUE
  ) +
  scale_y_continuous(
    labels = scales::label_number(
      suffix = " %",
      decimal.mark = ","
    )
  ) +
  labs(
    title = "Comportamiento estacional del empleo registrado",
    subtitle = "Ecuador, enero de 2011 - mayo de 2026",
    x = "Mes",
    y = "Variación mensual",
    caption = "Fuente: INEC - REESS. Elaboración propia."
  ) +
  theme_minimal(base_size = 12)

print(grafico_estacional)


# Comparación del comportamiento estacional entre períodos

serie_estacional_comparativa <- serie_estacional |>
  filter(
    anio %in% c(2016:2019, 2021:2024)
  ) |>
  mutate(
    periodo = case_when(
      anio <= 2019 ~ "2016-2019",
      anio >= 2021 ~ "2021-2024"
    )
  )

# Estadísticos mensuales por período

resumen_estacional_comparativo <- serie_estacional_comparativa |>
  group_by(periodo, mes) |>
  summarise(
    observaciones = n(),
    media = mean(variacion_mensual_empleo),
    mediana = median(variacion_mensual_empleo),
    desviacion_estandar = sd(variacion_mensual_empleo),
    rango_intercuartilico = IQR(variacion_mensual_empleo),
    porcentaje_positivo = mean(
      variacion_mensual_empleo > 0
    ) * 100,
    .groups = "drop"
  )

# Comparación gráfica de los perfiles estacionales

grafico_estacional_comparativo <- ggplot(
  data = resumen_estacional_comparativo,
  mapping = aes(
    x = mes,
    y = mediana,
    color = periodo,
    group = periodo
  )
) +
  geom_hline(
    yintercept = 0,
    color = "gray50",
    linetype = "dashed"
  ) +
  geom_line(
    linewidth = 0.8
  ) +
  geom_point(
    size = 2.5
  ) +
  scale_color_manual(
    values = c(
      "2016-2019" = "#21618C",
      "2021-2024" = "#148F77"
    )
  ) +
  scale_y_continuous(
    labels = scales::label_number(
      suffix = " %",
      decimal.mark = ","
    )
  ) +
  labs(
    title = "Comparación de los perfiles estacionales del empleo",
    subtitle = "Ecuador, períodos 2016-2019 y 2021-2024",
    x = "Mes",
    y = "Mediana de la variación mensual",
    color = "Período",
    caption = "Fuente: INEC - REESS. Elaboración propia."
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "top"
  )

print(grafico_estacional_comparativo)

# 9. Identificación de observaciones extraordinarias -------------------------

# Límites del criterio de Tukey para las variaciones mensuales

limites_atipicos <- serie_variaciones |>
  summarise(
    q1 = quantile(
      variacion_mensual_empleo,
      probs = 0.25,
      na.rm = TRUE
    ),
    
    q3 = quantile(
      variacion_mensual_empleo,
      probs = 0.75,
      na.rm = TRUE
    ),
    
    rango_intercuartilico = q3 - q1,
    
    limite_inferior = q1 - 1.5 * rango_intercuartilico,
    
    limite_superior = q3 + 1.5 * rango_intercuartilico
  )

# Clasificación de las variaciones mensuales

serie_atipicos <- serie_variaciones |>
  mutate(
    clasificacion = case_when(
      is.na(variacion_mensual_empleo) ~ NA_character_,
      
      variacion_mensual_empleo <
        limites_atipicos$limite_inferior ~ "Atípico inferior",
      
      variacion_mensual_empleo >
        limites_atipicos$limite_superior ~ "Atípico superior",
      
      TRUE ~ "Dentro de los límites"
    )
  )

# Extracción de las observaciones potencialmente atípicas

observaciones_atipicas <- serie_atipicos |>
  filter(
    clasificacion %in% c(
      "Atípico inferior",
      "Atípico superior"
    )
  ) |>
  select(
    fecha,
    empleo,
    variacion_mensual_empleo,
    clasificacion
  )

# Visualización de las observaciones potencialmente atípicas

grafico_atipicos <- ggplot(
  data = serie_atipicos,
  mapping = aes(
    x = fecha,
    y = variacion_mensual_empleo
  )
) +
  geom_hline(
    yintercept = 0,
    color = "gray50",
    linetype = "dashed"
  ) +
  geom_hline(
    yintercept = c(
      limites_atipicos$limite_inferior,
      limites_atipicos$limite_superior
    ),
    color = "#B96A59",
    linetype = "dashed",
    linewidth = 0.6
  ) +
  geom_line(
    color = "#21618C",
    linewidth = 0.7,
    na.rm = TRUE
  ) +
  geom_point(
    data = observaciones_atipicas,
    color = "#C0392B",
    size = 2
  ) +
  scale_x_date(
    date_breaks = "1 year",
    date_labels = "%Y"
  ) +
  scale_y_continuous(
    labels = scales::label_number(
      suffix = " %",
      decimal.mark = ","
    )
  ) +
  labs(
    title = "Observaciones extraordinarias del empleo registrado",
    subtitle = "Identificación mediante el criterio de Tukey, 2011-2026",
    x = "Año",
    y = "Variación mensual",
    caption = paste(
      "Líneas rojas discontinuas: límites del criterio de Tukey.",
      "Fuente: INEC - REESS. Elaboración propia.",
      sep = "\n"
    )
  ) +
  theme_minimal(base_size = 12)

print(grafico_atipicos)

# Resumen anual de las observaciones potencialmente atípicas

resumen_atipicos_anual <- serie_atipicos |>
  filter(!is.na(clasificacion)) |>
  mutate(
    anio = lubridate::year(fecha)
  ) |>
  group_by(anio) |>
  summarise(
    observaciones = n(),
    
    atipicos_inferiores = sum(
      clasificacion == "Atípico inferior"
    ),
    
    atipicos_superiores = sum(
      clasificacion == "Atípico superior"
    ),
    
    total_atipicos = (
      atipicos_inferiores + atipicos_superiores
    ),
    
    porcentaje_atipicos = (
      total_atipicos / observaciones
    ) * 100,
    
    .groups = "drop"
  )

# 10. Exportación de resultados -----------------------------------------------

# Función para exportar gráficos

exportar_grafico <- function(grafico, nombre_archivo) {
  
  ggplot2::ggsave(
    filename = file.path(ruta_figuras, nombre_archivo),
    plot = grafico,
    width = 12,
    height = 6,
    units = "in",
    dpi = 300,
    bg = "white"
  )
}

# Exportación de los gráficos del análisis exploratorio

graficos_eda <- list(
  "01_empleo_historico.png" = grafico_empleo_historico,
  "02_series_principales.png" = grafico_series_principales,
  "03_series_recientes.png" = grafico_series_recientes,
  "04_variacion_mensual.png" = grafico_variacion_mensual,
  "05_variacion_interanual.png" = grafico_variacion_interanual,
  "06_indice_recuperacion.png" = grafico_indice_recuperacion,
  "07_comportamiento_estacional.png" = grafico_estacional,
  "08_comparacion_estacional.png" = grafico_estacional_comparativo,
  "09_observaciones_atipicas.png" = grafico_atipicos
)

purrr::iwalk(
  graficos_eda,
  exportar_grafico
)

# Función para exportar tablas

exportar_tabla <- function(tabla, nombre_archivo) {
  
  readr::write_csv(
    x = tabla,
    file = file.path(ruta_tablas, nombre_archivo)
  )
}

# Exportación de las tablas del análisis exploratorio

tablas_eda <- list(
  "01_resumen_anual.csv" = resumen_anual,
  "02_resumen_periodos.csv" = resumen_periodos,
  "03_variaciones_mensuales.csv" = resumen_variaciones_mensuales,
  "04_variaciones_interanuales.csv" = resumen_variaciones_interanuales,
  "05_referencia_2019.csv" = referencia_2019,
  "06_resumen_recuperacion.csv" = resumen_recuperacion,
  "07_resumen_estacional.csv" = resumen_estacional,
  "08_comparacion_estacional.csv" = resumen_estacional_comparativo,
  "09_limites_atipicos.csv" = limites_atipicos,
  "10_observaciones_atipicas.csv" = observaciones_atipicas,
  "11_resumen_atipicos_anual.csv" = resumen_atipicos_anual
)

purrr::iwalk(
  tablas_eda,
  exportar_tabla
)
