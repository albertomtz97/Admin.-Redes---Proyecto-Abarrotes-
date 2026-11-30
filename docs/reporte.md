# Sistema de administración en Bash para una tienda de abarrotes sobre AlmaLinux 9

**Bash administration system for a grocery store on AlmaLinux 9**

> **Pendiente:** nombres completos de los integrantes, institución y correos.

<Nombre completo de Erick>¹, <Nombre completo de Beto>¹, <Nombre completo de Diego>¹,
<Nombre completo de Brian>¹, <Nombre completo de Gonzalo>¹

¹<Carrera, institución, dirección, ciudad, estado, México.>

<correo1>, <correo2>.

## Resumen

En este reporte presentamos el sistema que hicimos para administrar el servidor de una tienda de
abarrotes. Es un menú de terminal escrito en Bash que funciona en AlmaLinux 9 y que reúne en un solo
lugar las tareas más comunes de un administrador de sistemas: dar de alta y de baja usuarios y
grupos, revisar los procesos que están corriendo, programar tareas automáticas con cron y at,
respaldar la información con tar (gzip y bzip2) y rsync, y monitorear la red con Nagios, Wireshark y
nmap. Implementamos el proyecto en módulos independientes, uno por integrante, unidos por un menú
principal, un instalador y una librería de funciones compartidas. Además, cada acción queda
registrada en una bitácora. Logramos que el sistema sea fácil de usar para alguien sin experiencia
en Linux, porque pregunta cada dato paso a paso, valida lo que se escribe y avisa claramente cuando
algo falla.

_____________________

**Keywords and phrases:** Bash, AlmaLinux, Administración de sistemas, Respaldo de información,
Monitoreo de red.

_____________________

## 1 Introducción

Hoy en día casi cualquier negocio, incluso uno pequeño como una tienda de abarrotes, depende de una
computadora para guardar la información de sus empleados, proveedores y pagos. Si esa computadora
es un servidor Linux, alguien tiene que encargarse de crear las cuentas de las personas que lo usan,
revisar que no haya programas consumiendo recursos de más, hacer respaldos para no perder
información y vigilar la red para detectar problemas. Hacer todo esto escribiendo comandos sueltos
es lento y es fácil equivocarse, sobre todo si la persona no conoce bien Linux. Por eso, en este
proyecto hicimos un script en Bash con un menú que guía al usuario en cada tarea: le pregunta los
datos, revisa que sean correctos, ejecuta los comandos del sistema por él y le muestra el resultado.
Elegimos como ejemplo una tienda de abarrotes porque nos permitió darle un uso real a cada opción:
los usuarios tienen roles (comprador, proveedor y empleado), los proveedores tienen un monto de pago
semanal y los datos de la tienda son lo que se respalda.

### Objetivo de la práctica

Elaborar un script en Bash para AlmaLinux que contenga un menú con cuatro áreas de administración:

1. **Actividades de gestión:** alta, baja y consulta de usuarios y de grupos, y mostrar los procesos
   por usuario activo y del sistema.
2. **Automatización de tareas:** cron y at, con dos tareas de ejemplo y la opción de programar una
   nueva preguntando qué tarea y en qué fecha.
3. **Respaldo de la información:** tar + gzip, tar + bzip2 y rsync, preguntando qué carpeta
   respaldar y en qué ruta guardarla.
4. **Seguridad:** un submenú de monitoreo con tres herramientas (Nagios, Wireshark y nmap) que
   muestren el monitoreo en tiempo real.

### Materiales para utilizar

| Software | Versión | Para qué lo usamos |
|---|---|---|
| Oracle VirtualBox | 7.1.6 | Máquina virtual donde corre el servidor |
| AlmaLinux | 9.9 (Chartreuse Bobcat), kernel 5.14.0 | Sistema operativo del servidor |
| GNOME Shell | 40.10 | Entorno gráfico (para abrir Wireshark y el navegador) |
| GNU Bash | 5.1.8 | Lenguaje del script |
| shadow-utils | 4.9 | `useradd`, `userdel`, `groupadd`, `groupdel`, `passwd` |
| procps-ng | 3.3.17 | `ps` para mostrar procesos |
| cronie | 1.5.7 | Tareas que se repiten (cron) |
| at | 3.1.23 | Tareas de una sola vez (at) |
| GNU tar | 1.34 | Empaquetar carpetas para el respaldo |
| gzip | 1.12 | Compresión `.tar.gz` |
| bzip2 | 1.0.8 | Compresión `.tar.bz2` |
| rsync | 3.2.7 | Copia sincronizada de carpetas |
| Nagios Core | 4.4.14 (plugins 2.5) | Monitoreo de servicios en el navegador |
| Apache httpd / PHP-FPM | 2.4.62 / 8.0.30 | Servidor web para la página de Nagios |
| Wireshark | 3.4.10 | Captura de paquetes en tiempo real |
| Nmap | 7.92 | Escaneo de equipos y puertos de la red |
| Git | 2.52.0 | Control de versiones y trabajo en equipo (GitHub) |

