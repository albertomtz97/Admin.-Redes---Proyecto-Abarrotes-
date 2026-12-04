#!/bin/bash
# ==========================================================
# modulos/gestion.sh
# Módulo Gestión: usuarios, grupos y procesos de la tienda.
# Requiere: lib/comunes.sh cargado antes.
# ==========================================================

# ------------------------------------------
# menu_gestion
# Menú del módulo. menu.sh lo llama al elegir la opción.
# Recibe: nada
# Regresa: 0 al volver al menú principal
# ------------------------------------------
menu_gestion() {
    local opcion
    while true; do
        opcion=$(ui_menu "GESTIÓN" \
            usuarios "Usuarios" \
            grupos "Grupos" \
            procesos "Procesos") || return 0
        case "$opcion" in
            usuarios) gestion_menu_usuarios ;;
            grupos) gestion_menu_grupos ;;
            procesos) gestion_menu_procesos ;;
        esac
    done
}

# ------------------------------------------
# gestion_menu_usuarios
# Submenú de usuarios: alta, baja y consulta.
# Recibe: nada
# Regresa: 0
# ------------------------------------------
gestion_menu_usuarios() {
    local opcion
    while true; do
        opcion=$(ui_menu "USUARIOS" \
            agregar "Alta de usuario" \
            borrar "Baja de usuario" \
            consultar "Consulta de usuarios") || return 0
        case "$opcion" in
            agregar) gestion_pantalla_agregar_usuario ;;
            borrar) gestion_pantalla_borrar_usuario ;;
            consultar) ui_tabla_csv "$CSV_USUARIOS" ;;
        esac
    done
}

# ------------------------------------------
# gestion_menu_grupos
# Submenú de grupos: alta, baja y consulta.
# Recibe: nada
# Regresa: 0
# ------------------------------------------
gestion_menu_grupos() {
    local opcion
    while true; do
        opcion=$(ui_menu "GRUPOS" \
            agregar "Alta de grupo" \
            borrar "Baja de grupo" \
            consultar "Consulta de grupos") || return 0
        case "$opcion" in
            agregar) gestion_pantalla_agregar_grupo ;;
            borrar) gestion_pantalla_borrar_grupo ;;
            consultar) ui_comando gestion_listar_grupos ;;
        esac
    done
}

# ------------------------------------------
# gestion_menu_procesos
# Submenú de procesos: por usuario activo y del sistema.
# Recibe: nada
# Regresa: 0
# ------------------------------------------
gestion_menu_procesos() {
    local opcion
    while true; do
        opcion=$(ui_menu "PROCESOS" \
            usuario "Procesos por usuario activo" \
            sistema "Procesos del sistema") || return 0
        case "$opcion" in
            usuario) gestion_pantalla_procesos_usuario ;;
            sistema) gestion_mostrar_procesos ps -ef ;;
        esac
    done
}

# ==========================================================
# Usuarios
# ==========================================================

