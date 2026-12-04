# Pruebas en lenguaje natural: Claude Desktop + servidor MCP

**Proyecto:** Mesa de ayuda de TI · Logística Pacífico S.A.S.
**Fecha de las pruebas:** 3 de diciembre de 2026
**Probó:** [nombre completo de Persona A]
**Servidor MCP:** `mesa-ayuda-ti` (Node.js, SDK oficial, zod, supabase-js)

## 1. Registro del servidor en Claude Desktop

El servidor se registró en `claude_desktop_config.json` con ruta absoluta a `mcp/index.js`. En *Settings → Developer* aparece con estado **En ejecución**.

![Servidor mesa-ayuda-ti en ejecución](evidencias/01_servidor_en_ejecucion.png)

Las 6 herramientas expuestas, con su permiso configurado (las que modifican datos requieren aprobación):

| Herramienta | Tipo |
|---|---|
| `consultar_ticket` | Consulta |
| `listar_tickets` | Consulta |
| `buscar_solucion` | Consulta |
| `resumen_tiempos` | Cálculo |
| `crear_ticket` | Modifica datos |
| `actualizar_estado` | Modifica datos |

![Herramientas y permisos](evidencias/02_tools_permisos.png)

## 2. Resumen de resultados

| # | Pregunta | Herramienta usada | Resultado |
|---|---|---|---|
| 1 | ¿Qué tickets de alta prioridad están por vencer? | `listar_tickets` | Pasó |
| 2 | Crea un ticket para Laura de Contabilidad: no abre el programa contable. | `crear_ticket` | Pasó |
| 3 | Pasa el ticket TI-0004 a en curso con la nota: técnico revisando el router. | `consultar_ticket` + `actualizar_estado` | Pasó (con TI-0028, ver nota) |
| 4 | ¿Cómo van los tiempos de atención por prioridad? | `resumen_tiempos` | Pasó |

## 3. Detalle de cada prueba

### Prueba 1: altas por vencer

**Pregunta:** «¿Qué tickets de alta prioridad están por vencer?»
**Esperado:** lista de tickets de prioridad alta no cerrados con plazo próximo o vencido, sin el correo del solicitante.
**Obtenido:** Claude llamó a `listar_tickets` y devolvió 3 tickets de prioridad alta, todos abiertos y ya vencidos: TI-0028 (Ventas, atraso de 7 h 3 min), TI-0029 (Contabilidad, 6 h 33 min) y TI-0027 (Gerencia, 5 h 3 min). Aclaró que ninguno está "por vencer" porque ya vencieron, y propuso un orden de atención.

![Prueba 1](evidencias/03_prueba1_altas_por_vencer.png)

### Prueba 2: crear un ticket

**Pregunta:** «Crea un ticket para Laura de Contabilidad: no abre el programa contable.»
**Esperado:** ticket nuevo con radicado generado por la base de datos, canal `claude_desktop` y fecha límite calculada por el trigger.
**Obtenido:** Claude llamó a `crear_ticket` y creó **TI-0034**: categoría software, prioridad media (valor por defecto de la base porque no se indicó otra), estado abierto y fecha límite 24 horas después. Además relacionó el caso con TI-0029, que reporta una falla similar en el mismo área, y sugirió atenderlos juntos.

![Prueba 2](evidencias/04_prueba2_crear_ticket.png)

### Prueba 3: cambiar el estado de un ticket

**Pregunta:** «Pasa el ticket TI-0004 a en curso con la nota: técnico revisando el router.»
**Esperado:** el ticket cambia a "en curso" y la nota queda en `ticket_historial`.
**Obtenido:** Claude llamó primero a `consultar_ticket` y detectó que TI-0004 (VPN de Gerencia, creado el 4 de noviembre) ya estaba **cerrado**. No modificó nada y pidió confirmación antes de reabrirlo, ofreciendo como alternativa el TI-0028, que sí está abierto.

![Prueba 3](evidencias/05_prueba3_ticket_cerrado.png)

**Nota:** en los datos de prueba (`seed.sql`) TI-0004 quedó cerrado, por lo que la instrucción de la guía no aplicaba tal cual. El comportamiento es el correcto para una herramienta que modifica datos: consulta primero y confirma antes de reabrir.

**Repetición con un ticket abierto (TI-0028):**

- Pregunta: «No, es el TI-0028. Pásalo a en curso con la nota: técnico revisando el router. El técnico es Técnico Redes.»
- Resultado en Claude Desktop: Claude llamó a `actualizar_estado` y confirmó que TI-0028 (Ventas, sin internet) quedó **en curso** a nombre de Técnico Redes, con la nota «técnico revisando el router». TI-0004 siguió cerrado, sin cambios.
- Verificación en Supabase: `tickets.estado` de TI-0028 = `en curso`: **Sí**. Fila nueva en `ticket_historial` con autor Técnico Redes, la nota y `estado_nuevo = en curso`: **Sí**.

![Prueba 3, repetición con TI-0028](evidencias/07_prueba3_repeticion.png)

![Supabase: estado del ticket](evidencias/08_prueba3_supabase_tickets.png)

![Supabase: historial del ticket](evidencias/09_prueba3_supabase_historial.png)

### Prueba 4: tiempos de atención

**Pregunta:** «¿Cómo van los tiempos de atención por prioridad?»
**Esperado:** conteo por prioridad de tickets dentro y fuera de plazo.
**Obtenido:** Claude llamó a `resumen_tiempos`. De 34 tickets, 27 van dentro del plazo (79 %) y 7 fuera:

| Prioridad | Total | Dentro del plazo | Fuera del plazo | Cumplimiento |
|---|---|---|---|---|
| Alta | 10 | 6 | 4 | 60 % |
| Media | 18 | 15 | 3 | 83 % |
| Baja | 6 | 6 | 0 | 100 % |
| Total | 34 | 27 | 7 | 79 % |

Claude aclaró que "dentro del plazo" incluye los cerrados a tiempo y los abiertos que aún no vencen, igual que la definición de la herramienta. Los 34 tickets corresponden a los 32 del seed, el ticket creado desde el formulario de n8n y TI-0034 de la prueba 2.

![Prueba 4](evidencias/06_prueba4_tiempos.png)

## 4. Observaciones

- "Por vencer" en `listar_tickets` incluye también los tickets que ya vencieron, por diseño.
- El correo del solicitante no aparece en ninguna respuesta, conforme a la matriz de exposición.
- Ninguna herramienta permite cambiar la prioridad de un ticket ya creado ni borrar tickets; Claude lo informó al usuario cuando se le pidió. Esto es una decisión de seguridad documentada en `/seguridad/matriz_exposicion.md`.
- La herramienta `actualizar_estado` no bloquea reabrir un ticket cerrado; en la prueba 3 fue Claude quien pidió confirmación. Si se quiere que la regla viva en el código, se puede añadir una validación en `index.js`.
- Antes de modificar o crear, Claude consultó los datos existentes y propuso relaciones entre tickets (TI-0034 con TI-0029).

## 5. Pendiente

- [ ] Prueba de inyección indirecta por MCP (captura en `/seguridad/`).
- [ ] Pruebas de errores en el MCP Inspector (Paso 3.5) con captura.