## 2 Marco Teórico y Estado del Arte

A continuación definimos los conceptos más importantes para entender este reporte.

### 2.1 Bash y scripts de shell

Bash (Bourne Again Shell) es el intérprete de comandos que trae por defecto la mayoría de las
distribuciones Linux. Además de recibir comandos uno por uno, permite escribir *scripts*: archivos
de texto con instrucciones, variables, condiciones, ciclos y funciones que se ejecutan en orden [1].
Un script permite automatizar tareas que normalmente se harían a mano, que es justo lo que hace
nuestro menú.

### 2.2 Administración de usuarios, grupos y procesos

En Linux cada persona que usa el sistema tiene una **cuenta de usuario**, y los usuarios se
organizan en **grupos** para darles permisos en común. Las cuentas se crean con `useradd`, se
borran con `userdel` y su contraseña se asigna con `passwd`; los grupos se manejan con `groupadd` y
`groupdel` [2], [3]. Un **proceso** es un programa en ejecución; el comando `ps` muestra la lista de
procesos con su dueño, su identificador (PID) y cuánto procesador y memoria usan [4].

### 2.3 Automatización de tareas: cron y at

**cron** es un servicio que ejecuta tareas de forma repetida según una fecha y hora definidas con
cinco campos (minuto, hora, día del mes, mes y día de la semana) [5]. **at** sirve para ejecutar una
tarea **una sola vez** en un momento futuro [6]. Con los dos, el administrador no necesita estar
presente para que las tareas se realicen.

### 2.4 Respaldo de la información: tar, gzip, bzip2 y rsync

Un **respaldo** es una copia de la información que permite recuperarla si se pierde o se daña.
`tar` junta muchos archivos y carpetas en un solo archivo [7]; ese archivo se puede comprimir con
**gzip** (`.tar.gz`), que es rápido, o con **bzip2** (`.tar.bz2`), que comprime más pero tarda más
[8], [9]. **rsync** copia una carpeta a otra y, si se vuelve a ejecutar, solo copia lo que cambió,
lo que se conoce como copia incremental [10].

### 2.5 Monitoreo de red: Nagios, Wireshark y nmap

**Nagios** revisa constantemente si los equipos y servicios de una red están funcionando y muestra
su estado en una página web [11]. **Wireshark** es un analizador de protocolos: captura y muestra en
vivo los paquetes que pasan por la tarjeta de red [12]. **Nmap** es un escáner de red que descubre
qué equipos están conectados, qué puertos tienen abiertos y qué servicios ofrecen [13].

## 3 Metodología

En esta sección describimos los pasos que seguimos para construir el sistema.

**Paso 1. Preparar la máquina virtual.** Creamos una máquina virtual en VirtualBox con AlmaLinux 9
y entorno gráfico. Instalamos las *Guest Additions* para que la pantalla se ajustara al tamaño de la
ventana y se pudiera copiar y pegar entre la computadora y la máquina virtual.

**Paso 2. Organizar el trabajo en equipo.** Dividimos el proyecto en cuatro módulos, uno por
integrante, y usamos Git con GitHub. Cada quien trabajó en su propia rama (`beto/gestion`,
`diego/respaldo`, `brian/tareas` y `gonzalo/seguridad`) y después unimos todo primero en la rama
`dev` y luego en `main`. Así nadie borraba el trabajo de otro.

**Paso 3. Construir la base común.** Antes de los módulos hicimos tres piezas que todos usan
(ver Fig. 1):

- `menu.sh`: el menú principal. Revisa que se ejecute como administrador (root), prepara las
  carpetas y archivos de datos y carga cada módulo si su archivo existe. Si un módulo todavía no
  está, el menú avisa "Módulo no disponible todavía" en lugar de fallar.
