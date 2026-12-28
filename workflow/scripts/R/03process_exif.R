#!/usr/bin/env Rscript

suppressMessages(suppressWarnings({
    library(dplyr)
    library(readr)
    library(tidyr)
    library(stringr)
    library(lubridate)
}))

## -> Ahora que lo vuelvo a visitar a día de 18/11/2024 digo que este código 
## funciona e maravilla a pesar de ser BASURA xd, tengo pensado como solucionar 
## esta locura pero necesito tiempo para mentalizarme en cambiar este desastre

## -> 24/11/2024, bueno mejorando, pero quedan cosas que limpiar, quiero quitar 
## algún campo más

data_biota <- read_tsv("data/processed/biocan/biota_data_processed.tsv")
data_centinela <- read_tsv("data/processed/biocan/centinela_data_processed.tsv")
data_exos <- read_tsv("data/processed/biocan/exos_data_processed.tsv") |>
    select(-name)

##==============================================================================
## INFORMACIÓN:
## Función para procesar la columna "filename" de los EXIF de las fotogragías 
## de las especies, ya que son etiquetas con información extra, obtenida a 
## partir e BIOCAN, Gobierno de Canairas: https://www.biodiversidadcanarias.es/
## ARGUMENTOS:
##     path: Ruta donde se encuentran las fotografías
##     id_specie_start: comienzo del indetificador de las especies (FV=Plantae,
##                       AI=Metazoa)
## Resultado:
##     Data Frame con los datos de los EXIF procesados.
## EJEMPLO:
##     rp_species(path = "path/to/speices_plantae.tsv", id_specie_start = "^FV")
##==============================================================================
main <- read_and_processed_species_data <- function(path, id_specie_start)
{
    df_species_processed = read_tsv(path) |>
        mutate(
            filename = str_replace(filename, pattern = ".jpg", replacement = "")
        ) |>
        filter(
            str_detect(filename, id_specie_start) & 
            str_count(filename, "-") == 8 
        ) |> 
        separate_wider_delim(
            gpsposition, 
            delim = " ", 
            names = c("latitude", "longitude")
        ) |>
        mutate(
            latitude = as.numeric(latitude), 
            longitude = as.numeric(longitude)
        ) |>
        separate_wider_delim(
            filename, 
            delim = "-",
            names = c(
               "id", 
               "specie", 
               "estadio_biologico", 
               "rastro", 
               "vivo_muerto",
               "sexo",
               "estado",
               "seguridad_identificacion",
               "id_biota"
            )
        ) |>
        mutate(
    	    estadio_biologico = case_when(
                estadio_biologico == "" ~ "Indeterminado",
                estadio_biologico == "adulto" ~ "Adulto",
                estadio_biologico == "juvenil" ~ "Juvenil",
                estadio_biologico == "larva" ~ "Larva",
                estadio_biologico == "pupa" ~ "Pupa",
                estadio_biologico == "huevo" ~ "Huevo",
                estadio_biologico == "nido" ~ "Nido",
                estadio_biologico == "no aplica" | 
                    estadio_biologico == "no_aplica" ~ "No Aplica",
                estadio_biologico == "se" ~ "Semilla",
                estadio_biologico == "plantula" ~ "Plántula",
                estadio_biologico == "bf" ~ "Botón Floral",
                estadio_biologico == "fl" ~ "Flor",
                estadio_biologico == "fr" ~ "Fruto",
                estadio_biologico == "flfr" ~ "Flor y Fruto",
                estadio_biologico == "bffl" ~ "Botón Floral y Flor",
                estadio_biologico == "no" ~ "Sin flor ni fruto",
                estadio_biologico == "cf" ~ "Cuerpo Fructífero",
                estadio_biologico == "esp" ~ "Esporangio",
                TRUE ~ "Indeterminado"
    	    ),
            rastro = case_when(
                rastro == "muda" ~ "Muda",
                rastro == "excr" ~ "Excremento",
                rastro == "pluma" ~ "Pluma",
                rastro == "obs" ~ "Observación",
                rastro == "rastro" ~ "Rastro",
                rastro == "seca" ~ "Planta Seca",
                rastro == "semilla" ~ "Semilla o Fruto",
                rastro == "no aplica" | 
                    rastro == "no_aplica" ~ "No Aplica",
                TRUE ~ "Indeterminado",
                rastro == "" ~ "Indeterminado"
    	    ),
            vivo_muerto = case_when(
                vivo_muerto == "vivo" ~ "Vivo",
                vivo_muerto == "muerto" ~ "Muerto",
                vivo_muerto == "" ~ "Indeterminado",
                TRUE ~ "Indeterminado"
    	    ),
            sexo = case_when(
                sexo == "ma" ~ "Macho",
                sexo == "he" ~ "Hembra",
                sexo == "no aplica" |
                    sexo == "no_aplica" ~ "No Aplica",
                sexo == "andm" ~ "Androginodioico Macho", 
                sexo == "and" ~ "Androginodioico",
                sexo == "dhe" ~ "Dioico Hembra",
                sexo == "dma" ~ "Dioico Macho",
                sexo == "din" ~ "Dioico Indeterminado",
                sexo == "gdind" ~ "Ginodioico Indeterminado",
                sexo == "gmind" ~ "Ginomonoico Indeterminado",
                sexo == "her" ~ "Hermafrodita",
                sexo == "mon" ~ "Monóico",
                sexo == "pol" ~ "Polígamo",
                sexo == "" ~ "Indeterminado",
                TRUE ~ "Indeterminado"
            ),
            estado = case_when(
                estado == "silv" ~ "Silvestre",
                estado == "urb" ~ "Urbano",
                estado == "plant" ~ "Plantado indeterminado",
                estado == "plant_silv" ~ "Pantado Silvestre",
                estado == "plant_urb" ~ "Plantado Urbano",
                estado == "" ~ "Indeterminado",
                TRUE ~ "Indeterminado"
            ),
            seguridad_identificacion = case_when(
                seguridad_identificacion == "se" ~ "Seguridad Nivel 1 - Especie",
                seguridad_identificacion == "sg" ~ "Seguridad Nivel 2 - Género",
                seguridad_identificacion == "cs" ~ "Seguridad Nivel 3 - Probable",
                seguridad_identificacion == "cd" ~ "Seguridad Nivel 4 - Dudoso",
                TRUE ~ "Indeterminado"
            ),
            gpsdatetime = ymd_hms(gpsdatetime),
            gpsdatetime = format(gpsdatetime, "%d/%m/%Y")) |> 
        left_join(data_biota, ., by="id_biota") |> 
        mutate( 
            ## Para el futuro Es Necesario Especies Trasladadas
            category = case_when(
                scientific_name %in% 
                    data_centinela$scientific_name ~ "Especie Protegida",  
                scientific_name %in% 
                    data_exos$scientific_name ~ "Especie Introducida",
                TRUE ~ "Especie Nativa"
            ),
            origin = case_when(
                origin == "ns" ~ "Nativo seguro", 
                origin == "np" ~ "Nativo probable", 
                origin == "isi" ~ "Introducido seguro invasor", 
                origin == "isn" ~ "Introducido seguro no invasor", 
                origin == "ip" ~ "Introducido probable",
                origin == "isp" ~ "Introducido seguro potencialmente invasor",
                origin == "isf" ~ "Introducido seguro falta de datos",
    	    )) |>
        select(-subdivision, division) |>
        left_join(data_exos, ., by="scientific_name") |>
        relocate(id, .before = 1) 

    return(df_species_processed)

}

## Process species plantae and metazoa data and join them into a single file

metazoa <- main(
    path="data/interim/exif/raw_dropbox_links_metazoa_content.tsv", 
    id_specie_start="^ME"
    ) 

plantae <- main(
    path="data/interim/exif/raw_dropbox_links_plantae_content.tsv", 
    id_specie_start="^PA"
    ) 

fungi <- main(
    path="data/interim/exif/raw_dropbox_links_fungi_content.tsv", 
    id_specie_start="^FU"
    )

bryophyta <- main(
    path="data/interim/exif/raw_dropbox_links_bryophyta_content.tsv", 
    id_specie_start="^BR"
    )

rbind(metazoa, plantae, fungi, bryophyta) |>
    readr::write_tsv("data/processed/observations/coord_species.tsv")
