#!/bin/bash
# ==========================================================
# lib/dialogo.sh
# Interfaz con ventanas dentro de la terminal (programa dialog):
# menús con flechas, cuadros para escribir, confirmaciones y
# visores con scroll. Funciona también por SSH y sin escritorio.
# Vuelve a definir las funciones ui_* de lib/comunes.sh con el mismo
# contrato (mismos argumentos, misma salida por stdout y mismos
# códigos de regreso), así los módulos funcionan igual sin cambios.
# La carga menu.sh solo si existe dialog y hay terminal (ver
# base_elegir_interfaz); si no, se queda la versión de texto.
# Solo define variables y funciones; no ejecuta nada al cargarse.
# ==========================================================

DLG_TITULO="Tienda de Abarrotes"
DLG_FONDO="TIENDA DE ABARROTES · Administración del servidor · usuario: ${SUDO_USER:-${USER:-root}}"

# ==========================================================
# Auxiliares
# ==========================================================

# ------------------------------------------
# dlg
# Ejecuta dialog con el fondo y el título del sistema. La ventana se
# dibuja en la terminal (/dev/tty) y la respuesta sale por stdout,
# así se puede capturar con $(...). La entrada estándar pasa tal cual
# (sirve para mandarle texto a --programbox).
# Recibe: las opciones de dialog (ej. --msgbox "Hola" 0 0); un
#         --title posterior reemplaza al del sistema
# Regresa: lo que contesta dialog y su código (0 = Aceptar/Sí,
#          1 = Cancelar/No/Volver, 255 = tecla Esc)
# ------------------------------------------
dlg() {
    dialog --backtitle "$DLG_FONDO" --title " $DLG_TITULO " "$@" 2>&1 > /dev/tty
}

# ------------------------------------------
# dlg_pantalla
# Calcula el tamaño para los visores de texto: casi toda la terminal,
# dejando libre el encabezado de arriba.
# Recibe: nada
# Regresa: imprime "alto ancho"
# ------------------------------------------
dlg_pantalla() {
    local filas=24 columnas=80
    read -r filas columnas < <(stty size < /dev/tty 2> /dev/null) || true
    printf '%d %d\n' "$(( ${filas:-24} - 6 ))" "$(( ${columnas:-80} - 6 ))"
}

