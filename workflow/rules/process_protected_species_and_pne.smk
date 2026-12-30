rule process_protected_species_and_pne:
    input:
        smk = "workflow/rules/process_protected_species_and_pne.smk",
        py_script = "workflow/scripts/python/02protected_species_layer.py",
        r_script = "workflow/scripts/R/06delete_coordinates.R",
        coord_species = "data/processed/observations/coord_species.tsv",
        gc_grid_empty = "data/processed/geospatial/grid_empty.shp",
        gc_pne_shp = "data/processed/geospatial/eennpp.shp"
    output:
        "data/processed/geospatial/protected_species_layer.shp",
        "data/processed/geospatial/temp_protected_species.csv",
        "data/processed/geospatial/protected_species_layer_no_coordinates.shp"
    conda:
        "../../environments/env.yml"
    shell:
        """
        python {input.py_script}
        Rscript {input.r_script}
        """