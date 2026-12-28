#!/usr/bin/env Rscript

suppressMessages(suppressWarnings({
  library(dplyr)
  library(stringr)
  library(readr)
  library(ggplot2)
  library(tidyr)
  library(ggtext)
  library(sf)
  library(gt)
  library(glue)
  library(cowplot)
}))

##----------------------------------------------------------------------------#

## Loding scripts and fonts 

## loading Biota processed data
biota <- read_tsv("data/processed/biocan/biota_data_processed.tsv")

# Loading DB of my species
species <- read_csv("data/processed/db/species_data_base.csv") |>
  mutate(family = str_to_title(family),
         order = str_to_title(order),
         class = str_to_title(class), 
         phylo = str_to_title(phylo))

enp_map <- read_sf("data/processed/geospatial/eennpp.shp")
map <- read_sf("data/processed/geospatial/municipios.shp") |>
  st_transform(map, crs = 4326) 

# Procesado de datos
enp_map_processed <- enp_map |>
  st_transform(map, crs = 4326) |>
  mutate(categoria = factor(categoria,
                            levels = c("Monumento Natural", 
                                       "Paisaje Protegido",
                                       "Parque Natural", 
                                       "Parque Rural", 
                                       "Reserva Natural Especial",
                                       "Reserva Natural Integral", 
                                       "Sitio de Interés Científico",
                                       "Parque Nacional")))

##----------------------------------------------------------------------------#
## Nº de Especies clasificadas y sin clasificar
##----------------------------------------------------------------------------#

## Buscar: tabla_n_ai y tabla_n_fv sustituir!!! -> problemas ahora mismo bro

tabla_species <- species |>
  select(id, domain, id_biota) |>
  mutate(
    domain = case_when(
      str_detect(id, "^PA") | str_detect(id, "^BR") & is.na(domain) ~ "Plantae",
      str_detect(id, "^ME") & is.na(domain) ~ "Metazoa",
      str_detect(id, "^FU") & is.na(domain) ~ "Fungi",
      !(is.na(domain)) ~ domain
    ),
    clasificados = case_when(
      str_detect(id_biota, pattern = "NO CLASIFICADO") ~ "no clasificada",
      TRUE ~ "clasificada"
    )
  ) |> 
  group_by(domain, clasificados) |>
  count()

##----------------------------------------------------------------------------#
## Primer gráfico nº 1 mapa de portada
##----------------------------------------------------------------------------#

coord_species <- species %>%
  drop_na(domain) |>
  select(domain, latitude, longitude)

species_plot <- coord_species |>
  ggplot() +
  geom_sf(data = map, fill = "#edd393") +
  geom_sf(data = enp_map_processed, aes(fill = categoria),
          alpha = .3, show.legend = FALSE) +
  geom_point(data = coord_species, 
             aes(longitude, latitude, color = domain),
             size = .5, show.legend = FALSE) +
  coord_sf() +
  scale_color_manual(
    breaks = c("Metazoa", "Plantae", "Fungi"),
    values = c("red", "forestgreen", "purple")) +  
  scale_fill_manual(
    breaks = c("Monumento Natural", 
               "Paisaje Protegido",
               "Parque Natural", 
               "Parque Rural", 
               "Reserva Natural Especial",
               "Reserva Natural Integral", 
               "Sitio de Interés Científico",
               "Parque Nacional"),
    values = c("#004078", "#80a0bd", 
               "#f78000", "#e60000", 
               "#00913f", "#034a31", 
               "#BADBCA", "yellow")) +
  labs(
    title = "ESPECIES IDENTIFICADAS! (<span style = 'color: #870909'>ANIMALES</span>, <span style = 'color: forestgreen'>PLANTAS</span> Y <span style = 'color: purple'>HONGOS</span>)"
  ) +
  theme_test() +
  theme(
    plot.title = element_markdown(size = 4, face = "bold", hjust = .5),
    plot.background = element_blank(),
    panel.background = element_rect(color= "#cfe8fc", fill = "#cfe8fc"),
    axis.text = element_blank(),
    axis.ticks = element_blank()
  ) +
  #guides(color = FALSE) +
  labs(
    x = NULL, y = NULL,
    fill = NULL, color = NULL
  );species_plot

ggsave(plot= species_plot, 
       "results/figures/GC_mapa.png",
       width = 2, height = 2)  

##----------------------------------------------------------------------------#
## Númerod de especies encontradas según su Reino
##----------------------------------------------------------------------------#

