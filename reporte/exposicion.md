# Base de la presentación

Contenido para armar la presentación en PowerPoint con `plantilla de presentación-video.pptx`. Cada sección de este archivo es una diapositiva, en el orden de la plantilla:

- Lo que está en texto normal, listas o tablas va escrito en la diapositiva.
- Las imágenes están en la carpeta `capturas/`; en PowerPoint se insertan con Insertar, Imágenes.
- Lo que está en cursiva es lo que se dice al presentar. Conviene ponerlo en las notas del orador, no en la diapositiva.

Las diapositivas de Metodología y Resultados se pueden duplicar de la diapositiva de la plantilla que ya tiene ese título.

---

## 1. Portada

**Sistema de administración para una tienda de abarrotes en AlmaLinux**

Materia: Administración de Redes

Docente: Yeiny Romero Hernández

---

## 2. Integrantes

| Integrante | Módulo |
|---|---|
| Erick Méndez Grande | Base del sistema |
| Alberto Enrique Sánchez Martínez | Gestión |
| Brian Eduardo Ortiz Sánchez | Tareas |
| Diego Tequipa Tepox | Respaldo |
| Gonzalo Montiel Santos | Seguridad |

---

## 3. Índice

1. Objetivo
2. Introducción
3. Metodología
4. Resultados
5. Conclusiones
6. Referencias

---

## 4. Objetivo

Administrar el servidor de la tienda desde un solo menú, sin recordar comandos.

- Gestión: usuarios, grupos y procesos
- Automatización de tareas: `cron` y `at`
- Respaldo: `tar` con `gzip` y `bzip2`, y `rsync`
- Seguridad: Nagios, Wireshark y `nmap`

*Hicimos un script en Bash que pregunta los datos, los revisa y ejecuta los comandos por nosotros.*

---

## 5. Introducción

Administrar un servidor con comandos sueltos es lento y es fácil equivocarse.

| Módulo | Herramientas |
|---|---|
| Gestión | `useradd`, `userdel`, `groupadd`, `groupdel`, `ps` |
| Tareas | `cron` (se repite), `at` (una sola vez) |
| Respaldo | `tar`, `gzip`, `bzip2`, `rsync` |
| Seguridad | Nagios, Wireshark, `nmap` |

*Elegimos una tienda de abarrotes porque cada opción tiene un uso real: compradores, proveedores con pago semanal y datos que respaldar.*

---

## 6. Metodología: máquina virtual

AlmaLinux 9.9 en VirtualBox, con escritorio gráfico.

*Así pudimos crear y borrar usuarios sin arriesgar nuestras computadoras.*

---

## 7. Metodología: trabajo en equipo con Git

Una rama por integrante, unión en `dev` y versión final en `main`.

*Cada quien programó su módulo sin borrar el trabajo de los demás.*

---

## 8. Metodología: base común

`menu.sh`, `lib/comunes.sh` e `instalar.sh`.

![Menú principal](capturas/tareas/04-menu-principal.png)

*Todas las pantallas usan las mismas funciones, por eso todo el sistema se ve igual. El instalador deja el servidor listo con un comando.*

---

## 9. Metodología: gestión

Alta con rol, teléfono y correo; baja; grupos; procesos.

![Alta de un proveedor](capturas/gestion/02-alta-proveedor.png)

*Cada dato se revisa antes de crear la cuenta, y si falla la contraseña, el menú deshace el alta.*

---

## 10. Metodología: tareas

Pago a distribuidores cada viernes con `cron`; corte de caja con `at`.

![Tareas fijas de cron](capturas/tareas/01-plantilla-cron.png)

*El menú pregunta qué tarea programar y en qué fecha, y rechaza horarios mal escritos.*

---

## 11. Metodología: respaldo

Pregunta qué carpeta respaldar y dónde guardarla.

![Respaldo con gzip](capturas/respaldo/02-gzip.png)

*Cada respaldo lleva fecha y hora en el nombre, y solo el administrador puede leerlo.*

---

## 12. Metodología: seguridad

Submenú de monitoreo con tres herramientas.

![Submenú de monitoreo y Wireshark](capturas/seguridad/03-wireshark.png)

*Las ventanas abren como el usuario del escritorio, porque las del administrador no se ven en AlmaLinux.*

---

## 13. Resultados: gestión

![Consulta de usuarios](capturas/gestion/04-consulta-usuarios.png)

![Consulta de grupos](capturas/gestion/11-consulta-grupos.png)

![El sistema no deja borrar a root](capturas/gestion/08-error-borrar-root.png)

![Procesos del sistema](capturas/gestion/17-procesos-sistema.png)

*Las tres cuentas con su rol, los grupos con sus miembros, la protección de root y todos los procesos del sistema.*

---

## 14. Resultados: tareas

![Tarea cron nueva](capturas/tareas/09-nueva-cron.png)

![Tarea at nueva](capturas/tareas/12-nueva-at.png)

![Las tareas se ejecutaron](capturas/tareas/13-ejecucion-real.png)

*cron escribió una línea cada minuto y at se ejecutó a las 20:05 en punto.*

---

## 15. Resultados: respaldo

![Respaldo con bzip2](capturas/respaldo/03-bzip2.png)

![Primera copia con rsync](capturas/respaldo/04-rsync.png)

![Segunda copia con rsync](capturas/respaldo/06-rsync-repetido.png)

*La segunda vez rsync ya no copió archivos: solo mandó 187 bytes, contra 747 la primera.*

---

## 16. Resultados: seguridad

![Estado en Nagios](capturas/seguridad/02-nagios-estado.png)

![Puertos abiertos con nmap](capturas/seguridad/05-nmap-puertos.png)

![Avance en tiempo real de nmap](capturas/seguridad/07-nmap-en-vivo.png)

*Nagios muestra el estado de los servicios, nmap encontró los puertos 80, 631 y 9090, y su avance se ve en vivo.*

---

## 17. Resultados: bitácora

![Bitácora](capturas/bitacora.png)

*Cada acción de todos los módulos queda anotada con fecha, hora y usuario.*

---

## 18. Conclusiones

- Un solo menú para administrar el servidor, que revisa cada dato antes de tocar el sistema.
- Lo más difícil fue unir el trabajo de todos sin que una parte rompiera otra.
- No hicimos `dump` y `restore` ni Cacti: elegimos `rsync` y tres herramientas de monitoreo.
- A futuro: respaldo completo en USB, respaldos automáticos y ventanas con botones.

---

## 19. Referencias

[1] E. Nemeth et al., *UNIX and Linux System Administration Handbook*, 5th ed., 2017.

[2] GNU Bash Reference Manual. https://www.gnu.org/software/bash/manual/

[3] crontab(5). https://man7.org/linux/man-pages/man5/crontab.5.html

[4] at(1p). https://man7.org/linux/man-pages/man1/at.1p.html

[5] GNU tar. https://www.gnu.org/software/tar/manual/

[6] GNU Gzip. https://www.gnu.org/software/gzip/manual/

[7] bzip2. https://sourceware.org/bzip2/manual/manual.html

[8] rsync(1). https://download.samba.org/pub/rsync/rsync.1

[9] Nagios Core. https://assets.nagios.com/downloads/nagioscore/docs/nagioscore/4/en/

[10] Wireshark User's Guide. https://www.wireshark.org/docs/wsug_html_chunked/

[11] G. Lyon, *Nmap Network Scanning*, 2009. https://nmap.org/book/

[12] useradd(8). https://man7.org/linux/man-pages/man8/useradd.8.html

[13] ps(1). https://man7.org/linux/man-pages/man1/ps.1.html
