# Guía de redacción del reporte y la presentación

Cómo escribir el reporte final y la presentación del sistema de abarrotes. La forma de escribir sale de los documentos de Reserva-Citas-Medicas (`docs/documento-final/planteamiento.md`, `arquitectura.md` y `docs/auditoria/conclusion-general.md`), cambiada a plural porque este proyecto es de equipo. El orden de las secciones sale de `plantilla de presentación-video.pptx`.

## Cómo hablamos

- **En plural y en pasado:** hicimos, decidimos, probamos, logramos, nuestro sistema. Nunca en singular (hice, mi sistema) ni impersonal (se creó, se implementó, se verificó).
- **Prosa que explica:** oraciones completas, en párrafos que dicen qué hicimos, cómo y por qué. Debe sonar como si se lo explicáramos a un compañero que no conoce Linux.
- **Palabras sencillas:** "lo probamos en la máquina virtual" en lugar de "se verificó en entorno real"; "cron lo ejecuta solo" en lugar de "ejecución desatendida"; "instalamos" en lugar de "desplegamos".
- **Cada comando se explica la primera vez que aparece:** qué hace en palabras simples. Los nombres de comandos, archivos y carpetas van en formato de código: `crontab`, `datos/pagos.csv`.
- **Nada de símbolos:** sin flechas (→), virgulillas (~), palomitas (✔) ni puntos medios (·). Tampoco ejemplos forzados entre paréntesis como "(ej. ...)": si hace falta un ejemplo, va en su propia oración.
- **No agregar de más:** solo lo que hicimos y lo que se ve en las capturas. Nada de funciones que no existen o promesas.
- **Dirigido al público:** se escribe como si el sistema fuera a usarlo una tienda real. No se menciona al profesor, la clase, la calificación ni la IA.
- **Lo que no esté definido** lleva una nota en cursiva: *Nota: esta parte todavía puede cambiar.*

### Ejemplo: de impersonal a nuestra forma

Así no:

> Se creó un script independiente dentro de la carpeta tareas/ para ser ejecutado en segundo plano por cron sin intervención interactiva (sin llamadas a funciones ui_*).

Así sí:

> Hicimos el pago a distribuidores como un script aparte, `tareas/pago_distribuidores.sh`, porque cron lo ejecuta solo, sin nadie frente a la pantalla. Por eso el script no pregunta nada: lee la lista de usuarios, busca a los proveedores y anota el pago de la semana de cada uno en `datos/pagos.csv`.

Así no:

> El módulo quedó completamente funcional, verificado en entorno real, con validaciones preventivas contra errores de sintaxis.

Así sí:

> Logramos que el módulo de tareas funcione completo en AlmaLinux. Probamos una tarea cron que se repite cada minuto y una tarea at a dos minutos de la hora actual, y las dos se ejecutaron a tiempo. También revisamos que el menú rechace un horario incompleto o con letras, para que un error al escribir no detenga las demás tareas.

## Figuras

- Se numeran en orden y su pie dice qué se ve: *Figura 3. Menú de tareas cron.*
- El texto las cita antes de que aparezcan: "como se ve en la Figura 3".
- Las capturas se usan tal como las tomó cada integrante, sin recortarlas ni combinarlas.

## Estructura (la de la plantilla de presentación)

El reporte y las diapositivas llevan las mismas secciones y en el mismo orden.

| Sección | Qué lleva en el reporte | Qué lleva en la diapositiva |
|---|---|---|
| **Portada** | Título del proyecto, materia y docente | Lo mismo |
| **Integrantes** | Nombre completo de los cinco y el módulo de cada uno | Nombres y módulo |
| **Índice** | Las secciones de abajo | Lo mismo |
| **Objetivo** | Un párrafo: qué queríamos lograr. Las cuatro opciones del menú (gestión, tareas, respaldo y seguridad) en una lista corta | Una oración y las cuatro opciones |
| **Introducción** | Por qué una tienda de abarrotes necesita administrar su servidor y por qué hicimos un menú en Bash. Después, qué es cada herramienta que usamos (cron, at, tar, rsync, Nagios, Wireshark y nmap), un párrafo corto cada una, y la tabla de software con versiones | El problema en una oración y las herramientas agrupadas por módulo |
| **Metodología** | Los pasos en orden, en plural: preparar la máquina virtual, repartir el trabajo y usar Git, hacer la base común (`menu.sh`, `lib/comunes.sh`, `instalar.sh`) y luego un apartado por módulo. Cada módulo explica qué hicimos y por qué lo hicimos así | Un paso por diapositiva, con una captura y una frase |
| **Resultados** | Las pruebas de cada opción del menú con sus capturas: qué hicimos, qué esperábamos y qué pasó. Incluye los errores que el menú rechaza | Capturas de cada opción funcionando |
| **Conclusiones** | Qué logramos, qué fue lo más difícil, qué decidimos no hacer y por qué (dump-restore y Cacti) y qué se podría agregar después | Tres o cuatro ideas cortas |
| **Referencias** | Numeradas en orden de aparición, como [1], [2], y citadas así en el texto | Las mismas |

## Cómo integrar la parte de cada integrante

Brian y Gonzalo entregaron su parte en Word (`Reporte_Parte_Brian_tareas.docx` y `reporte_parte_gonza_seguridad.docx`). Al pasarla al reporte:

1. Lo que cuenta cómo se programó va en **Metodología**, en el apartado de su módulo.
2. Las pruebas con capturas van en **Resultados**.
3. Su conclusión se junta en la **Conclusión** general; no lleva conclusión propia.
4. Se reescribe en plural y con palabras sencillas, como en los ejemplos de arriba.
5. Se quitan los datos que no aportan al lector, como la ruta personal de la máquina virtual o los números de commit.

## Antes de entregar

- [ ] Todo está en plural y en pasado.
- [ ] No hay "se creó", "se implementó" ni "se verificó".
- [ ] No hay flechas, virgulillas ni otros símbolos.
- [ ] Cada figura tiene número, pie y se cita en el texto.
- [ ] Cada comando se explica la primera vez que aparece.
- [ ] Las secciones siguen el orden de la plantilla.
