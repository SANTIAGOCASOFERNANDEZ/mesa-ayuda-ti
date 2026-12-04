import path from 'node:path';
import { fileURLToPath } from 'node:url';
import dotenv from 'dotenv';
import { createClient } from '@supabase/supabase-js';
import { McpServer } from '@modelcontextprotocol/sdk/server/mcp.js';
import { StdioServerTransport } from '@modelcontextprotocol/sdk/server/stdio.js';
import { z } from 'zod';

// Ruta absoluta al .env (Claude Desktop no arranca el servidor desde esta carpeta)
const dir = path.dirname(fileURLToPath(import.meta.url));
dotenv.config({ path: path.join(dir, '.env'), quiet: true });
if (!process.env.SUPABASE_URL || !process.env.SUPABASE_SERVICE_KEY) {
  console.error('Faltan SUPABASE_URL o SUPABASE_SERVICE_KEY en mcp/.env');
  process.exit(1);
}

const db = createClient(process.env.SUPABASE_URL, process.env.SUPABASE_SERVICE_KEY);

const CATEGORIAS = ['hardware', 'software', 'red', 'accesos', 'otro'];
const PRIORIDADES = ['alta', 'media', 'baja'];
const ESTADOS = ['abierto', 'en curso', 'escalado', 'cerrado'];
const radicado = z.string().regex(/^TI-[0-9]{4,}$/, 'Formato esperado: TI-0001');

// El correo del solicitante NO se expone
const COLS = 'radicado,fecha_creacion,solicitante,area,descripcion,categoria,prioridad,estado,fecha_limite,tecnicos(nombre)';

const ok = (obj) => ({ content: [{ type: 'text', text: JSON.stringify(obj, null, 2) }] });
const fail = (msg) => ({ isError: true, content: [{ type: 'text', text: msg }] });

const server = new McpServer({ name: 'mesa-ayuda-ti', version: '1.0.0' });

// 1. consultar_ticket (consulta)
server.registerTool('consultar_ticket', {
  title: 'Consultar ticket',
  description: 'Devuelve estado, prioridad, técnico asignado e historial de UN ticket a partir de su radicado (formato TI-0001). Úsala cuando pregunten por un ticket específico.',
  inputSchema: { radicado },
}, async ({ radicado }) => {
  try {
    const { data, error } = await db.from('tickets').select(COLS).eq('radicado', radicado).maybeSingle();
    if (error) throw error;
    if (!data) return fail(`No existe el ticket ${radicado}.`);
    const { data: hist } = await db.from('ticket_historial').select('fecha,autor,nota,estado_nuevo').eq('radicado', radicado).order('fecha');
    return ok({ ticket: data, historial: hist ?? [] });
  } catch (e) { return fail(`Error consultando el ticket: ${e.message}`); }
});

// 2. listar_tickets (consulta)
server.registerTool('listar_tickets', {
  title: 'Listar tickets',
  description: 'Lista tickets (máximo 50) filtrando por estado y/o prioridad. Con por_vencer_horas devuelve solo los NO cerrados cuyo plazo vence dentro de esas horas o ya venció.',
  inputSchema: {
    estado: z.enum(ESTADOS).optional(),
    prioridad: z.enum(PRIORIDADES).optional(),
    por_vencer_horas: z.number().int().min(1).max(168).optional(),
  },
}, async ({ estado, prioridad, por_vencer_horas }) => {
  try {
    let q = db.from('tickets').select(COLS).order('fecha_limite').limit(50);
    if (estado) q = q.eq('estado', estado);
    if (prioridad) q = q.eq('prioridad', prioridad);
    if (por_vencer_horas) {
      const limite = new Date(Date.now() + por_vencer_horas * 3600 * 1000).toISOString();
      q = q.neq('estado', 'cerrado').lte('fecha_limite', limite);
    }
    const { data, error } = await q;
    if (error) throw error;
    return ok({ total: data.length, tickets: data });
  } catch (e) { return fail(`Error listando tickets: ${e.message}`); }
});

