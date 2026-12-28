#!/usr/bin/env Python

import geopandas as gpd
import pandas as pd
from shapely.geometry import box

def main():
    
    ##-----------------------------------------------------------------##
    ## Cargar los archivos SHP de las islas canarias de IDECanarias
    canary_islands = gpd.read_file("data/raw/gis/municipios.shp")
    pne = gpd.read_file("data/raw/gis/eennpp.shp")
    zec = gpd.read_file("data/raw/gis/ZEC.shp")
    malla_5km = gpd.read_file("data/raw/gis/Malla_5x5_tierra_c.shp")
    ##-----------------------------------------------------------------##

    ##-----------------------------------------------------------------##
    ## Procesar los datos para obtener SHPs específicos de Gran Canaria
    gc_muni = canary_islands[canary_islands["isla"].isin(["GRAN CANARIA", 
                                                          "TENERIFE", 
                                                          "FUERTEVENTURA", 
                                                          "LANZAROTE"])]
    gc_pne = pne[pne["codigo"].str.contains(r"^[CTFL]")]
    gc_zec = zec[zec["ISLA"].isin(["Gran Canaria", 
                                   "Tenerife", 
                                   "Fuerteventura", 
                                   "Lanzarote"])]

    ## Arrglar el archivo de Espacios Naturales de Gran Canaria
    gc_filter1 = gc_pne[gc_pne["codigo"].isin([
        "C-01", "C-21", "C-20", "C-14",
        "C-15", "C-02", "C-05", "C-04",
        "T-24", "T-1", "T-2", "T-4", "T-10",
        "L-00", "L-07"
    ])] 

    gc_filter2 = gpd.overlay(gc_pne, gc_filter1, how="difference")

    gc_pne_processed = pd.concat([gc_filter1, gc_filter2], ignore_index=True)

    malla_islas = gpd.sjoin(
        malla_5km,
        gc_muni,
        how="inner",
        predicate="intersects"
    )

    ##-----------------------------------------------------------------##
    # Write the new Gran Canaria SHP files 
    ## Guardar los archivos SHP de Gran Canaria procesados en una carpeta llamada "gran_canaria_shp"
    gc_muni.to_file("data/processed/geospatial/municipios.shp")
    gc_pne_processed.to_file("data/processed/geospatial/eennpp.shp")
    gc_zec.to_file("data/processed/geospatial/zec.shp")
    malla_islas.to_file("data/processed/geospatial/grid_empty.shp")
    ##-----------------------------------------------------------------##

    return print(">>> Prosado de Islas Canarias a Gran Canaria terminado")

if __name__ == "__main__":
    main()
