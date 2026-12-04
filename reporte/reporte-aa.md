# Sistema de administración para una tienda de abarrotes en AlmaLinux

**Bash administration system for a grocery store on AlmaLinux**

Erick Méndez Grande¹, Alberto Enrique Sánchez Martínez¹, Brian Eduardo Ortiz Sánchez¹, Diego Tequipa Tepox¹, Gonzalo Montiel Santos¹

¹*Pendiente: facultad, institución, dirección, ciudad y estado.*

*Pendiente: correos de los integrantes.*

*Nota para Word: en el encabezado de la plantilla, cambiar "NOMBRE DE LA MATERIA" por "ADMINISTRACIÓN DE REDES" y el periodo a Otoño 2026, también en el pie de página.*

## Resumen

En este reporte presentamos el sistema que hicimos para administrar el servidor de una tienda de abarrotes. Es un menú de terminal escrito en Bash que funciona en AlmaLinux 9 y reúne en un solo lugar las tareas más comunes de un administrador: dar de alta y de baja usuarios y grupos, revisar los procesos, programar tareas con `cron` y `at`, respaldar la información con `tar`, `gzip`, `bzip2` y `rsync`, y monitorear con Nagios, Wireshark y `nmap`. Dividimos el proyecto en un módulo por integrante, unidos por un menú principal, un instalador y funciones compartidas, y cada acción queda anotada en una bitácora. Logramos que alguien sin experiencia en Linux pueda usarlo, porque el menú pregunta cada dato, lo revisa y avisa con claridad cuando algo falla.

_____________________

**Keywords and phrases:** Bash, AlmaLinux, Administración de sistemas, Respaldo de información, Monitoreo de red.

_____________________

## 1 Introducción

Una tienda de abarrotes guarda en su computadora la información de sus empleados, sus proveedores y los pagos que les hace. Si esa computadora es un servidor Linux, alguien tiene que crear las cuentas de las personas que lo usan, revisar que ningún programa acapare los recursos, hacer respaldos para no perder información y vigilar la red [1]. Hacerlo escribiendo comandos sueltos es lento y es fácil equivocarse, sobre todo si quien lo hace no conoce Linux. Por eso hicimos un menú que guía cada tarea: pregunta los datos, revisa que estén bien, ejecuta los comandos y muestra el resultado.

Elegimos una tienda de abarrotes porque nos dio un uso real para cada opción. Las personas tienen un rol, que puede ser comprador, proveedor o empleado; los proveedores reciben un pago cada semana, y los datos de la tienda son lo que respaldamos. En el marco teórico explicamos las herramientas que usamos.

### Objetivo de la práctica

Hacer un script en Bash para AlmaLinux con un menú que permita administrar el servidor de la tienda sin recordar los comandos de Linux. El menú tiene cuatro opciones:

1. **Actividades de gestión:** alta, baja y consulta de usuarios y grupos, y ver los procesos por usuario activo y del sistema.
2. **Automatización de tareas:** `cron` y `at`, con dos ejemplos de cada uno y la opción de programar una tarea nueva preguntando qué tarea y en qué fecha.
3. **Respaldo de la información:** `tar` con `gzip`, `tar` con `bzip2` y `rsync`, preguntando qué carpeta respaldar y en qué ruta guardarla.
4. **Seguridad:** monitoreo en tiempo real con Nagios, Wireshark y `nmap`.

### Materiales para utilizar

*Tabla 1. Software utilizado.*

| Software | Versión | Para qué lo usamos |
|---|---|---|
| Oracle VirtualBox | 7.1.6 | Máquina virtual donde corre el servidor |
| AlmaLinux | 9.9, kernel 5.14.0 | Sistema operativo del servidor |
| GNOME Shell | 40.10 | Escritorio, para abrir Wireshark y el navegador |
| GNU Bash | 5.1.8 | Lenguaje de los scripts |
| shadow-utils | 4.9 | `useradd`, `userdel`, `groupadd`, `groupdel` y `passwd` |
| procps-ng | 3.3.17 | `ps`, para ver los procesos |
| cronie | 1.5.7 | Tareas que se repiten |
| at | 3.1.23 | Tareas de una sola vez |
| GNU tar | 1.34 | Juntar carpetas en un archivo |
| gzip | 1.12 | Compresión `.tar.gz` |
| bzip2 | 1.0.8 | Compresión `.tar.bz2` |
| rsync | 3.2.7 | Copia de carpetas |
| Nagios Core | 4.4.14 y 4.5.9 | Monitoreo de servicios en el navegador |
| Apache httpd y PHP-FPM | 2.4.62 y 8.0.30 | Servidor web para la página de Nagios |
| Wireshark | 3.4.10 | Captura de paquetes en vivo |
| Nmap | 7.92 | Revisión de equipos y puertos |
| Git | 2.52.0 | Trabajo en equipo con GitHub |

