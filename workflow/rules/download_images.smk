rule download_images:
    input:
        r_script = "workflow/scripts/R/01download_images.R",
        smk = "workflow/rules/download_images.smk",
        metadata_metazoa = "metadata/dropbox_links_metazoa.csv",
        metadata_plantae = "metadata/dropbox_links_plantae.csv",
        metadata_fungi = "metadata/dropbox_links_fungi.csv",
        metadata_bryophyta = "metadata/dropbox_links_bryophyta.csv"
    output:
        "data/interim/exif/raw_dropbox_links_metazoa_content.tsv",
        "data/interim/exif/raw_dropbox_links_plantae_content.tsv",
        "data/interim/exif/raw_dropbox_links_fungi_content.tsv",
        "data/interim/exif/raw_dropbox_links_bryophyta_content.tsv"
    conda:
        "../../environments/env.yml"
    shell:
        """
        mkdir -p data/ data/raw/ data/raw/images/ data/interim/exif/
        Rscript {input.r_script}
        """

