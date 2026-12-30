rule process_canary_islands_shp:
    input:
        smk_file = "workflow/rules/process_canary_islands_shp.smk",
        python_script = "workflow/scripts/python/01process_canary_island.py",
        shp_muni = "data/raw/gis/municipios.shp",
        shp_pne = "data/raw/gis/eennpp.shp",
        shp_zec = "data/raw/gis/ZEC.shp"
    output:
        "data/processed/geospatial/municipios.shp",
        "data/processed/geospatial/eennpp.shp",
        "data/processed/geospatial/zec.shp",
        "data/processed/geospatial/grid_empty.shp"
    conda:
        "../../environments/env.yml"
    shell:
        """
        mkdir -p data/processed data/processed/geospatial
        python {input.python_script}
        """