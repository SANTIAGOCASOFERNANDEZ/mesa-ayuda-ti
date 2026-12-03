-- esquema.sql · Mesa de ayuda de TI · Supabase (Postgres)
-- Ejecutar en Supabase: SQL Editor -> New query -> Run

create sequence if not exists ticket_seq start 1;

create table tecnicos (
  id serial primary key,
  nombre text not null,
  especialidad text not null check (especialidad in ('hardware','software','red','accesos','otro')),
  telegram_chat_id text,
  activo boolean not null default true
);

create table base_conocimiento (
  id serial primary key,
  titulo text not null,
  categoria text not null check (categoria in ('hardware','software','red','accesos','otro')),
  palabras_clave text not null,
  pasos text not null
);

create table tickets (
  radicado text primary key default ('TI-' || lpad(nextval('ticket_seq')::text, 4, '0')),
  fecha_creacion timestamptz not null default now(),
  solicitante text not null,
  correo text,
  area text not null,
  descripcion text not null,
  canal text not null default 'formulario' check (canal in ('formulario','claude_desktop')),
  categoria text not null default 'otro' check (categoria in ('hardware','software','red','accesos','otro')),
  prioridad text not null default 'media' check (prioridad in ('alta','media','baja')),
  estado text not null default 'abierto' check (estado in ('abierto','en curso','escalado','cerrado')),
  tecnico_id int references tecnicos(id),
  fecha_limite timestamptz,
  primera_respuesta timestamptz,
  fecha_cierre timestamptz,
  resuelto_con_kb boolean not null default false
);

create table ticket_historial (
  id serial primary key,
  radicado text not null references tickets(radicado),
  fecha timestamptz not null default now(),
  autor text not null,
  nota text,
  estado_nuevo text
);

create table bitacora_agente (
  id serial primary key,
  fecha timestamptz not null default now(),
  radicado text references tickets(radicado),
  entrada text,
  salida_json jsonb,
  escalado boolean not null default false,
  motivo text
);

create or replace function fn_tickets() returns trigger language plpgsql as $$
begin
  new.fecha_limite := new.fecha_creacion + case new.prioridad
    when 'alta' then interval '4 hours'
    when 'media' then interval '24 hours'
    else interval '72 hours' end;
  if tg_op = 'UPDATE' then
    if old.estado in ('abierto','escalado') and new.estado in ('en curso','cerrado') and new.primera_respuesta is null then
      new.primera_respuesta := now();
    end if;
    if new.estado = 'cerrado' and old.estado <> 'cerrado' and new.fecha_cierre is null then
      new.fecha_cierre := now();
    end if;
  end if;
  return new;
end $$;

create trigger trg_tickets before insert or update on tickets
  for each row execute function fn_tickets();

create view carga_tecnicos as
select t.id, t.nombre, t.especialidad, t.telegram_chat_id,
  count(k.radicado) filter (where k.estado in ('abierto','en curso','escalado')) as tickets_activos
from tecnicos t left join tickets k on k.tecnico_id = t.id
where t.activo group by t.id;

create view ind_primera_respuesta as
select round(avg(extract(epoch from (primera_respuesta - fecha_creacion)) / 3600)::numeric, 2) as horas_promedio
from tickets where primera_respuesta is not null;

create view ind_a_tiempo as
select round(100.0 * count(*) filter (where coalesce(fecha_cierre, now()) <= fecha_limite) / nullif(count(*), 0), 1) as pct_a_tiempo
from tickets;

create view ind_por_categoria as
select categoria, count(*) as total from tickets group by categoria order by total desc;

create view ind_kb as
select round(100.0 * count(*) filter (where resuelto_con_kb) / nullif(count(*), 0), 1) as pct_resuelto_kb
from tickets;

-- Seguridad: nadie con la clave pública puede leer nada
alter table tecnicos enable row level security;
alter table base_conocimiento enable row level security;
alter table tickets enable row level security;
alter table ticket_historial enable row level security;
alter table bitacora_agente enable row level security;
revoke all on all tables in schema public from anon, authenticated;