species_domain <- species |>
  drop_na(domain) |>
  group_by(domain, id_biota) |>
  count() |>
  ungroup() |>
  group_by(domain) |>
  count() |>
  mutate(domain = factor(domain, levels = c("Metazoa", "Plantae", "Fungi"))) 

y_domain_axis <- max(species_domain$n) + (max(species_domain$n) * 0.2)

species_domain_plot <- species_domain |>
  ggplot(aes(domain, n, fill = domain)) +
  geom_col(color = "black", linewidth = 2,width = .3, show.legend = FALSE) +
  geom_text(aes(domain, n, label = n),
            position = "identity",
            color = "black", 
            fontface = "bold",
            size=7, 
            show.legend = FALSE,
            vjust = -.5) +
  scale_fill_manual(values = c("#870909", "forestgreen", "#8b1367")) +
  scale_y_continuous(expand = expansion(0),
                     limits = c(0, y_domain_axis)) +
  scale_x_discrete(breaks = c("Metazoa", 
                              "Plantae",
                              "Fungi"),
                   labels = c("<span style = 'color: #870909'>Metazoa</span>", 
                              "<span style = 'color: forestgreen'>Plantae</span>",
                              "<span style = 'color: #8b1367'>Fungi</span>")) +
   labs(
     title = "Especies de <span style = 'color: #870909'>*ANIMALES*</span>, <span style = 'color: forestgreen'>*PLANTAS*</span> y <span style = 'color: #8b1367'>*HONGOS*</span>",
     y = "Nº de especies",
     x = "Reino"
  ) + 
  theme_classic() +
  theme(
    plot.background = element_rect(fill = "transparent", color = "transparent"),
    panel.background = element_rect(fill = "transparent", color = "transparent"),
    plot.title = element_markdown(face = "bold", size = 18, hjust = .5,
                                  margin = margin(b = .75, unit = "cm")),
    axis.title = element_text(face = "bold", size = 18),
    axis.title.x = element_text(margin = margin(t = .5, unit = "cm")), 
    axis.title.y = element_text(margin = margin(r = .5, unit = "cm")),     
    axis.text = element_text(face = "bold", size = 14),
    axis.text.x = element_markdown(),
    axis.line = element_line(linewidth = 1.5), 
    axis.ticks = element_blank(),
  );species_domain_plot  

ggsave(plot = species_domain_plot, 
       "results/figures/n_plantae_metazoa.png",
       width = 8, height = 5)  

## Comparción entre las especies que he clasificado, con el total de especies
## del Banco de Biodiversidad de Canarias

n_biota_dominio <- biota %>%
  filter(medium == "Terrestre") %>%
  select(domain) %>%
  count(domain) %>%
  rename(n_biota = n)

n_biodiversidadgjc_dominio <- species %>% 
  filter(medium == "Terrestre") %>%
  group_by(scientific_name, domain) %>%
  count() %>%
  ungroup() %>%
  count(domain) %>%
  rename(n_biodiversidadgjc = n)

n_domain_joined <- inner_join(n_biota_dominio, 
                              n_biodiversidadgjc_dominio, 
                              by = "domain") %>%
  pivot_longer(-domain, 
               names_to = "datos",
               values_to = "num") %>%
  group_by(domain) %>%
  mutate(
    datos = case_when(
      datos == "n_biota" ~ "Biota",
      datos == "n_biodiversidadgjc" ~ "Mis datos"
    ),
    per = case_when(
      datos == "Biota" ~ 100,
      datos == "Mis datos" ~ num/sum(num)*100),
    label = glue("{round(per,2)}% ({round(num,2)})")
  ) 
  

plot_domain_biota_biodiversidadgjc <- n_domain_joined %>%
  mutate(
    datos = factor(
      datos,
      levels = c("Mis datos", "Biota")
    ),
    domain = factor(
      domain,
      levels = c("Metazoa", "Plantae", "Fungi")
    )
  ) %>%
  ggplot(aes(domain, per, fill = datos)) +
  geom_col(position = position_dodge(.8), 
           color = "black", 
           size = 2, 
           width = .5) + 
