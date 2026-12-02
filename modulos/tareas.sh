# Módulo de automatización de tareas (cron y at)

menu_tareas() {
    local op
    while true; do
        op=$(ui_menu "AUTOMATIZACIÓN DE TAREAS" \
            cron "Tareas cron (repetitivas)" \
            at   "Tareas at (una sola vez)") || return 0

        case "$op" in
            cron) tareas_menu_cron ;;
            at)   tareas_menu_at ;;
        esac
    done
}

# ==============================================================================
# CRON
# ==============================================================================

tareas_menu_cron() {
    local op
    while true; do
        op=$(ui_menu "TAREAS CRON" \
            ver   "Ver tareas cron programadas" \
            nueva "Programar nueva tarea cron") || return 0

        case "$op" in
            ver)   tareas_cron_ver ;;
            nueva) tareas_cron_nueva ;;
        esac
    done
}

tareas_cron_ver() {
    if [[ -f "$CRON_FIJAS" ]]; then
        ui_archivo "$CRON_FIJAS"
    else
        ui_mensaje "No existe $CRON_FIJAS todavía (ejecuta sudo ./instalar.sh)."
    fi

    if [[ -f "$CRON_USUARIO" ]]; then
        ui_archivo "$CRON_USUARIO"
    else
        ui_mensaje "Aún no hay tareas cron programadas desde el menú ($CRON_USUARIO)."
    fi
}

tareas_cron_nueva() {
    local comando horario campo linea
    local -a campos

    comando=$(ui_pedir "Comando o tarea a ejecutar (no uses el carácter %)") || return 0
    if [[ -z "$comando" ]]; then
        ui_error "El comando no puede estar vacío."
        return 0
    fi
    if [[ "$comando" == *%* ]]; then
        ui_error "El comando no puede contener '%' (cron lo toma como salto de línea)."
        return 0
    fi

    horario=$(ui_pedir "Horario (minuto hora día mes día-semana | ej: 30 9 1 12 *)") || return 0
    read -r -a campos <<< "$horario"

    if [[ "${#campos[@]}" -ne 5 ]]; then
        ui_error "Debes ingresar exactamente 5 campos separados por espacios (ej: 30 9 1 12 *)."
        return 0
    fi

    for campo in "${campos[@]}"; do
        if [[ ! "$campo" =~ ^[0-9*,/-]+$ ]]; then
            ui_error "Campo inválido '$campo'. Solo se permiten números y * , - /"
            return 0
        fi
    done

    linea="${campos[0]} ${campos[1]} ${campos[2]} ${campos[3]} ${campos[4]} root $comando"

    if printf '%s\n' "$linea" >> "$CRON_USUARIO"; then
        chmod 644 "$CRON_USUARIO" 2>/dev/null
        registrar tareas "Nueva tarea cron: $linea"
        ui_mensaje "Tarea cron guardada en $CRON_USUARIO: $linea"
    else
        ui_error "No se pudo guardar la tarea en $CRON_USUARIO."
    fi
}

# ==============================================================================
# AT
# ==============================================================================

tareas_menu_at() {
    local op
    while true; do
        op=$(ui_menu "TAREAS AT" \
            ver      "Ver tareas at pendientes" \
            detalle  "Ver detalle de una tarea at" \
            nueva    "Programar nueva tarea at" \
            ejemplos "Cargar tareas at de ejemplo") || return 0

        case "$op" in
            ver)      tareas_at_ver ;;
            detalle)  tareas_at_detalle ;;
            nueva)    tareas_at_nueva ;;
            ejemplos) tareas_at_ejemplos ;;
        esac
    done
}

tareas_at_ver() {
    requiere at at || return 0
    ui_comando atq
}

tareas_at_detalle() {
    local id
    requiere at at || return 0

    id=$(ui_pedir "Número de tarea at a revisar (consulta primero con Ver tareas)") || return 0
    if [[ ! "$id" =~ ^[0-9]+$ ]]; then
        ui_error "El número de tarea debe ser un entero positivo."
        return 0
    fi

    ui_comando at -c "$id"
}

tareas_at_ejemplos() {
    local err1 err2
    requiere at at || return 0

    if ! err1=$(echo "$BASE_DIR/tareas/pago_distribuidores.sh" | at now + 1 hour 2>&1); then
        ui_error "Error al programar ejemplo 1: $err1"
        return 0
    fi

    if ! err2=$(echo "wall 'Hacer corte de caja'" | at 23:00 2>&1); then
        ui_error "Error al programar ejemplo 2: $err2"
        return 0
    fi

    registrar tareas "Cargados 2 ejemplos de tareas at"
    ui_mensaje "Se cargaron las 2 tareas de ejemplo en at (pago en 1 hora y corte de caja a las 23:00)."
}

tareas_at_nueva() {
    local comando fecha hora salida
    requiere at at || return 0

    comando=$(ui_pedir "Comando o tarea a ejecutar") || return 0
    if [[ -z "$comando" ]]; then
        ui_error "El comando no puede estar vacío."
        return 0
    fi

    fecha=$(ui_pedir "Fecha de ejecución (AAAA-MM-DD, ej: $(date '+%Y-%m-%d'))") || return 0
    if [[ ! "$fecha" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]]; then
        ui_error "Formato de fecha inválido. Usa AAAA-MM-DD (ej: 2026-12-01)."
        return 0
    fi

    hora=$(ui_pedir "Hora de ejecución (HH:MM en 24h, ej: 18:30)") || return 0
    if [[ ! "$hora" =~ ^[0-9]{2}:[0-9]{2}$ ]]; then
        ui_error "Formato de hora inválido. Usa HH:MM (ej: 18:30)."
        return 0
    fi

    if salida=$(echo "$comando" | at "$hora" "$fecha" 2>&1); then
        registrar tareas "Nueva tarea at ($fecha $hora): $comando"
        ui_mensaje "Tarea at programada para $fecha a las $hora."
    else
        ui_error "No se pudo programar la tarea (fecha/hora inválida o ya pasada): $salida"
    fi
}