# ------------------------------------------
# dlg_alto
# Calcula el alto de un aviso de 64 columnas de ancho según su texto
# (dialog no lo calcula bien cuando el ancho es fijo).
# Recibe: $1 texto
# Regresa: imprime el alto
# ------------------------------------------
dlg_alto() {
    local linea lineas=0
    while IFS= read -r linea; do
        lineas=$(( lineas + 1 + ${#linea} / 56 ))
    done <<< "${1-}"
    printf '%d\n' "$(( lineas + 4 ))"
}

# ==========================================================
# Pantallas (mismo contrato que en lib/comunes.sh)
# ==========================================================

# ------------------------------------------
# ui_pausa
# Cada ventana ya espera a que el usuario presione su botón, así que
# no hay nada que esperar.
# Recibe: nada
# Regresa: 0
# ------------------------------------------
ui_pausa() {
    return 0
}

# ------------------------------------------
# ui_menu
# Muestra un menú y devuelve la etiqueta elegida. Se elige con las
# flechas y Enter, o con el número de la opción.
# Recibe: $1 título, luego pares: etiqueta "texto" etiqueta "texto" ...
#         (opcional) variable UI_TEXTO_CERO para el botón de volver
# Regresa: imprime la etiqueta elegida y regresa 0;
#          regresa 1 si elige Volver/Salir o presiona Esc
# ------------------------------------------
ui_menu() {
    local titulo="$1"; shift
    local -a etiquetas=() filas=()
    local numero
    while (( $# >= 2 )); do
        etiquetas+=("$1")
        filas+=("${#etiquetas[@]}" "$2")
        shift 2
    done
    numero=$(dlg --ok-label "Abrir" --cancel-label "$UI_TEXTO_CERO" \
        --menu "$titulo" 0 64 0 "${filas[@]}") || return 1
    [[ "$numero" =~ ^[0-9]+$ ]] && (( numero >= 1 && numero <= ${#etiquetas[@]} )) || return 1
    printf '%s\n' "${etiquetas[numero - 1]}"
}

# ------------------------------------------
# ui_pedir
# Pide un dato en un cuadro de texto.
# Recibe: $1 etiqueta, $2 (opcional) valor inicial ya escrito
# Regresa: imprime el valor y regresa 0; 1 si cancela o queda vacío
# ------------------------------------------
ui_pedir() {
    local etiqueta="$1" inicial="${2-}" valor
    valor=$(dlg --ok-label "Aceptar" --cancel-label "Cancelar" \
        --inputbox "$etiqueta" 0 64 "$inicial") || return 1
    [[ -z "$valor" ]] && return 1
    printf '%s\n' "$valor"
}

# ------------------------------------------
# ui_password
# Pide una contraseña; se ven asteriscos en lugar de las letras.
# Recibe: $1 etiqueta
# Regresa: imprime la contraseña y regresa 0; 1 si cancela o queda vacía
# ------------------------------------------
ui_password() {
    local valor
    valor=$(dlg --ok-label "Aceptar" --cancel-label "Cancelar" \
        --insecure --passwordbox "$1" 0 64) || return 1
    [[ -z "$valor" ]] && return 1
    printf '%s\n' "$valor"
}

# ------------------------------------------
# ui_confirmar
# Pregunta sí o no.
# Recibe: $1 pregunta
# Regresa: 0 si elige "Sí", 1 en cualquier otro caso
# ------------------------------------------
ui_confirmar() {
    dlg --yes-label "Sí" --no-label "No" --defaultno --yesno "$1" "$(dlg_alto "$1")" 64
}

# ------------------------------------------
# ui_mensaje
# Muestra un aviso y espera a que presione Aceptar.
# Recibe: $1 texto
# Regresa: 0
# ------------------------------------------
ui_mensaje() {
    dlg --ok-label "Aceptar" --msgbox "$1" "$(dlg_alto "$1")" 64 || true
    return 0
}

# ------------------------------------------
# ui_error
# Muestra un error (con "ERROR" en rojo) y espera Aceptar.
# Recibe: $1 texto
# Regresa: 0
# ------------------------------------------
ui_error() {
    dlg --title " Error " --colors --ok-label "Aceptar" \
        --msgbox "\\Z1\\ZbERROR:\\Zn $1" "$(dlg_alto "ERROR: $1")" 64 || true
    return 0
}

# ------------------------------------------
# ui_archivo
# Muestra un archivo en un visor con scroll (flechas, RePág, AvPág).
# Recibe: $1 ruta
# Regresa: 0 si lo mostró, 1 si no existe
# ------------------------------------------
ui_archivo() {
    local ruta="$1" alto ancho
    if [[ ! -f "$ruta" ]]; then
        ui_error "No existe el archivo $ruta"
        return 1
    fi
    read -r alto ancho < <(dlg_pantalla)
    dlg --title " $(basename "$ruta") " --exit-label "Volver" \
        --textbox "$ruta" "$alto" "$ancho" || true
    return 0
}

# ------------------------------------------
# ui_tabla_csv
# Muestra un CSV como tabla alineada en el visor con scroll.
# Recibe: $1 ruta del CSV
# Regresa: 0 si lo mostró, 1 si no existe
# ------------------------------------------
ui_tabla_csv() {
    local ruta="$1" temporal alto ancho
    if [[ ! -f "$ruta" ]]; then
        ui_error "No existe el archivo $ruta"
        return 1
    fi
    temporal=$(mktemp) || { ui_error "No se pudo crear un archivo temporal."; return 1; }
    tr -d '\r' < "$ruta" | column -t -s, > "$temporal"
    read -r alto ancho < <(dlg_pantalla)
    dlg --title " $(basename "$ruta") " --exit-label "Volver" \
        --textbox "$temporal" "$alto" "$ancho" || true
    rm -f "$temporal"
    return 0
}

# ------------------------------------------
# ui_comando
# Ejecuta un comando y muestra su salida (y sus errores) mientras
# corre (sirve para ver el avance de nmap); al terminar la muestra
# completa en el visor con scroll.
# Recibe: el comando y sus argumentos (puede ser una función)
# Regresa: el código de salida del comando
# ------------------------------------------
ui_comando() {
    local codigo temporal alto ancho
    temporal=$(mktemp) || { ui_error "No se pudo crear un archivo temporal."; return 1; }
    read -r alto ancho < <(dlg_pantalla)
    "$@" 2>&1 < /dev/null | tee "$temporal" |
        dlg --title " $* " --progressbox "$alto" "$ancho"
    codigo="${PIPESTATUS[0]}"
    if [[ -s "$temporal" ]]; then
        dlg --title " $* " --exit-label "Volver" \
            --textbox "$temporal" "$alto" "$ancho" || true
    else
        ui_mensaje "El comando terminó sin mostrar nada."
    fi
    rm -f "$temporal"
    return "$codigo"
}