- `lib/comunes.sh`: una librería con funciones compartidas para mostrar menús y mensajes, pedir
  datos, validarlos (nombres de usuario, montos, textos sin comas), guardar la información en
  archivos CSV y escribir en la bitácora.
- `instalar.sh`: un instalador que deja el servidor listo con un solo comando. Activa los
  repositorios, instala los paquetes, enciende los servicios, crea las carpetas, los grupos de rol
  y la configuración de Nagios y Wireshark. Se puede ejecutar varias veces sin romper nada: lo que
  ya está hecho lo salta.

![Figura 1](capturas/00-estructura.png)

*Figura 1. Estructura de carpetas del proyecto.*

**Paso 4. Módulo de gestión.** Implementamos los submenús de usuarios, grupos y procesos. Al dar
de alta un usuario el sistema pide su nombre y su rol; según el rol lo agrega al grupo
`compradores`, `proveedores` o `empleados`, y si es proveedor también pide la empresa y el monto
de pago semanal. Después crea la cuenta con `useradd`, le pide la contraseña con `passwd` y guarda
sus datos en `datos/usuarios.csv`. Si algún paso falla, deshace lo que hizo. Por seguridad no
permite borrar a `root`, al usuario que está usando el sistema ni a los grupos de rol. Para los
procesos usamos `who` (quién tiene sesión abierta) y `ps`.

**Paso 5. Módulo de respaldo.** Implementamos las tres opciones de respaldo. En todas el sistema
pregunta qué carpeta respaldar y en qué ruta guardarla (propone `datos/` y `respaldos/`). Antes de
respaldar revisa que las rutas sean completas, que la carpeta exista, que no sea la raíz `/` y que
el destino no esté dentro del origen. Los archivos `.tar.gz` y `.tar.bz2` llevan la fecha y hora en
el nombre y solo root puede leerlos; rsync copia el contenido con `rsync -av`.

> **Pendiente:** Paso 6, módulo de automatización de tareas (cron y at), cuando Brian lo suba.

> **Pendiente:** Paso 7, módulo de seguridad (Nagios, Wireshark y nmap), cuando Gonzalo lo suba.

**Paso 8. Bitácora.** Cada acción importante (alta, baja, respaldo, instalación) se guarda en
`logs/bitacora.log` con el formato `fecha | usuario | módulo | mensaje`. Desde el menú se puede ver
completa o filtrada por módulo.

**Paso 9. Pruebas.** Hicimos pruebas automáticas (`pruebas/correr_todas.sh`) que revisan la
sintaxis de todos los scripts y el funcionamiento de las validaciones, los CSV, la bitácora y los
menús. Después probamos cada opción del menú en la máquina virtual, incluyendo casos de error, y
tomamos las capturas de la sección de resultados.

## 4 Resultados

En esta sección mostramos con capturas que cada parte del sistema funciona.

### 4.1 Pruebas automáticas e instalación

Ejecutamos las pruebas automáticas y las 65 pasaron sin fallas (Fig. 2). Después ejecutamos el
instalador, que mostró un resumen de lo que hizo y de lo que ya estaba listo (Fig. 3).

![Figura 2](capturas/01-pruebas-automaticas.png)

*Figura 2. Resultado de las pruebas automáticas.*

![Figura 3](capturas/02-instalador.png)

*Figura 3. Resumen del instalador.*

### 4.2 Menú principal

Al ejecutar `sudo ./menu.sh` aparece el menú principal con las cuatro áreas y la bitácora (Fig. 4).
Si se intenta abrir sin `sudo`, el sistema avisa que necesita permisos de administrador y no abre
(Fig. 5).

![Figura 4](capturas/03-menu-principal.png)

*Figura 4. Menú principal del sistema.*

![Figura 5](capturas/03b-menu-sin-sudo.png)

*Figura 5. Aviso al ejecutar el menú sin sudo.*

### 4.3 Gestión de usuarios

Dimos de alta un usuario de cada rol: un comprador (Fig. 6), un proveedor con su empresa y monto
(Fig. 7) y un empleado (Fig. 8). En la consulta aparecen los tres con sus datos (Fig. 9).

![Figura 6](capturas/04-alta-comprador.png)

*Figura 6. Alta de un usuario comprador.*

![Figura 7](capturas/05-alta-proveedor.png)

*Figura 7. Alta de un usuario proveedor con empresa y monto semanal.*

![Figura 8](capturas/06-alta-empleado.png)

*Figura 8. Alta de un usuario empleado.*

![Figura 9](capturas/07-consulta-usuarios.png)

