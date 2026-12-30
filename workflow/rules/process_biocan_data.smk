rule process_biocan_data:
    input:
        smk = "workflow/rules/process_biocan_data.smk",
        r_script = "workflow/scripts/R/02process_biocan_data.R",
        biota_file = "data/raw/biocan/biota_species.csv"
    output:
        "data/processed/biocan/biota_data_processed.tsv",
        "data/processed/biocan/centinela_data_processed.tsv",
        "data/processed/biocan/exos_data_processed.tsv"
    conda:
        "../../environments/env.yml"
    shell:
        """
        Rscript {input.r_script}
        """