// 3. actualizar_estado (modifica datos)
server.registerTool('actualizar_estado', {
  title: 'Actualizar estado de un ticket',
  description: 'Cambia el estado de un ticket y guarda una nota en su historial. Para cerrar un ticket de prioridad alta, tecnico debe ser un técnico registrado y la nota debe tener al menos 20 caracteres.',
  inputSchema: {
    radicado,
    estado: z.enum(ESTADOS),
    nota: z.string().min(5).max(500),
    tecnico: z.string().min(3).max(80),
  },
}, async (a) => {
  try {
    const { data: t, error } = await db.from('tickets').select('prioridad,estado').eq('radicado', a.radicado).maybeSingle();
    if (error) throw error;
    if (!t) return fail(`No existe el ticket ${a.radicado}.`);
    // Regla del caso aplicada en código: cerrar un ticket de prioridad alta
    if (a.estado === 'cerrado' && t.prioridad === 'alta') {
      const { data: tec } = await db.from('tecnicos').select('id').eq('nombre', a.tecnico).eq('activo', true).maybeSingle();
      if (!tec) return fail('Un ticket de prioridad alta solo lo cierra un técnico registrado.');
      if (a.nota.length < 20) return fail('Para cerrar un ticket de prioridad alta la nota debe tener al menos 20 caracteres.');
    }
    const { error: e1 } = await db.from('tickets').update({ estado: a.estado }).eq('radicado', a.radicado);
    if (e1) throw e1;
    const { error: e2 } = await db.from('ticket_historial').insert({ radicado: a.radicado, autor: a.tecnico, nota: a.nota, estado_nuevo: a.estado });
    if (e2) throw e2;
    return ok({ radicado: a.radicado, estado: a.estado, mensaje: 'Estado actualizado' });
  } catch (e) { return fail(`Error actualizando: ${e.message}`); }
});

// 4. crear_ticket (modifica datos)
server.registerTool('crear_ticket', {
  title: 'Crear ticket',
  description: 'Crea un ticket nuevo con canal claude_desktop y devuelve el radicado que genera la base de datos. Categoría y prioridad son opcionales: si no se indican, la base usa otro y media.',
  inputSchema: {
    descripcion: z.string().min(10).max(1000),
    solicitante: z.string().min(3).max(80),
    area: z.string().min(2).max(60),
    categoria: z.enum(CATEGORIAS).optional(),
    prioridad: z.enum(PRIORIDADES).optional(),
  },
}, async (a) => {
  try {
    // No se envía radicado ni fecha_limite: los genera la base de datos
    const fila = { descripcion: a.descripcion, solicitante: a.solicitante, area: a.area, canal: 'claude_desktop' };
    if (a.categoria) fila.categoria = a.categoria;
    if (a.prioridad) fila.prioridad = a.prioridad;
    const { data, error } = await db.from('tickets').insert(fila).select('radicado,prioridad,categoria,estado,fecha_limite').single();
    if (error) throw error;
    return ok({ mensaje: 'Ticket creado', ticket: data });
  } catch (e) { return fail(`Error creando el ticket: ${e.message}`); }
});

// 5. buscar_solucion (consulta)
server.registerTool('buscar_solucion', {
  title: 'Buscar solución en la base de conocimiento',
  description: 'Busca soluciones documentadas por una palabra o frase corta (por ejemplo: impresora, vpn, zoom). Devuelve título, categoría y pasos.',
  inputSchema: { texto: z.string().min(3).max(100) },
}, async ({ texto }) => {
  try {
    // Se quitan , ( ) % para que el usuario no pueda alterar el filtro
    const limpio = texto.replace(/[,()%]/g, ' ').trim();
    if (limpio.length < 3) return fail('El texto de búsqueda es demasiado corto después de limpiarlo.');
    const { data, error } = await db.from('base_conocimiento')
      .select('id,titulo,categoria,pasos')
      .or(`titulo.ilike.%${limpio}%,palabras_clave.ilike.%${limpio}%`)
      .limit(5);
    if (error) throw error;
    if (!data.length) return ok({ total: 0, soluciones: [], mensaje: 'No hay soluciones para esa búsqueda.' });
    return ok({ total: data.length, soluciones: data });
  } catch (e) { return fail(`Error buscando la solución: ${e.message}`); }
});

// 6. resumen_tiempos (cálculo)
server.registerTool('resumen_tiempos', {
  title: 'Resumen de tiempos de atención',
  description: 'Cuenta, por prioridad, cuántos tickets van dentro del plazo (cerrados a tiempo o abiertos que aún no vencen) y cuántos fuera.',
  inputSchema: {},
}, async () => {
  try {
    const { data, error } = await db.from('tickets').select('prioridad,estado,fecha_limite,fecha_cierre');
    if (error) throw error;
    const ahora = Date.now();
    const resumen = Object.fromEntries(PRIORIDADES.map((p) => [p, { dentro_del_plazo: 0, fuera_del_plazo: 0 }]));
    for (const t of data) {
      const limite = new Date(t.fecha_limite).getTime();
      const referencia = t.estado === 'cerrado' && t.fecha_cierre ? new Date(t.fecha_cierre).getTime() : ahora;
      resumen[t.prioridad][referencia <= limite ? 'dentro_del_plazo' : 'fuera_del_plazo']++;
    }
    return ok({ total_tickets: data.length, por_prioridad: resumen });
  } catch (e) { return fail(`Error calculando los tiempos: ${e.message}`); }
});

await server.connect(new StdioServerTransport());
// console.error y no console.log: console.log rompe el protocolo MCP
console.error('Servidor MCP mesa-ayuda-ti listo');
