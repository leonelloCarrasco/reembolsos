-- ============================================================
-- Reembolsos Médicos — Agrega el N° de solicitud
-- Ejecutar UNA vez en: Supabase Dashboard > SQL Editor > New query
-- No modifica los datos existentes: las solicitudes actuales
-- quedan con el número vacío y puedes completarlo desde la app.
-- ============================================================

alter table reembolsos_solicitudes
  add column if not exists numero_solicitud text;
