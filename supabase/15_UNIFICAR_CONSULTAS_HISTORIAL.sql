-- Unifica las consultas del portal con el historial clínico que consume la app.
-- Ejecutar después de 05_ADMIN_WEB_SCHEMA_RLS.sql y 01_SCHEMA_RLS.sql.
-- No borra public.consultas ni sus filas: copia por id y conserva sincronización
-- para instancias antiguas del portal que todavía escriban en esa tabla.

begin;

do $$
begin
  if to_regclass('public.consultas') is null then
    raise exception 'Falta public.consultas. Ejecuta primero 05_ADMIN_WEB_SCHEMA_RLS.sql.';
  end if;
  if to_regclass('public.historiales_clinicos') is null then
    raise exception 'Falta public.historiales_clinicos. Ejecuta primero 01_SCHEMA_RLS.sql.';
  end if;
  if to_regprocedure('public.es_personal()') is null then
    raise exception 'Falta public.es_personal(). Ejecuta primero 05_ADMIN_WEB_SCHEMA_RLS.sql.';
  end if;
end;
$$;

alter table public.historiales_clinicos
  add column if not exists autorizado boolean not null default false;
alter table public.historiales_clinicos enable row level security;

grant select, insert, update, delete on table public.historiales_clinicos to authenticated;

-- El personal administra expedientes desde el portal.
drop policy if exists personal_historiales_clinicos on public.historiales_clinicos;
create policy personal_historiales_clinicos
  on public.historiales_clinicos for all to authenticated
  using (public.es_personal())
  with check (public.es_personal());

-- El propietario consulta solo filas autorizadas de mascotas vinculadas a su UID.
drop policy if exists historial_autorizado on public.historiales_clinicos;
create policy historial_autorizado
  on public.historiales_clinicos for select to authenticated
  using (
    autorizado
    and exists (
      select 1 from public.mascotas as m
      where m.id = mascota_id and m.cliente_id = (select auth.uid())
    )
  );

-- Restringe cualquier otra política permisiva de SELECT: al propietario solo
-- le permite las filas autorizadas de sus mascotas; el personal conserva acceso.
drop policy if exists historiales_clinicos_scope on public.historiales_clinicos;
create policy historiales_clinicos_scope
  on public.historiales_clinicos as restrictive for select to authenticated
  using (
    public.es_personal()
    or (
      autorizado
      and exists (
        select 1 from public.mascotas as m
        where m.id = mascota_id and m.cliente_id = (select auth.uid())
      )
    )
  );

-- Las consultas anteriores del portal se convierten en entradas visibles para
-- el propietario, conservando el UUID, la fecha, el motivo y el diagnóstico.
insert into public.historiales_clinicos (
  id, mascota_id, fecha, motivo, diagnostico, indicaciones,
  autorizado, created_at, updated_at
)
select
  c.id, c.mascota_id, c.fecha, c.motivo, c.diagnostico, c.observaciones,
  true, c.created_at, c.created_at
from public.consultas as c
on conflict (id) do nothing;

-- Compatibilidad durante la transición: cualquier escritura realizada por una
-- versión antigua del portal se refleja en el historial con el mismo UUID.
create or replace function public.sincronizar_consulta_legacy_historial()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  if tg_op = 'DELETE' then
    delete from public.historiales_clinicos where id = old.id;
    return old;
  end if;

  insert into public.historiales_clinicos (
    id, mascota_id, fecha, motivo, diagnostico, indicaciones,
    autorizado, created_at, updated_at
  ) values (
    new.id, new.mascota_id, new.fecha, new.motivo, new.diagnostico,
    new.observaciones, true, new.created_at, now()
  )
  on conflict (id) do update set
    mascota_id = excluded.mascota_id,
    fecha = excluded.fecha,
    motivo = excluded.motivo,
    diagnostico = excluded.diagnostico,
    indicaciones = excluded.indicaciones,
    autorizado = true,
    updated_at = now();

  return new;
end;
$$;

drop trigger if exists sincronizar_consulta_legacy_historial on public.consultas;
create trigger sincronizar_consulta_legacy_historial
  after insert or update or delete on public.consultas
  for each row execute function public.sincronizar_consulta_legacy_historial();

commit;