geom_text(aes(domain, per, label = label),
             color = "black", 
             fontface = "bold",
             size=5, 
             show.legend = FALSE,
             vjust = -.5,
          position = position_dodge(.8)) + 
  scale_y_continuous(
    expand = expansion(0),
    limits = c(0, 120),
    breaks = seq(0, 100, 25)
  ) +
  labs(
    title = "Comparación de mis datos con el total de BIOCAN",
    subtitle = "Por el momento solo comparo especies <span style='color: brown'>TERRESTRES</span>",
    fill = NULL,
    x = "Dominio",
    y = "Porcentaje"
  ) +
  scale_fill_manual(values = c("green2", "red")) +
  scale_x_discrete(breaks = c(
    "Metazoa",
    "Plantae",
    "Fungi"
    ),
    labels = c(
      "<span style = 'color: #870909'>Metazoa</span>", 
      "<span style = 'color: forestgreen'>Plantae</span>",
      "<span style = 'color: #8b1367'>Fungi</span>")
    ) + 
  theme_classic() +
  theme(
    plot.background = element_rect(fill = "transparent", color = "transparent"),
    panel.background = element_rect(fill = "transparent", color = "transparent"),
    plot.title = element_markdown(face = "bold", size = 18, hjust = .5, 
                                  margin = margin(b = .5, unit = "cm")),
    plot.subtitle = element_markdown(face = "bold", size = 13, hjust = .5, 
                                     margin = margin(b = .75, unit = "cm")), 
    axis.title = element_text(face = "bold", size = 18),
    axis.title.x = element_text(margin = margin(t = .5, unit = "cm")), 
    axis.title.y = element_text(margin = margin(r = .5, unit = "cm")),     
    axis.text = element_text(face = "bold", size = 14),
    axis.text.x = element_markdown(),
    axis.line = element_line(linewidth = 1.5), 
    axis.ticks = element_blank(),
    legend.position = "top",
    legend.background = element_rect(fill = "transparent", 
                                     color = "transparent")
  ) 
  
ggsave(plot= plot_domain_biota_biodiversidadgjc, 
       "results/figures/domain_biota_biodiversidadgjc.png",
       width = 8, height = 5)  

##----------------------------------------------------------------------------#
## Estadísticas de las Especies Nativas, Protegidas e Introducidas/traslocadas
##----------------------------------------------------------------------------#

# Procesado de datos
category_metazoa <- species |>
  filter(domain == "Metazoa") |>
  group_by(id_biota, category) |>
  count() |>
  ungroup() |>
  group_by(category) |>
  count() |>
  mutate(category = factor(category,
                           levels = c("Especie Nativa", 
                                      "Especie Protegida", 
                                      "Especie Introducida"),
                           labels = c("Nativas", "Protegidas", "Introducidas")))

category_plantae <- species |>
  filter(domain == "Plantae") |>  
  group_by(id_biota, category) |>
  count() |>
  ungroup() |>
  group_by(category) |>
  count() |>
  mutate(category = factor(category,
                           levels = c("Especie Nativa", 
                                      "Especie Protegida", 
                                      "Especie Introducida"),
                           labels = c("Nativas", "Protegidas", "Introducidas")))

category_fungi <- species |>
  filter(domain == "Fungi") |>   
  group_by(id_biota, category) |>
  count() |>
  ungroup() |>
  group_by(category) |>
  count() |>
  mutate(category = factor(category,
                           levels = c("Especie Nativa", 
                                      "Especie Protegida", 
                                      "Especie Introducida"),
                           labels = c("Nativas", "Protegidas", "Introducidas")))

# Gráfico de los invertebrados
y_category_animal_axis <- max(category_metazoa$n) + (max(category_metazoa$n) * 0.2)

category_metazoa_plot <- category_metazoa  |>
  ggplot(aes(category, n, fill = category)) +
  geom_col(color = "black", size = 2,width = .3, show.legend = FALSE) +
  geom_text(aes(category, n, label = n),
             color = "black", 
             fontface = "bold",
             size=7, 
             show.legend = FALSE,
             vjust = -.5) +
  scale_fill_manual(values = c("#59ff00", "#2600ff", "#ff0000")) +
  scale_y_continuous(expand = expansion(0),
                     limits = c(0, y_category_animal_axis)) +
   labs(
     title = "<span style = 'color: #870909'>*ANIMALES*</span>", 
     y = "Nº de especies",
     x = "Categoría"
  ) + 
  theme_classic() +
  theme(
    plot.background = element_rect(fill = "transparent", color = "transparent"),
    panel.background = element_rect(fill = "transparent", color = "transparent"),
    plot.title = element_markdown(face = "bold", size = 18, hjust = .5, 
                                  margin = margin(b = .5, unit = "cm")),
    plot.subtitle = element_markdown(face = "bold", size = 16, hjust = .5, 
                                     margin = margin(b = .75, unit = "cm")), 
    axis.title = element_text(face = "bold", size = 18),
    axis.title.x = element_text(margin = margin(t = .5, unit = "cm")), 
    axis.title.y = element_text(margin = margin(r = .5, unit = "cm")),     
    axis.text = element_text(face = "bold", size = 14),
    axis.text.x = element_markdown(),
    axis.line = element_line(linewidth = 1.5), 
    axis.ticks = element_blank(),
  );category_metazoa_plot 