*Figura 9. Consulta de usuarios registrados.*

También comprobamos que el sistema rechaza los datos incorrectos: un nombre con mayúsculas y
espacios (Fig. 10), un usuario que ya existe (Fig. 11), un monto escrito con letras (Fig. 12) y el
intento de borrar a `root` (Fig. 13).

![Figura 10](capturas/08-error-nombre.png)

*Figura 10. Error por nombre de usuario inválido.*

![Figura 11](capturas/09-error-ya-existe.png)

*Figura 11. Error por usuario repetido.*

![Figura 12](capturas/10-error-monto.png)

*Figura 12. Error por monto inválido.*

![Figura 13](capturas/11-error-borrar-root.png)

*Figura 13. El sistema no permite borrar a root.*

Por último dimos de baja a un usuario (Fig. 14) y comprobamos con comandos de Linux que las
cuentas realmente se crearon y se borraron (Fig. 15).

![Figura 14](capturas/12-baja-usuario.png)

*Figura 14. Baja de un usuario.*

![Figura 15](capturas/13-comprobar-usuarios-linux.png)

*Figura 15. Comprobación con `id` y `ls /home`.*

### 4.4 Gestión de grupos

Creamos un grupo nuevo (Fig. 16) y en la consulta aparecen los grupos con su descripción y sus
miembros (Fig. 17). El sistema no deja borrar un grupo de rol (Fig. 18) ni uno que no está
registrado (Fig. 19). Después borramos el grupo creado (Fig. 20) y lo comprobamos con `getent`
(Fig. 21).

![Figura 16](capturas/14-alta-grupo.png)

*Figura 16. Alta de un grupo.*

![Figura 17](capturas/15-consulta-grupos.png)

*Figura 17. Consulta de grupos con sus miembros.*

![Figura 18](capturas/16-error-grupo-rol.png)

*Figura 18. Los grupos de rol no se pueden borrar.*

![Figura 19](capturas/17-error-grupo-noexiste.png)

*Figura 19. Error al borrar un grupo no registrado.*

![Figura 20](capturas/18-baja-grupo.png)

*Figura 20. Baja de un grupo.*

![Figura 21](capturas/19-comprobar-grupos-linux.png)

*Figura 21. Comprobación con `getent group`.*

### 4.5 Procesos

El sistema muestra quién tiene sesión abierta y los procesos de ese usuario (Fig. 22), así como
todos los procesos del sistema (Fig. 23). Si el usuario no existe, lo avisa (Fig. 24).

![Figura 22](capturas/20-procesos-usuario.png)

*Figura 22. Procesos por usuario activo.*

![Figura 23](capturas/21-procesos-sistema.png)

*Figura 23. Procesos del sistema.*

![Figura 24](capturas/22-error-procesos.png)

*Figura 24. Error con un usuario que no existe.*

### 4.6 Automatización de tareas

> **Pendiente:** capturas y explicación del módulo de Brian (ejemplos de cron y at y programar una
> tarea nueva preguntando tarea y fecha).

### 4.7 Respaldo de la información

Respaldamos la carpeta de datos de la tienda con tar + gzip (Fig. 25) y con tar + bzip2 (Fig. 26).
Con rsync copiamos la carpeta a `/tmp/copia_datos` (Fig. 27); al repetirlo, rsync casi no copió
nada porque los archivos no habían cambiado (Fig. 28).

![Figura 25](capturas/23-respaldo-gzip.png)

*Figura 25. Respaldo con tar + gzip.*

![Figura 26](capturas/24-respaldo-bzip2.png)

*Figura 26. Respaldo con tar + bzip2.*

![Figura 27](capturas/25-respaldo-rsync.png)

*Figura 27. Sincronización con rsync.*

![Figura 28](capturas/26-rsync-incremental.png)

*Figura 28. Segunda sincronización: rsync solo copia lo que cambió.*

El sistema rechaza rutas que no empiezan con `/` (Fig. 29), carpetas que no existen (Fig. 30) y un
destino dentro del origen (Fig. 31). Finalmente revisamos el contenido de los respaldos y vimos que
tienen los archivos correctos (Fig. 32).

![Figura 29](capturas/27-error-ruta.png)

*Figura 29. Error por ruta relativa.*

![Figura 30](capturas/28-error-origen.png)

*Figura 30. Error por carpeta de origen inexistente.*

![Figura 31](capturas/29-error-destino.png)

