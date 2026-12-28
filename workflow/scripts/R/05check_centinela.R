#!/usr/bin/env Rscript

## Testear si no se me ha colado ninguna especie donde no debería

library(tidyverse)

species <- read_tsv("data/processed/observations/coord_species.tsv")

centinela_species <- read_tsv(
    "data/processed/biocan/centinela_data_processed.tsv"
  ) 

print("--------------------------------------------")
print(">>> There should only be 'Especie protegida'")
print("--------------------------------------------")

filtering <- species %>%
  filter(scientific_name %in% centinela_species$scientific_name) %>%
  group_by(category) %>%
  count() 

filtering$category