# Gráfico para plantas
y_category_planta_axis <- max(category_plantae$n) + (max(category_plantae$n) * 0.2)

category_plantae_plot <- category_plantae  |>
  ggplot(aes(category, n, fill = category)) +
  geom_col(color = "black", size = 2,width = .3, show.legend = FALSE) +
  geom_text(aes(category, n, label = n),
            color = "black", 
            fontface = "bold",
            size=7, 
            show.legend = FALSE,
            vjust = -.5) +
  scale_fill_manual(values = c("#59ff00", "#2600ff", "#ff0000", "#ffae00")) +
  scale_y_continuous(expand = expansion(0),
                     limits = c(0, y_category_planta_axis)) +
   labs(
     title = "<span style = 'color: forestgreen'>*PLANTAS*</span>", 
     y = "Nº de especies",
     x = "Categoría"
  ) + 
  theme_classic() +
  theme(
    plot.background = element_rect(fill = "transparent", color = "transparent"),
    panel.background = element_rect(fill = "transparent", color = "transparent"),
    plot.title = element_markdown(face = "bold", size = 18, hjust = .5, 
                                  margin = margin(b = .5, unit = "cm")),
    plot.subtitle = element_markdown(face = "bold", size = 14, hjust = .5, 
                                     margin = margin(b = .75, unit = "cm")),
    axis.title = element_text(face = "bold", size = 18),
    axis.title.x = element_text(margin = margin(t = .5, unit = "cm")), 
    axis.title.y = element_text(margin = margin(r = .5, unit = "cm")),     
    axis.text = element_text(face = "bold", size = 14),
    axis.text.x = element_markdown(),
    axis.line = element_line(linewidth = 1.5), 
    axis.ticks = element_blank(),
  );category_plantae_plot 

y_category_hongos_axis <- max(category_fungi$n) + (max(category_fungi$n) * 0.2)

category_fungi_plot <- category_fungi  |>
  ggplot(aes(category, n, fill = category)) +
  geom_col(color = "black", size = 2,width = .3, show.legend = FALSE) +
  geom_text(aes(category, n, label = n),
            color = "black", 
            fontface = "bold",
            size=7, 
            show.legend = FALSE,
            vjust = -.5) +
  scale_fill_manual(values = c("#59ff00", "#2600ff", "#ff0000", "#ffae00")) +
  scale_y_continuous(expand = expansion(0),
                     limits = c(0, y_category_hongos_axis)) +
   labs(
     title = "<span style = 'color: #8b1367'>*HONGOS*</span>", 
     y = "Nº de especies",
     x = "Categoría"
  ) + 
  theme_classic() +
  theme(
    plot.background = element_rect(fill = "transparent", color = "transparent"),
    panel.background = element_rect(fill = "transparent", color = "transparent"),
    plot.title = element_markdown(face = "bold", size = 18, hjust = .5, 
                                  margin = margin(b = .5, unit = "cm")),
    plot.subtitle = element_markdown(face = "bold", size = 14, hjust = .5, 
                                     margin = margin(b = .75, unit = "cm")),
    axis.title = element_text(face = "bold", size = 18),
    axis.title.x = element_text(margin = margin(t = .5, unit = "cm")), 
    axis.title.y = element_text(margin = margin(r = .5, unit = "cm")),     
    axis.text = element_text(face = "bold", size = 14),
    axis.text.x = element_markdown(),
    axis.line = element_line(linewidth = 1.5), 
    axis.ticks = element_blank(),
  );category_fungi_plot 

plot_category_joined <- plot_grid(category_metazoa_plot, category_plantae_plot, category_fungi_plot)

ggsave(plot= plot_category_joined, 
       "results/figures/plot_category_joined.png",
       width = 16, height = 9)  