*Nota: Nagios tiene dos versiones porque las capturas de seguridad las tomamos en otra computadora del equipo.*

## 2 Marco Teórico y Estado del Arte

A continuación definimos los conceptos más importantes para entender este reporte.

### 2.1 Bash

Bash es el programa que lee lo que escribimos en la terminal de Linux. También permite escribir scripts: archivos con instrucciones, preguntas, condiciones y repeticiones que se ejecutan en orden [2]. Todo nuestro sistema es un conjunto de scripts de Bash.

### 2.2 Usuarios, grupos y procesos

En Linux cada persona que usa el sistema tiene una cuenta de usuario, y las cuentas se organizan en grupos para darles permisos en común. Linux crea las cuentas con `useradd`, las borra con `userdel` y les pone contraseña con `passwd`; para los grupos usa `groupadd` y `groupdel` [3]. Un proceso es un programa que está corriendo, y el comando `ps` muestra la lista de procesos con su dueño, su número de identificación y cuánto procesador y memoria usan [4].

### 2.3 Automatización de tareas: cron y at

`cron` es un servicio de Linux que ejecuta tareas que se repiten. Cada tarea lleva un horario de cinco datos: minuto, hora, día del mes, mes y día de la semana. Un asterisco en alguno de ellos significa "todos" [5]. Lo usamos para el trabajo que la tienda necesita hacer siempre, como registrar el pago semanal de los distribuidores.

`at`, en cambio, ejecuta una tarea una sola vez, en la fecha y la hora que le indicamos [6]. Lo usamos para lo que no se repite, como avisar que es momento de hacer el corte de caja.

### 2.4 Respaldo de la información: tar, gzip, bzip2 y rsync

Un respaldo es una copia de la información que permite recuperarla si se pierde o se daña. `tar` junta muchos archivos y carpetas en uno solo, parecido a un archivo `.zip` [7]. Ese archivo se puede comprimir con `gzip`, que es rápido y deja un `.tar.gz` [8], o con `bzip2`, que tarda más pero suele comprimir más y deja un `.tar.bz2` [9]. `rsync` copia el contenido de una carpeta a otra. Si lo volvemos a ejecutar, solo copia lo que cambió desde la última vez, por eso es útil para respaldos que se repiten [10].

### 2.5 Monitoreo de red: Nagios, Wireshark y nmap

Nagios revisa sin parar si los equipos y sus servicios funcionan, como el disco, la carga del procesador o la página web, y muestra su estado en una página que se abre en el navegador [11].

Wireshark muestra en vivo cada paquete que pasa por la tarjeta de red: de dónde viene, a dónde va y qué protocolo usa [12].

`nmap` revisa la red para saber qué equipos están conectados, qué puertos tienen abiertos y qué servicios atienden en ellos [13].

## 3 Metodología

En esta sección describimos los pasos que seguimos para construir el sistema.

### 3.1 Preparar la máquina virtual

Creamos una máquina virtual en VirtualBox con AlmaLinux 9 y escritorio gráfico. Le instalamos las Guest Additions, unas herramientas de VirtualBox que ajustan la pantalla al tamaño de la ventana y permiten copiar y pegar entre la computadora y la máquina virtual. Usamos una máquina virtual para poder crear y borrar usuarios sin poner en riesgo nuestra computadora.

### 3.2 Repartir el trabajo y usar Git

Dividimos el sistema en cuatro módulos, uno por integrante, y una base común. Para trabajar al mismo tiempo sin borrar el trabajo de otros usamos Git, un programa que guarda el historial de cambios, con un repositorio en GitHub. Cada quien programó en su propia rama, que es una copia aparte del proyecto. Cuando un módulo funcionaba, lo unimos primero en la rama `dev`, que usamos para probar, y después en `main`, que tiene la versión final.

### 3.3 Hacer la base común

Antes de los módulos hicimos tres archivos que todos usan:

- `menu.sh` es el menú principal. Revisa que se abra con permisos de administrador, prepara las carpetas y archivos de datos y carga cada módulo si su archivo existe. Si un módulo todavía no estaba listo, el menú avisaba "Módulo no disponible todavía" en lugar de fallar, así cada integrante pudo probar su parte sin esperar a los demás.
- `lib/comunes.sh` tiene las funciones que comparten todos los módulos: mostrar menús y mensajes, pedir datos, revisar que estén bien escritos, guardar información en archivos CSV y escribir en la bitácora. Gracias a esto todas las pantallas se ven y se usan igual.
- `instalar.sh` deja el servidor listo con un solo comando. Activa los repositorios de software, instala los paquetes, enciende los servicios, crea las carpetas y los grupos de rol, instala las tareas fijas de `cron` y prepara Nagios y Wireshark. Si algo ya estaba hecho, lo salta, por eso se puede ejecutar varias veces sin romper nada.

