-- indicadores.sql · Mesa de ayuda de TI · Logística Pacífico S.A.S.
-- Cuatro vistas de indicadores sobre la tabla tickets.
-- Ejecutar después de esquema.sql y seed.sql. Se pueden volver a correr sin duplicar nada (create or replace).

-- Tiempo promedio de primera respuesta, en horas
-- (promedio de primera_respuesta - fecha_creacion en los tickets que ya fueron atendidos)
create or replace view ind_primera_respuesta as
select round(avg(extract(epoch from (primera_respuesta - fecha_creacion)) / 3600)::numeric, 2) as horas_promedio
from tickets where primera_respuesta is not null;

-- Porcentaje atendido a tiempo
-- (tickets cerrados antes de fecha_limite, o aún abiertos sin vencer, sobre el total)
create or replace view ind_a_tiempo as
select round(100.0 * count(*) filter (where coalesce(fecha_cierre, now()) <= fecha_limite) / nullif(count(*), 0), 1) as pct_a_tiempo
from tickets;

-- Tickets por categoría
-- (conteo de tickets agrupado por categoria, de mayor a menor)
create or replace view ind_por_categoria as
select categoria, count(*) as total from tickets group by categoria order by total desc;

-- Porcentaje resuelto con la base de conocimiento
-- (tickets con resuelto_con_kb = true sobre el total)
create or replace view ind_kb as
select round(100.0 * count(*) filter (where resuelto_con_kb) / nullif(count(*), 0), 1) as pct_resuelto_kb
from tickets;