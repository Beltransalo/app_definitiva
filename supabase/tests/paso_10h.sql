begin;
-- Datos inventados; todo se revierte con rollback al final.
insert into auth.users (id, email, email_confirmed_at, aud, role) values
  ('91111111-1111-4111-8111-111111111111', 'p10h.admin@example.test', now(), 'authenticated', 'authenticated');

select set_config('request.jwt.claims', '{"sub":"91111111-1111-4111-8111-111111111111","role":"authenticated"}', true);
set local role authenticated;
do $$
declare
  e uuid := '9a000000-0000-4000-8000-000000000001';
  alm uuid := '9a100000-0000-4000-8000-000000000011';
  tie uuid := '9a100000-0000-4000-8000-000000000012';
  p uuid := '9b000000-0000-4000-8000-000000000001';
  motivo uuid;
  i integer;
begin
  perform public.crear_empresa(e, 'P10h', alm, tie, '9c000000-0000-4000-8000-000000000001', 'Ana');
  perform public.guardar_productos_nuevos(e, alm, '9d000000-0000-4000-8000-000000000001',
    jsonb_build_array(jsonb_build_object('id', p, 'nombre', 'Uno', 'sku', 'H-1', 'cantidad', 10)));
  select id into motivo from public.motivos where empresa_id = e and codigo = 'reposicion_tienda';
  for i in 1..2 loop
    -- Dos veces la misma operación: el reintento no gasta número.
    perform public.registrar_transferencia(e, ('9e000000-0000-4000-8000-00000000000' || i)::uuid,
      'h-' || i, motivo, alm, tie,
      jsonb_build_array(jsonb_build_object('id', '9f000000-0000-4000-8000-00000000000' || i, 'producto_id', p, 'cantidad', 1)));
    perform public.registrar_transferencia(e, ('9e000000-0000-4000-8000-00000000000' || i)::uuid,
      'h-' || i, motivo, alm, tie,
      jsonb_build_array(jsonb_build_object('id', '9f000000-0000-4000-8000-00000000000' || i, 'producto_id', p, 'cantidad', 1)));
  end loop;
  if (select array_agg(numero order by numero) from public.movimientos where empresa_id = e and tipo = 'transferencia') <> array[1, 2] then
    raise exception 'FALLO 1: numeración';
  end if;
  if exists (select 1 from public.movimientos where empresa_id = e and tipo <> 'transferencia' and numero is not null) then
    raise exception 'FALLO 2: numeró otro tipo';
  end if;
end $$;
rollback;