El sistema se abre con `sudo ./menu.sh`. La palabra `sudo` ejecuta un comando con permisos de administrador, que Linux exige para crear cuentas, programar tareas del sistema o leer los respaldos. Guardamos los datos de la tienda en archivos CSV dentro de la carpeta `datos/`. Un CSV es una tabla en texto donde las columnas van separadas por comas, y se puede abrir con cualquier hoja de cálculo.

**Bitácora.** Cada acción importante queda anotada en `logs/bitacora.log` con la fecha, el usuario, el módulo y lo que pasó. Desde el menú principal se puede ver completa o solo la de un módulo. Así la tienda sabe quién hizo cada cambio y cuándo.

### 3.4 Módulo de actividades de gestión

Este módulo reúne lo que el administrador de la tienda hace con las personas que usan el servidor: darlas de alta, darlas de baja, organizarlas en grupos y revisar qué programas tienen abiertos.

**Alta de usuarios.** El menú pregunta el nombre de la cuenta, el rol, el teléfono y el correo. El rol puede ser comprador, proveedor o empleado, y cada uno tiene su grupo: `compradores`, `proveedores` o `empleados`. Si la persona es proveedor, también pregunta la empresa y el monto que se le paga cada semana, porque ese dato lo usa el pago automático a distribuidores. El correo es opcional: si se deja vacío, se guarda como `N/A`. Antes de crear nada revisamos cada dato: el nombre solo puede llevar minúsculas, números, guion o guion bajo; el teléfono debe tener 10 dígitos y el correo debe tener la forma `nombre@dominio.com`.

Con los datos correctos, el sistema crea la cuenta con `useradd` [3], que da de alta al usuario en Linux, le crea su carpeta en `/home` y lo agrega al grupo de su rol. Después pide la contraseña con `passwd`. Si la contraseña no se pone, el sistema borra la cuenta recién creada, porque una cuenta sin contraseña no sirve. Al final guarda los datos de la persona en `datos/usuarios.csv` y lo anota en la bitácora.

**Baja de usuarios.** El menú pregunta qué cuenta borrar y pide confirmarlo. La borra con `userdel -r`, que elimina la cuenta y su carpeta, y la quita de `datos/usuarios.csv`. Para proteger el servidor, no permite borrar a `root`, que es el administrador de Linux, ni a la persona que está usando el menú. Tampoco borra cuentas que no se dieron de alta desde el sistema de la tienda.

**Grupos.** Para crear un grupo el menú pide su nombre y una descripción, lo crea con `groupadd` y lo guarda en `datos/grupos.csv`. La consulta muestra cada grupo con su descripción y sus miembros, que obtenemos con `getent group`, un comando que lee los grupos de Linux. El grupo se borra con `groupdel`. Los tres grupos de rol no se pueden borrar, porque cada cuenta de la tienda pertenece a uno.

**Procesos.** Un proceso es un programa que está corriendo. Para ver los procesos por usuario activo, primero mostramos quién tiene una sesión abierta con `who`. Luego el menú pregunta de qué usuario queremos ver los procesos y los muestra con `ps` [4], el comando que lista los procesos. Para los procesos del sistema usamos `ps -ef`, que muestra todos los procesos de todos los usuarios. Como las listas son largas, se abren en `less`, un visor que permite bajar con las flechas y salir con la tecla `q`.

### 3.5 Módulo de automatización de tareas

Queríamos que la tienda pudiera programar trabajo sin que alguien tuviera que estar frente a la computadora. Para eso hicimos un submenú con dos partes: una para `cron` y otra para `at`. En las dos dejamos dos tareas de ejemplo y la opción de programar una tarea nueva.

**Pago a distribuidores.** Hicimos el pago como un script aparte, `tareas/pago_distribuidores.sh`, porque `cron` lo ejecuta solo. Por eso el script no hace preguntas: lee la lista `datos/usuarios.csv`, busca a los proveedores y anota el pago de la semana de cada uno en `datos/pagos.csv`. Al terminar, escribe en la bitácora cuántos proveedores registró. El sistema solo anota el pago, no mueve dinero.

**Tareas fijas de cron.** Escribimos dos tareas en la plantilla `config/abarrotes.cron`, que se ve en la Figura 1. La primera ejecuta el pago a distribuidores los viernes a las 18:00. La segunda usa `df -h`, un comando que muestra cuánto espacio ocupado y libre tiene el disco, y guarda ese reporte en `logs/disco.log` todos los días a las 08:00.

![Figura 1](capturas/tareas/01-plantilla-cron.png)

*Figura 1. Las dos tareas fijas en la plantilla de cron.*

