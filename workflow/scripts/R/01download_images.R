#!/usr/bin/env Rscript

suppressMessages(suppressWarnings({
  library(glue)
  library(tidyverse)
  library(exifr)
}))

## Función para descargar las imágenes de los metadatos de los archivos CSV que 
## contienen los links de Dropbox.

function_download_images <- function(link_metazoa, link_plantae, link_fungi, link_bryophyta) {

	## Primeto se descargarán las imágenes de plantas y posteriormente de los metazoos. 
	## el iterador org = organism (organismo) 
	#"dropbox_links_plantae", "dropbox_links_metazoa" 
	for (org in c(link_metazoa, link_plantae, link_fungi, link_bryophyta)) {

		## Se descargarán las imágenes a partir de los links de los archivos de  metadata/
		suppressMessages(suppressWarnings({
		  metadata <- read_csv(glue("metadata/{org}.csv"), 
		                       col_names = FALSE)
		})) 

	    ## Como el csv de los metadatos está compuesto de una sola columna, podemos
	    ## seleccionar los links como un vector con X1
		  links <- metadata$X1

	    ## Creamos listas vacías con la información de las imágenes (metadados) de interés:
	    ## * Sourcefile: Ruta y nombre del archivo JPG con la especie
	    ## * Filename: Nombre del archivo JPG
	    ## * GPSDatatime: Fecha y Hora donde se tomó la foto
	    ## * GPSPosition: Longitud y Latitud de la foto	
	    ## * GPSAltitude: Altitud donde se tomó la foto
		  list_sourcefile <- c()
		  list_filename <- c()
		  list_gpsdatetime <- c()
		  list_gpsposition <- c()
		  list_gpsaltitude <- c()
		  list_usercomments <- c()

	          ## Los links en formato de vector lo añadimos a un segundo bucle. 
		  for (link in links){
	              ## Primera parte de descarga de datos
		      print(glue(glue(">>> Se están descargando los archivos de {org}")))
		      system(glue(glue('wget -P data/raw/images/ -O data/raw/images/{org}.zip "{link}" -N -q')))
					## Para ello además hay que descomprimir el archivo zip de la carpetac on las imágenes	
		      unzip(glue("data/raw/images/{org}.zip"), exdir = glue("data/raw/images/{org}"))

	        ## Este condicional es para prevenir errores, como lo que se descargan son varias carpetas
	        ## si he añadido alguna nueva pero no hay fotos en ella, dirá que no se encuentran fotos, 
	        ## por el contrario si hay fotos, se continúa con la creación de los vectores con los me_
	        ## tadados de las imágenes para cada parámetro especificado anteriormente.
		      archivos <- list.files(glue("data/raw/images/{org}"), full.names = TRUE)

		      if (length(archivos) > 0) {
		          exif_file <- read_exif(archivos) %>% 
		              rename_all(tolower) %>%
					  mutate(usercomment = if ("usercomment" %in% colnames(.)) usercomment else NA_character_) 

	                  ## Creamos vectores con la información de interés y se concatenan dependiendo de 
	                  ## cuantas carpetas tengamod en los metadatos/links_*
		          list_sourcefile <- c(list_sourcefile, exif_file$sourcefile)
		          list_filename <- c(list_filename, exif_file$filename)
		          list_gpsdatetime <- c(list_gpsdatetime, exif_file$datetimeoriginal)
		          list_gpsposition <- c(list_gpsposition, exif_file$gpsposition)
		          list_gpsaltitude <- c(list_gpsaltitude, exif_file$gpsaltitude)
				  list_usercomments <- c(list_usercomments, exif_file$usercomment)

		        print(glue(glue(">>> Se Han descargado los archivos de {org}")))
		      } else {
		        print("No hay archivos en el directorio especificado.")
		      }
	        ## Cuando se guarden en la memoria la información de los metadatos en los vectores
	        ## de R, se eliminan las fotos dentro del la carpeta images/. La razónde hacerlo de
	        ## esta manera, es que al haber gran cantidad de imágenes, no hay memoria que pueda
	        ## guardarla en la máquina virtual de GitHub Actions
		      system("rm -rf data/raw/images/*")
		  }

		  ## Combinar los vectores con la información en un Data Frame
		  combined_df <- data.frame(sourcefile = list_sourcefile,
		                            filename = list_filename,
		                            gpsdatetime = list_gpsdatetime,
		                            gpsposition = list_gpsposition,
		                            gpsaltitude = list_gpsaltitude,
									usercomment = list_usercomments) 

		  ## Guardar el data frame combinado si es necesario. De esta manera tenemos un 
	    ## Archivo TSV para cada organismo, sin imágenes de por medio, es mucho más
	    ## pequeño un archivo de este tipo que un JPG.
		  write_tsv(combined_df, glue("data/interim/exif/raw_{org}_content.tsv")) 
	}

}

function_download_images("dropbox_links_plantae", "dropbox_links_metazoa", "dropbox_links_fungi", "dropbox_links_bryophyta")