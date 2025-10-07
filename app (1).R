# ==========================================
# LIMPIEZA Y SHINY APP - NATALIDAD ARGENTINA
# ==========================================

# ---- Librerías ----
library(dplyr)
library(tidyr)
library(stringr)
library(lubridate)
library(janitor)
library(ggplot2)
library(shiny)
library(plotly)
library(RColorBrewer)
library(bslib)

# ---- 1) Leer dataset ----
natalidad <- read.csv("tasa-natalidad-deis-2000-2023.csv", stringsAsFactors = FALSE)

# ---- 2) Chequeo inicial y limpieza ----
cat("===== CHEQUEO DE BASE DE DATOS: natalidad =====\n\n")

# Renombrar columna fecha
natalidad <- natalidad %>% rename(fecha = indice_tiempo)

# Transformar a formato largo
natalidad_long <- natalidad %>%
  pivot_longer(
    cols = -fecha,
    names_to = "jurisdiccion",
    values_to = "tasa"
  ) %>%
  mutate(
    anio = lubridate::year(as.Date(fecha)),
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

# ---- 3) Preparación de colores y escalas globales ----
paleta_base <- brewer.pal(12, "Set3")
colores_fijos <- setNames(
  colorRampPalette(paleta_base)(length(unique(natalidad_long$jurisdiccion))),
  sort(unique(natalidad_long$jurisdiccion))
)

y_min <- floor(min(natalidad_long$tasa, na.rm = TRUE))
y_max <- ceiling(max(natalidad_long$tasa, na.rm = TRUE))
x_min <- 1999
x_max <- 2024

# ==========================================
# SHINY APP
# ==========================================

ui <- page_navbar(
  title = "Tasa de natalidad en Argentina (2000–2023)",
  theme = bs_theme(version = 5, bootswatch = "flatly", base_font = "Poppins"),
  
  # ---- Botón de ayuda flotante (arriba a la derecha) ----
  tags$div(
    style = "
      position: absolute;
      top: 15px; 
      right: 20px;
      z-index: 9999;
    ",
    actionButton(
      inputId = "btn_ayuda",
      label = NULL,
      icon = icon("question-circle"),
      style = "padding:4px 6px; font-size:14px; border-radius:50%;"
    )
  ),
  
  nav_panel(
    NULL,
    fluidRow(
      # ---- Sidebar ----
      column(3,
             selectizeInput(
               inputId = "provincias",
               label = strong("Selecciona una o más provincias:"),
               choices = sort(unique(natalidad_long$jurisdiccion[natalidad_long$jurisdiccion != "Argentina"])),
               multiple = TRUE
             ),
             checkboxInput("mostrar_argentina", "Mostrar promedio nacional (Argentina)", TRUE),
             
             # ---- Card de información general ----
             card(
               card_header(strong("Información general")),
               p(HTML("En Argentina, al igual que en muchos países del mundo, se observa una tendencia decreciente en la natalidad. 
                       Los datos provienen del portal oficial de datos abiertos del Gobierno de Argentina:")),
               tags$a(href="https://datos.gob.ar/dataset/salud-tasa-natalidad", 
                      "https://datos.gob.ar/dataset/salud-tasa-natalidad", target="_blank"),
               height = "225px"
             ),
             
             # ---- KPI Argentina ----
             card(
               card_header(strong("Argentina")),
               selectInput(
                 inputId = "anio_kpi",
                 label = "Selecciona año:",
                 choices = sort(unique(natalidad_long$anio)),
                 selected = max(natalidad_long$anio, na.rm = TRUE)
               ),
               uiOutput("vb_val"),
               uiOutput("vb_var"),
               height = "180px"
             )
      ),
      
      # ---- Gráfico principal ----
      column(9,
             card(
               card_header(strong("Evolución de la tasa de natalidad")),
               plotlyOutput("graf1", height = "450px")
             )
      )
    )
  )
)

server <- function(input, output, session) {
  
  enableBookmarking("url")
  
  # ---- Filtrado reactivo ----
  datos_filtrados <- reactive({
    seleccion <- c(input$provincias, if(input$mostrar_argentina) "Argentina")
    natalidad_long %>% filter(jurisdiccion %in% seleccion)
  })
  
  # ---- Gráfico principal ----
  output$graf1 <- renderPlotly({
    df <- datos_filtrados()
    req(!is.null(df))
    
    if (nrow(df) == 0) {
      plot_ly() %>%
        layout(
          #title = list(text = "Evolución de la tasa de natalidad", x = 0.5),
          xaxis = list(title = "Año", dtick = 1, range = c(x_min, x_max)),
          yaxis = list(title = "Nacidos vivos por cada 1.000 habitantes", range = c(y_min, y_max)),
          annotations = list(
            text = "Selecciona una provincia o Argentina",
            xref = "paper", yref = "paper", x = 0.5, y = 0.5,
            showarrow = FALSE, font = list(size = 16, color = "red")
          )
        )
    } else {
      plot_ly(df,
              x = ~anio, y = ~tasa,
              color = ~jurisdiccion, colors = colores_fijos,
              type = "scatter", mode = "lines+markers") %>%
        layout(
          xaxis = list(title = "Año", dtick = 2, range = c(x_min, x_max)),
          yaxis = list(title = "Nacidos vivos por cada 1.000 habitantes", range = c(y_min, y_max))
        )
    }
  }) %>% bindCache(input$provincias, input$mostrar_argentina, input$anio_kpi)
  
  # ---- KPI valor Argentina ----
  output$vb_val <- renderUI({
    req(input$anio_kpi)
    arg <- natalidad_long %>% filter(jurisdiccion == "Argentina")
    ult <- arg %>% filter(anio == as.integer(input$anio_kpi)) %>% pull(tasa)
    
    if (length(ult) == 0 || is.na(ult)) {
      return(tags$div("Sin datos para este año", style = "text-align:center; font-size:12px; color:gray;"))
    }
    
    tags$div(
      style = "text-align:center; color:#2c3e50;",
      tags$div(sprintf("%.1f", ult), style = "font-size:20px; font-weight:bold;"),
      tags$div(strong("Nacidos vivos por cada 1.000 habitantes"), style = "font-size:14px;")
    )
  })
  
  # ---- KPI variación respecto al año anterior ----
  output$vb_var <- renderUI({
    req(input$anio_kpi)
    arg <- natalidad_long %>% filter(jurisdiccion == "Argentina") %>% arrange(anio)
    
    anio_sel <- as.integer(input$anio_kpi)
    tasa_act <- arg %>% filter(anio == anio_sel) %>% pull(tasa)
    tasa_prev <- arg %>% filter(anio == (anio_sel - 1)) %>% pull(tasa)
    
    if (length(tasa_act) == 0 || length(tasa_prev) == 0 || is.na(tasa_act) || is.na(tasa_prev)) {
      return(tags$div("Sin datos suficientes", style = "text-align:center; font-size:14px; color:gray;"))
    }
    
    var_pct <- ((tasa_act - tasa_prev) / tasa_prev) * 100
    signo <- ifelse(var_pct >= 0, "+", "")
    flecha <- ifelse(var_pct >= 0, "▲", "▼")
    color <- ifelse(var_pct >= 0, "green", "red")
    
    tags$div(
      style = paste0("text-align:center; font-size:14px; color:", color, ";"),
      paste0("Variación interanual respecto del año anterior: ", signo, sprintf("%.1f%% ", var_pct), flecha)
    )
  })
  
  # ---- Botón de ayuda ----
  observeEvent(input$btn_ayuda, {
    showModal(modalDialog(
      title = "Ayuda - Cómo usar la App",
      HTML("
        <ul>
          <li>Selecciona una o más provincias para ver la evolución de la tasa de natalidad.</li>
          <li>Marca 'Mostrar promedio nacional' para incluir la tasa de Argentina.</li>
          <li>El gráfico principal muestra la evolución año por año.</li>
          <li>Los KPIs indican la tasa actual de Argentina y la variación respecto al año anterior.</li>
          <li>Si no seleccionas ninguna provincia, el gráfico aparecerá en blanco y mostrará un mensaje.</li>
        </ul>
      "),
      easyClose = TRUE,
      footer = modalButton("Cerrar")
    ))
  })
}

# ---- Ejecutar App ----
shinyApp(ui, server)
