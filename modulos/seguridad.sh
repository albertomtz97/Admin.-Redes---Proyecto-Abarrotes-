#!/usr/bin/env bash
# ==============================================================================
# Módulo: Seguridad (Monitoreo de red y servicios)
# Ubicación: modulos/seguridad.sh
# Rama: gonzalo/seguridad
# Herramientas: Nagios, Wireshark, nmap
# ==============================================================================

# Menú principal del módulo Seguridad
menu_seguridad() {
    local op
    while true; do
        op=$(ui_menu "SEGURIDAD" \
            monitoreo "Monitoreo") || return 0

        case "$op" in
            monitoreo)
                seguridad_monitoreo
                ;;
        esac
    done
}

# Submenú con las 3 herramientas de monitoreo obligatorias
seguridad_monitoreo() {
    local op
    while true; do
        op=$(ui_menu "SEGURIDAD - MONITOREO" \
            nagios "Nagios (Estado de equipos y servicios)" \
            wireshark "Wireshark (Captura de paquetes en vivo)" \
            nmap "nmap (Escaneo de red y puertos)") || return 0

        case "$op" in
            nagios)
                seguridad_nagios
                ;;
            wireshark)
                seguridad_wireshark
                ;;
            nmap)
                seguridad_nmap
                ;;
        esac
    done
}

# 1. Nagios: inicia servicios web/monitoreo y abre la interfaz en el navegador
seguridad_nagios() {
    if ! systemctl start httpd php-fpm nagios; then
        ui_error "No se pudieron iniciar los servicios de Nagios (httpd, php-fpm, nagios). Revisa con: systemctl status httpd php-fpm nagios"
        return 0
    fi

    if ! abrir_como_usuario xdg-open http://localhost/nagios; then
        ui_mensaje "Servicios iniciados, pero no se pudo abrir el navegador (sin escritorio). Abre manualmente: http://localhost/nagios (usuario: nagiosadmin)"
    else
        ui_mensaje "Nagios abierto en http://localhost/nagios — Inicia sesión con usuario 'nagiosadmin' y la contraseña que definiste en instalar.sh."
    fi

    registrar seguridad "Nagios abierto"
}

# 2. Wireshark: detecta interfaz por defecto y abre capturando en vivo
seguridad_wireshark() {
    requiere wireshark wireshark || return 0

    local interfaz
    interfaz=$(ip route show default | awk '{for (i=1; i<NF; i++) if ($i=="dev") {print $(i+1); exit}}')

    if [[ -z "$interfaz" ]]; then
        ui_error "No se detectó conexión de red (no hay interfaz con ruta por defecto)."
        return 0
    fi

    if ! abrir_como_usuario wireshark -i "$interfaz" -k; then
        ui_error "No se pudo abrir Wireshark. Se necesita ejecutar el menú desde el escritorio gráfico (revisa logs/gui.log)."
        return 0
    fi

    registrar seguridad "Wireshark abierto capturando en interfaz $interfaz"
    ui_mensaje "Wireshark iniciado capturando en vivo en la interfaz: $interfaz"
}

# 3. nmap: 5 opciones de escaneo con validación de objetivo y avance cada 5s
seguridad_nmap() {
    requiere nmap nmap || return 0

    local op parametro descripcion objetivo
    while true; do
        op=$(ui_menu "MONITOREO - ESCANEO CON NMAP" \
            equipos "Equipos conectados (-sn)" \
            puertos "Puertos abiertos (--open)" \
            versiones "Versiones de servicios (-sV)" \
            so "Sistema operativo (-O)" \
            completo "Completo, tarda más (-A)") || return 0

        case "$op" in
            equipos)
                parametro="-sn"
                descripcion="Equipos conectados"
                ;;
            puertos)
                parametro="--open"
                descripcion="Puertos abiertos"
                ;;
            versiones)
                parametro="-sV"
                descripcion="Versiones de servicios"
                ;;
            so)
                parametro="-O"
                descripcion="Sistema operativo"
                ;;
            completo)
                parametro="-A"
                descripcion="Escaneo completo"
                ;;
        esac

        objetivo=$(ui_pedir "IP o red a escanear (ej. localhost o 192.168.1.0/24)") || continue

        if [[ ! "$objetivo" =~ ^[A-Za-z0-9][A-Za-z0-9./-]*$ ]]; then
            ui_error "Objetivo inválido: '$objetivo'. Solo se aceptan letras, números, puntos, '/' y '-', sin empezar con '-'."
            continue
        fi

        if ui_comando nmap --stats-every 5s "$parametro" "$objetivo"; then
            registrar seguridad "Escaneo nmap ($descripcion: $parametro) a $objetivo"
        else
            ui_error "El escaneo nmap ($parametro) sobre '$objetivo' falló o fue interrumpido."
        fi
    done
}
