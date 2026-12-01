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

# 1. Nagios: verifica instalación/permisos, inicia servicios y abre la interfaz web
seguridad_nagios() {
    requiere nagios nagios || return 0

    if [[ "$EUID" -ne 0 ]]; then
        ui_error "Se requieren privilegios de root para iniciar los servicios de Nagios. Ejecuta el menú con sudo."
        return 0
    fi

    if ! systemctl start httpd php-fpm nagios; then
        ui_error "No se pudieron iniciar los servicios de Nagios (httpd, php-fpm, nagios). Revisa con: systemctl status httpd php-fpm nagios"
        return 0
    fi

    registrar seguridad "Servicios de Nagios iniciados (httpd, php-fpm, nagios)"

    if ! abrir_como_usuario xdg-open http://localhost/nagios; then
        ui_mensaje "Servicios iniciados, pero no se pudo abrir el navegador (sin entorno gráfico). Abre manualmente: http://localhost/nagios (usuario: nagiosadmin)"
    else
        registrar seguridad "Interfaz web de Nagios abierta en navegador"
        ui_mensaje "Nagios abierto en http://localhost/nagios — Inicia sesión con usuario 'nagiosadmin' y la contraseña definida en instalar.sh."
    fi
}

# 2. Wireshark: detecta interfaz por defecto (IPv4/IPv6) y captura en vivo
seguridad_wireshark() {
    requiere wireshark wireshark || return 0

    local interfaz
    interfaz=$(ip -4 route show default | awk '{for (i=1; i<NF; i++) if ($i=="dev") {print $(i+1); exit}}')

    if [[ -z "$interfaz" ]]; then
        interfaz=$(ip -6 route show default | awk '{for (i=1; i<NF; i++) if ($i=="dev") {print $(i+1); exit}}')
    fi

    if [[ -z "$interfaz" ]]; then
        ui_error "No se detectó conexión de red activa (sin ruta por defecto IPv4 ni IPv6)."
        return 0
    fi

    if ! abrir_como_usuario wireshark -i "$interfaz" -k; then
        ui_error "No se pudo abrir Wireshark. Verifica que estás en entorno gráfico y que tu usuario pertenece al grupo 'wireshark' (revisa logs/gui.log)."
        return 0
    fi

    registrar seguridad "Wireshark abierto capturando en vivo en interfaz $interfaz"
    ui_mensaje "Wireshark iniciado capturando en vivo en la interfaz: $interfaz"
}

# 3. nmap: 5 modos de escaneo con verificación de permisos, soporte IPv6 y validación
seguridad_nmap() {
    requiere nmap nmap || return 0

    local op parametro descripcion objetivo
    while true; do
        op=$(ui_menu "MONITOREO - ESCANEO CON NMAP" \
            equipos "Equipos conectados (-sn)" \
            puertos "Puertos abiertos (--open)" \
            versiones "Versiones de servicios (-sV)" \
            so "Sistema operativo (-O, requiere root)" \
            completo "Completo, tarda más (-A, requiere root)") || return 0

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

        if [[ ("$parametro" == "-O" || "$parametro" == "-A") && "$EUID" -ne 0 ]]; then
            ui_error "El escaneo '$descripcion' ($parametro) requiere privilegios de root. Ejecuta el menú con sudo."
            continue
        fi

        objetivo=$(ui_pedir "IPv4, IPv6, rango CIDR, dominio o lista separada por comas (ej. localhost, 192.168.1.0/24 o fe80::1)") || continue

        # Acepta IPv4, IPv6 (:), CIDR (/), dominios (.), listas (,) y guiones internos (-); bloquea guion inicial
        if [[ ! "$objetivo" =~ ^[A-Za-z0-9][A-Za-z0-9.:/,-]*$ || "$objetivo" == *".."* ]]; then
            ui_error "Objetivo inválido: '$objetivo'. Usa IPv4, IPv6, CIDR o dominios válidos sin empezar con '-'."
            continue
        fi

        local -a nmap_args=(--stats-every 5s)
        if [[ "$objetivo" == *:* ]]; then
            nmap_args+=(-6)
        fi

        if ui_comando nmap "${nmap_args[@]}" "$parametro" "$objetivo"; then
            registrar seguridad "Escaneo nmap ($descripcion: ${nmap_args[*]} $parametro) a $objetivo"
        else
            ui_error "El escaneo nmap ($parametro) sobre '$objetivo' falló o fue interrumpido."
        fi
    done
}
