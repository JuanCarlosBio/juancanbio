#!/usr/bin/env Rscript

## CARGAR Y PROCESAR DATOS
##==============================================

## Se usarán los datos del procesados en 07process_map_layers.R 
source("../workflow/scripts/R/09process_map_layers.R")

## URL donde pongo fotos para las etiquetas de las especies
url_photos_species <- "https://raw.githubusercontent.com/biologyphotos/flora_gc/refs/heads/main/"

## Cargamos las especies
species <- f_species("species_data_base.csv") |>
  filter(category != "Especie Protegida" &
         id_biota != "NO CLASIFICADO") |>
  drop_na(scientific_name, id_biota) |> ## Hay un problema y es que hay valores NA que no se de donde vienen, hay que  buscarlos
  mutate(species_photos = glue("{url_photos_species}{id_biota}.jpg"))

## Creamos un recuento de especies en los ENP y lo añadiremos a la etiqueta
system("python3 ../workflow/scripts/python/05_count_pne_species.py")
species_pne <- read_csv("../data/interim/pne_species_count.csv")
protected_species_pne <- read_csv("../data/processed/geospatial/temp_protected_species.csv")
all_species_pne <- rbind(species_pne, protected_species_pne)

## Capa de las especies protegidas formada por las especies y número de estas
enp_map <- enp_map |> 
  left_join(all_species_pne, by = "codigo") |>
  mutate(category = str_replace_all(tolower(category), pattern = " ", replacement = "_")) |> 
  distinct() |>
  pivot_wider(
    names_from = "category", 
    values_from = n,
    values_fn = sum
  ) |> 
  select(-"NA") |>   
  mutate(across(where(is.numeric), ~replace_na(., 0)),
         total_species = especie_nativa + especie_protegida + especie_introducida)


## Establecemos colores para las especies:
## * Especie Introducida = rojo
## * Especie Nativa = verde
## * Especie traslocada = naranja
pal_species <- colorFactor(
  palette = c("#8b1367", "#870909", "#067d10"),
  domain = species$domain
)

## La capa de especies protegidas se colorearás según el siguente intervalo:
bins <- c(1, 4, 7, 10, Inf)
pal_protected_especies <- colorBin("YlOrRd", domain = protected_species$n, bins = bins)

## Para poder filtrar las especies, tenemos que crear un objeto SharedData,
## Al que llamaremos "sd"
sd <- SharedData$new(data = species)

## FIN DE CARGAR Y PROCESAR DATOS
##==============================================

## MAPA INTERACTIVO DE LEAFLET
##==============================================
map <- leaflet() |>
  setView(-15.6, 28.5, zoom = 8) |>
#  addTiles() |>
  addProviderTiles(
    providers$Esri.WorldImagery,
    options = providerTileOptions(minZoom = 8) 
  ) |>
