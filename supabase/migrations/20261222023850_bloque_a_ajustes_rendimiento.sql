begin;
alter policy usuarios_select_propio on public.usuarios
  using (id = (select auth.uid()));
alter policy miembros_empresa_select on public.miembros_empresa
  using (usuario_id = (select auth.uid()) or privado.es_administrador(empresa_id));
create index historial_activacion_realizado_por_idx on public.historial_activacion (realizado_por);
create index miembros_empresa_desactivado_por_idx on public.miembros_empresa (desactivado_por);
create index miembros_empresa_reactivado_por_idx on public.miembros_empresa (reactivado_por);
create index ubicaciones_desactivado_por_idx on public.ubicaciones (desactivado_por);
create index ubicaciones_reactivado_por_idx on public.ubicaciones (reactivado_por);
commit;
