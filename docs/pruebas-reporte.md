# Pruebas para el reporte (lo que está en `main`)

Guía para probar lo que ya está unido en `main` y tomar las capturas del reporte.

| Parte | Estado en `main` |
|---|---|
| Base: menú, instalador, bitácora | Listo |
| Gestión (Beto) | Listo |
| Respaldo (Diego) | Listo |
| Tareas (Brian) | Falta: el menú dice "Módulo no disponible todavía" |
| Seguridad (Gonzalo) | Falta: el menú dice "Módulo no disponible todavía" |

**Cómo usar esta guía:** sigue los pasos en orden. Donde dice 📸 toma una captura y guárdala con
el nombre que se indica (ej. `01-instalador.png`), así quedan ordenadas para el reporte.

En los menús: escribe el **número** de la opción y Enter. `0` regresa o sale. En las preguntas,
`q` cancela y Enter acepta el valor que aparece entre corchetes `[ ]`.

---

## 0. Preparar

```bash
cd ~/Escritorio/Admin.-Redes---Proyecto-Abarrotes-
git checkout main
git pull
```

## 1. Pruebas automáticas

```bash
./pruebas/correr_todas.sh
```

**Debe salir:** una lista de líneas con `OK`, el resumen `65 OK, 0 FALLA` y al final `Todas las pruebas pasaron.`
📸 `01-pruebas-automaticas.png`

## 2. Instalador

```bash
sudo ./instalar.sh
```

**Debe salir:** pasos marcados con `[hecho]` o `[ya estaba]` y un resumen al final. Si lo corres
otra vez, todo sale como `[ya estaba]` (se puede correr varias veces sin romper nada).
📸 `02-instalador.png` (el resumen final)

## 3. Menú principal

```bash
sudo ./menu.sh
```

**Debe salir:** el menú "ADMINISTRACIÓN · TIENDA DE ABARROTES" con 5 opciones y `0) Salir`.
📸 `03-menu-principal.png`

Prueba extra (sin sudo):

```bash
./menu.sh
```

**Debe salir:** `Este sistema debe ejecutarse con sudo (ejemplo: sudo ./menu.sh)` y el menú no abre. 📸 `03b-menu-sin-sudo.png`

---

## 4. Gestión → Usuarios

Menú principal → `1` Actividades de gestión → `1` Usuarios.

| # | Prueba | Qué escribir | Debe salir | 📸 |
|---|---|---|---|---|
| 4.1 | Alta de comprador | `1` → `juan` → rol `1` (Comprador) → contraseña 2 veces | "Usuario juan creado como comprador (grupo compradores)" | `04-alta-comprador.png` |
| 4.2 | Alta de proveedor | `1` → `lala` → rol `2` → empresa `Lala` → monto `1500` → contraseña | "Usuario lala creado como proveedor" | `05-alta-proveedor.png` |
| 4.3 | Alta de empleado | `1` → `maria` → rol `3` → contraseña | "Usuario maria creado como empleado" | `06-alta-empleado.png` |
| 4.4 | Consulta | `3` | Tabla con juan, lala (con empresa y monto) y maria | `07-consulta-usuarios.png` |
| 4.5 | Error: nombre inválido | `1` → `Juan Perez` | "Nombre inválido..." | `08-error-nombre.png` |
| 4.6 | Error: ya existe | `1` → `juan` | "El usuario juan ya existe." | `09-error-ya-existe.png` |
| 4.7 | Error: monto inválido | `1` → `bimbo` → rol `2` → empresa `Bimbo` → monto `mil` | "Monto inválido..." | `10-error-monto.png` |
| 4.8 | Error: borrar root | `2` → `root` | "No se permite borrar a root." | `11-error-borrar-root.png` |
| 4.9 | Baja | `2` → `maria` → `s` | "Usuario maria borrado." | `12-baja-usuario.png` |

Comprobar en Linux (en otra terminal):

```bash
id juan              # debe mostrar el grupo compradores
id maria             # debe decir "no existe ese usuario"
ls /home             # juan y lala tienen carpeta; maria ya no
```

📸 `13-comprobar-usuarios-linux.png`

## 5. Gestión → Grupos

Gestión → `2` Grupos.

| # | Prueba | Qué escribir | Debe salir | 📸 |
|---|---|---|---|---|
| 5.1 | Alta | `1` → `cajeros` → descripción `Cajeros de turno` | "Grupo cajeros creado." | `14-alta-grupo.png` |
| 5.2 | Consulta | `3` | Lista de grupos con descripción y miembros (juan en compradores, lala en proveedores) | `15-consulta-grupos.png` |
| 5.3 | Error: grupo de rol | `2` → `compradores` | "compradores es un grupo de rol; no se puede borrar." | `16-error-grupo-rol.png` |
| 5.4 | Error: no registrado | `2` → `noexiste` | "noexiste no está registrado..." | `17-error-grupo-noexiste.png` |
| 5.5 | Baja | `2` → `cajeros` → `s` | "Grupo cajeros borrado." | `18-baja-grupo.png` |

Comprobar: `getent group compradores` (debe mostrar a juan). 📸 `19-comprobar-grupos-linux.png`

