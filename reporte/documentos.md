# Qué documento es para qué

Guía rápida de todos los archivos `.md` del proyecto: para quién es cada uno y cuándo usarlo.

## Entrega final (carpeta `reporte/`)

| Archivo | Para qué es | Cómo se usa |
|---|---|---|
| `exposicion.md` | **Base de la presentación.** Una sección por diapositiva, en el orden de la plantilla: portada, integrantes, índice, objetivo, introducción, metodología, resultados, conclusiones y referencias | En Windows, abrir `plantilla de presentación-video.pptx` en PowerPoint y copiar cada sección a su diapositiva. Lo que está en cursiva va en las notas del orador |
| `reporte-aa.md` | **Reporte escrito con el formato A&A.** Título en español e inglés, autores, resumen, palabras clave, introducción con objetivo y materiales, marco teórico, metodología, resultados, conclusiones y referencias | En Windows, abrir la plantilla A&A en Word y pegar cada sección en su lugar. Faltan la facultad, los correos y la opinión de cada integrante (marcados como *Pendiente*) |
| `reporte.md` | **Reporte explicado para el equipo.** El mismo contenido con la estructura de las diapositivas y más explicación de cada punto | Leerlo para entender todo el sistema antes de exponer. Es la fuente de los otros dos |
| `documentos.md` | Este archivo | Consultarlo cuando no sepas qué archivo abrir |
| `capturas/` | Las 48 imágenes, ordenadas por módulo: `gestion/`, `tareas/`, `respaldo/`, `seguridad/` y `bitacora.png` | Se insertan en Word o PowerPoint. El nombre de cada imagen dice qué muestra |

Los tres documentos usan las mismas capturas, los mismos datos y las mismas 13 referencias, así que no se contradicen. En `reporte.md` y `reporte-aa.md` las figuras llevan el mismo número; en las referencias cambia el orden, porque en A&A usuarios y procesos se explican antes que `cron`.

## Reglas para escribir (rama `erick/base`)

| Archivo | Para qué es |
|---|---|
| `reporte/guia-redaccion.md` | Cómo escribimos: en plural y en pasado, con palabras sencillas, explicando cada comando, sin símbolos y con las figuras numeradas. También trae el orden de las secciones y la lista para revisar antes de entregar |

## Documentación del proyecto (rama `main`)

| Archivo | Para qué es | Quién lo lee |
|---|---|---|
| `README.md` | Presentación del proyecto y qué lee cada quien | Cualquiera que llegue al repositorio |
| `docs/requisitos.md` | **Qué pide el proyecto:** el enunciado oficial, lo que entregamos y lo que decidimos como equipo (rsync en lugar de dump y restore, nmap como tercer monitoreo) | Todos, primero que nada |
| `docs/guia-maquina-virtual.md` | Cómo crear la máquina virtual con AlmaLinux, conectar GitHub e instalar el sistema | Quien prepara su computadora |
| `equipo/GUIA.md` | Cómo trabajamos: dónde está cada cosa, las 5 reglas para programar, las funciones que ya existen, cómo probar y subir a Git | Cada integrante antes de programar |
| `equipo/beto-gestion.md` | Qué programar en el módulo de gestión, paso a paso | Alberto |
| `equipo/brian-tareas.md` | Qué programar en el módulo de tareas, paso a paso | Brian |
| `equipo/diego-respaldo.md` | Qué programar en el módulo de respaldo, paso a paso | Diego |
| `equipo/gonzalo-seguridad.md` | Qué programar en el módulo de seguridad, paso a paso | Gonzalo |
| `docs/specs/0001-sistema-abarrotes/` | Diseño detallado de cada módulo (`0002-base.md` a `0006-seguridad.md`), con un índice (`index.md`) y las razones de cada decisión (`rationale.md`) | Solo de consulta: trae más de lo obligatorio. Si contradice a `requisitos.md` o a tu instrucción, mandan esos dos |

## Borradores viejos (rama `erick/pruebas-reporte`)

| Archivo | Estado |
|---|---|
| `docs/reporte.md` | Primer borrador del reporte. Ya lo reemplazan `reporte.md` y `reporte-aa.md` |
| `docs/pruebas-reporte.md` | Primera guía de capturas. Ya no hace falta: las capturas están tomadas |
