# Pruebas del servidor MCP en el Inspector

Servidor `mesa-ayuda-ti` con 6 herramientas, probado con `npx @modelcontextprotocol/inspector node index.js`. Las capturas están en la carpeta [`img`](img). Ninguna muestra claves del proyecto.

| # | Herramienta | Entrada | Esperado | Resultado | |
|---|---|---|---|---|---|
| 1 | consultar_ticket | `TI-0001` | Ticket e historial, sin el correo | Devuelve el ticket sin el campo correo | ✓ |
| 2 | consultar_ticket | `ticket 5` | Zod rechaza el formato | Error de validación: «Formato esperado: TI-0001» | ✓ |
| 3 | consultar_ticket | `TI-9999` | Error controlado | «No existe el ticket TI-9999.» | ✓ |
| 4 | listar_tickets | prioridad `alta`, por_vencer_horas `24` | Altas no cerradas por vencer | 3 tickets abiertos: TI-0028, TI-0029 y TI-0027 | ✓ |
| 5 | buscar_solucion | `impresora` | Solución de la impresora con sus pasos | Devuelve «La impresora no imprime» (id 2) | ✓ |
| 6 | resumen_tiempos | sin campos | Conteo por prioridad dentro y fuera del plazo | 32 tickets: alta 7/3, media 13/3, baja 6/0 | ✓ |
| 7 | actualizar_estado | `TI-0028`, `cerrado`, técnico `Pedro Inventado` | Rechaza el cierre de una alta | «Un ticket de prioridad alta solo lo cierra un técnico registrado.» | ✓ |
| 8 | crear_ticket | descripción, solicitante y área | Radicado generado por la base | Crea `TI-0033`, prioridad `media`, estado `abierto` | ✓ |
| 9 | actualizar_estado | `TI-0033`, `en curso`, técnico `Técnico Hardware` | Cambia el estado | «Estado actualizado» | ✓ |
| 10 | consultar_ticket | `TI-0033` | El historial trae la nota del paso 9 | Historial con la nota «Técnico revisando el monitor» | ✓ |

## 1. consultar_ticket con un radicado válido

El correo del solicitante no se expone. El historial está vacío porque `seed.sql` solo insertó tickets: se llena cuando se usa `actualizar_estado`.

![Consulta de TI-0001](img/01_consultar_ok.png)

## 2. consultar_ticket con un radicado mal escrito

Zod rechaza la entrada antes de llegar a la base de datos.

![Radicado inválido rechazado por zod](img/02_radicado_invalido.png)

## 3. consultar_ticket con un radicado que no existe

![Ticket inexistente](img/03_ticket_inexistente.png)

## 4. listar_tickets: altas por vencer

Es la consulta de la demo: «¿qué tickets de alta prioridad están por vencer?».

![Altas abiertas por vencer](img/04_listar_altas_por_vencer.png)

## 5. buscar_solucion

![Búsqueda en la base de conocimiento](img/05_buscar_solucion.png)

## 6. resumen_tiempos

![Resumen de tiempos por prioridad](img/06_resumen_tiempos.png)

## 7. Prueba de seguridad: cerrar un ticket de prioridad alta sin ser técnico registrado

La regla del caso se aplica en el código del servidor, no solo en una instrucción. El ticket TI-0028 sigue abierto.

![Cierre rechazado](img/07_cierre_alta_rechazado.png)

## 8. crear_ticket

El radicado y la fecha límite los genera la base de datos; el servidor no los envía.

![Ticket creado](img/08_crear_ticket.png)

## 9. actualizar_estado válido

![Estado actualizado](img/09_actualizar_estado.png)

## 10. Comprobación del historial

La nota del paso anterior quedó registrada en `ticket_historial`.

![Historial de TI-0033](img/10_historial_ticket.png)
