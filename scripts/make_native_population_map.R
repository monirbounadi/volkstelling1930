#!/usr/bin/env Rscript

# Maps of Native population density in 1930, for wide screens and for phones.
# Run from the repository root:  Rscript scripts/make_native_population_map.R
# Required packages: sf, dplyr, ggplot2, patchwork, ragg, systemfonts.

suppressPackageStartupMessages({
  library(sf); library(dplyr); library(ggplot2); library(patchwork)
})
sf_use_s2(FALSE)
utf8 <- function(x) { Encoding(x) <- "UTF-8"; x }

# ---- Data -------------------------------------------------------------------

key <- c("AREA_2", "CODE_2")
census <- read.csv("data/administrative_units.csv", encoding = "UTF-8") |>
  select(all_of(key), adm0, adm2, nativetotal, area_km2)
stopifnot(nrow(census) == 691, !anyDuplicated(census[key]), !anyNA(census$area_km2))

# Equal-area projection that also keeps shapes close to true near the equator.
crs <- "+proj=cea +lat_ts=0 +lon_0=118 +datum=WGS84 +units=m"
parts <- st_read("data/spatial/map1930.shp", quiet = TRUE)[key] |>
  st_transform(crs) |> st_make_valid() |>
  left_join(census, by = key)
stopifnot(!anyNA(parts$nativetotal))
neighbours <- st_read("data/spatial/neighbours.geojson", quiet = TRUE) |> st_transform(crs)

breaks <- c(0, 5, 25, 100, 250, 500, Inf)
labels <- utf8(c("Under 5", "5–25", "25–100", "100–250", "250–500", "Over 500"))
fills  <- setNames(c("#f8ecce", "#badba8", "#64bcad", "#288ba8", "#1e5389", "#152347"), labels)
edges  <- setNames(c("#cdb67c", "#86b573", "#3f9c8d", "#1b718b", "#163f6b", "#0c1530"), labels)

units <- parts |>
  group_by(AREA_2, CODE_2, adm0, adm2, nativetotal, area_km2) |>
  summarise(.groups = "drop") |> st_make_valid() |>
  mutate(band = cut(nativetotal / area_km2, breaks, labels = labels, right = FALSE))
print(table(units$band))
java <- units$adm0 == "JAVA EN MADOERA"
regencies <- units[java, ] |> group_by(AREA_2, adm2) |> summarise(.groups = "drop")

# Units outside Java whose largest piece of land would be a speck: shown as a dot in the class colour.
largest <- vapply(st_geometry(units), function(g) max(as.numeric(st_area(st_cast(st_sfc(g), "POLYGON")))), 0) / 1e6
biggest_piece <- function(g) { p <- st_cast(st_sfc(g, crs = crs), "POLYGON"); st_point_on_surface(p[which.max(st_area(p))])[[1]] }
speck <- which(!java & largest < 330)
dots <- st_drop_geometry(units[speck, c(key, "band")])
xy <- t(vapply(st_geometry(units)[speck], biggest_piece, numeric(2))); dots$x <- xy[, 1]; dots$y <- xy[, 2]
cat("Units shown as dots:", nrow(dots), "\n")

# ---- Drawing helpers --------------------------------------------------------

ink <- "#1f2a2e"; mute <- "#56646a"; label_ink <- "#3c494e"; land <- "#e7e7e7"
font <- if ("Avenir Next" %in% systemfonts::system_fonts()$family) "Avenir Next" else "sans"
project <- function(x, y) st_coordinates(st_transform(st_sfc(Map(function(a, b) st_point(c(a, b)), x, y), crs = 4326), crs))
frame <- function(x0, y0, x1, y1) { p <- project(c(x0, x1), c(y0, y1)); c(p[1, 1], p[1, 2], p[2, 1], p[2, 2]) }
crop <- function(b) coord_sf(xlim = b[c(1, 3)], ylim = b[c(2, 4)], expand = FALSE, datum = NA, default = TRUE)
fill_scale <- scale_fill_manual(values = fills, drop = FALSE)
edge_scale <- scale_colour_manual(values = edges, drop = FALSE)
bare <- theme_void(base_family = font) + theme(legend.position = "none", plot.margin = margin(0, 0, 0, 0))

