#!/usr/bin/env bash

biota_link="https://www.biodiversidadcanarias.es/biota/especies/export?pagina=1&tipoBusqueda=NOMBRE&searchSpeciesTabs=fastSearchTab&orderBy=nombreCientifico&orderForm=true"
centinela_link="https://www.biodiversidadcanarias.es/centinela/especies/export?pagina=1&tipoBusqueda=NOMBRE"
exos_link="https://www.biodiversidadcanarias.es/exos/especies/export?pagina=1&tipoBusqueda=NOMBRE"

mkdir -p data/raw/biocan

## Descargar los datos de Biota
wget -P data/data/raw/biocan -O data/raw/biocan/biota_species.csv $biota_link -N -q

## Descargar los datos de Centinela
wget -P data/data/raw/biocan -O data/raw/biocan/centinela_species.csv $centinela_link -N -q

## Descargar los datos de Exos
wget -P data/data/raw/biocan -O data/raw/biocan/exos_species.csv $exos_link -N -q