## 6. Gestión → Procesos

Gestión → `3` Procesos.

| # | Prueba | Qué escribir | Debe salir | 📸 |
|---|---|---|---|---|
| 6.1 | Por usuario activo | `1` → aparece quién tiene sesión (`who`) → escribe tu usuario (`ericks`) | Tabla de procesos de ese usuario (USER, PID, %CPU, %MEM...). `q` para salir | `20-procesos-usuario.png` |
| 6.2 | Del sistema | `2` | Todos los procesos (`ps -ef`). Flechas para moverte, `q` para salir | `21-procesos-sistema.png` |
| 6.3 | Error | `1` → `fantasma` | "El usuario fantasma no existe." | `22-error-procesos.png` |

---

## 7. Respaldo

Menú principal → `3` Respaldo de la información. Las rutas propuestas entre `[ ]` son la carpeta
`datos/` del proyecto (origen) y la carpeta `respaldos/` (destino); con Enter las aceptas.

| # | Prueba | Qué escribir | Debe salir | 📸 |
|---|---|---|---|---|
| 7.1 | tar + gzip | `1` → Enter → Enter | Una línea `ls -lh` con el archivo `datos_<fecha>.tar.gz` y "Respaldo completado correctamente." | `23-respaldo-gzip.png` |
| 7.2 | tar + bzip2 | `2` → Enter → Enter | Archivo `datos_<fecha>.tar.bz2` | `24-respaldo-bzip2.png` |
| 7.3 | rsync | `3` → Enter → `/tmp/copia_datos` | Lista de archivos copiados y "Sincronización rsync completada." | `25-respaldo-rsync.png` |
| 7.4 | rsync otra vez | Repite 7.3 | Casi no copia nada (solo copia lo que cambió) | `26-rsync-incremental.png` |
| 7.5 | Error: ruta relativa | `1` → `datos` | "Ambas rutas deben empezar con /." | `27-error-ruta.png` |
| 7.6 | Error: no existe | `1` → `/noexiste` → Enter | "La carpeta de origen no existe" | `28-error-origen.png` |
| 7.7 | Error: destino dentro del origen | `1` → `/tmp/copia_datos` → `/tmp/copia_datos/sub` | "El destino no puede ser la misma carpeta de origen ni estar dentro de ella." | `29-error-destino.png` |

Comprobar que los respaldos sirven (en otra terminal):

```bash
sudo ls -lh respaldos/                       # los .tar.gz y .tar.bz2
sudo tar -tzf respaldos/datos_*.tar.gz       # contenido del gzip
sudo tar -tjf respaldos/datos_*.tar.bz2      # contenido del bzip2
ls /tmp/copia_datos                          # los CSV copiados por rsync
```

📸 `30-comprobar-respaldos.png`

---

## 8. Bitácora

Menú principal → `5` Ver bitácora.

| # | Prueba | Debe salir | 📸 |
|---|---|---|---|
| 8.1 | `1` Todo | Todas las acciones con fecha, usuario y módulo | `31-bitacora-todo.png` |
| 8.2 | `3` Gestión | Solo altas y bajas de usuarios y grupos | `32-bitacora-gestion.png` |
| 8.3 | `5` Respaldo | Solo los respaldos hechos | `33-bitacora-respaldo.png` |

## 9. Módulos que faltan

Menú principal → `2` Tareas y → `4` Seguridad: por ahora sale "Módulo no disponible todavía.".
No va en el reporte final; cuando Brian y Gonzalo los suban, se agregan sus pruebas aquí.

## 10. Limpiar al terminar

Desde el menú: Gestión → Usuarios → Baja de `juan` y de `lala`. Después:

```bash
rm -rf /tmp/copia_datos
```

---

## Cómo tomar capturas en la máquina virtual

**Dentro de AlmaLinux (GNOME)**, con el teclado dentro de la VM (haz clic en la ventana primero):

| Tecla | Qué captura |
|---|---|
| `Impr Pant` | Toda la pantalla |
| `Alt` + `Impr Pant` | Solo la ventana activa (la terminal). **La mejor para el reporte** |
| `Shift` + `Impr Pant` | Un área que eliges con el mouse |

Se guardan solas en la carpeta **Imágenes** (`~/Imágenes`) con la fecha en el nombre.
Para renombrarlas: `mv ~/Imágenes/"Captura de pantalla"*.png ~/Imágenes/04-alta-comprador.png`
(o con clic derecho → Renombrar en el gestor de Archivos).

**Desde VirtualBox** (si la tecla no funciona dentro de la VM): menú **Ver → Tomar captura de
pantalla** (o `Ctrl derecho` + `E`). Te pregunta dónde guardarla en tu computadora.

**Pasar las capturas a tu computadora** para el reporte: activa en VirtualBox
**Dispositivos → Arrastrar y soltar → Bidireccional** (necesita las Guest Additions) o súbelas a
tu correo o Drive desde Firefox dentro de la VM.

**Consejos:** agranda la letra de la terminal (`Ctrl` + `+`) para que se lea bien, y limpia la
pantalla con `clear` antes de cada prueba.
