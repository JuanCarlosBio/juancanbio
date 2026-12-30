rule download_biota_data:
    input:
        smk = "workflow/rules/download_biocan_data.smk",
        bash_script = "workflow/scripts/bash/02download_biocan_data.sh"
    output:
        "data/raw/biocan/biota_species.csv", 
        "data/raw/biocan/centinela_species.csv",
        "data/raw/biocan/exos_species.csv" 
    conda:
        "../../environments/env.yml"
    shell:
        """
        bash {input.bash_script}
        """