En la plantilla pusimos la marca `@BASE_DIR@` en lugar de la ruta del proyecto, porque cada computadora lo guarda en una carpeta distinta. Cuando ejecutamos el instalador con `sudo ./instalar.sh`, este cambia la marca por la ruta real y copia las tareas a `/etc/cron.d/abarrotes`, de donde las toma `cron`. En la Figura 2 revisamos el archivo instalado con `cat`, que muestra el contenido de un archivo.

![Figura 2](capturas/tareas/02-cron-instalado.png)

*Figura 2. Tareas fijas instaladas con la ruta real del proyecto.*

**Tareas nuevas de cron.** El menú pregunta qué comando queremos ejecutar y en qué horario. Antes de guardar, revisa que el comando no esté vacío ni lleve el signo de porcentaje, porque `cron` lo toma como un salto de línea. También revisa que el horario tenga exactamente cinco datos y que solo lleve números, asteriscos, comas, guiones o diagonales. Hicimos estas revisiones para que un error al escribir no llegue al archivo de `cron`. Las tareas nuevas se guardan en otro archivo, `/etc/cron.d/abarrotes_usuario`, así el instalador puede actualizar las fijas sin borrar las que se crearon desde el menú.

**Tareas de at.** Esta parte permite ver las tareas pendientes, ver el detalle de una, programar una nueva y cargar dos ejemplos. El primer ejemplo ejecuta el pago a distribuidores dentro de una hora. El segundo usa `wall`, que manda un mensaje a las personas con una terminal abierta, para avisar a las 23:00 que se haga el corte de caja. Al programar una tarea nueva, el menú pregunta el comando, la fecha y la hora. Si la fecha no es válida o ya pasó, avisa y no la programa.

Antes de probar el módulo revisamos los dos scripts con `bash -n`, que busca errores de escritura sin ejecutar el script.

### 3.6 Módulo de respaldo de la información

Este módulo ofrece tres formas de respaldar una carpeta. En las tres, el menú pregunta qué carpeta respaldar y en qué ruta guardar el respaldo. Si solo presionamos Enter, propone la carpeta `datos/` de la tienda como origen y la carpeta `respaldos/` como destino.

**Revisión de rutas.** Antes de respaldar, el menú revisa que las dos rutas sean completas, es decir, que empiecen con `/`; que la carpeta de origen exista y que no sea la raíz del sistema. También revisa que el destino no esté dentro del origen, porque entonces cada respaldo terminaría copiándose dentro de sí mismo. Si la carpeta de destino no existe, la crea.

**tar con gzip y con bzip2.** Usamos `tar` para juntar la carpeta en un solo archivo y lo comprimimos con `gzip` o con `bzip2`. El nombre del archivo lleva la fecha y la hora, para no reemplazar respaldos anteriores y saber cuándo hicimos cada uno. Solo el administrador puede leer los respaldos, porque contienen los datos de las personas. Si `tar` falla a la mitad, el menú borra el archivo incompleto para que nadie confíe en un respaldo dañado.

**rsync.** Copia el contenido de la carpeta con `rsync -av`. La `a` conserva los permisos y las fechas de los archivos, y la `v` muestra la lista de lo que copió. No borra en el destino lo que ya no existe en el origen, así un error en los datos no se lleva también la copia.

### 3.7 Módulo de seguridad

Este módulo tiene un submenú de monitoreo con tres herramientas. Antes de usar cada una, el menú revisa que esté instalada y, si falta, indica que ejecutemos el instalador.

**Nagios.** El menú enciende los servicios que necesita Nagios con `systemctl start`, que arranca servicios de Linux: el servidor web `httpd`; `php-fpm`, que ejecuta las páginas de Nagios, y el propio `nagios`. Después abre el navegador en `http://localhost/nagios`. Para entrar usamos el usuario `nagiosadmin` y la contraseña que definimos al instalar.

**Wireshark.** El menú busca la tarjeta de red que usa el equipo para salir a internet con `ip route`, que muestra por dónde viajan los paquetes, y abre Wireshark capturando en ella desde el primer momento. El instalador agrega al usuario al grupo `wireshark`, que tiene permiso de capturar paquetes, así Wireshark no necesita correr como administrador.

Al probar estas dos herramientas encontramos un problema: el menú corre como administrador, y en AlmaLinux las ventanas que abre el administrador no aparecen en el escritorio del usuario. Lo resolvimos abriendo el navegador y Wireshark como el usuario que inició el menú.

**nmap.** Ofrece cinco tipos de revisión: equipos conectados, puertos abiertos, versiones de los servicios, sistema operativo y una revisión completa. El menú pregunta qué equipo o red revisar y no acepta textos que empiecen con guion, para que nadie pueda colar opciones extra a `nmap`. Mientras revisa, muestra su avance cada 5 segundos, así se ve el monitoreo en tiempo real.

