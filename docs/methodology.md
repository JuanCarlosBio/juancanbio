# **Metodología para el desarrollo de la Base de Datos y el desarrollo de la web.**

## **Introducción**

### **Objetivos**

Creación de una base de datos conforme a los metadatos de imágenes de especies fotografiadas, así como su procesado con bases de datos oficiales de especies y datos espaciales del Gobierno de Canarias.

### **Etapas del flujo de trabajo.**

Podemos diferenciar 4 etapas necesarias para el desarollo de esta base de datos:

1. Trabajo de campo para la obtención de los datos, mediante la toma de fotografías, y en contadas ocasiones, toma de muestras físicas.

2. Almacenamiento de la informaición en DROPBOX.

3. Trabajo de identificación taxonómica de las especies y etiquetado de las imágenes en DROPBOX. Se usan tanto metodologías tradicionales, pero haciendo énfasis el uso de nuevas tecnologías como IA.

4. Procesado de las imágenes una vez identificadas (o no, también se guardan especies, si se ha llegado al orden, familia, género...).  

## Materiales usados a tener encuenta

### Laboratorio, cuanto sea pertinente (briófitos y algunos invertebrados)

* Materiales de laboratorio (pinzas, placas de petri...).
* Microscopio cuando sea necesario.

### Procesado y Análisis Informático

* Snakemake para control de flujos de trabajo
* Docker y conda

## Flujo de Trabajo de Snakemake

Snakemake es un gestor de flujos de trabajos que usa python como su interfaz, para ello, hace uso de lo que se conocen como *"rules"* (reglas), que consisten en procesos para el desarrollo del workflow teniendo en cuenta dependencias que se le especifiquen, siguiendo un orden específico según estas dependencias.

En la siguiente imágen se muestra las etapas del flujo de trabajo:

<center>

![](snakemake_workflow.png)

</center>

A continuación, se procederá a explicar el funcionamiento de cada una de las reglas del flujo de trabajo.

#### ***<u>Aclaración</u>:*** no se muestra necesariamente, las reglas en función del orden cronológico, ya que cada una depende de dependencias de las anteriores.

## 1. Parte del flujo de trabajo con el objetivo de crear la base de datos

### 1.1 Descarga de las imágenes almacenadas en DROPBOX (`rule: download_images`)

Esta regla consiste en la descarga de las imágenes almacenadas en Dropbox, almacenándolos en el directorio especificado dentro en `data/`.

* [download_images](../workflow/rules/download_images.smk)

### 1.2. Descarga de los datos de BIOCAN (`rule: download_biocan_data`) 

Descarga de las especies que se encuentran en BIOCAN, el Banco de Biodiversidad Canario, del Gobierno de Canarias.

En concreto se descargan: los datos de BIOTA (toda la información disponible de las especies), CENTINELA (información de las especies protegidas) y EXOS (información de las especies introducidas).

* [download_biocan_data](../workflow/rules/download_biocan_data.smk)

### 1.3. Descarga de los datos geoespaciales (`rule: download_canary_islands_shp`)

Descarga de los datos geoespaciales.

En concreto se descargan datos abiertos de GRAFCAN (Gobierno de Canarias), con informaición de los municipios, Red de Espacios Naturales Protegidos (ENP) y Zonas de Especial Conservación (ZEC).

Por otro lado, para el desrrollo de una capa de Especies Protegidas, y así no mostrar datos sensibles a partir de la información de CENTINELA.

* [download_canary_islands_shp](../workflow/rules/download_canary_islands_shp.smk)

### 1.4. Procesamiento de los datos de BIOCAN (`rule: process_biocan_data`)

Se procesan los datos de BIOTA, CENTINELA y EXOS, para que tengan la correcta codificación y seleccionar las columnas que nos interesan.

* [process_biocan_data](../workflow/rules/process_biocan_data.smk)

### 1.5. Procesamiento de los datos de los datos geoespaciales (`rule: process_canary_islands_shp`)

Se procesan los datos geoespaciales, principalmente para filtrar las islas a las que he obtenido fotografías de espeices e identificado. Es posible, que si en algún momento, muestreo todas las islas, esta regla pase a eliminarse.

* [process_canary_islands_shp](../workflow/rules/process_canary_islands_shp.smk)

### 1.6. Procesamiento de los metadatos de las fotografías de las especies (`rule: process_exif_images`)

Se procesan los metadatos de las imágenes, se combinarán esta información con: los datos de BIOCAN, y los datos geoespaciales de GRAFCAN. 

* [process_exif_images](../workflow/rules/process_exif_images.smk)

### 1.7. Creación de una base de datos tabular (`rule: species_tabular_data_base`)

Se culmina con la creación de una base de datos tabular (CSV) de especies que he encontrado e identificado, al menos parcialmente en las islas canarias.

A parte, se creará la misma versión del CSV pero como capa geoespacial (SHP). 

Para consultar la información de la base de datos, se puede consultar al [diccionario](./data_dictionary.md) de los datos en la documentación.

* [species_tabular_data_base](../workflow/rules/species_tabular_data_base.smk)

## Parte 2 del workflow con la intención de mostrar mis resultados gráficamente en GitHub Pages.

### 2.1. Creación de una base de datos tabular (`rule: process_protected_species_and_pne`)

Se crea una capa para la web de cuadrículas de Especies Protegidas para no mostrar datos sensibles.

* [process_protected_species_and_pne](../workflow/rules/process_protected_species_and_pne.smk)

### 2.2. Obtención de gráficos de los datos (`rule: figures_and_stats`)

Se realiza unas gráficas con las estadísticas, de los datos que voy obteniendo y se publicarán en la web.

* [figures_and_stats](../workflow/rules/figures_and_stats.smk)

### 2.2. Creación de los HTML de la web (`rule: webpage_html`)

Creación de los HTML de los que estará compuesta la web mediante el uso de GitHub Pages.

* [webpage_html](../workflow/rules/webpage_html.smk)