# ------------------------------------------
# gestion_pantalla_agregar_usuario
# PANTALLA: pide nombre, rol, teléfono, correo (opcional)
# (y empresa/monto si es proveedor),
# crea la cuenta, le pone contraseña y la guarda en el CSV.
# Recibe: nada
# Regresa: 0
# ------------------------------------------
gestion_pantalla_agregar_usuario() {
    local usuario rol grupo telefono correo empresa="N/A" monto="N/A"
    usuario=$(ui_pedir "Nombre de usuario") || return 0
    if ! validar_usuario "$usuario"; then
        ui_error "Nombre inválido: usa minúsculas, números, _ o - (empieza con letra o _)."
        return 0
    fi
    if id "$usuario" &>/dev/null; then
        ui_error "El usuario $usuario ya existe."
        return 0
    fi

    rol=$(ui_menu "ROL DE $usuario" \
        comprador "Comprador" \
        proveedor "Proveedor" \
        empleado "Empleado") || return 0
    case "$rol" in
        comprador) grupo=compradores ;;
        proveedor) grupo=proveedores ;;
        empleado) grupo=empleados ;;
    esac

    telefono=$(ui_pedir "Teléfono (10 dígitos)") || return 0
    if ! validar_telefono "$telefono"; then
        ui_error "Teléfono inválido: escribe 10 dígitos, sin espacios ni guiones."
        return 0
    fi
    # El correo es opcional: con Enter se queda en N/A
    correo=$(ui_pedir "Correo (Enter si no tiene)" "N/A") || return 0
    if [[ "$correo" != N/A ]] && ! validar_correo "$correo"; then
        ui_error "Correo inválido (ej. ventas@lala.com.mx)."
        return 0
    fi

    if [[ "$rol" == proveedor ]]; then
        empresa=$(ui_pedir "Empresa") || return 0
        if ! validar_campo "$empresa"; then
            ui_error "La empresa no puede tener comas."
            return 0
        fi
        monto=$(ui_pedir "Monto de pago semanal") || return 0
        if ! validar_monto "$monto"; then
            ui_error "Monto inválido (ej. 1500 o 1500.50)."
            return 0
        fi
    fi

    if ! gestion_crear_grupo "$grupo" "Grupo de rol $grupo"; then
        ui_error "No se pudo crear el grupo $grupo."
        return 0
    fi
    if ! useradd -m -G "$grupo" "$usuario"; then
        ui_error "useradd falló; no se creó $usuario."
        return 0
    fi
    # Sin contraseña la cuenta no sirve: si passwd falla, se deshace todo
    if ! passwd "$usuario"; then
        userdel -r "$usuario" &>/dev/null
        ui_error "No se puso la contraseña; se canceló la creación de $usuario."
        return 0
    fi
    if ! csv_agregar "$CSV_USUARIOS" "$usuario" "$rol" "$telefono" "$correo" "$empresa" "$monto"; then
        ui_error "La cuenta $usuario se creó, pero no se pudo guardar en el CSV."
        return 0
    fi
    registrar gestion "Usuario agregado: $usuario ($rol)"
    ui_mensaje "Usuario $usuario creado como $rol (grupo $grupo)."
}

# ------------------------------------------
# gestion_pantalla_borrar_usuario
# PANTALLA: borra una cuenta registrada en el CSV (nunca root
# ni la cuenta de quien usa el sistema), con su carpeta /home.
# Recibe: nada
# Regresa: 0
# ------------------------------------------
gestion_pantalla_borrar_usuario() {
    local usuario
    usuario=$(ui_pedir "Usuario a borrar") || return 0
    if [[ "$usuario" == root || "$usuario" == "${SUDO_USER-}" ]]; then
        ui_error "No se permite borrar a $usuario."
        return 0
    fi
    if ! csv_existe "$CSV_USUARIOS" 1 "$usuario"; then
        ui_error "$usuario no está registrado en el sistema de la tienda."
        return 0
    fi
    ui_confirmar "¿Borrar a $usuario y su carpeta?" || return 0

    userdel -r "$usuario"
    # userdel -r puede dar error solo por avisos (ej. sin buzón de correo); lo que importa es si la cuenta ya no existe
    if id "$usuario" &>/dev/null; then
        ui_error "userdel falló; $usuario sigue existiendo."
        return 0
    fi
    csv_quitar "$CSV_USUARIOS" 1 "$usuario"
    registrar gestion "Usuario borrado: $usuario"
    ui_mensaje "Usuario $usuario borrado."
}

# ==========================================================
# Grupos
# ==========================================================

# ------------------------------------------
# gestion_crear_grupo
# LÓGICA: crea el grupo en Linux y lo anota en el CSV si falta.
# No pregunta nada (la usa instalar.sh para los grupos de rol).
# Si ya existía todo, termina bien sin repetir filas.
# Recibe: $1 grupo, $2 descripción
# Regresa: 0 si quedó creado, 1 si falló
# ------------------------------------------
gestion_crear_grupo() {
    local grupo="$1" descripcion="$2"
    validar_usuario "$grupo" || return 1
    validar_campo "$descripcion" || return 1
    if ! getent group "$grupo" >/dev/null; then
        groupadd "$grupo" || return 1
    fi
    if ! csv_existe "$CSV_GRUPOS" 1 "$grupo"; then
        csv_agregar "$CSV_GRUPOS" "$grupo" "$descripcion" "$(date +%F)" || return 1
        registrar gestion "Grupo creado: $grupo"
    fi
    return 0
}

