rule webpage_html:
    input:
        smk = "workflow/rules/webpage_html.smk",
        rmd_index = "web/index.Rmd",
        rmd_visor = "web/visor.Rmd",
        rmd_inventario = "web/inventario.Rmd",
        rmd_data = "web/data.Rmd",
        rmd_contact = "web/contact.Rmd",
        site_yml = "web/_site.yml",
        r_script_process_layers = "workflow/scripts/R/09process_map_layers.R",
        r_script_mapping = "workflow/scripts/R/10plot_species.R",
        py_pns_info_script = "workflow/scripts/python/04protected_natural_spaces_info.py",
        count_species_py_script = "workflow/scripts/python/05_count_pne_species.py",
        tables = "workflow/scripts/R/11tables.R",
        gc_muni_shp = "data/processed/geospatial/municipios.shp",
        gc_pne_shp = "data/processed/geospatial/eennpp.shp", 
        species = "data/processed/observations/coord_species.tsv",
        pspecies_layer = "data/processed/geospatial/protected_species_layer.shp", 
        figure_map_index = "results/figures/GC_mapa.png",
        figure_n_plantae_metazoa = "results/figures/n_plantae_metazoa.png",
        figure_n_category_species = "results/figures/plot_category_joined.png",
        figure_plot_species_per_islands = "results/figures/plot_species_per_islands.png",
        figure_plot_species_per_islands_type = "results/figures/plot_species_per_islands_type.png",
        figure_plot_observations = "results/figures/plot_observations.png",
        figure_plot_gc_species_pne = "results/figures/plot_gc_species_pne.png",
        figure_plot_tn_species_pne = "results/figures/plot_tn_species_pne.png",
        figure_gc_grid_plot = "results/figures/gc_grid_plot.png",
        figure_domain_biota_jcb = "results/figures/domain_biota_jcb.png",
        figure_plotgrid_gc_zec = "results/figures/gc_grid_plot_zec.png",
        figure_plotgrid__tn_zec = "results/figures/tn_grid_plot_zec.png"
    output:
        "web/index.html",
        "web/visor.html",
        "web/inventario.html",
        "web/data.html",
        "web/contact.html"
    log:
        pne_sp_count = "results/reports/protected_natural_spaces_species_count.txt"
    conda:
        "../../environments/env.yml"
    shell:
        """
        R -e "rmarkdown::render('{input.rmd_index}')"
        R -e "rmarkdown::render('{input.rmd_visor}')"
        cat data/interim/pne_species_count.csv > {log.pne_sp_count} ; \
            rm data/interim/pne_species_count.csv
        R -e "rmarkdown::render('{input.rmd_inventario}')"
        R -e "rmarkdown::render('{input.rmd_data}')"
        R -e "rmarkdown::render('{input.rmd_contact}')"
        """  
