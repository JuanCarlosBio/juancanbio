# Usaré la versión 24.04 de Ubuntu como base para mi contenedor
FROM ubuntu:24.04

# Para ello necesito las variables de entorno de LINUX
ARG DEBIAN_FRONTEND=noninteractive

# Instalar dependencias necesarias para R, python y otros paquetes
RUN apt-get update && apt-get install -y \
    wget \
    bzip2 \
    ca-certificates \
    libglib2.0-0 \
    vim \
    locales \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

RUN locale-gen en_US.UTF-8

ENV LANG=en_US.UTF-8
ENV LC_ALL=en_US.UTF-8

# Instalar Miniconda
RUN wget --quiet https://repo.anaconda.com/miniconda/Miniconda3-latest-Linux-x86_64.sh \
    -O /tmp/miniconda.sh && \
    bash /tmp/miniconda.sh -b -p /usr/miniconda3 && \
    rm /tmp/miniconda.sh

# Añadir Conda al PATH
ENV PATH="/usr/miniconda3/bin:${PATH}"

# Aceptar términos de servicio de Anaconda
RUN conda tos accept --override-channels --channel https://repo.anaconda.com/pkgs/main && \
    conda tos accept --override-channels --channel https://repo.anaconda.com/pkgs/r

# Fijar versión de Conda
RUN conda install -n base -y conda=26.10.0 && \
    conda clean -afy

# Copiar archivo de dependencias
COPY environments/env.yml /tmp/env.yml

# Crear entorno Conda
RUN conda env create -f /tmp/env.yml && \
    conda clean -afy

# Activar el entorno de Conda por defecto
ENV PATH="/usr/miniconda3/envs/species/bin:/usr/miniconda3/bin:${PATH}"

# Directorio de trabajo dentro del contenedor
WORKDIR /workspace

# Terminal predeterminada
CMD ["/bin/bash"]