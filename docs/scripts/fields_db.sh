#!/usr/bin/env bash

dp_path="data/processed/db/species_data_base.csv"

if [[ -f $dp_path ]]; then
    echo "## Número de campos de la base de datos: $(head -n 1 "$dp_path" | sed 's/\,/\n/g' | wc -l) hasta el momento"
    echo ""
    head -n 1 "$dp_path" | sed 's/\,/\n/g'
else
    echo "El archivo no existe; comprueba que el workflow se haya ejecutado"
fi
