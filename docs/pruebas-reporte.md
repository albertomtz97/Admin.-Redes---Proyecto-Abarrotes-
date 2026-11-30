# Pruebas y capturas para el reporte

Guía para probar lo que ya está en `main` y tomar las capturas que van en
[reporte.md](reporte.md). Cada captura tiene un número de figura del reporte; si la guardas con
el nombre exacto en `docs/capturas/`, aparece sola en el reporte.

| Parte | Estado en `main` |
|---|---|
| Base: menú, instalador, bitácora | Listo |
| Gestión (Beto) | Listo |
| Respaldo (Diego) | Listo |
| Tareas (Brian) | Falta: el menú dice "Módulo no disponible todavía" |
| Seguridad (Gonzalo) | Falta: el menú dice "Módulo no disponible todavía" |

En los menús: escribe el **número** de la opción y Enter. `0` regresa o sale. En las preguntas,
`q` cancela y Enter acepta el valor que aparece entre corchetes `[ ]`.

## Reglas para las capturas

1. **Captura solo la terminal:** haz clic en ella y presiona `Alt` + `Impr Pant`.
2. **Toma la captura cuando aparezca el mensaje, antes de presionar Enter.** Al presionar Enter
   el menú borra la pantalla.
3. Antes de empezar agranda la letra (`Ctrl` + `+`, 2 o 3 veces) y maximiza la terminal.
4. En cada captura debe verse **lo que escribiste y la respuesta del sistema**.
5. Renómbrala con el nombre de la tabla y muévela a `docs/capturas/` (ver el final de la guía).

---

## 0. Preparar

```bash
cd ~/Escritorio/Admin.-Redes---Proyecto-Abarrotes-
git switch erick/pruebas-reporte
git fetch
git merge origin/main        # trae lo último de main
mkdir -p docs/capturas
```

| Fig. | Archivo | Comando | Qué debe verse en la captura |
|---|---|---|---|
| 1 | `00-estructura.png` | `clear; tree -L 2 -I 'respaldos\|docs'` | El árbol de carpetas: `menu.sh`, `instalar.sh`, `lib/`, `modulos/`, `datos/`, `logs/`, `pruebas/` |

## 1. Pruebas automáticas e instalador

| Fig. | Archivo | Comando | Qué debe verse en la captura |
|---|---|---|---|
| 2 | `01-pruebas-automaticas.png` | `clear; ./pruebas/correr_todas.sh` | Las últimas líneas `OK`, el resumen `65 OK, 0 FALLA` y `Todas las pruebas pasaron.` |
| 3 | `02-instalador.png` | `clear; sudo ./instalar.sh` | El resumen final con los pasos `[hecho]` / `[ya estaba]` |

## 2. Menú principal

| Fig. | Archivo | Comando | Qué debe verse en la captura |
|---|---|---|---|
| 4 | `03-menu-principal.png` | `sudo ./menu.sh` | El título "ADMINISTRACIÓN · TIENDA DE ABARROTES", las 5 opciones y `0) Salir` |
| 5 | `03b-menu-sin-sudo.png` | `clear; ./menu.sh` | El comando sin sudo y el mensaje `Este sistema debe ejecutarse con sudo (ejemplo: sudo ./menu.sh)` |

---

## 3. Gestión → Usuarios

Menú principal → `1` Actividades de gestión → `1` Usuarios.

| Fig. | Archivo | Qué escribir | Qué debe verse en la captura |
|---|---|---|---|
| 6 | `04-alta-comprador.png` | `1` → `juan` → rol `1` → contraseña 2 veces | El nombre `juan`, el menú de rol, las preguntas de contraseña y "Usuario juan creado como comprador (grupo compradores)." |
| 7 | `05-alta-proveedor.png` | `1` → `lala` → rol `2` → empresa `Lala` → monto `1500` → contraseña | Empresa `Lala`, monto `1500` y "Usuario lala creado como proveedor (grupo proveedores)." |
| 8 | `06-alta-empleado.png` | `1` → `maria` → rol `3` → contraseña | "Usuario maria creado como empleado (grupo empleados)." |
| 9 | `07-consulta-usuarios.png` | `3` | La tabla con juan, lala (con `Lala` y `1500`) y maria |
| 10 | `08-error-nombre.png` | `1` → `Juan Perez` | `Juan Perez` y "ERROR: Nombre inválido..." |
| 11 | `09-error-ya-existe.png` | `1` → `juan` | "ERROR: El usuario juan ya existe." |
| 12 | `10-error-monto.png` | `1` → `bimbo` → rol `2` → empresa `Bimbo` → monto `mil` | Monto `mil` y "ERROR: Monto inválido (ej. 1500 o 1500.50)." |
| 13 | `11-error-borrar-root.png` | `2` → `root` | "ERROR: No se permite borrar a root." |
| 14 | `12-baja-usuario.png` | `2` → `maria` → `s` | La pregunta "¿Borrar a maria y su carpeta? (s/n)", la `s` y "Usuario maria borrado." |

En **otra terminal** (deja el menú abierto):

| Fig. | Archivo | Comando | Qué debe verse en la captura |
|---|---|---|---|
| 15 | `13-comprobar-usuarios-linux.png` | `clear; id juan; id lala; id maria; ls /home` | juan en `compradores`, lala en `proveedores`, maria "no existe ese usuario" y `/home` sin maria |

## 4. Gestión → Grupos

Gestión → `2` Grupos.

