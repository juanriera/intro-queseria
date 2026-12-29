# Genera imagenes/000/fig-razas.png
# Ejecutar desde la raíz del proyecto: source("scripts/fig-razas.R", encoding = "UTF-8")

library(tidyverse)
library(grid)
library(png)

dir_img <- "imagenes/000"

# lado: posición de la etiqueta respecto a la imagen
razas <- tribble(
  ~raza, ~produccion, ~mg, ~mp, ~imagen, ~lado,
  "Normanda", 6500, 4.35, 3.50, "normanda.png", "derecha",
  "Jersey", 5250, 5.50, 4.00, "jersey.png", "derecha",
  "Parda alpina (Suiza)", 7000, 4.10, 3.45, "parda-alpina.png", "derecha",
  "Parda alpina\n(Asturias)", 1800, 3.70, 3.50, "parda-alpina.png", "arriba",
  "Frisona", 10000, 3.80, 3.20, "frisona.png", "arriba",
  "Abondance", 5500, 4.00, 3.45, "abondance.png", "izquierda",
  "Tarine", 6000, 4.10, 3.45, "tarine.png", "izquierda",
  "Montbéliarde", 8000, 4.00, 3.45, "montbeliarde.png", "abajo",
  "Asturiana\nde la montaña", 1350, 4.10, 3.90, "asturiana-montana.png", "abajo"
) |>
  mutate(
    mgmp = mg / mp,
    msu = mg + mp,
    diametro = 1.35 * sqrt(msu / max(msu)),   # en cm; superficie proporcional a la MSU
        # la casina y la parda (Asturias) comparten una posición intermedia, ligeramente solapadas
    x_img = case_when(str_detect(raza, "Asturias") ~ 1915,
                      str_detect(raza, "montaña") ~ 1235,
                      .default = produccion),
    y_img = if_else(str_detect(raza, "Asturias|montaña"), 1.054, mgmp),
    etiqueta = paste0(raza, "\nMSU ", format(msu, nsmall = 2, decimal.mark = ",", trim = TRUE), " %")
  )

# Imagen circular centrada en las coordenadas de la raza, con su etiqueta
medallon_raza <- function(x_img, y_img, imagen, diametro, etiqueta, lado, ...) {
  r <- diametro / 2
  d <- r + 0.12
  dx <- switch(lado, derecha = d, izquierda = -d, 0)
  dy <- switch(lado, arriba = d, abajo = -d, 0)
  annotation_custom(
    grobTree(
      rasterGrob(readPNG(file.path(dir_img, imagen)),
                 width = unit(diametro, "cm"), height = unit(diametro, "cm")),
      circleGrob(r = unit(r, "cm"), gp = gpar(fill = NA, col = "#5B4636", lwd = 2)),
      textGrob(etiqueta,
               x = unit(0.5, "npc") + unit(dx, "cm"), y = unit(0.5, "npc") + unit(dy, "cm"),
               hjust = switch(lado, derecha = 0, izquierda = 1, 0.5),
               vjust = switch(lado, arriba = 0, abajo = 1, 0.5),
               gp = gpar(fontsize = 9, lineheight = 0.95, col = "grey15"))
    ),
    xmin = x_img, xmax = x_img, ymin = y_img, ymax = y_img
  )
}

g <- ggplot(razas, aes(produccion, mgmp)) +
  pmap(razas, medallon_raza) +
  scale_x_continuous(limits = c(700, 10600), breaks = seq(2000, 10000, 2000),
                     labels = scales::label_number(big.mark = ".", decimal.mark = ",")) +
  scale_y_continuous(limits = c(1.00, 1.40), breaks = seq(1.00, 1.40, 0.05),
                     labels = scales::label_number(accuracy = 0.01, decimal.mark = ",")) +
  labs(x = "Producción anual (litros)", y = "Relación grasa/proteína") +
  theme_bw()

ggsave(file.path(dir_img, "fig-razas.png"), g,
       width = 7, height = 6.2, units = "in", dpi = 300, bg = "white")
