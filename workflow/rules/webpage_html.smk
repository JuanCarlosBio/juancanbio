rule webpage_html:
    input:
        rmd_index = "web/index.Rmd",
        rmd_visor = "web/visor.Rmd",
        rmd_inventario = "web/inventario.Rmd",
        rmd_data = "web/data.Rmd",
        rmd_contact = "web/contact.Rmd",
        site_yml = "_site.yml",
        r_script_process_layers = "code/R/07process_map_layers.R",
        r_script_mapping = "code/R/14plot_species.R",
        py_pns_info_script = "code/python/02protected_natural_spaces_info.py",
        count_species_py_script = "code/python/03_count_pne_species.py",
        gc_muni_shp = "data/gran_canaria_shp/gc_muni.shp",
        gc_pne_shp = "data/gran_canaria_shp/gc_pne.shp", 
        species = "data/species/processed/coord_species.tsv",
        pspecies_layer = "data/gran_canaria_shp/processed/protected_species_layer.shp", 
        figure_map_index = "results/figures/GC_mapa.png",
        figure_n_plantae_metazoa = "results/figures/n_plantae_metazoa.png",
        figure_n_category_species = "results/figures/plot_category_joined.png",
        figure_plot_species_per_islands = "results/figures/plot_species_per_islands.png",
        figure_plot_species_per_islands_type = "results/figures/plot_species_per_islands_type.png",
        figure_plot_observations = "results/figures/plot_observations.png",
        figure_plot_gc_species_pne = "results/figures/plot_gc_species_pne.png",
        figure_gc_grid_plot = "results/figures/gc_grid_plot.png",
        figure_domain_biota_biodiversidadgjc = "results/figures/domain_biota_biodiversidadgjc.png",
        tables = "code/R/10tables.R"
    output:
        "web/index.html",
        "web/visor.html",
        "web/inventario.html",
        "web/data.html",
        "web/contact.html"
    conda:
        "../../enviroments/env.yml"
    shell:
        """
        R -e "rmarkdown::render('{input.rmd_index}')"
        R -e "rmarkdown::render('{input.rmd_visor}')"
        R -e "rmarkdown::render('{input.rmd_inventario}')"
        R -e "rmarkdown::render('{input.rmd_data}')"
        R -e "rmarkdown::render('{input.rmd_contact}')"
        """  