# Coasts and small islands get a thin rim in a darker shade of their own class; borders between units are white.
archipelago <- function(b, rim, border, dot) {
  ggplot() +
    geom_sf(data = neighbours, fill = land, colour = NA) +
    geom_sf(data = units, aes(fill = band, colour = band), linewidth = rim) +
    geom_sf(data = units[!java, ], aes(fill = band), colour = "white", linewidth = border) +
    geom_sf(data = units[java, ], aes(fill = band), colour = NA) +
    geom_point(data = dots, aes(x, y, fill = band), shape = 21, size = dot, stroke = .35, colour = ink) +
    fill_scale + edge_scale + crop(b) + bare
}
java_panel <- function(b, district, regency) {
  ggplot() +
    geom_sf(data = units[java, ], aes(fill = band, colour = band), linewidth = .3) +
    geom_sf(data = units[java, ], aes(fill = band), colour = alpha("white", .75), linewidth = district) +
    geom_sf(data = regencies, fill = NA, colour = "white", linewidth = regency) +
    fill_scale + edge_scale + crop(b) + bare
}
# The projection is true to scale along the equator; lengths are adjusted for the latitude of the bar.
scale_bar <- function(b, x, y, km, size, h = .013, gap = .022) {
  p <- project(x, y); len <- km * 1000 / cos(y * pi / 180); x0 <- p[1]; y0 <- p[2]; h <- (b[4] - b[2]) * h; up <- y0 + h * 3.1
  list(annotate("rect", xmin = x0, xmax = x0 + len / 2, ymin = y0, ymax = y0 + h, fill = ink, colour = ink, linewidth = .3),
       annotate("rect", xmin = x0 + len / 2, xmax = x0 + len, ymin = y0, ymax = y0 + h, fill = "white", colour = ink, linewidth = .3),
       annotate("text", x = x0 + c(0, .5, 1) * len, y = up, label = c(0, km / 2, km), hjust = c(0, .5, .5), family = font, size = size, colour = ink),
       annotate("text", x = x0 + len + (b[3] - b[1]) * gap, y = up, label = "km", hjust = 0, family = font, size = size, colour = ink))
}
names_on_map <- function(d, size) { p <- project(d$x, d$y); annotate("text", x = p[, 1], y = p[, 2], label = d$t, family = font, fontface = "bold", size = size, colour = label_ink, lineheight = .9) }
cities <- function(d, size, gap) {
  a <- project(d$x, d$y); b <- project(d$lx, d$ly); d$x <- a[, 1]; d$y <- a[, 2]; d$lx <- b[, 1]; d$ly <- b[, 2]; line <- d[d$line == 1, ]
  side <- line$h == 0                                          # label to the right of its line, not above or below it
  line$xend <- line$lx - ifelse(side, gap * .6, 0); line$yend <- line$ly + ifelse(side, 0, ifelse(line$ly > line$y, -gap, gap))
  list(geom_segment(data = line, aes(x = x, y = y, xend = xend, yend = yend), colour = "white", linewidth = 1.1),
       geom_segment(data = line, aes(x = x, y = y, xend = xend, yend = yend), colour = ink, linewidth = .35),
       geom_point(data = d, aes(x, y), shape = 21, size = 2, stroke = .6, fill = "white", colour = ink),
       geom_text(data = d, aes(lx, ly, label = t, hjust = h), family = font, fontface = "bold", size = size, colour = ink))
}
legend_bar <- function(title_size, label_size, title_y, label_y) {
  k <- length(labels); d <- data.frame(i = seq_len(k), band = factor(labels, labels))
  ggplot(d) + geom_rect(aes(xmin = i - .985, xmax = i - .015, ymin = 0, ymax = 1, fill = band)) + fill_scale +
    geom_text(aes(i - .5, label_y, label = band), family = font, size = label_size, colour = ink) +
    annotate("text", x = .015, y = title_y, label = "Native inhabitants per km²", hjust = 0, family = font, fontface = "bold", size = title_size, colour = ink) +
    coord_cartesian(xlim = c(0, k), ylim = c(-1.1, 2.2), expand = FALSE, clip = "off") + bare
}
dot_key <- function(b, x, y, size, dot) { p <- project(x, y); list(
  annotate("point", x = p[1], y = p[2], shape = 21, size = dot, stroke = .35, fill = "white", colour = ink),
  annotate("text", x = p[1] + (b[3] - b[1]) * .011 * size / 3, y = p[2], label = "Unit too small to see, enlarged", hjust = 0, family = font, size = size, colour = ink)) }
