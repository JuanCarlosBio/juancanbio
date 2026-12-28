rule figures_and_stats:
    input:
        script_r = "workflow/scripts/R/07statistics.R",
        script_r_protectd_areas = "workflow/scripts/R/08protected_areas_statistics.R",
        gc_muni_shp = "data/processed/geospatial/municipios.shp",
        gc_pne_shp = "data/processed/geospatial/eennpp.shp",
        species = "data/processed/db/species_data_base.csv",
        biota = "data/processed/biocan/biota_data_processed.tsv"
    output:
        "results/figures/GC_mapa.png",
        "results/figures/n_plantae_metazoa.png",
        "results/figures/plot_category_joined.png",
        "results/figures/plot_species_per_islands.png",
        "results/figures/plot_species_per_islands_type.png",
        "results/figures/plot_observations.png",
        "results/figures/plot_gc_species_pne.png",
        "results/figures/gc_grid_plot.png",
        "results/figures/domain_biota_biodiversidadgjc.png"
    conda:
        "../../enviroments/env.yml"
    shell:
        """
        Rscript {input.script_r}
        Rscript {input.script_r_protectd_areas}
        """