## 4 Resultados

En esta sección mostramos cada opción del menú funcionando, qué esperábamos y qué pasó.

### 4.1 Menú principal

Al abrir el sistema con `sudo ./menu.sh` aparece el menú principal con las cuatro opciones y la bitácora, como se ve en la Figura 3.

![Figura 3](capturas/tareas/04-menu-principal.png)

*Figura 3. Menú principal del sistema.*

### 4.2 Actividades de gestión

**Alta de usuarios.** Dimos de alta una cuenta de cada rol. En la Figura 4 creamos a `juan` como comprador y dejamos el correo vacío. En la Figura 5 creamos a `lala` como proveedor, con su correo, la empresa Lala y un pago semanal de 1500. En la Figura 6 creamos a `maria` como empleada. En las tres, `passwd` avisó que la contraseña se parece a una palabra del diccionario; como el menú corre con permisos de administrador, Linux solo lo advierte y la acepta.

![Figura 4](capturas/gestion/01-alta-comprador.png)

*Figura 4. Alta de un comprador sin correo.*

![Figura 5](capturas/gestion/02-alta-proveedor.png)

*Figura 5. Alta de un proveedor con empresa y monto semanal.*

![Figura 6](capturas/gestion/03-alta-empleado.png)

*Figura 6. Alta de un empleado.*

**Consulta de usuarios.** En la Figura 7 aparecen las tres cuentas con su rol, teléfono y correo. Solo `lala` tiene empresa y monto, porque es la única proveedora, y `juan` tiene `N/A` en el correo.

![Figura 7](capturas/gestion/04-consulta-usuarios.png)

*Figura 7. Consulta de usuarios.*

**Datos incorrectos.** Probamos que el menú no acepte datos con errores. En la Figura 8 rechaza un nombre con espacio. En la Figura 9 rechaza un teléfono incompleto. En la Figura 10 no deja crear una cuenta con un nombre que ya existe, en este caso `root`. En la Figura 11 no deja borrar a `root`. En ninguno de estos casos el menú creó ni borró algo.

![Figura 8](capturas/gestion/05-error-nombre.png)

*Figura 8. Nombre de usuario con espacio.*

![Figura 9](capturas/gestion/06-error-telefono.png)

*Figura 9. Teléfono incompleto.*

![Figura 10](capturas/gestion/07-error-ya-existe.png)

*Figura 10. Usuario que ya existe.*

![Figura 11](capturas/gestion/08-error-borrar-root.png)

*Figura 11. El sistema no permite borrar a root.*

**Baja de usuarios.** Borramos a `maria`. El menú pidió confirmación antes de hacerlo, como se ve en la Figura 12.

![Figura 12](capturas/gestion/09-baja-usuario.png)

*Figura 12. Baja de un usuario.*

**Grupos.** Creamos el grupo `cajeros` con la descripción "Cajeros de turno" (Figura 13). En la consulta de la Figura 14 aparecen los tres grupos de rol, cada uno con su miembro, y el grupo nuevo sin miembros. Después comprobamos que el menú no deja crear un grupo que ya existe (Figura 15) ni borrar un grupo de rol (Figura 16). Por último borramos `cajeros`, como se ve en la Figura 17.

![Figura 13](capturas/gestion/10-alta-grupo.png)

*Figura 13. Alta de un grupo.*

![Figura 14](capturas/gestion/11-consulta-grupos.png)

*Figura 14. Consulta de grupos con sus miembros.*

![Figura 15](capturas/gestion/12-error-grupo-repetido.png)

*Figura 15. Grupo que ya existe.*

![Figura 16](capturas/gestion/13-error-grupo-rol.png)

*Figura 16. Los grupos de rol no se pueden borrar.*

![Figura 17](capturas/gestion/14-baja-grupo.png)

*Figura 17. Baja de un grupo.*

**Procesos por usuario activo.** En la Figura 18, `who` muestra dos sesiones abiertas del usuario `ericks`. La primera, `tty2`, es la sesión del escritorio, abierta desde las 21:24. La segunda, `pts/2`, es la ventana de la terminal donde corre el menú. Después de esa lista, el menú preguntó de qué usuario queríamos ver los procesos y escribimos `ericks`.

![Figura 18](capturas/gestion/15-procesos-who.png)

*Figura 18. Usuarios con sesión abierta.*

En la Figura 19 están los procesos de `ericks`. La columna `PID` es el número que identifica a cada proceso; `%CPU` y `%MEM` dicen cuánto procesador y memoria usa; `ELAPSED` es el tiempo que lleva abierto y `CMD` es el programa. El que más consume es `gnome-shell`, el escritorio, con 8.6 % del procesador y 17.7 % de la memoria.

![Figura 19](capturas/gestion/16-procesos-usuario.png)

*Figura 19. Procesos de un usuario activo.*

