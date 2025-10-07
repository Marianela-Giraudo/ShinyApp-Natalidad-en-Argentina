# ==========================================
# LIMPIEZA Y PREPARACIÓN DE DATOS - NATALIDAD
# ==========================================

library(dplyr)
library(tidyr)
library(stringr)
library(lubridate)
library(janitor)
library(skimr)
library(ggplot2)
library(viridis)
library(readr)

# ---- Leer dataset original ----
natalidad <- read_csv("tasa-natalidad-deis-2000-2023.csv")

# ---- Cambio de nombre de variables ----
natalidad <- natalidad %>%
  rename(fecha = indice_tiempo)

# ---- 1) Resumen general ----
cat("===== CHEQUEO DE BASE DE DATOS: natalidad =====\n\n")
cat("1) Dimensiones de la base:\n")
print(dim(natalidad))
cat("Estructura:\n")
glimpse(natalidad)

# ---- 2) Valores faltantes ----
cat("\n2) Valores faltantes:\n")
na_total <- sum(is.na(natalidad))
if(na_total == 0){
  cat("no hay valores faltantes\n")
} else {
  cat("hay", na_total, "valores faltantes\n")
  print(colSums(is.na(natalidad)))
}

# ---- 3) Duplicados ----
cat("\n3) Filas duplicadas:\n")
dup_total <- sum(duplicated(natalidad))
if(dup_total == 0){
  cat("no hay filas duplicadas\n")
} else {
  cat("hay", dup_total, "filas duplicadas\n")
}

# ---- 4) Consistencia de variables categóricas ----
cat("\n4) Valores únicos por variable categórica:\n")
categoricas <- natalidad %>% select(where(is.character) | where(is.factor))
if(ncol(categoricas) > 0){
  lapply(categoricas, unique) %>% print()
} else {
  cat("No hay variables categóricas\n")
}

# ---- 5) Rango en variables numéricas ----
cat("\n5) Resumen de variables numéricas:\n")
numericas <- natalidad %>% select(where(is.numeric))
if(ncol(numericas) > 0){
  print(summary(numericas))
} else {
  cat("No hay variables numéricas\n")
}

# ---- 6) Limpieza de nombres de columnas ----
cat("\n6) Nombres de columnas:\n")
print(names(natalidad))
cat("Sugerencia de nombres limpios:\n")
print(janitor::clean_names(natalidad) %>% names())

# ---- 7) Outliers visuales ----
cat("\n7) Boxplots rápidos de variables numéricas:\n")
if(ncol(numericas) > 0){
  par(mfrow=c(1, min(3, ncol(numericas))))
  for(v in names(numericas)){
    boxplot(numericas[[v]], main=paste("Boxplot:", v))
  }
  par(mfrow=c(1,1))
} else {
  cat("No hay variables numéricas para graficar\n")
}

# ---- 8) Transformación a formato largo para Shiny ----
natalidad_long <- natalidad %>%
  pivot_longer(
    cols = -fecha,
    names_to = "jurisdiccion",
    values_to = "tasa"
  ) %>%
  mutate(
    anio = year(as.Date(fecha)),
    jurisdiccion = str_replace(jurisdiccion, "^natalidad_", "") %>%
      str_replace_all("_", " ") %>%
      str_to_title()
  ) %>%
  mutate(jurisdiccion = recode(jurisdiccion,
                               "Ciudad Autonoma De Buenos Aires" = "CABA",
                               "Cordoba" = "Córdoba",
                               "Entre Rios" = "Entre Ríos",
                               "Rio Negro" = "Río Negro",
                               "Tucuman" = "Tucumán")) %>%
  select(anio, jurisdiccion, tasa)

# ---- 9) Valores extremos en la Shiny App ----

ggplot(natalidad_long, aes(x = "Argentina", y = tasa)) +
  geom_boxplot(aes(fill = "Tasa de natalidad"), 
               width = 0.3, 
               alpha = 0.7, 
               color = "gray30") +
  geom_jitter(width = 0.15, 
              alpha = 0.4, 
              color = viridis(1, option = "C")) +
  scale_fill_manual(values = viridis(1, option = "C")) +
  labs(
    title = "Distribución de la Tasa de Natalidad",
    subtitle = "Visualización de valores centrales y extremos",
    x = "",
    y = "Tasa por mil habitantes",
    fill = ""
  ) +
  coord_flip() +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "none",
    plot.title = element_text(face = "bold", size = 12, color = "#2c3e50"),
    plot.subtitle = element_text(size = 10, color = "#34495e"),
    axis.text.y = element_blank(),
    axis.ticks.y = element_blank()
  )
# ---- 10) Verificación final ----
cat("\n===== REPORTE FINAL =====\n")
if(na_total == 0 & dup_total == 0){
  cat("base limpia (sin NA ni duplicados)\n")
} else {
  cat("base requiere revisión (hay NA o duplicados)\n")
}
