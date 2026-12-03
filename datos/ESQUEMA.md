# Esquema de datos · Mesa de ayuda de TI

Base de datos en Supabase (Postgres). El script completo está en [`esquema.sql`](esquema.sql), los datos de prueba en [`seed.sql`](seed.sql) y los indicadores en [`indicadores.sql`](indicadores.sql).

## Diagrama entidad-relación

```mermaid
erDiagram
    tecnicos ||--o{ tickets : "atiende"
    tickets ||--o{ ticket_historial : "tiene"
    tickets ||--o{ bitacora_agente : "genera"

    tecnicos {
        int id PK
        text nombre
        text especialidad
        text telegram_chat_id
        boolean activo
    }
    base_conocimiento {
        int id PK
        text titulo
        text categoria
        text palabras_clave
        text pasos
    }
    tickets {
        text radicado PK
        timestamptz fecha_creacion
        text solicitante
        text correo
        text area
        text descripcion
        text canal
        text categoria
        text prioridad
        text estado
        int tecnico_id FK
        timestamptz fecha_limite
        timestamptz primera_respuesta
        timestamptz fecha_cierre
        boolean resuelto_con_kb
    }
    ticket_historial {
        int id PK
        text radicado FK
        timestamptz fecha
        text autor
        text nota
        text estado_nuevo
    }
    bitacora_agente {
        int id PK
        timestamptz fecha
        text radicado FK
        text entrada
        jsonb salida_json
        boolean escalado
        text motivo
    }
```

`base_conocimiento` no tiene llave foránea: el agente la consulta por palabra clave y guarda el `id` de la solución en su salida (`solucion_kb_id`).

## Tablas

### tickets
Solicitudes de soporte. Es la tabla central.

| Columna | Tipo | Para qué sirve |
|---|---|---|
| radicado | text (PK) | Identificador `TI-0001`. Lo genera la base con la secuencia `ticket_seq`. |
| fecha_creacion | timestamptz | Momento en que se registró. Por defecto `now()`. |
| solicitante | text | Nombre de quien reporta. |
| correo | text | Correo del solicitante. No se expone por MCP. |
| area | text | Área de la empresa del solicitante. |
| descripcion | text | Texto del problema. Se trata siempre como dato, nunca como instrucción. |
| canal | text | `formulario` o `claude_desktop`. |
| categoria | text | `hardware`, `software`, `red`, `accesos` u `otro`. Por defecto `otro`. |
| prioridad | text | `alta`, `media` o `baja`. Por defecto `media`. |
| estado | text | `abierto`, `en curso`, `escalado` o `cerrado`. Por defecto `abierto`. |
| tecnico_id | int (FK) | Técnico asignado (`tecnicos.id`). |
| fecha_limite | timestamptz | La calcula el trigger según la prioridad (alta 4 h, media 24 h, baja 72 h). |
| primera_respuesta | timestamptz | El trigger la marca cuando el ticket pasa de abierto o escalado a en curso o cerrado. |
| fecha_cierre | timestamptz | El trigger la marca al cerrar. |
| resuelto_con_kb | boolean | `true` si se resolvió con la base de conocimiento. |

### tecnicos
Personas que atienden los tickets.

| Columna | Tipo | Para qué sirve |
|---|---|---|
| id | serial (PK) | Identificador del técnico. |
| nombre | text | Nombre del técnico. |
| especialidad | text | `hardware`, `software`, `red`, `accesos` u `otro`. |
| telegram_chat_id | text | Chat al que se le envía la notificación. |
| activo | boolean | Solo los activos reciben tickets. |

### base_conocimiento
Soluciones documentadas que el agente puede sugerir.

| Columna | Tipo | Para qué sirve |
|---|---|---|
| id | serial (PK) | Identificador de la solución. |
| titulo | text | Nombre del problema que resuelve. |
| categoria | text | Misma lista de categorías de los tickets. |
| palabras_clave | text | Términos para buscar la solución. |
| pasos | text | Pasos de la solución. No incluye cambio de contraseña. |

### ticket_historial
Registro de cambios de cada ticket.

| Columna | Tipo | Para qué sirve |
|---|---|---|
| id | serial (PK) | Identificador del registro. |
| radicado | text (FK) | Ticket al que pertenece (`tickets.radicado`). |
| fecha | timestamptz | Cuándo ocurrió el cambio. |
| autor | text | Quién lo hizo (un técnico o `agente-ia`). |
| nota | text | Qué se hizo. |
| estado_nuevo | text | Estado en que quedó el ticket. |

### bitacora_agente
Decisiones del agente de IA, para poder auditarlas. Es interna y no se expone por MCP.

| Columna | Tipo | Para qué sirve |
|---|---|---|
| id | serial (PK) | Identificador del registro. |
| fecha | timestamptz | Cuándo decidió. |
| radicado | text (FK) | Ticket analizado. |
| entrada | text | Texto que recibió el agente. |
| salida_json | jsonb | Respuesta completa del agente (formato del contrato). |
| escalado | boolean | Si decidió escalar a un técnico. |
| motivo | text | Motivo del escalamiento. |

## Vistas

| Vista | Qué devuelve |
|---|---|
| carga_tecnicos | Técnicos activos con su número de tickets en estado abierto, en curso o escalado (`tickets_activos`). |
| ind_primera_respuesta | Horas promedio entre la creación y la primera respuesta. |
| ind_a_tiempo | Porcentaje de tickets atendidos dentro del plazo. |
| ind_por_categoria | Total de tickets por categoría. |
| ind_kb | Porcentaje de tickets resueltos con la base de conocimiento. |

## Reglas aplicadas en la base

- **Radicado:** lo genera la base (`TI-` más la secuencia con 4 dígitos). Nadie lo inventa en código.
- **Trigger `trg_tickets`:** calcula `fecha_limite`, marca `primera_respuesta` y `fecha_cierre`.
- **Restricciones `check`:** limitan categoría, prioridad, estado y canal a los valores permitidos.
- **Seguridad:** Row Level Security activo en todas las tablas y permisos revocados para las claves públicas (`anon`, `authenticated`). Solo la clave `service_role` accede, y vive únicamente en `.env` o en las credenciales de n8n.
