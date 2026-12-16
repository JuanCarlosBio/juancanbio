#!/usr/bin/env bash

url_muni=https://opendata.sitcan.es/upload/unidades-administrativas/gobcan_unidades-administrativas_municipios.zip
url_pne=https://opendata.sitcan.es/upload/medio-ambiente/eennpp.zip 
url_zec=https://www.gobiernodecanarias.org/medioambiente/descargas/Biodiversidad/Red-Natura/Planes-ZEC/Cartografia-ZEC.rar 
malla_5km="https://www.miteco.gob.es/content/dam/miteco/es/biodiversidad/servicios/banco-datos-naturaleza/malla_5x5_tierra_c_tcm30-508791.zip"

wget --no-check-certificate -P data/ $url_muni -N -q 
wget --no-check-certificate -P data/ $url_pne -N -q
wget --no-check-certificate -P data/ $url_zec -N -q
wget --no-check-certificate -P data/ $malla_5km -N -q

mkdir -p data/islands_shp

unzip -o data/gobcan_unidades-administrativas_municipios.zip -d data/islands_shp
unzip -o data/eennpp.zip -d data/islands_shp
unzip -o data/malla_5x5_tierra_c_tcm30-508791.zip -d data/islands_shp
unrar x data/Cartografia-ZEC.rar data/islands_shp/

rm data/gobcan_unidades-administrativas_municipios.zip data/eennpp.zip data/Cartografia-ZEC.rar data/malla_5x5_tierra_c_tcm30-508791.zip