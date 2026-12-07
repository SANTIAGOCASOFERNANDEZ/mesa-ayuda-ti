# Mesa de ayuda de TI · Logística Pacífico S.A.S.

Proyecto final · Seminario de Actualización 2026-2 · Caso 1: Mesa de ayuda de TI.

Sistema que recibe solicitudes de soporte de los empleados, las clasifica con un agente de IA, notifica al técnico y permite consultar y gestionar los tickets en lenguaje natural desde Claude Desktop.

## Integrantes

| Nombre completo | Rol | Carpetas |
|---|---|---|
| Santiago Caso Fernandez | Datos, calidad y documentación; servidor MCP | `/datos`, `/mcp`, `/seguridad/matriz_exposicion.md`, `/seguridad/inyeccion_mcp.md`, este README |
| Francisco Javier Renteria | Integración y automatización (n8n) y agente de IA | `/automatizacion`, `/agente`, `/seguridad/prueba_inyeccion.md` |

## El caso

Logística Pacífico S.A.S. recibe solicitudes de soporte informático de varias áreas (ventas, contabilidad, bodega, gerencia). La mesa de ayuda necesita:

- Recibir las solicitudes por un formulario, con validación de los datos.
- Clasificarlas por categoría y prioridad, con plazos de atención según la prioridad (alta 4 h, media 24 h, baja 72 h).
- Resolver automáticamente las que tienen solución en la base de conocimiento y escalar las demás a un técnico.
- Permitir al técnico consultar y actualizar tickets en lenguaje natural.
- Medir el cumplimiento de los plazos con indicadores.

## Arquitectura

```mermaid
flowchart LR
    U[Empleado] -->|Formulario| N8N[n8n local<br/>Form Trigger]
    N8N -->|Crea ticket| DB[(Supabase<br/>Postgres)]
    N8N -->|Clasifica| AG[Agente de IA<br/>Gemini]
    AG -->|Consulta base de conocimiento| DB
    AG -->|Decisión| N8N
    N8N -->|Correo| U
    N8N -->|Telegram| T[Técnico]
    TEC[Técnico] -->|Lenguaje natural| CD[Claude Desktop]
    CD -->|6 herramientas| MCP[Servidor MCP<br/>Node.js]
    MCP --> DB
```

| Pieza | Tecnología | Carpeta |
|---|---|---|
| Base de datos | Supabase (Postgres) con triggers, vistas e indicadores | [`/datos`](datos/) |
| Automatización | n8n local: formulario, agente y notificaciones | [`/automatizacion`](automatizacion/LEEME.md) |
| Agente de clasificación | Google Gemini con salida JSON fija | [`/agente`](agente/) |
| Servidor MCP | Node.js, SDK oficial, zod y supabase-js | [`/mcp`](mcp/) |
| Seguridad | Matriz de exposición y pruebas de inyección | [`/seguridad`](seguridad/) |

### Reglas que aplica la base de datos

- El **radicado** (TI-0001) lo genera solo la base.
- Los **plazos** los calcula un trigger según la prioridad.
- La **primera respuesta** la marca la base cuando el ticket pasa a en curso o cerrado.

### Reglas del caso aplicadas en código, no solo en el prompt

- Todo cambio de contraseña se escala a un técnico y nunca se responde con una clave.
- Un ticket de prioridad alta solo lo cierra un técnico registrado y con una nota de al menos 20 caracteres (el agente no puede cerrarlo).

## Cómo instalar y ejecutar

Requisitos: Node.js 20 o superior, una cuenta de Supabase y Claude Desktop.

1. **Clonar el repositorio**
   ```bash
   git clone https://github.com/SANTIAGOCASOFERNANDEZ/mesa-ayuda-ti.git
   cd mesa-ayuda-ti
   ```
2. **Crear la base de datos.** En el SQL Editor de Supabase ejecuta, en este orden, `datos/esquema.sql`, `datos/indicadores.sql` y `datos/seed.sql`.
3. **Servidor MCP.**
   ```bash
   cd mcp
   npm install
   cp .env.example .env
   ```
   Edita `.env` con tu `SUPABASE_URL` y `SUPABASE_SERVICE_KEY`. Este archivo no se sube al repositorio. En Windows PowerShell, el equivalente de `cp` es `copy .env.example .env`.
4. **Probar en el MCP Inspector.**
   ```bash
   npx @modelcontextprotocol/inspector node index.js
   ```
5. **Registrar en Claude Desktop.** En *Settings → Developer → Edit Config* agrega el bloque de `mcp/claude_desktop_config.ejemplo.json` con la ruta absoluta de tu `index.js`, y reinicia Claude Desktop por completo.
6. **n8n.** Sigue las instrucciones de [`automatizacion/LEEME.md`](automatizacion/LEEME.md): ejecutar con `npx n8n`, importar los flujos con *Import from File* y recrear las 5 credenciales.

