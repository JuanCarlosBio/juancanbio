rule species_tabular_data_base:
    input:
        smk = "workflow/rules/species_tabular_data_base.smk",
        py_script = "workflow/scripts/python/03create_data_base.py",
        coord_species = "data/processed/observations/coord_species.tsv",
        pne_shp = "data/processed/geospatial/eennpp.shp",
        zec_shp = "data/processed/geospatial/zec.shp",
        muni_shp = "data/processed/geospatial/municipios.shp"
    output:
        "data/processed/db/species_data_base.csv",
        "data/processed/db/species_data_base.shp"
    conda:
        "../../environments/env.yml"
    shell:
        """
        mkdir -p data/processed/db
        python {input.py_script}
        """
