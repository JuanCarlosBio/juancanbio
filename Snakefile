
rule targets:
    input:
        "data/interim/exif/raw_dropbox_links_metazoa_content.tsv",
        "data/interim/exif/raw_dropbox_links_plantae_content.tsv",
        "data/interim/exif/raw_dropbox_links_fungi_content.tsv",
        "data/interim/exif/raw_dropbox_links_bryophyta_content.tsv",
        "data/raw/gis/municipios.shp",
        "data/raw/gis/eennpp.shp",
        "data/raw/gis/ZEC.shp",
        "data/raw/gis/Malla_5x5_tierra_c.shp",
        "data/raw/biocan/biota_species.csv",
        "data/raw/biocan/centinela_species.csv",
        "data/raw/biocan/exos_species.csv",
        "data/processed/geospatial/municipios.shp",
        "data/processed/geospatial/eennpp.shp",
        "data/processed/geospatial/zec.shp",
        "data/processed/geospatial/grid_empty.shp",
        "data/processed/biocan/biota_data_processed.tsv",
        "data/processed/biocan/centinela_data_processed.tsv",
        "data/processed/biocan/exos_data_processed.tsv",
        "data/processed/observations/coord_species.tsv",
        "data/processed/geospatial/protected_species_layer.shp",
        "data/processed/geospatial/temp_protected_species.csv",
        "data/processed/geospatial/protected_species_layer_no_coordinates.shp",
        "data/processed/db/species_data_base.csv",
        "data/processed/db/species_data_base.shp",
        "results/figures/GC_mapa.png",
        "results/figures/n_plantae_metazoa.png",
        "results/figures/plot_category_joined.png",
        "results/figures/plot_species_per_islands.png",
        "results/figures/plot_species_per_islands_type.png",
        "results/figures/plot_observations.png",
        "results/figures/plot_gc_species_pne.png",
        "results/figures/gc_grid_plot.png",
        "results/figures/tn_grid_plot.png",
        "results/figures/domain_biota_jcb.png",
        "results/figures/gc_grid_plot_zec.png",
        "results/figures/tn_grid_plot_zec.png",
        "web/index.html",
        "web/visor.html",
        "web/inventario.html",
        "web/data.html",
        "web/contact.html"

include: "workflow/rules/download_images.smk"
include: "workflow/rules/download_canary_islands_shp.smk"
include: "workflow/rules/download_biocan_data.smk"
include: "workflow/rules/process_canary_islands_shp.smk" 
include: "workflow/rules/process_biocan_data.smk" 
include: "workflow/rules/process_exif_images.smk"
include: "workflow/rules/process_protected_species_and_pne.smk"
include: "workflow/rules/species_tabular_data_base.smk"
include: "workflow/rules/figures_and_stats.smk"
include: "workflow/rules/webpage_html.smk"

