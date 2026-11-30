#!/bin/bash
# ==========================================================
# modulos/respaldo.sh
# Módulo de respaldo: tar + gzip, tar + bzip2 y rsync.
# Requiere: lib/comunes.sh cargado antes.
# ==========================================================

# ------------------------------------------
# menu_respaldo
# Menú del módulo. menu.sh lo llama al elegir la opción.
# Recibe: nada
# Regresa: 0 al volver al menú principal
# ------------------------------------------
menu_respaldo() {
    local opcion
    while true; do
        opcion=$(ui_menu "RESPALDO DE LA INFORMACIÓN" \
            gzip "Respaldo tar + gzip (.tar.gz)" \
            bzip2 "Respaldo tar + bzip2 (.tar.bz2)" \
            rsync "Sincronizar con rsync") || return 0

        case "$opcion" in
            gzip) respaldo_pantalla_tar "gz" ;;
            bzip2) respaldo_pantalla_tar "bz2" ;;
            rsync) respaldo_pantalla_rsync ;;
        esac
    done
}

# ------------------------------------------
# respaldo_validar_rutas
# Revisa origen y destino, los normaliza con realpath y crea el
# destino si falta. Si algo está mal, avisa con ui_error.
# Recibe: $1 origen escrito, $2 destino escrito,
#         $3 y $4 nombres de las variables donde dejar las rutas limpias
# Regresa: 0 si las rutas sirven, 1 si no
# ------------------------------------------
respaldo_validar_rutas() {
    local origen_raw="$1"
    local destino_raw="$2"
    local -n ref_origen="$3"
    local -n ref_destino="$4"

    [[ "$origen_raw" == /* && "$destino_raw" == /* ]] || {
        ui_error "Ambas rutas deben empezar con /."
        return 1
    }
    [[ -d "$origen_raw" ]] || {
        ui_error "La carpeta de origen no existe: $origen_raw"
        return 1
    }

    ref_origen=$(realpath "$origen_raw" 2>/dev/null) || {
        ui_error "No se pudo resolver la ruta de origen: $origen_raw"
        return 1
    }
    ref_destino=$(realpath -m "$destino_raw" 2>/dev/null) || {
        ui_error "No se pudo resolver la ruta de destino: $destino_raw"
        return 1
    }

    [[ "$ref_origen" != "/" ]] || {
        ui_error "No se permite respaldar la raíz / directamente."
        return 1
    }
    [[ "$ref_destino" != "$ref_origen" && "$ref_destino/" != "$ref_origen/"* ]] || {
        ui_error "El destino no puede ser la misma carpeta de origen ni estar dentro de ella."
        return 1
    }

    mkdir -p "$ref_destino" 2>/dev/null || {
        ui_error "No se pudo crear la carpeta de destino: $ref_destino"
        return 1
    }
    return 0
}

# ------------------------------------------
# respaldo_crear_tar
# LÓGICA: crea <destino>/<carpeta>_<fecha>.tar.gz o .tar.bz2
# (solo root puede leerlo). Si tar falla, borra el archivo a medias.
# Recibe: $1 origen, $2 destino (ya validados), $3 formato gz|bz2
# Regresa: 0 si se creó, 1 si falló
# ------------------------------------------
respaldo_crear_tar() {
    local origen="$1"
    local destino="$2"
    local formato="$3"
    local flag_comp ext archivo rc

    case "$formato" in
        gz)  flag_comp="z"; ext="tar.gz" ;;
        bz2) flag_comp="j"; ext="tar.bz2" ;;
        *)   return 1 ;;
    esac

    archivo="$destino/$(basename "$origen")_$(date '+%Y%m%d_%H%M%S').$ext"
    rc=0
    (
        umask 077
        tar "-c${flag_comp}f" "$archivo" -C "$(dirname "$origen")" "$(basename "$origen")"
    ) || rc=$?

    if (( rc != 0 )); then
        rm -f "$archivo"
        return 1
    fi

    printf '\n' >&2
    ls -lh "$archivo" >&2
    registrar respaldo "Respaldo $ext creado en $archivo desde $origen"
    return 0
}

# ------------------------------------------
# respaldo_pantalla_tar
# PANTALLA: pide carpeta y destino y crea el respaldo tar.
# Recibe: $1 formato gz|bz2
# Regresa: 0
# ------------------------------------------
respaldo_pantalla_tar() {
    local formato="$1"
    local origen_in destino_in origen destino

    origen_in=$(ui_pedir "Carpeta a respaldar (ruta completa)" "$DATOS_DIR") || return 0
    destino_in=$(ui_pedir "Ruta donde guardar el respaldo" "$RESPALDOS_DIR") || return 0

    respaldo_validar_rutas "$origen_in" "$destino_in" origen destino || return 0

    if respaldo_crear_tar "$origen" "$destino" "$formato"; then
        ui_mensaje "Respaldo completado correctamente."
    else
        ui_error "Falló la creación del respaldo."
    fi
}

# ------------------------------------------
# respaldo_pantalla_rsync
# PANTALLA: pide carpeta y destino y copia el contenido con
# rsync -av (sin --delete; al repetir solo copia lo que cambió).
# Recibe: nada
# Regresa: 0
# ------------------------------------------
respaldo_pantalla_rsync() {
    local origen_in destino_in origen destino

    origen_in=$(ui_pedir "Carpeta a respaldar (ruta completa)" "$DATOS_DIR") || return 0
    destino_in=$(ui_pedir "Ruta donde guardar el respaldo" "$RESPALDOS_DIR") || return 0

    respaldo_validar_rutas "$origen_in" "$destino_in" origen destino || return 0

    printf '\n' >&2
    if rsync -av -- "$origen/" "$destino/" >&2; then
        registrar respaldo "Sincronización rsync completada de $origen/ a $destino/"
        ui_mensaje "Sincronización rsync completada."
    else
        ui_error "Falló la sincronización con rsync."
    fi
}
