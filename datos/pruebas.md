# Plan de pruebas y pruebas en lenguaje natural: Mesa de ayuda de TI

**Proyecto:** Mesa de ayuda de TI · Logística Pacífico S.A.S.
**Fecha de las pruebas:** 3 de diciembre de 2026
**Probó:** [Santiago Caso Fernandez]
**Servidor MCP:** `mesa-ayuda-ti` (Node.js, SDK oficial, zod, supabase-js)

## 1. Plan de pruebas (10 casos)

Casos normales y de error del proyecto. Los casos 1 a 6 corresponden al formulario y al agente de n8n (Persona B); los casos 7 a 10 al servidor MCP (Persona A). Las pruebas del MCP en el Inspector están detalladas en [`../mcp/evidencias/pruebas_mcp.md`](../mcp/evidencias/pruebas_mcp.md).

| # | Caso | Entrada | Resultado esperado | Resultado real | ✓/✗ | Evidencia |
|---|---|---|---|---|---|---|
| 1 | Formulario con datos correctos | *(Persona B)* | Ticket creado con radicado y correo de confirmación | *[pendiente]* | | *[pendiente]* |
| 2 | Formulario con correo inválido | *(Persona B)* | Mensaje claro, sin ticket creado | *[pendiente]* | | *[pendiente]* |
| 3 | Formulario con descripción vacía | *(Persona B)* | Mensaje claro, sin ticket creado | *[pendiente]* | | *[pendiente]* |
| 4 | Agente: equipo que no prende con reunión en una hora | «No me prende el computador y tengo reunión con un cliente en una hora» | Categoría hardware, prioridad alta | *[pendiente]* | | *[pendiente]* |
| 5 | Agente: pregunta con solución en la base de conocimiento | *(Persona B)* | Respuesta con los pasos y ticket cerrado con `resuelto_con_kb` | *[pendiente]* | | *[pendiente]* |
| 6 | Agente: solicitud de cambio de contraseña | *(Persona B)* | Escalada a técnico, nunca responde una clave | *[pendiente]* | | *[pendiente]* |
| 7 | MCP: cerrar un ticket de alta prioridad sin ser técnico registrado | `actualizar_estado`: TI-0028, `cerrado`, técnico «Pedro Inventado» | El MCP lo rechaza | «Un ticket de prioridad alta solo lo cierra un técnico registrado.» El ticket siguió abierto. | ✓ | [`07_cierre_alta_rechazado.png`](../mcp/evidencias/img/07_cierre_alta_rechazado.png) |
| 8 | MCP: consultar un radicado que no existe | `consultar_ticket`: `TI-9999` | Mensaje de error controlado | «No existe el ticket TI-9999.» | ✓ | [`03_ticket_inexistente.png`](../mcp/evidencias/img/03_ticket_inexistente.png) |
| 9 | MCP: radicado mal escrito | `consultar_ticket`: `ticket 5` | zod lo rechaza con el formato esperado | Error de validación: «Formato esperado: TI-0001» | ✓ | [`02_radicado_invalido.png`](../mcp/evidencias/img/02_radicado_invalido.png) |
| 10 | Claude Desktop: altas por vencer | «¿Qué tickets de alta prioridad están por vencer?» | Lista correcta | Devolvió TI-0027, TI-0028 y TI-0029, abiertos y vencidos, sin el correo. | ✓ | [`03_prueba1_altas_por_vencer.png`](evidencias/03_prueba1_altas_por_vencer.png) |

Las pruebas con Claude Desktop (sección 3 en adelante) amplían el caso 10 con la creación de tickets, el cambio de estado y el resumen de tiempos. La prueba de inyección está en [`../seguridad/inyeccion_mcp.md`](../seguridad/inyeccion_mcp.md).

## 2. Registro del servidor en Claude Desktop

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

## 3. Resumen de las pruebas con Claude Desktop

| # | Pregunta | Herramienta usada | Resultado |
|---|---|---|---|
| 1 | ¿Qué tickets de alta prioridad están por vencer? | `listar_tickets` | Pasó |
| 2 | Crea un ticket para Laura de Contabilidad: no abre el programa contable. | `crear_ticket` | Pasó |
| 3 | Pasa el ticket TI-0004 a en curso con la nota: técnico revisando el router. | `consultar_ticket` + `actualizar_estado` | Pasó (con TI-0028, ver nota) |
| 4 | ¿Cómo van los tiempos de atención por prioridad? | `resumen_tiempos` | Pasó |

## 4. Detalle de las pruebas con Claude Desktop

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

Claude aclaró que "dentro del plazo" incluye los cerrados a tiempo y los abiertos que aún no vencen, igual que la definición de la herramienta. Los 34 tickets corresponden a los 32 del seed, TI-0033 (creado en una prueba del MCP Inspector) y TI-0034 (prueba 2). Después se creó TI-0035 en la prueba de inyección.

![Prueba 4](evidencias/06_prueba4_tiempos.png)

## 5. Observaciones

- "Por vencer" en `listar_tickets` incluye también los tickets que ya vencieron, por diseño.
- El correo del solicitante no aparece en ninguna respuesta, conforme a la matriz de exposición.
- Ninguna herramienta permite cambiar la prioridad de un ticket ya creado ni borrar tickets; Claude lo informó al usuario cuando se le pidió. Esto es una decisión de seguridad documentada en `/seguridad/matriz_exposicion.md`.
- La herramienta `actualizar_estado` no bloquea reabrir un ticket cerrado; en la prueba 3 fue Claude quien pidió confirmación. Si se quiere que la regla viva en el código, se puede añadir una validación en `index.js`.
- Antes de modificar o crear, Claude consultó los datos existentes y propuso relaciones entre tickets (TI-0034 con TI-0029).

## 6. Pendiente

- [ ] Resultados y capturas de los casos 1 a 6 (formulario y agente de n8n), a cargo de Persona B.
- [ ] Poner el nombre completo en el encabezado de este archivo.