| Fig. | Archivo | Qué escribir | Qué debe verse en la captura |
|---|---|---|---|
| 16 | `14-alta-grupo.png` | `1` → `cajeros` → `Cajeros de turno` | "Grupo cajeros creado." |
| 17 | `15-consulta-grupos.png` | `3` | La lista con `cajeros`, `compradores` (juan) y `proveedores` (lala) |
| 18 | `16-error-grupo-rol.png` | `2` → `compradores` | "ERROR: compradores es un grupo de rol; no se puede borrar." |
| 19 | `17-error-grupo-noexiste.png` | `2` → `noexiste` | "ERROR: noexiste no está registrado en el sistema de la tienda." |
| 20 | `18-baja-grupo.png` | `2` → `cajeros` → `s` | "Grupo cajeros borrado." |
| 21 | `19-comprobar-grupos-linux.png` | En otra terminal: `clear; getent group compradores proveedores cajeros` | compradores con juan, proveedores con lala, y cajeros ya no aparece |

## 5. Gestión → Procesos

Gestión → `3` Procesos.

| Fig. | Archivo | Qué escribir | Qué debe verse en la captura |
|---|---|---|---|
| 22 | `20-procesos-usuario.png` | `1` → Enter → `ericks` | La tabla con columnas USER, PID, %CPU, %MEM, ELAPSED, CMD (sales con `q`) |
| 23 | `21-procesos-sistema.png` | `2` | El inicio de la lista `ps -ef` (UID, PID, PPID...) con procesos de root (sales con `q`) |
| 24 | `22-error-procesos.png` | `1` → Enter → `fantasma` | La salida de `who` y "ERROR: El usuario fantasma no existe." |

En la opción `1` primero aparece la salida de `who` (quién tiene sesión). Si quieres que se vea
en la figura 22, toma antes otra captura con el nombre `20a-who.png`.

---

## 6. Respaldo

Menú principal → `3` Respaldo de la información. Enter acepta las rutas propuestas: la carpeta
`datos/` (origen) y `respaldos/` (destino).

| Fig. | Archivo | Qué escribir | Qué debe verse en la captura |
|---|---|---|---|
| 25 | `23-respaldo-gzip.png` | `1` → Enter → Enter | Las dos rutas, la línea `ls -lh` con `datos_<fecha>.tar.gz` y "Respaldo completado correctamente." |
| 26 | `24-respaldo-bzip2.png` | `2` → Enter → Enter | Igual, con `datos_<fecha>.tar.bz2` |
| 27 | `25-respaldo-rsync.png` | `3` → Enter → `/tmp/copia_datos` | La lista de archivos `.csv` copiados, el resumen `sent ... bytes` y "Sincronización rsync completada." |
| 28 | `26-rsync-incremental.png` | Repite la anterior | El resumen de rsync **sin** lista de CSV (no había cambios) |
| 29 | `27-error-ruta.png` | `1` → `datos` → Enter | "ERROR: Ambas rutas deben empezar con /." |
| 30 | `28-error-origen.png` | `1` → `/noexiste` → Enter | "ERROR: La carpeta de origen no existe: /noexiste" |
| 31 | `29-error-destino.png` | `1` → `/tmp/copia_datos` → `/tmp/copia_datos/sub` | "ERROR: El destino no puede ser la misma carpeta de origen ni estar dentro de ella." |

En **otra terminal**:

| Fig. | Archivo | Comando | Qué debe verse en la captura |
|---|---|---|---|
| 32 | `30-comprobar-respaldos.png` | `clear; sudo sh -c 'ls -lh respaldos/; tar -tzf respaldos/datos_*.tar.gz'; ls /tmp/copia_datos` | Los dos archivos de respaldo con su tamaño, la lista de CSV dentro del `.tar.gz` y los CSV copiados por rsync |

## 7. Bitácora

Menú principal → `5` Ver bitácora. Se abre con scroll; sales con `q`.

| Fig. | Archivo | Qué escribir | Qué debe verse en la captura |
|---|---|---|---|
| 33 | `31-bitacora-todo.png` | `1` | Líneas `fecha \| usuario \| módulo \| mensaje` de base, gestión y respaldo |
| 34 | `32-bitacora-gestion.png` | `3` | Solo líneas de `gestion` (usuarios y grupos agregados y borrados) |
| 35 | `33-bitacora-respaldo.png` | `5` | Solo líneas de `respaldo` (los dos tar y las dos rsync) |

## 8. Módulos que faltan

Tareas (Brian) y Seguridad (Gonzalo): cuando los suban a `main` agrego aquí sus pruebas y
capturas, y en el reporte las secciones 4.6 y 4.8.

## 9. Limpiar al terminar

Desde el menú: Gestión → Usuarios → Baja de `juan` y de `lala`. Después: `rm -rf /tmp/copia_datos`

---

## Cómo tomar, renombrar y subir las capturas

**Tomar** (con clic dentro de la VM):

| Tecla | Qué captura |
|---|---|
| `Alt` + `Impr Pant` | Solo la ventana activa. **Usa esta** |
| `Impr Pant` | Toda la pantalla |
| `Shift` + `Impr Pant` | Un área que eliges con el mouse |

Si la tecla no responde: menú de VirtualBox **Ver → Tomar captura de pantalla** (`Ctrl derecho` +
`E`), pero esa se guarda en tu computadora y no en la VM.

**Renombrar y mover:** se guardan en `~/Imágenes` como "Captura de pantalla de ... .png". Después
de cada captura renombra la última:

```bash
mv "$(ls -t ~/Imágenes/*.png | head -1)" docs/capturas/04-alta-comprador.png
```

**Ver el reporte con las imágenes:** abre `docs/reporte.md` en GitHub (o en VS Code con
`Ctrl` + `Shift` + `V`). Si una figura no aparece, revisa que el nombre del archivo sea exacto.

**Subir al repo** cuando las tengas:

```bash
git add docs/capturas/
git commit -m "docs: capturas del reporte"
git push
```
