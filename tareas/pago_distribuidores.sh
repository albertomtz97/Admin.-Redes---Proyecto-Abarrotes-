#!/bin/bash
source "$(dirname "$0")/../lib/comunes.sh"

if [[ ! -f "$CSV_USUARIOS" ]]; then
    registrar tareas "Error en pago_distribuidores: no existe $CSV_USUARIOS"
    exit 1
fi

fecha=$(date '+%Y-%m-%d')
pagados=0

while IFS=, read -r usuario rol telefono correo empresa monto || [[ -n "$usuario" ]]; do
    rol="${rol%$'\r'}"
    empresa="${empresa%$'\r'}"
    monto="${monto%$'\r'}"

    if [[ "$rol" == "proveedor" ]]; then
        csv_agregar "$CSV_PAGOS" "$fecha" "$usuario" "$empresa" "$monto" "semanal"
        pagados=$((pagados + 1))
    fi
done < <(tail -n +2 "$CSV_USUARIOS")

registrar tareas "Pago semanal a distribuidores ejecutado: $pagados proveedor(es) registrado(s)"