# ------------------------------------------
# gestion_pantalla_agregar_grupo
# PANTALLA: pide nombre y descripción y llama a gestion_crear_grupo.
# Recibe: nada
# Regresa: 0
# ------------------------------------------
gestion_pantalla_agregar_grupo() {
    local grupo descripcion
    grupo=$(ui_pedir "Nombre del grupo") || return 0
    if ! validar_usuario "$grupo"; then
        ui_error "Nombre inválido: usa minúsculas, números, _ o - (empieza con letra o _)."
        return 0
    fi
    if csv_existe "$CSV_GRUPOS" 1 "$grupo"; then
        ui_error "El grupo $grupo ya está registrado."
        return 0
    fi
    descripcion=$(ui_pedir "Descripción") || return 0
    if gestion_crear_grupo "$grupo" "$descripcion"; then
        ui_mensaje "Grupo $grupo creado."
    else
        ui_error "No se pudo crear el grupo (la descripción no puede tener comas)."
    fi
}

# ------------------------------------------
# gestion_pantalla_borrar_grupo
# PANTALLA: borra un grupo registrado en el CSV (nunca los 3 de rol).
# Recibe: nada
# Regresa: 0
# ------------------------------------------
gestion_pantalla_borrar_grupo() {
    local grupo
    grupo=$(ui_pedir "Grupo a borrar") || return 0
    case "$grupo" in
        compradores|proveedores|empleados)
            ui_error "$grupo es un grupo de rol; no se puede borrar."
            return 0 ;;
    esac
    if ! csv_existe "$CSV_GRUPOS" 1 "$grupo"; then
        ui_error "$grupo no está registrado en el sistema de la tienda."
        return 0
    fi
    ui_confirmar "¿Borrar el grupo $grupo?" || return 0
    if ! groupdel "$grupo"; then
        ui_error "groupdel falló; el grupo $grupo no se borró."
        return 0
    fi
    csv_quitar "$CSV_GRUPOS" 1 "$grupo"
    registrar gestion "Grupo borrado: $grupo"
    ui_mensaje "Grupo $grupo borrado."
}

# ------------------------------------------
# gestion_listar_grupos
# Imprime cada grupo del CSV con su descripción y sus miembros
# (los toma de getent group).
# Recibe: nada
# Regresa: 0
# ------------------------------------------
gestion_listar_grupos() {
    local grupo descripcion fecha miembros
    printf '%-20s %-30s %s\n' "GRUPO" "DESCRIPCIÓN" "MIEMBROS"
    while IFS=, read -r grupo descripcion fecha; do
        miembros=$(getent group "$grupo" | cut -d: -f4)
        printf '%-20s %-30s %s\n' "$grupo" "$descripcion" "${miembros:-(sin miembros)}"
    done < <(tail -n +2 "$CSV_GRUPOS" 2>/dev/null)
}

# ==========================================================
# Procesos (solo consultan, no cambian nada)
# ==========================================================

# ------------------------------------------
# gestion_pantalla_procesos_usuario
# PANTALLA: muestra quién tiene sesión, pide un usuario y
# muestra sus procesos.
# Recibe: nada
# Regresa: 0
# ------------------------------------------
gestion_pantalla_procesos_usuario() {
    local usuario
    ui_comando who
    usuario=$(ui_pedir "¿De qué usuario quieres ver los procesos?") || return 0
    if ! id "$usuario" &>/dev/null; then
        ui_error "El usuario $usuario no existe."
        return 0
    fi
    gestion_mostrar_procesos ps -u "$usuario" -o user,pid,%cpu,%mem,etime,cmd
}

# ------------------------------------------
# gestion_mostrar_procesos
# Corre el comando ps dado y muestra su salida con scroll (q = salir).
# Recibe: el comando y sus argumentos
# Regresa: 0
# ------------------------------------------
gestion_mostrar_procesos() {
    local temporal
    temporal=$(mktemp) || { ui_error "No se pudo crear un archivo temporal."; return 0; }
    "$@" > "$temporal"
    ui_archivo "$temporal"
    rm -f "$temporal"
}