words <- function(label, size, colour = ink, face = "plain") ggplot() + annotate("text", x = 0, y = .5, label = label, hjust = 0, family = font, fontface = face, size = size, colour = colour) +
  coord_cartesian(xlim = c(0, 1), ylim = c(0, 1), expand = FALSE, clip = "off") + bare
rule <- ggplot() + annotate("segment", x = 0, xend = 1, y = .5, yend = .5, colour = "#c9ced0", linewidth = .35) + coord_cartesian(xlim = c(0, 1), ylim = c(0, 1), expand = FALSE) + bare
height <- function(b, width) width * (b[4] - b[2]) / (b[3] - b[1])
page <- function(file, width, high, pixels, items) {          # items: list(plot, left, bottom, right, top) in inches
  high <- ceiling(high * pixels / width) / (pixels / width)
  full <- ggplot() + theme_void() + theme(plot.background = element_rect(fill = "white", colour = "white", linewidth = 2))
  for (i in items) full <- full + inset_element(i[[1]], i[[2]] / width, i[[3]] / high, i[[4]] / width, i[[5]] / high, align_to = "full", clip = FALSE)
  full <- full & theme(plot.margin = margin(0, 0, 0, 0))
  ggsave(file, full, width = width, height = high, dpi = pixels / width, bg = "white", device = ragg::agg_png); cat(file, "\n")
}
table_of <- function(text) read.table(text = text, header = TRUE)
title <- "Native population density, 1930"; subtitle <- "Netherlands Indies, 691 districts and subdivisions"
dir.create("assets", showWarnings = FALSE)

# ---- Wide version -----------------------------------------------------------

