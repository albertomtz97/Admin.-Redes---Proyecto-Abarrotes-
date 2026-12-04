#!/bin/bash
# ==========================================================
# pruebas/probar_dialogo.sh
# Pruebas de la interfaz de ventanas (lib/dialogo.sh) SIN dibujar
# nada: cambia dlg por un dialog falso que anota lo que recibió y
# contesta lo que la prueba le indique. Revisa que cada ui_* cumpla
# el mismo contrato que su versión de texto.
# No necesita root ni tener dialog instalado.
# Uso: ./pruebas/probar_dialogo.sh
# ==========================================================

set -Eeuo pipefail
source "$(dirname "$0")/lib_pruebas.sh"
source "$BASE_DIR/lib/dialogo.sh"
# Sin teclado: el dialog falso lee la entrada y no debe quedarse esperando
exec < /dev/null

FALSO_ARGS="$PRUEBA_DIR/dlg_args"
FALSO_ENTRADA="$PRUEBA_DIR/dlg_entrada"
FALSO_RESPUESTA=""
FALSO_CODIGO=0

# ------------------------------------------
# dlg (falso)
# Guarda sus argumentos (uno por línea), lo que le llegó por la
# entrada y, si es un visor (--textbox), el contenido del archivo;
# imprime FALSO_RESPUESTA y regresa FALSO_CODIGO.
# Recibe: las opciones de dialog
# Regresa: FALSO_CODIGO
# ------------------------------------------
dlg() {
    local -a args=("$@")
    local i
    printf '%s\n' "$@" > "$FALSO_ARGS"
    cat > "$FALSO_ENTRADA"
    for i in "${!args[@]}"; do
        [[ "${args[i]}" == --textbox ]] && cat -- "${args[i + 1]}" > "$FALSO_ENTRADA"
    done
    [[ -n "$FALSO_RESPUESTA" ]] && printf '%s\n' "$FALSO_RESPUESTA"
    return "$FALSO_CODIGO"
}

# dlg_pantalla falso: la prueba no tiene terminal
dlg_pantalla() { printf '20 76\n'; }

# ------------------------------------------
# responder
# Indica qué contestará el dialog falso en la siguiente llamada.
# Recibe: $1 texto a imprimir, $2 (opcional) código, 0 por omisión
# Regresa: 0
# ------------------------------------------
responder() { FALSO_RESPUESTA="$1"; FALSO_CODIGO="${2:-0}"; }

# ------------------------------------------
# recibio
# Revisa que el dialog falso haya recibido un argumento exacto.
# Recibe: $1 argumento
# Regresa: 0 si lo recibió, 1 si no
# ------------------------------------------
recibio() { grep -qxF -- "$1" "$FALSO_ARGS"; }

printf '== Tamaño de los avisos ==\n'
verificar_igual "dlg_alto de una línea corta" "5" "$(dlg_alto "Hecho")"
verificar_igual "dlg_alto crece con el texto largo" "7" "$(dlg_alto "$(printf '%0.sx' {1..120})")"
verificar_igual "dlg_alto cuenta los saltos de línea" "7" "$(dlg_alto $'uno\ndos\ntres')"

printf '\n== ui_menu ==\n'
responder "2"
verificar_igual "ui_menu traduce el número a la etiqueta" "dos" "$(ui_menu "Prueba" uno "Uno" dos "Dos")"
verificar "ui_menu numera las opciones" recibio "2"
verificar "ui_menu manda el texto de cada opción" recibio "Dos"
verificar "ui_menu usa Volver por omisión" recibio "Volver"
responder "" 1
esperar_falla "ui_menu con Volver regresa 1" ui_menu "Prueba" uno "Uno"
responder "" 255
esperar_falla "ui_menu con Esc regresa 1" ui_menu "Prueba" uno "Uno"
responder "7"
esperar_falla "ui_menu con número fuera de rango regresa 1" ui_menu "Prueba" uno "Uno"
responder "1"
UI_TEXTO_CERO="Salir" ui_menu "Principal" gestion "Gestión" > /dev/null
verificar "ui_menu usa UI_TEXTO_CERO en el botón" recibio "Salir"

printf '\n== Datos y confirmación ==\n'
responder "hola"
verificar_igual "ui_pedir devuelve lo escrito" "hola" "$(ui_pedir "Dato")"
ui_pedir "Dato" "5" > /dev/null
verificar_igual "ui_pedir pone el valor inicial al final" "5" "$(tail -n 1 "$FALSO_ARGS")"
responder ""
esperar_falla "ui_pedir vacío regresa 1" ui_pedir "Dato"
responder "" 1
esperar_falla "ui_pedir con Cancelar regresa 1" ui_pedir "Dato"
responder "secreta"
verificar_igual "ui_password devuelve lo escrito" "secreta" "$(ui_password "Contraseña")"
verificar "ui_password usa el cuadro de contraseña" recibio "--passwordbox"
responder "" 0
verificar "ui_confirmar con Sí" ui_confirmar "¿Seguro?"
verificar "ui_confirmar marca No por omisión" recibio "--defaultno"
responder "" 1
esperar_falla "ui_confirmar con No" ui_confirmar "¿Seguro?"
verificar "ui_mensaje regresa 0 aunque presionen Esc" ui_mensaje "Aviso"
verificar "ui_error regresa 0 aunque presionen Esc" ui_error "Falla"
responder "" 0
verificar "ui_pausa no espera" ui_pausa

printf '\n== Archivos, tablas y comandos ==\n'
printf 'usuario,rol,correo\r\nana,compradores,\r\nluis,empleados,l@x.mx\r\n' > "$PRUEBA_DIR/tabla.csv"
ui_tabla_csv "$PRUEBA_DIR/tabla.csv"
verificar_igual "ui_tabla_csv alinea las columnas y quita los \\r" \
    "$(tr -d '\r' < "$PRUEBA_DIR/tabla.csv" | column -t -s,)" "$(cat "$FALSO_ENTRADA")"
esperar_falla "ui_tabla_csv con archivo inexistente" ui_tabla_csv "$PRUEBA_DIR/no_existe.csv"

printf 'línea 1\nlínea 2\n' > "$PRUEBA_DIR/texto.txt"
ui_archivo "$PRUEBA_DIR/texto.txt"
verificar_igual "ui_archivo muestra el contenido" "$(cat "$PRUEBA_DIR/texto.txt")" "$(cat "$FALSO_ENTRADA")"
esperar_falla "ui_archivo con archivo inexistente" ui_archivo "$PRUEBA_DIR/no_existe.txt"

ui_comando printf 'salida\n'
verificar_igual "ui_comando muestra la salida del comando" "salida" "$(cat "$FALSO_ENTRADA")"
ui_comando sh -c 'echo fallo >&2; exit 3' && codigo=0 || codigo=$?
verificar_igual "ui_comando regresa el código del comando" "3" "$codigo"
verificar_igual "ui_comando también muestra los errores" "fallo" "$(cat "$FALSO_ENTRADA")"
ui_comando true
verificar "ui_comando avisa si no hubo salida" recibio "El comando terminó sin mostrar nada."

resumen
