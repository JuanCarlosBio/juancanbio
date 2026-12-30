rule process_exif_images:
    input:
        smk = "workflow/rules/process_exif_images.smk",
        r_script = "workflow/scripts/R/03process_exif.R",
        pa_files ="data/interim/exif/raw_dropbox_links_metazoa_content.tsv",
        me_files ="data/interim/exif/raw_dropbox_links_plantae_content.tsv",
        fu_files ="data/interim/exif/raw_dropbox_links_fungi_content.tsv",
        br_files ="data/interim/exif/raw_dropbox_links_bryophyta_content.tsv",
        biota_file = "data/processed/biocan/biota_data_processed.tsv",
        centinela_file = "data/processed/biocan/centinela_data_processed.tsv",
        exos_file = "data/processed/biocan/exos_data_processed.tsv",
        check_errors_labels = "workflow/scripts/R/04check_errors_labels.R",
        check_centinela = "workflow/scripts/R/05check_centinela.R"
    output:
        "data/processed/observations/coord_species.tsv"
    log:
        check_labels = "results/reports/week_names_label_errors.txt",
        check_centinela = "results/reports/check_centinela.txt"
    conda:
        "../../environments/env.yml"
    shell:
        """
        mkdir -p data/processed/observations/ results/ results/reports/
        Rscript {input.r_script}
        Rscript {input.check_errors_labels} > {log.check_labels}
        Rscript {input.check_centinela} > {log.check_centinela}
        """