A <- frame(94.3, -11.75, 143.0, 6.3); J <- frame(104.95, -8.95, 114.95, -5.62)
islands <- table_of("x y t
98.1 -3.35 SUMATRA
113.9 -0.75 BORNEO
109.95 -5.15 JAVA
121.9 2.35 CELEBES
132.9 1.75 MOLUCCAS
138.75 -3.85 'NEW GUINEA'
116.0 -10.55 'LESSER SUNDA ISLANDS'")
places <- table_of("t x y lx ly h line
Batavia 106.83 -6.14 106.83 -5.80 0.5 1
Bandoeng 107.61 -6.92 107.45 -8.22 0.5 1
Semarang 110.42 -6.98 110.02 -6.50 0.5 1
Jogjakarta 110.37 -7.80 109.85 -8.48 0.5 1
Soerakarta 110.82 -7.57 111.35 -8.66 0.5 1
Soerabaja 112.74 -7.25 113.1 -7.47 0 1")
main <- archipelago(A, rim = .28, border = .09, dot = 2) +
  annotate("rect", xmin = J[1], ymin = J[2], xmax = J[3], ymax = J[4], fill = NA, colour = ink, linewidth = .4) +
  names_on_map(islands, 3.15) + scale_bar(A, 94.33, -10.9, 500, 3.3) + dot_key(A, 130.3, -10.75, 3.3, 2)
enlarged <- java_panel(J, .14, .42) + cities(places, 3.5, (J[3] - J[1]) * .006) + scale_bar(J, 104.965, -8.78, 100, 3.3)
w <- 10; m <- .25; inner <- w - 2 * m; a <- height(A, inner); j <- height(J, inner); top <- .98; H <- top + a + .34 + j + .12
page("assets/native-population-density-1930.png", w, H, 5400, list(
  list(main, m, H - top - a, w - m, H - top), list(enlarged, m, .12, w - m, .12 + j),
  list(words(title, 6.6, face = "bold"), m, H - .55, 5, H - .16), list(words(subtitle, 4.1, mute), m, H - .86, 5, H - .56),
  list(legend_bar(3.9, 3.55, 1.75, -.62), 5.05, H - .96, w - m, H - .14),
  list(words("Java and Madura", 5, face = "bold"), m, .12 + j + .02, 5, .12 + j + .3), list(rule, m, .12 + j + .33, w - m, .12 + j + .37)))

# ---- Phone version ----------------------------------------------------------

P <- list(frame(94.7, -9.6, 118.9, 6.0), frame(117.3, -11.35, 141.5, 4.6), frame(104.95, -8.45, 110.25, -5.75), frame(109.75, -8.9, 115.05, -5.68))
west <- archipelago(P[[1]], .28, .09, 1.9) + names_on_map(table_of("x y t
98.2 -3.2 SUMATRA
113.7 -0.6 BORNEO
110.3 -5.3 JAVA
116.6 -9.35 LOMBOK"), 3.1) + scale_bar(P[[1]], 94.75, -8.9, 500, 3.2, gap = .038)
east <- archipelago(P[[2]], .28, .09, 1.9) + names_on_map(table_of("x y t
121.9 2.2 CELEBES
131.6 1.7 MOLUCCAS
137.6 -5.9 'NEW\nGUINEA'
123.1 -11.0 TIMOR"), 3.1) + scale_bar(P[[2]], 133.4, -10.75, 500, 3.2, gap = .038)
java_west <- java_panel(P[[3]], .14, .42) + cities(table_of("t x y lx ly h line
Batavia 106.83 -6.14 106.83 -5.83 0.5 1
Bandoeng 107.61 -6.92 107.3 -8.0 0.5 1"), 3.4, (P[[3]][3] - P[[3]][1]) * .012) + scale_bar(P[[3]], 104.965, -8.32, 100, 3.2, gap = .038)
java_east <- java_panel(P[[4]], .14, .42) + cities(table_of("t x y lx ly h line
Semarang 110.42 -6.98 110.21 -6.5 0.5 1
Jogjakarta 110.37 -7.80 110.28 -8.42 0.5 1
Soerakarta 110.82 -7.57 111.35 -8.66 0.5 1
Soerabaja 112.74 -7.25 113.08 -7.45 0 1"), 3.4, (P[[4]][3] - P[[4]][1]) * .012) + scale_bar(P[[4]], 112.45, -8.78, 100, 3.2, gap = .038)
w <- 4.2; m <- .13; inner <- w - 2 * m; h <- vapply(P, height, 0, width = inner); head <- 1.36; gap <- .42; H <- head + sum(h) + 4 * gap + .3
items <- list(list(words(title, 5.5, face = "bold"), m, H - .42, w, H - .1), list(words(subtitle, 3.45, mute), m, H - .66, w, H - .44),
  list(legend_bar(3.5, 3.2, 1.75, -.62), m, H - 1.42, w - m, H - .74))
heads <- c("Sumatra, Borneo and Java", "Celebes, the Moluccas and New Guinea", "West and Central Java", "East Java and Madura"); y <- H - head
for (i in 1:4) {
  items <- c(items, list(list(rule, m, y - .1, w - m, y - .06), list(words(heads[i], 4, face = "bold"), m, y - gap, w - m, y - .12), list(list(west, east, java_west, java_east)[[i]], m, y - gap - h[i], w - m, y - gap)))
  y <- y - gap - h[i]
}
items <- c(items, list(list(ggplot() + annotate("point", x = .02, y = .5, shape = 21, size = 1.9, stroke = .35, fill = "white", colour = ink) +
  annotate("text", x = .05, y = .5, label = "Unit too small to see, enlarged", hjust = 0, family = font, size = 3.2, colour = ink) + coord_cartesian(xlim = c(0, 1), ylim = c(0, 1), expand = FALSE, clip = "off") + bare, m, .06, w - m, .26)))
page("assets/native-population-density-1930-phone.png", w, H, 2100, items)
