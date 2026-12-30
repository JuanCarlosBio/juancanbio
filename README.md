# ***Página web de especies que encuentro por Canarias***.

![](./web/assets/logo/logo_color.png)

Creación de una base de datos y una web con [***GitHub Pages***](https://pages.github.com/) usando los metadatos de observaciones de especies que encuentro en las islas canarias, visualizando los datos en visores geográficos (GIS), gráficos con estadísticas, e inventarios de especies con tablas interactivas.

* Para ello usaré [***SANAKEMAKE***](https://snakemake.readthedocs.io/en/stable/) y [***GITHUB ACTIONS***](https://github.com/features/actions).

* Las imágenes se guardarán en mi cuenta de ***DROPBOX***, y los metadatos serán procesados para crear la base de datos. 

* Los datos pertenecen hasta el momento a ANIMALES, FLORA Y VEGETACIÓN y recientemente HONGOS. En un futuro tengo cosas pensadas con microorganismos...

* Se complementan los metadatos usan datos de bases de datos públicos:
    * Datos abiertos que usa la entidad de [GRAFCAN](https://www.grafcan.es/) (Gobierno de Canarias) en su Infraestructura de Datos Espaciales de Canarias ([IDECanarias](https://www.idecanarias.es/)): [SITCAN](https://opendata.sitcan.es/)
    * Banco de datos de Biodiversidad de canarias ([BIOCAN, Gobierno de Canarias](https://www.biodiversidadcanarias.es/))

### **Estado del workflow de snakemake**

En la documentación se profundiza sobre la [metodología](docs/methodology.md) del proyecto.

![](docs/snakemake_workflow.png)