**Procesos del sistema.** En la Figura 20 están todos los procesos. `PPID` es el proceso que lo abrió, `STIME` la hora en que empezó y `TTY` la terminal; el signo de interrogación significa que corre en segundo plano. El primero, con `PID` 1, es `systemd`, el proceso que arranca a todos los demás al encender el equipo. Los nombres entre corchetes son procesos del propio núcleo de Linux.

![Figura 20](capturas/gestion/17-procesos-sistema.png)

*Figura 20. Procesos del sistema.*

### 4.3 Automatización de tareas

**Pago a distribuidores.** Agregamos a mano un proveedor de prueba de la empresa Bimbo con un pago semanal de 1500 y ejecutamos el script. Esperábamos que apareciera un pago nuevo. Como se ve en la Figura 21, en `datos/pagos.csv` quedó la fecha, el proveedor, la empresa, el monto y el tipo de pago.

![Figura 21](capturas/tareas/03-pago-distribuidores.png)

*Figura 21. Proveedor de prueba y pago registrado.*

**Entrada al módulo.** En el menú principal elegimos la opción 2, como se ve en la Figura 3. El menú nos llevó al submenú de la Figura 22, donde elegimos las tareas `cron` y llegamos a las opciones de la Figura 23.

![Figura 22](capturas/tareas/05-submenu-tareas.png)

*Figura 22. Submenú de automatización de tareas.*

![Figura 23](capturas/tareas/06-submenu-cron.png)

*Figura 23. Menú de tareas cron.*

**Consulta de las tareas fijas.** Elegimos ver las tareas programadas. En la Figura 24 aparecen las dos tareas fijas, el pago a distribuidores y el reporte del disco.

![Figura 24](capturas/tareas/07-ver-cron.png)

*Figura 24. Tareas fijas consultadas desde el menú.*

**Horario incorrecto.** Escribimos `abc 1 2` como horario, que solo tiene tres datos. Esperábamos que el menú lo rechazara y así fue: en la Figura 25 se ve el mensaje que pide exactamente cinco.

![Figura 25](capturas/tareas/08-error-horario.png)

*Figura 25. El menú rechaza un horario incompleto.*

**Tarea nueva de cron.** Programamos una tarea que se repite cada minuto y guarda la fecha y la hora en un archivo de prueba. Para eso usamos `date`, que muestra la fecha y la hora actuales. El menú confirmó que la guardó, como se ve en la Figura 26.

![Figura 26](capturas/tareas/09-nueva-cron.png)

*Figura 26. Tarea cron nueva guardada desde el menú.*

**Tareas de ejemplo de at.** Cargamos los dos ejemplos desde el menú, como se ve en la Figura 27. Después consultamos las pendientes. El menú usa `atq`, que muestra la lista de espera de `at`. En la Figura 28 nuestros ejemplos son las tareas 16 y 17; la 11 ya estaba programada antes de la prueba.

![Figura 27](capturas/tareas/10-ejemplos-at.png)

*Figura 27. Carga de las dos tareas de ejemplo de at.*

![Figura 28](capturas/tareas/11-tareas-at-pendientes.png)

*Figura 28. Tareas at pendientes.*

**Tarea nueva de at.** Programamos otra tarea con `date` para el 1 de diciembre de 2026 a las 20:05. La Figura 29 muestra el comando, la fecha, la hora y la confirmación.

![Figura 29](capturas/tareas/12-nueva-at.png)

*Figura 29. Tarea at nueva con fecha y hora.*

**Ejecución de las tareas.** Salimos del menú para revisar los archivos de prueba. En la Figura 30 se ve que `cron` escribió una línea cada minuto desde las 19:53. En la primera revisión el archivo de `at` todavía no existía, porque no había llegado su hora. En la segunda ya aparece, con la hora 20:05:00. Las dos tareas se ejecutaron cuando debían.

![Figura 30](capturas/tareas/13-ejecucion-real.png)

*Figura 30. Resultado de las tareas cron y at.*

**Limpieza.** Al final quitamos la tarea que se repetía cada minuto con `sed`, un comando que edita archivos de texto. En la Figura 31 el archivo ya no la contiene.

![Figura 31](capturas/tareas/14-limpieza-cron.png)

*Figura 31. Archivo de tareas sin la prueba.*

### 4.4 Respaldo de la información

**Menú de respaldo.** En la Figura 32 están las tres formas de respaldar.

![Figura 32](capturas/respaldo/01-menu-respaldo.png)

*Figura 32. Menú de respaldo.*

**tar con gzip.** Elegimos la opción 1 y presionamos Enter en las dos preguntas para usar las rutas que propone el menú. En la Figura 33 se ve que creó `datos_20261203_232549.tar.gz`, de 434 bytes, y que solo `root` lo puede leer y escribir: eso significa `-rw-------`.

