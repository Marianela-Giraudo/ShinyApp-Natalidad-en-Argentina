# Trabajo Final Individual - Manejo y Visualización de Datos

Este repositorio contiene el trabajo final individual de la asignatura **Manejo y Visualización de Datos (UNR, 2025)**.

El producto desarrollado es una **aplicación interactiva en Shiny** que permite explorar la evolución de la **tasa de natalidad en Argentina** en el período **2000 - 2023**, a partir de datos oficiales provistos por el **Ministerio de Salud de la Nación (DEIS)**.

------------------------------------------------------------------------

## Objetivo del proyecto

El objetivo principal es **desarrollar un producto reproducible y visualmente interactivo** que permita:

-   Analizar la evolución de la tasa de natalidad en Argentina y sus provincias.\
-   Comparar tendencias entre diferentes jurisdicciones.\
-   Facilitar la interpretación de los datos mediante gráficos dinámicos y KPIs de referencia.

------------------------------------------------------------------------

## Fuente de datos

Los datos provienen de la **Dirección de Estadísticas e Información en Salud (DEIS)** y corresponden a registros oficiales de nacimientos ocurridos entre los años 2000 y 2023.\
- **Archivo:** `tasa-natalidad-deis-2000-2023.csv`\
- Contiene la tasa de natalidad anual para Argentina y cada una de las provincias.

------------------------------------------------------------------------

## Herramientas utilizadas

El desarrollo se llevó a cabo con **R y RStudio**, empleando las siguientes librerías:

-   `tidyverse` → para la manipulación y limpieza de datos.\
-   `shiny` → para el desarrollo de la aplicación interactiva.\
-   `plotly` → para la creación de gráficos dinámicos.

Además, se utilizó **Quarto** para la elaboración del informe (`index.qmd`), lo que permitió documentar el proceso y presentar resultados de forma ordenada y reproducible.

------------------------------------------------------------------------

## Descripción de la aplicación

La aplicación Shiny incluye las siguientes funcionalidades:

-   **Selector de provincias**: el usuario puede elegir analizar una provincia específica o bien visualizar el total nacional.\
-   **Gráficos interactivos**: se muestran series temporales de la tasa de natalidad con posibilidad de explorar valores año a año.\
-   **KPIs numéricos**: indicadores clave que permiten resumir la evolución de la natalidad en el período seleccionado.\
-   **Botón de ayuda**: ubicado en la esquina superior derecha para guiar al usuario en la navegación de la app.

------------------------------------------------------------------------

## Estructura del repositorio

-   `app.R` → código principal de la aplicación Shiny.\

-   `index.qmd` → informe en Quarto (incluye el descripción de la limpieza y análisis realizado).\

-   `tasa-natalidad-deis-2000-2023.csv` → dataset utilizado.

-   `limpieza.R` → código de limpieza y exploración del dataset.\

-   `README.md` → este archivo con la documentación del proyecto.

------------------------------------------------------------------------

## Resultados esperados

La aplicación permite:

Observar cómo ha evolucionado la tasa de natalidad en Argentina en los últimos 20 años.

Comparar diferencias regionales y provinciales.

Brindar un soporte visual y analítico para la discusión en torno a políticas de salud, población y demografía.

### Autor

Marianela Giraudo – Trabajo final individual, UNR 2025.
