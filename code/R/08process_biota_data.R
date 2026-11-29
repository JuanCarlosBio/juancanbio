#!/usr/bin/env Rscript

df_biota <- readr::read_delim("data/biota/raw/biota_species.csv", delim = ";", 
                              locale=readr::locale(encoding="latin1")) |> 
    dplyr::select(
        "id_biota" = `Código`,
        scientific_name = Especie,
        "name"=`Nombre común/vulgar`,
        "medium"=Medio ,
        "class" = Clase,
        "family" = Familia,
        "origin" = Origen,
        "endemicity" = Endemicidad,
        "domain" = Reino,
        "division" = `División`,
        "subdivision" = `Subdivisión`,
        "phylo" = Filo,
        "order" = Orden ,
        "presence" = Presencia 
    ) |>
    dplyr::mutate(origin = stringr::str_to_lower(origin)) |>
    readr::write_tsv("data/biota/processed/biota_data_processed.tsv")

df_centinela <- readr::read_delim("data/biota/raw/centinela_species.csv", delim = ";", 
                              locale=readr::locale(encoding="latin1")) |> 
    dplyr::select(
        scientific_name = `Nombre especie/subespecie`,
        "name"=`Nombre común`,
        "medium"=Medio ,
        "class" = Clase,
        "family" = Familia,
        "endemicity" = Endemicidad
    ) |>
    readr::write_tsv("data/biota/processed/centinela_data_processed.tsv")

df_centinela <- readr::read_delim("data/biota/raw/exos_species.csv", delim = ";", 
                              locale=readr::locale(encoding="latin1")) |> 
    dplyr::select(
        scientific_name = `Nombre especie/subespecie`,
        "name"=`Nombre común`,
        "status" = Status 
    ) |>
    readr::write_tsv("data/biota/processed/exos_data_processed.tsv")

