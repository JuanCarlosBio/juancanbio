#!/usr/bin/env Rscript

suppressMessages(suppressWarnings({
    library(tidyverse)
    library(gt)
    library(glue)
}))

#----------------------------------------------------------------------#
# Reading the data of the Speciecies of Invertebrates and Plantae
#----------------------------------------------------------------------#

species <- read_csv("data/species/processed/species_data_base.csv")

# Url for finding the species in biota https://www.biodiversidadcanarias.es/biota/

url_biota <- "https://www.biodiversidadcanarias.es/biota/especie/"

#----------------------------------------------------------------------#
# Processing the data 
#----------------------------------------------------------------------#

table_species <- species %>%
    drop_na(scientific_name) %>%
    mutate(
        name = ifelse(is.na(name), "-", as.character(name)),
        division = str_to_title(division),
        isla_muni = case_when(
            isla_muni == "GRAN CANARIA" ~ "GC",
            isla_muni == "TENERIFE" ~ "TF",
            isla_muni == "LA PALMA" ~ "LP",
            isla_muni == "LA GOMERA" ~ "LG",
            isla_muni == "EL HIERRO" ~ "EH",
            isla_muni == "LANZAROTE" ~ "LZ",
            isla_muni == "FUERTEVENTURA" ~ "FE",
            TRUE ~ "-"
        )
    ) %>%
    group_by(scientific_name, name, id_biota, family,
             endemicity, origin) %>%
    summarise(
        isla_muni = str_c(sort(unique(isla_muni)), collapse = ", "),
        .groups = "drop"
    ) %>%
    arrange(scientific_name, family)

gt_species <- table_species %>% 
    as_tibble() %>% 
    mutate(id_biota = glue("[Link Biota {id_biota}]({url_biota}{id_biota})"),
           id_biota = map(id_biota, md),
           scientific_name = map(glue("*{scientific_name}*"), md)) %>%
    gt() %>%
    cols_align(
        align = "center"
    ) %>%
    tab_header(
        title = md("**Tabla con todas las especies**")
    ) %>%
    cols_label(
        scientific_name = md("**ESPECIE**"),
        name = md("**NOMBRE COMÚN**"),
        family = md("**FAMILIA**"),
        id_biota = md("**LINK BIOTA**"),
        endemicity = md("**ENDEMICIDAD**"),
        origin = md("**ORIGEN**"),
        isla_muni = md("**ISLA**"),
    ) %>%
#    opt_stylize(
#        color = "blue"
#    ) %>%
    opt_interactive(
        use_search = TRUE,
        use_filters = TRUE,
        use_resizers = TRUE,
        use_highlight = TRUE,
        use_compact_mode = TRUE,
        use_text_wrapping = FALSE,
        use_page_size_select = TRUE
    ) %>%    
    tab_options(
        table.background.color = "transparent",
        table_body.hlines.style = "none",
        table_body.vlines.style = "none"
    )  %>%
    tab_style(
        style = cell_text(
            weight = "bold",
            color = "black"
        ),
        locations = cells_body()
    ) 