![Figura 33](capturas/respaldo/02-gzip.png)

*Figura 33. Respaldo con tar y gzip.*

**tar con bzip2.** Repetimos con la opción 2. En la Figura 34 el archivo `.tar.bz2` pesa 447 bytes, un poco más que el de `gzip`. Esto pasa porque nuestros archivos son muy pequeños; `bzip2` comprime mejor cuando los archivos son grandes.

![Figura 34](capturas/respaldo/03-bzip2.png)

*Figura 34. Respaldo con tar y bzip2.*

**rsync.** Con la opción 3 copiamos la carpeta de datos a `respaldos/`. En la Figura 35 `rsync` muestra cada archivo que copió y cuántos bytes mandó. En la Figura 36 escribimos otra ruta, `/tmp/copia_datos`, para comprobar que el menú respeta el destino que elegimos.

![Figura 35](capturas/respaldo/04-rsync.png)

*Figura 35. Copia con rsync.*

![Figura 36](capturas/respaldo/05-rsync-otra-ruta.png)

*Figura 36. Copia con rsync a otra ruta.*

**rsync repetido.** Volvimos a copiar a `respaldos/` sin cambiar ningún dato. Esperábamos que no copiara nada, y así fue: en la Figura 37 ya no aparece la lista de archivos y solo mandó 187 bytes, contra 747 la primera vez.

![Figura 37](capturas/respaldo/06-rsync-repetido.png)

*Figura 37. Segunda copia con rsync: no había cambios.*

**Rutas incorrectas.** El menú rechazó una ruta que no empieza con `/`, como se ve en la Figura 38; una carpeta de origen que no existe, en la Figura 39, y un destino dentro de la carpeta de origen, en la Figura 40. En ninguno de estos casos creó un respaldo.

![Figura 38](capturas/respaldo/07-error-ruta.png)

*Figura 38. Ruta que no empieza con /.*

![Figura 39](capturas/respaldo/08-error-origen.png)

*Figura 39. Carpeta de origen que no existe.*

![Figura 40](capturas/respaldo/09-error-destino.png)

*Figura 40. Destino dentro de la carpeta de origen.*

### 4.5 Seguridad

**Nagios.** Al elegir Nagios en el submenú de monitoreo, el menú encendió los servicios y abrió el navegador en `http://localhost/nagios`. Después de entrar con `nagiosadmin` apareció la página de inicio de la Figura 41, que indica que Nagios está corriendo.

![Figura 41](capturas/seguridad/01-nagios-inicio.png)

*Figura 41. Página de inicio de Nagios.*

En la Figura 42 está el resumen del monitoreo: el equipo revisado está encendido, cinco servicios están bien, dos tienen advertencias y uno está en estado crítico. Nagios actualiza esta página sola cada 90 segundos.

![Figura 42](capturas/seguridad/02-nagios-estado.png)

*Figura 42. Resumen del estado de equipos y servicios en Nagios.*

**Wireshark.** En la Figura 43 se ve el submenú de monitoreo con las tres herramientas. Al elegir Wireshark, el menú avisó en qué tarjeta de red empezó a capturar y se abrió la ventana con los paquetes llegando en vivo. Aparecen protocolos como ARP, que busca qué equipo tiene una dirección IP; DHCP, que reparte direcciones en la red, y TCP, que lleva las conexiones.

![Figura 43](capturas/seguridad/03-wireshark.png)

*Figura 43. Wireshark capturando en vivo desde el menú.*

**nmap.** Revisamos nuestro propio equipo, `localhost`. En la Figura 44 la primera opción confirmó que el equipo responde. En la Figura 45 la segunda encontró tres puertos abiertos: el 80, de la página web de Nagios; el 631, que usa el servicio de impresión, y el 9090. `nmap` lo nombra `zeus-admin` porque adivina por el número; en AlmaLinux ese puerto suele ser Cockpit, el panel web de administración.

![Figura 44](capturas/seguridad/04-nmap-equipos.png)

*Figura 44. Equipos conectados con nmap.*

![Figura 45](capturas/seguridad/05-nmap-puertos.png)

*Figura 45. Puertos abiertos con nmap.*

En la Figura 46 pedimos el sistema operativo. `nmap` dijo Linux 2.6, aunque el equipo usa una versión más nueva: esta opción es una estimación a partir de cómo responde el equipo, y no siempre acierta con la versión exacta. En la Figura 47 está la revisión completa mientras trabaja: cada 5 segundos muestra cuánto tiempo lleva y qué porcentaje le falta.

![Figura 46](capturas/seguridad/06-nmap-so.png)

*Figura 46. Sistema operativo detectado con nmap.*

![Figura 47](capturas/seguridad/07-nmap-en-vivo.png)