## Documentación y pruebas

| Qué | Dónde |
|---|---|
| Modelo de datos y diagrama entidad-relación | [`datos/ESQUEMA.md`](datos/ESQUEMA.md) |
| Plan de pruebas (10 casos) y pruebas con Claude Desktop | [`datos/pruebas.md`](datos/pruebas.md) |
| Pruebas del servidor MCP en el Inspector | [`mcp/evidencias/pruebas_mcp.md`](mcp/evidencias/pruebas_mcp.md) |
| Matriz de exposición del MCP | [`seguridad/matriz_exposicion.md`](seguridad/matriz_exposicion.md) |
| Prueba de inyección por MCP | [`seguridad/inyeccion_mcp.md`](seguridad/inyeccion_mcp.md) |
| Prueba de inyección sobre el agente | [`seguridad/prueba_inyeccion.md`](seguridad/prueba_inyeccion.md) |
| Tablero de indicadores | [Google Sheets](https://docs.google.com/spreadsheets/d/1o0wCW_QgXyxk4GVK3YW_WLy5EcJ3JW7UgXBH_TeTge4/edit?usp=sharing) · capturas en [`datos/evidencias/`](datos/evidencias/) |

## Video de demostración

[Enlace al video (no listado)](PEGAR_ENLACE_AQUI)

## Bitácora de uso de IA

Cada fila corresponde a una ayuda de IA que se usó en el proyecto, qué se aceptó y qué se cambió. Quien aparece en la columna «Quién» puede explicar cada línea.

| Fecha | Quién | Herramienta | Para qué | Qué se aceptó o cambió |
|---|---|---|---|---|
| 2026-12-03 | Santiago | Claude | Orientación para registrar el servidor MCP en Claude Desktop y diagnosticar por qué no aparecía | Se aceptó el diagnóstico: dotenv imprimía una línea por la salida estándar y rompía el protocolo MCP. Se aplicó `quiet: true` en `dotenv.config` de `mcp/index.js` |
| 2026-12-03 | Santiago | Claude | Plan de pruebas en lenguaje natural y plantilla de `datos/pruebas.md` | Se aceptó la estructura; se ejecutaron las pruebas y se reemplazaron los resultados por los reales. Se cambió la prueba 3 (TI-0004 estaba cerrado) y se repitió con TI-0028 |
| 2026-12-03 | Santiago | Claude | Redacción de `seguridad/matriz_exposicion.md` y `seguridad/inyeccion_mcp.md` | Se aceptó la estructura de la guía; se completó con los resultados y capturas propias |
| 2026-12-03 | Santiago | Claude | Corrección de errores de Git (los `git add` se ejecutaron desde la carpeta equivocada) y revisión de claves antes de subir | Se aceptó la secuencia de comandos; se revisó con `git grep` que no hubiera claves en lo preparado |
| 2026-12-05 | Santiago | Claude | Diagnóstico del fallo del aviso por Telegram: la tabla `tecnicos` tenía filas duplicadas sin `telegram_chat_id` | Se aceptó el diagnóstico; se reasignaron los tickets afectados, se eliminaron los duplicados y se comprobó el resultado en Supabase |
| 2026-12-05 | Santiago | Claude | Tablero de indicadores en Google Sheets (libro con una pestaña por indicador y gráfico por categoría) | Se aceptó la estructura; se cargaron los valores reales de las vistas `ind_*` y se actualizaron tras las pruebas finales |
| *[fecha]* | Santiago | *[herramienta]* | Esquema SQL, triggers y vistas de indicadores (`datos/esquema.sql`, `datos/indicadores.sql`) | *[completar]* |
| *[fecha]* | Santiago | *[herramienta]* | Datos de prueba (`datos/seed.sql`) y base de conocimiento | *[completar]* |
| *[fecha]* | Santiago | *[herramienta]* | Código del servidor MCP (`mcp/index.js`) | *[completar]* |
| 2026-12 | Francisco | IA generativa (confirmar herramienta) | Flujo de n8n (formulario, validaciones, notificaciones), prompt y salida estructurada del agente de clasificación, y bitácora de decisiones | Se aceptó la estructura propuesta; se probó y ajustó con casos propios (tickets de hardware, software, red y accesos) y se corrigieron los fallos encontrados, como el aviso de Telegram |

## Seguridad

- Los secretos (clave de Supabase) viven solo en `mcp/.env`, que está en `.gitignore`. El repositorio incluye únicamente `.env.example` con los nombres de las variables.
- La base tiene Row Level Security activo en todas las tablas.
- El servidor MCP expone 6 herramientas con consultas fijas, valida las entradas con zod y no entrega el correo de los solicitantes.
- Detalle en [`seguridad/`](seguridad/).