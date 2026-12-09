# ==============================================================================
# ANÁLISIS PRELIMINAR DEL EMPLEO REGISTRADO EN ECUADOR
# ==============================================================================
# Autor: Levi Otoniel Parrales Choez
#
# Descripción:
# Configuración de librerías, rutas y parámetros estadísticos para el análisis
# preliminar que permitirá justificar la delimitación temporal del estudio.
# ==============================================================================


# 1. Librerías -----------------------------------------------------------------

library(tidyverse)
library(readxl)
library(here)
library(lubridate)
library(forecast)
library(strucchange)
library(zoo)
library(tseries)
library(lmtest)
library(sandwich)


# 2. Rutas del proyecto --------------------------------------------------------

ruta_proyecto <- here()

ruta_preliminar <- file.path(ruta_proyecto, "preliminary")

ruta_datos <- file.path(ruta_preliminar, "data")

ruta_datos_crudos <- file.path(ruta_datos, "raw")
ruta_datos_procesados <- file.path(ruta_datos, "processed")

ruta_scripts <- file.path(ruta_preliminar, "scripts")

ruta_resultados <- file.path(ruta_preliminar, "outputs")

ruta_figuras <- file.path(ruta_resultados, "figures")
ruta_tablas <- file.path(ruta_resultados, "tables")
ruta_reportes <- file.path(ruta_resultados, "reports")


# 3. Fuentes de información ----------------------------------------------------

archivo_empleo <- file.path(
  ruta_datos_crudos,
  "Indicadores Laborales_Empleo_05_2026.xlsx"
)

archivo_plazas <- file.path(
  ruta_datos_crudos,
  "Indicadores Laborales_Plazas_05_2026.xlsx"
)


# 4. Parámetros temporales -----------------------------------------------------

fecha_inicio_historico <- as.Date("2009-01-01")

fecha_inicio_analisis <- as.Date("2011-01-01")

fecha_fin_analisis <- as.Date("2026-05-01")

frecuencia_temporal <- 12


# 5. Parámetros estadísticos ---------------------------------------------------

set.seed(123)

nivel_confianza <- 0.95

nivel_significancia <- 1 - nivel_confianza

ventana_movil <- 12

persistencia_minima <- 12