rule download_canary_islands_shp:
    input:
        smk = "workflow/rules/download_canary_islands_shp.smk",
        bash_script = "workflow/scripts/bash/01canary_islands_idecanarias.bash"
    output:
        "data/raw/gis/municipios.shp",
        "data/raw/gis/eennpp.shp",
        "data/raw/gis/ZEC.shp",
        "data/raw/gis/Malla_5x5_tierra_c.shp"
    conda:
        "../../environments/env.yml"
    shell:
        """
        bash {input.bash_script}
        """