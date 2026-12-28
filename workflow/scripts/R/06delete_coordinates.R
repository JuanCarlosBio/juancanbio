#!/usr/bin/env Rscript

library(tidyverse)
library(sf)
library(glue)

sf_pe <- read_sf("data/processed/geospatial/protected_species_layer.shp") %>%
    filter(!(str_detect(specie, "PEXTINCION"))) %>%
    mutate(longitude = NA,
           latitude = NA) %>%
    st_write("data/processed/geospatial/protected_species_layer_no_coordinates.shp", append=FALSE)