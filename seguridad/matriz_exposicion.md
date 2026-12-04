# Matriz de exposición del servidor MCP `mesa-ayuda-ti`

Qué datos y acciones puede alcanzar Claude Desktop a través del servidor MCP, y por qué.

| Qué | ¿Se expone por MCP? | Por qué |
|---|---|---|
| Consultar y listar tickets | Sí, sin el correo | Necesario para atender; el correo es un dato personal que no hace falta. La consulta usa una lista fija de columnas que no lo incluye. |
| Crear ticket y cambiar estado | Sí, con validación zod | Es la gestión diaria del técnico. Los datos de entrada se validan (longitud, formato de radicado, listas cerradas de estado, categoría y prioridad). |
| Cerrar un ticket de prioridad alta | Solo técnico registrado y nota larga | Regla del caso, aplicada en el código del servidor, no en el prompt: el técnico debe existir y estar activo en `tecnicos`, y la nota debe tener al menos 20 caracteres. |
| Cambiar la prioridad de un ticket existente | No | No existe la herramienta. La prioridad solo se fija al crear o la ajusta el flujo del agente. |
| Borrar tickets o tablas | No existe la herramienta | Reduce el daño posible. |
| SQL libre | No | Evita lecturas o cambios no previstos. Solo hay 6 herramientas con consultas fijas. |
| `bitacora_agente` | No | Es interna del agente de n8n. |
| Clave de Supabase | Nunca | Vive solo en `mcp/.env` (fuera del repositorio por `.gitignore`). Es una clave de alto poder: está documentada como riesgo, la base tiene RLS activo y se rota al terminar el proyecto. |
| Texto de los tickets (descripciones) | Sí, como dato | Es contenido no confiable escrito por usuarios. Se devuelve como dato en la respuesta de la herramienta; el control real contra instrucciones inyectadas son las reglas del código (ver `inyeccion_mcp.md`). |

## Riesgos residuales

- **La clave de servicio salta el RLS.** El servidor usa la clave de servicio, que tiene acceso total a la base. Mitigación: la clave está solo en `.env`, el servidor solo expone 6 consultas fijas y la clave se rota al terminar.
- **Las herramientas que modifican datos dependen de la aprobación del usuario en Claude Desktop.** En la configuración de permisos, `crear_ticket` y `actualizar_estado` están en modo "requiere aprobación".
- **`actualizar_estado` permite reabrir un ticket cerrado.** El código solo restringe el cierre de prioridad alta. Posible mejora: rechazar el paso de `cerrado` a otro estado.
- **El nombre del técnico no se verifica al pasar a "en curso" o "escalado"**, solo al cerrar un ticket de prioridad alta. Queda registrado como autor en `ticket_historial`.