*Figura 47. Avance en tiempo real de la revisión completa.*

### 4.6 Bitácora

Al final abrimos la bitácora desde el menú principal. En la Figura 48 aparecen, en orden, las acciones de todas nuestras pruebas: las altas y bajas de gestión, las tareas programadas, los respaldos y la apertura de Nagios y Wireshark, cada una con su fecha, su hora y el usuario que la hizo.

![Figura 48](capturas/bitacora.png)

*Figura 48. Bitácora con las acciones de todos los módulos.*

## 5 Conclusiones y Trabajo a futuro

Logramos juntar en un solo menú las tareas principales para administrar el servidor de la tienda: manejar cuentas y grupos, ver los procesos, programar tareas, respaldar la información y vigilar la red. Cada opción pregunta los datos paso a paso, los revisa antes de tocar el sistema y avisa con claridad cuando algo está mal, así alguien que no conoce Linux puede usarlo sin dañar el servidor.

Aprendimos que detrás de una acción sencilla, como dar de alta a una persona, hay varios comandos que deben ejecutarse en orden, y que si uno falla hay que deshacer lo anterior para no dejar el sistema a medias. También vimos en la práctica la diferencia entre `cron` y `at`, por qué `rsync` conviene para respaldos que se repiten y que `bzip2` no siempre gana con archivos pequeños.

Lo más difícil fue trabajar en equipo sobre el mismo proyecto. Tuvimos que ponernos de acuerdo en una estructura común, trabajar cada quien en su rama y unir todo sin que una parte rompiera otra. La base común y la bitácora nos ayudaron a que todos los módulos se vieran y se comportaran igual. Otro reto fue que las ventanas de Nagios y Wireshark aparecieran en el escritorio aunque el menú corra como administrador.

Decidimos no hacer el respaldo con `dump` y `restore`, porque está pensado para respaldar el sistema completo en una memoria USB, y elegimos `rsync`, que respalda las carpetas de la tienda. Tampoco usamos Cacti ni `iftop`, porque con Nagios, Wireshark y `nmap` ya teníamos tres formas de monitorear.

Como trabajo a futuro proponemos agregar el respaldo completo con `dump` y `restore` en una USB, programar respaldos automáticos con `cron` y cambiar las pantallas por ventanas con botones usando `whiptail`, que ya viene instalado en AlmaLinux.

*Pendiente: la opinión de cada integrante sobre lo que aprendió o lo que se le hizo difícil. La plantilla la pide en esta sección.*

## Referencias

[1] E. Nemeth, G. Snyder, T. R. Hein, B. Whaley y D. Mackin, *UNIX and Linux System Administration Handbook*, 5th ed. Addison-Wesley Professional, 2017.

[2] C. Ramey y B. Fox, "GNU Bash Reference Manual". [Online]. Available: https://www.gnu.org/software/bash/manual/. [Accessed: 3/Diciembre/2026].

[3] "useradd(8), Linux manual page". [Online]. Available: https://man7.org/linux/man-pages/man8/useradd.8.html. [Accessed: 3/Diciembre/2026].

[4] "ps(1), Linux manual page". [Online]. Available: https://man7.org/linux/man-pages/man1/ps.1.html. [Accessed: 3/Diciembre/2026].

[5] "crontab(5), Linux manual page". [Online]. Available: https://man7.org/linux/man-pages/man5/crontab.5.html. [Accessed: 3/Diciembre/2026].

[6] "at(1p), Linux manual page". [Online]. Available: https://man7.org/linux/man-pages/man1/at.1p.html. [Accessed: 3/Diciembre/2026].

[7] "GNU tar: an archiver tool". [Online]. Available: https://www.gnu.org/software/tar/manual/. [Accessed: 3/Diciembre/2026].

[8] "GNU Gzip Manual". [Online]. Available: https://www.gnu.org/software/gzip/manual/. [Accessed: 3/Diciembre/2026].

[9] J. Seward, "bzip2 and libbzip2 Manual". [Online]. Available: https://sourceware.org/bzip2/manual/manual.html. [Accessed: 3/Diciembre/2026].

[10] "rsync(1) manual page". [Online]. Available: https://download.samba.org/pub/rsync/rsync.1. [Accessed: 3/Diciembre/2026].

[11] "Nagios Core Documentation". [Online]. Available: https://assets.nagios.com/downloads/nagioscore/docs/nagioscore/4/en/. [Accessed: 3/Diciembre/2026].

[12] "Wireshark User's Guide". [Online]. Available: https://www.wireshark.org/docs/wsug_html_chunked/. [Accessed: 3/Diciembre/2026].

[13] G. Lyon, *Nmap Network Scanning: The Official Nmap Project Guide to Network Discovery and Security Scanning*. Insecure.Com LLC, 2009. [Online]. Available: https://nmap.org/book/.
