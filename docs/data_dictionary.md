# Diccionario de la base de datos

Información sobre los datos. Es posible que en algún momento quite alguno de los campos.

## <strong><u>Número de campos de la base de datos: 48 hasta el momento</u></strong> 

* `id`: Identificador de la Base de datos:
  * Metazoos: empiezan con `ME` + número identificativo
  * Plantae: empiezan con `PA` + número identificativo
  * Briófitos: empiezan con `BR` + número identificativo 
  * Hongos: empiezan con `FU` + número identificativo
  * #### ***Aclaración***: los briófitos son del Reino Plantae, pero normalmente su identificación es más compleja, con lo que los identifico de ID diferentes.

* `sourcefile`: ruta donde se encuentra la base de datos. 

* `specie`: Nombre de la especie que pongo como etiquetas a las fotografías.

* `estadio_biologico`: información que considero interesante del estado biológico que se encuentra el organismo.
  * Ej. Metazoos: adulto, larva, juvenil...
  * Ej. Plantae: con/sin flor, botones florales, plántula...
  * Ej. Fungi: apotecios, cuerpo fructífero... 

* `rastro`: En caso de lo que no se esté observando sea el organismo en sí, sino otra cosa:
  * Ej. Excrementos, mudas, plantas secas/muertas, etc.

* `vivo_muerto`: En caso de encontrar un organismo, especificar si se encontró vivo o muerto.

* `sexo`: si se puede especificar, el sexo del organismo.

* `estado`: Si el organismo se encontró en una zona urbana/antrópica o en estado salvaje/silvestre/natural.

* `seguridad_identificacion`: una forma de intentar especificar cuán seguro estoy de haber identificado la especie. Por el momento tengo 4 niveles.
  * Nivel 1 - seguro a nivel de especie: me aventuro a asegurar que es la especie correcta.
  * Nivel 2 - Seguro a nivel de género: si no es la especie, seguramente sea el género correcto.
  * Nivel 3 - Probable: Tengo mis sospechas que es la especie, pero es posible que sea complicado asegurar con la información que tengo, pero al menos es la familia/orden correcto.
  * Nivel 4 - Dudoso: tengo pruebas visuales que me llevan a proponer una especie, pero engo muchas dudas.

* `id_biota`: Número identificativo de BIOTA (BIOCAN).

* `gpsdatetime`: Fecha y Hora donde se tomó la fotografía.

* `latitude`: Coordenada de la LATITUD donde se tomó la fotografía.

* `longitude`: Coordenada de la LONGITUD donde se tomó la fotografía.

* `gpsaltitude`: Valor de la ALTITUD donde se tomó la fotografía.

* `usercomment`: Si considero oportuno dejar un comentario informativo.

* `scientific_name`: Nombre científico de la Especie (BIOTA).

* `name`: Nombre común de la especie.

* `medium`: Medio en el que vive la especie: Terrestre/Marino (BIOTA).

* `class`: Clase taxonómica de la especie (BIOTA)

* `family`: Familia de la especie (BIOTA)

* `origin`: Información del origen de la especie, si es introducida, nativa... (BIOTA).

* `endemicity`: Si la especie es endémica o no (BIOTA).

* `domain`: Dominio de la especie (BIOTA).

* `division`: división de la especie (biota).

* `phylo`: Filo de la especie (BIOTA). 

* `order`: Orden de la especie (BIOTA).

* `presence`: Presencia de la especie en las islas (BIOTA)

* `category`: Si la especie es nativa, protegida o introducida (BIOTA, CENTINELA y EXOS).

* `status`: Para las especies introducidas, el nivel en el que se encuntran de introducción (EXOS)

* `geometry`: Geometría para la transformación de esta base de datos que se encuentra en CSV a un archivo geoespacial (Ej. Shapefile).

* `categoria`: En caso de que la especie se encuentre en espacio natural protegido, la categoría del mismo, ej. Paisaje Protegido, Monumento Natural, Parque Nacional... (GRAFCAN).

* `nombre`: Nombre del Espacio Natrual Protegido (GRAFCAN).

* `codigo`: Código del Espacio Natural Protegido (GRAFCAN). 

* `NOMZEC`: Nombre de la Zona de Especial Conservación (ZEC), en caso de que el punto de la especie se encuentre en uno de ellos (GRAFCAN)

* `OBJECTID`: ID de la ZEC, en caso de que el punto de la especie se encuentre en uno de ellos (GRAFCAN) 

* `NUM_ZEC`: Número de la ZEC, en caso de que el punto de la especie se encuentre en uno de ellos (GRAFCAN). 

* `COD_ISLA`: Código de la Isla de la ZEC, en caso de que el punto de la especie se encuentre en uno de ellos (GRAFCAN).  

* `AREA`: Área la ZEC, en caso de que el punto de la especie se encuentre en uno de ellos (GRAFCAN).  

* `PERIMETER` Perímetro la ZEC, en caso de que el punto de la especie se encuentre en uno de ellos (GRAFCAN). 

* `HECTARES`: Hectáreas que ocupa la ZEC, en caso de que el punto de la especie se encuentre en uno de ellos (GRAFCAN). 

* `FEC_DECLAR`: Fecha de declaración la ZEC, en caso de que el punto de la especie se encuentre en uno de ellos (GRAFCAN). 

* `ISLA`: Isla de la zec, en caso de que el punto de la especie se encuentre en uno de ellos (GRAFCAN). 

* `AMBITO`: Si la ZEC es Terrestre / Marina (GRAFCAN).

* `COD_LIC`: Código `ES` de la ZEC (GRAFCAN). 

* `id_muni`: Identificador del Municipio (GRAFCAN). 

* `codmun_muni`: Código del Municipio (GRAFCAN)

* `municipio_muni`: Nombre del Municipio (GRAFCAN) 

* `isla_muni`: Isla del Municipio (GRAFCAN)
