# ==============================================================================#
#              ESTRUCTURA DEL EMPLEO FORMAL EN ECUADOR (2019–2025)              #
# ==============================================================================#
#
# Archivo:
#   00_configuracion.R
#
# Autor:
#   Levi Otoniel Parrales Choez
#
# Descripción:
#  Configura el entorno general del proyecto.
#  Carga las librerías necesarias, define las rutas
#  de trabajo y establece los parámetros globales
#  utilizados por los diferentes módulos del análisis.
#
# ==============================================================================#

# ==============================================================================#
#                           LIBRERÍAS                                            #
# ==============================================================================#

library(tidyverse)
library(data.table)
library(readr)
library(here)

# ==============================================================================#
#                           RUTAS                                               #
# ==============================================================================#

ruta_proyecto <- here()

# Configuración
ruta_config <- file.path(ruta_proyecto, "config")

# Datos
ruta_datos <- file.path(ruta_proyecto, "data")
ruta_datos_crudos <- file.path(ruta_datos, "raw")
ruta_datos_procesados <- file.path(ruta_datos, "processed")
ruta_metadatos <- file.path(ruta_datos, "metadata")

# Scripts
ruta_scripts <- file.path(ruta_proyecto, "scripts")

# Resultados
ruta_resultados <- file.path(ruta_proyecto, "outputs")
ruta_figuras <- file.path(ruta_resultados, "figures")
ruta_tablas <- file.path(ruta_resultados, "tables")
ruta_modelos <- file.path(ruta_resultados, "models")
ruta_reportes <- file.path(ruta_resultados, "reports")

# Documentación
ruta_documentacion <- file.path(ruta_proyecto, "docs")

# Registros
ruta_logs <- file.path(ruta_proyecto, "logs")

# ==============================================================================#
#                    PARÁMETROS GENERALES
# ==============================================================================#

set.seed(123)

periodo_estudio <- 2019:2025

nivel_confianza <- 0.95

# ==============================================================================
#                    PARÁMETROS DE IMPORTACIÓN
# ==============================================================================

columnas_esperadas <- c(
  "id_empresa",
  "ano",
  "mes",
  "plazas",
  "empleo",
  "plazas_total",
  "empleo_total",
  "sueldo",
  "sbu",
  "s_atip",
  "dias",
  "sector_afiliacion",
  "agrupa",
  "edad",
  "edadc",
  "edadcj",
  "est_civil_rc",
  "genero",
  "nacionalidad_rc",
  "tipo_empleador",
  "ciiu4_1",
  "ciiu4_2",
  "ciiu4_3",
  "ciiu4_4",
  "provincia",
  "canton",
  "tamano_empleo",
  "situacion"
)

tipos_esperados <- c(
  id_empresa = "character",
  ano = "numeric",
  mes = "numeric",
  plazas = "numeric",
  empleo = "numeric",
  plazas_total = "character",
  empleo_total = "character",
  sueldo = "numeric",
  sbu = "numeric",
  s_atip = "character",
  dias = "numeric",
  sector_afiliacion = "character",
  agrupa = "character",
  edad = "numeric",
  edadc = "character",
  edadcj = "character",
  est_civil_rc = "character",
  genero = "character",
  nacionalidad_rc = "character",
  tipo_empleador = "character",
  ciiu4_1 = "character",
  ciiu4_2 = "character",
  ciiu4_3 = "character",
  ciiu4_4 = "character",
  provincia = "character",
  canton = "character",
  tamano_empleo = "character",
  situacion = "character"
)