#  addProviderTiles(
#    providers$CartoDB.VoyagerOnlyLabels,
#    options = providerTileOptions(minZoom = 10)   
#  ) |>
  addTiles(
    urlTemplate = "https://server.arcgisonline.com/ArcGIS/rest/services/Reference/World_Boundaries_and_Places/MapServer/tile/{z}/{y}/{x}",
    attribution = "Tiles &copy; Esri",
    options = tileOptions(minZoom = 10)
  ) |>
  addTiles(
    urlTemplate = "https://server.arcgisonline.com/ArcGIS/rest/services/Reference/World_Transportation/MapServer/tile/{z}/{y}/{x}",
    attribution = "Tiles &copy; Esri",
    options = tileOptions(minZoom = 10)
  ) |>
  addPolygons(
    data = enp_map, 
    fillColor = ~pal_pne(categoria), 
    color = "transparent",
    weight = 0, fillOpacity = .5,
    dashArray = "3",
    highlightOptions = highlightOptions(weight = 5, 
                                        color = "#666", 
                                        fillOpacity = .7,
                                        dashArray = "", 
                                        bringToFront = FALSE),
    popup =  paste0(
      "<strong>ENP</strong>: ", 
      enp_map$codigo, " ", 
      glue("<u>{enp_map$nombre}</u>"), 
      "<br>", 
      "<strong>Categoría</strong>: ", 
      enp_map$categoria,
      glue("<br><a href={url_pne_info}{enp_map$info}>Información del espacio</a>"),
      "<hr style=border: 1px solid black; width: 100%>",
      "<strong><u>Nº de especies observadas en el ENP:</u></strong>",
      glue("<br><strong><span style='color: #15d600'>Nativas</span></strong> = {enp_map$especie_nativa}, <strong><span style='color: blue'>Protegidas</span></strong> = {enp_map$especie_protegida}"), 
      glue("<br><strong><span style='color: #ff0000'>Introducidas</span></strong> = {enp_map$especie_introducida}"),
      glue("<br><strong>Total de especies observadas</strong> = <u>{enp_map$total_species}</u>")
      ) |> 
        lapply(htmltools::HTML),
    popupOptions = labelOptions(
      style = list("font-weight" = "normal",
                   padding = "3px 8px"),
      textsize = "15px",
      direction = "auto"
    ),
    group = "Espacios Naturales Protegidos") |>
  addPolygons(data = zec_map,  
              fillColor = "#4CE600",
              color = "transparent",
              dashArray = "3",
              highlightOptions = highlightOptions(weight = 5,
                                                  color = "#666",
                                                  fillOpacity = .7,
                                                  dashArray = "",
                                                  bringToFront = FALSE),              
              popup = paste0("<p align='left'>",
                             "<strong>Código:</strong> ", zec_map$cod_lic, 
                             glue("<br><strong>Nombre de la ZEC:</strong> <u>{zec_map$nomzec}</u>"),
                             "</p>") |> 
                lapply(htmltools::HTML),
              labelOptions = labelOptions(
                style = list("font-weight" = "normal",
                             padding = "3px 8px"),
                textsize = "15px",
                direction = "auto"
              ),              
              weight = 0, fillOpacity = .5,
              group = "Red Natura 2000") |>
  addPolygons(data = protected_species,
              fillColor = ~pal_protected_especies(n),
              color = "transparent",
              dashArray = "3",
              popup = paste0("<p style='text-align:left;'>",
                             "<strong>ESPECIES PROTEGIUDAS DEL LUGAR</strong>", 
                             "<hr style=border: 1px solid black; width: 100%>", 
                             glue("🌱️ <strong>Número de especies protegidas en total: <u>{protected_species$n}</u></strong>"),
                             glue("<br>> {protected_species$species}"),
                             "</p>") |> 
                lapply(htmltools::HTML),
              popupOptions = popupOptions(
                style = list(
                  "font-weight" = "normal",
                  "padding" = "3px 8px",
                  "font-size" = "12px"
                ),
                maxHeight = 220
              ),           
              highlightOptions = highlightOptions(weight = 5,
                                                  color = "#666",
                                                  fillOpacity = .7,
                                                  dashArray = "",
                                                  bringToFront = FALSE),
              weight = 0, fillOpacity = .9,
              group = "Especies Protegidas") |>
  addCircleMarkers(data = sd, 
                   lat = ~latitude, lng = ~longitude,
                   popup = paste0(
     #glue("<img src='{species$sourcefile}'/>"),
     "<p style='text-align:left;'>", 
     "<strong><u>FICHA DE LA ESPECIE</u></strong>",
     "<br><strong><u>Identificador (ID):</u></strong> ", species$id,
     "<br><strong>Fecha de la observación:</strong> ", species$gpsdatetime,
     "<br><strong>Nivel de Identificación:</strong> ", species$seguridad_identificacion,
     glue("<br><a href={url_biota}{species$id_biota}><strong>Biota:</strong> {species$id_biota}</a>"), 
     "<hr style=border: 1px solid black; width: 100%>",
     "<strong><u>INFORMACIÓN TAXONÓMICA</u></strong>",
     "<br><strong>Dominio:</strong> ", species$domain,
     "<br><strong>División:</strong> ", species$division,
     "<br><strong>Clase:</strong> ", species$class,
     "<br><strong>Orden:</strong> ", species$order,
     "<br><strong>Familia:</strong> ", species$family,
     "<br><strong>Especie:</strong> ", glue("<i>{species$scientific_name}</i>"),
     "<br><strong>Nomb. común:</strong> ", species$name,
     "<hr style=border: 1px solid black; width: 100%>",
     "<strong><u>INFORMACIÓN DE LA ESPECIE</u></strong>",
     "<br><strong>Información de la especie:</strong> ", species$estadio_biologico, 
     "<br><strong>Condición:</strong> ", species$vivo_muerto,
     "<br><strong>Esdtado:</strong> ", species$estado,
     "<br><strong>Endemicidad:</strong> ", species$endemicity,
     "<br><strong>Origen:</strong> ", species$origin,
     "<hr style=border: 1px solid black; width: 100%>",
     "<strong><u>UBICACIÓN</u></strong>",
     "<br><strong>Isla:</strong> ", species$isla_muni,
     "<br><strong>Municipio:</strong> ", species$municipio_muni,
     "<br><strong>ENP:</strong> ", 
     glue("{if_else(is.na(species$codigo), '-', species$codigo)} {if_else(is.na(species$nombre), '', species$nombre)} {if_else(is.na(species$categoria), '', species$categoria)}"), 
     "<br><strong>ZEC:</strong> ",
     glue("{if_else(is.na(species$COD_LIC), '-', species$COD_LIC)} {if_else(is.na(species$NOMZEC), '', species$NOMZEC)}"),
     "<hr style=border: 1px solid black; width: 100%>",
     "<strong><u>FOTO DE LA ESPECIE</u></strong>",
     "<br><span style='color=darkgray'>Es posible que no haya imágen por el momento:</span>",
     glue("<br><img class='center' src='{species$species_photos}' style='width: 270px; height: 200px;'>"),
     "</p>"
     ) |> lapply(htmltools::HTML), 
     popupOptions = popupOptions(
       style = list(
         "font-weight" = "normal",
         "padding" = "3px 8px",
         "font-size" = "12px"
       ),
       maxHeight = 220
     ),
     label = paste0("<strong>Especie</strong>",
                    glue("<br><i>{species$scientific_name}</i>"),
                    glue("<br><i>{species$name}</i>")
                  ) |> lapply(htmltools::HTML), 
     labelOptions = labelOptions(textsize = 11),
     fillOpacity = 1, 
     fillColor = ~pal_species(domain), weight = .3, # fillColor = ~pal_species(class)  
     radius = 8,
     group = "Especies") |>
  addLegend(data = protected_species, 
            "bottomright", 
            pal = pal_protected_especies,
            values = ~n, 
            title = "<strong>Especies protegidas</strong>", 
            opacity=1, 
            group = "Leyenda especies protegidas") |>
  addLegend(data = species, "bottomright", pal = pal_species,
            values = ~domain, title = "<strong>Especies NO protegidas</strong>", 
            opacity=1, group = "Leyenda Especies") |> 
  addLayersControl(baseGroups = c("SIN CAPA", 
                                  "Espacios Naturales Protegidos", 
                                  "Red Natura 2000", 
                                  "Especies Protegidas"), 
                   overlayGroups = c("Especies", "Leyenda Especies", 
                                     "Leyenda especies protegidas"),
                   options = layersControlOptions(collapsed = T, autoZIndex = TRUE))  |>
  addResetMapButton() |>
  addScaleBar("bottomleft", scaleBarOptions(metric = TRUE, imperial = FALSE)) |>
  htmlwidgets::onRender("
    function(el, x) {
      this.on('baselayerchange', function(e) {
        e.layer.bringToBack();
      });

      var css = '.info.legend.leaflet-control { text-align: left; }';
      var head = document.head || document.getElementsByTagName('head')[0];
      var style = document.createElement('style');
      style.type = 'text/css';
      if (style.styleSheet) {
        style.styleSheet.cssText = css;
      } else {
        style.appendChild(document.createTextNode(css));
      }
      head.appendChild(style);
    }
  ") 

