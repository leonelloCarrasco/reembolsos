-- ============================================================
-- Reembolsos Médicos — Migración de seguridad
-- Ejecutar UNA vez en: Supabase Dashboard > SQL Editor > New query
--
-- Qué hace:
--   1. Crea una lista de usuarios autorizados y te agrega a ti.
--   2. Reemplaza las políticas RLS para que solo esos usuarios
--      puedan leer/escribir (antes: cualquier usuario autenticado).
--   3. Impide dos solicitudes a la misma entidad para un mismo gasto.
--
-- ANTES DE EJECUTAR: reemplaza TU_CORREO@ejemplo.com por el correo
-- con el que inicias sesión en la app.
-- ============================================================

begin;

-- 1. Usuarios autorizados -------------------------------------
create table if not exists reembolsos_usuarios_autorizados (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);
alter table reembolsos_usuarios_autorizados enable row level security;
-- Sin políticas: nadie la lee ni escribe desde la app; se administra desde el SQL Editor.

insert into reembolsos_usuarios_autorizados (user_id)
select id from auth.users where email = 'TU_CORREO@ejemplo.com'
on conflict do nothing;

-- Si el correo no coincide, se cancela todo para que no quedes sin acceso.
do $$
begin
  if not exists (select 1 from reembolsos_usuarios_autorizados) then
    raise exception 'No se encontró el usuario: revisa el correo en la línea del insert.';
  end if;
end $$;

create or replace function reembolsos_es_autorizado()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (select 1 from reembolsos_usuarios_autorizados where user_id = auth.uid());
$$;

-- 2. Políticas nuevas -----------------------------------------
drop policy if exists "solo autenticados - reembolsos_familiares" on reembolsos_familiares;
drop policy if exists "solo autenticados - reembolsos_gastos" on reembolsos_gastos;
drop policy if exists "solo autenticados - reembolsos_solicitudes" on reembolsos_solicitudes;

create policy "solo autorizados - reembolsos_familiares" on reembolsos_familiares
  for all to authenticated using (reembolsos_es_autorizado()) with check (reembolsos_es_autorizado());

create policy "solo autorizados - reembolsos_gastos" on reembolsos_gastos
  for all to authenticated using (reembolsos_es_autorizado()) with check (reembolsos_es_autorizado());

create policy "solo autorizados - reembolsos_solicitudes" on reembolsos_solicitudes
  for all to authenticated using (reembolsos_es_autorizado()) with check (reembolsos_es_autorizado());

-- 3. Una solicitud por entidad y gasto ------------------------
-- Si falla aquí es porque ya tienes duplicados: revísalos con
--   select gasto_id, entidad, count(*) from reembolsos_solicitudes group by 1,2 having count(*) > 1;
alter table reembolsos_solicitudes
  add constraint reembolsos_solicitudes_gasto_entidad_unica unique (gasto_id, entidad);

commit;

-- Para autorizar a otra persona más adelante:
--   insert into reembolsos_usuarios_autorizados (user_id)
--   select id from auth.users where email = 'otro@correo.com';