*Figura 31. Error por destino dentro del origen.*

![Figura 32](capturas/30-comprobar-respaldos.png)

*Figura 32. Contenido de los respaldos creados.*

### 4.8 Seguridad (monitoreo)

> **Pendiente:** capturas y explicación del módulo de Gonzalo (Nagios en el navegador, Wireshark
> capturando y nmap).

### 4.9 Bitácora

La bitácora guardó todas las acciones que hicimos durante las pruebas (Fig. 33) y se puede filtrar
para ver solo las de gestión (Fig. 34) o las de respaldo (Fig. 35).

![Figura 33](capturas/31-bitacora-todo.png)

*Figura 33. Bitácora completa.*

![Figura 34](capturas/32-bitacora-gestion.png)

*Figura 34. Bitácora filtrada por gestión.*

![Figura 35](capturas/33-bitacora-respaldo.png)

*Figura 35. Bitácora filtrada por respaldo.*

## 5 Conclusiones y Trabajo a futuro

Con este proyecto logramos juntar en un solo menú las tareas principales de la administración de
un servidor Linux. Aprendimos que detrás de una acción sencilla, como dar de alta a un usuario, hay
varios comandos que deben ejecutarse en orden, y que si uno falla hay que deshacer lo anterior para
no dejar el sistema a medias. También entendimos la diferencia entre comprimir con gzip y con bzip2,
y por qué rsync es útil para respaldos que se repiten.

Lo más difícil fue trabajar en equipo sobre el mismo proyecto: tuvimos que ponernos de acuerdo en
una estructura común, usar ramas de Git y unir el trabajo de todos sin que una parte rompiera otra.
Para eso nos sirvieron la librería de funciones compartidas y las pruebas automáticas.

> **Pendiente:** agregar la opinión de cada integrante sobre lo que aprendió o lo que se le hizo
> difícil.

Como trabajo a futuro proponemos agregar el respaldo completo del sistema con `dump` y `restore`
en una USB, programar respaldos automáticos con cron y sumar otras herramientas de monitoreo como
Cacti o iftop.

## Referencias

[1] C. Ramey y B. Fox, "GNU Bash Reference Manual". [Online]. Available:
https://www.gnu.org/software/bash/manual/. [Accessed: 29/Noviembre/2026].

[2] E. Nemeth, G. Snyder, T. R. Hein, B. Whaley y D. Mackin, *UNIX and Linux System Administration
Handbook*, 5th ed. Addison-Wesley Professional, 2017.

[3] "useradd(8) — Linux manual page". [Online]. Available:
https://man7.org/linux/man-pages/man8/useradd.8.html. [Accessed: 29/Noviembre/2026].

[4] "ps(1) — Linux manual page". [Online]. Available:
https://man7.org/linux/man-pages/man1/ps.1.html. [Accessed: 29/Noviembre/2026].

[5] "crontab(5) — Linux manual page". [Online]. Available:
https://man7.org/linux/man-pages/man5/crontab.5.html. [Accessed: 29/Noviembre/2026].

[6] "at(1p) — Linux manual page". [Online]. Available:
https://man7.org/linux/man-pages/man1/at.1p.html. [Accessed: 29/Noviembre/2026].

[7] "GNU tar: an archiver tool". [Online]. Available: https://www.gnu.org/software/tar/manual/.
[Accessed: 29/Noviembre/2026].

[8] "GNU Gzip Manual". [Online]. Available: https://www.gnu.org/software/gzip/manual/.
[Accessed: 29/Noviembre/2026].

[9] J. Seward, "bzip2 and libbzip2 Manual". [Online]. Available:
https://sourceware.org/bzip2/manual/manual.html. [Accessed: 29/Noviembre/2026].

[10] "rsync(1) manual page". [Online]. Available: https://download.samba.org/pub/rsync/rsync.1.
[Accessed: 29/Noviembre/2026].

[11] "Nagios Core Documentation". [Online]. Available:
https://assets.nagios.com/downloads/nagioscore/docs/nagioscore/4/en/. [Accessed: 29/Noviembre/2026].

[12] "Wireshark User's Guide". [Online]. Available:
https://www.wireshark.org/docs/wsug_html_chunked/. [Accessed: 29/Noviembre/2026].

[13] G. Lyon, *Nmap Network Scanning: The Official Nmap Project Guide to Network Discovery and
Security Scanning*. Insecure.Com LLC, 2009. [Online]. Available: https://nmap.org/book/.
