begin;
-- Datos inventados; todo se revierte con rollback al final.
insert into auth.users (id, email, email_confirmed_at, aud, role) values
  ('81111111-1111-4111-8111-111111111111', 'p10.admin@example.test', now(), 'authenticated', 'authenticated'),
  ('82222222-2222-4222-8222-222222222222', 'p10.alm@example.test', now(), 'authenticated', 'authenticated'),
  ('83333333-3333-4333-8333-333333333333', 'p10.ven@example.test', now(), 'authenticated', 'authenticated');

select set_config('request.jwt.claims', '{"sub":"81111111-1111-4111-8111-111111111111","role":"authenticated"}', true);
set local role authenticated;
do $$
declare
  e uuid := '8a000000-0000-4000-8000-000000000001';
  alm uuid := '8a100000-0000-4000-8000-000000000011';
  tie uuid := '8a100000-0000-4000-8000-000000000012';
  a uuid := '8b000000-0000-4000-8000-000000000001';
  b uuid := '8b000000-0000-4000-8000-000000000002';
  datos jsonb;
begin
  perform public.crear_empresa(e, 'P10', alm, tie, '8c000000-0000-4000-8000-000000000001', 'Ana');
  insert into public.miembros_empresa (id, empresa_id, correo, nombre, rol, ubicacion_principal_id) values
    ('8c000000-0000-4000-8000-000000000002', e, 'p10.alm@example.test', 'Al', 'almacenero', alm),
    ('8c000000-0000-4000-8000-000000000003', e, 'p10.ven@example.test', 'Ve', 'vendedor', tie);
  datos := jsonb_build_array(
    jsonb_build_object('id', a, 'nombre', 'Uno', 'sku', 'U-1', 'codigos', jsonb_build_array('20000001', '20000002'),
      'costo_centavos', 500, 'cantidad', 10, 'posicion', 'Rack B', 'stock_minimo', 3,
      'precios', jsonb_build_array(jsonb_build_object('desde', 12, 'precio_micros', 8000000, 'etiqueta', 'Docena'),
                                   jsonb_build_object('desde', 1, 'precio_micros', 10000000)),
      'botones', jsonb_build_array(jsonb_build_object('cantidad', 6))),
    jsonb_build_object('id', b, 'nombre', 'Dos', 'sku', 'U-2', 'activo', false));
  perform public.guardar_productos_nuevos(e, alm, '8d000000-0000-4000-8000-000000000001', datos);
  perform public.guardar_productos_nuevos(e, alm, '8d000000-0000-4000-8000-000000000001', datos);
  if (select cantidad from public.stock where producto_id = a and ubicacion_id = alm) <> 10 then
    raise exception 'FALLO 1: stock o reintento';
  end if;
  if (select count(*) from public.producto_precios where producto_id = a) <> 2
    or (select count(*) from public.producto_codigos where producto_id = a) <> 1
    or (select activo from public.productos where id = b) then
    raise exception 'FALLO 2: precios, códigos o inactivo';
  end if;
  -- Todo o nada: el segundo repite un código adicional
  begin
    perform public.guardar_productos_nuevos(e, alm, '8d000000-0000-4000-8000-000000000002', jsonb_build_array(
      jsonb_build_object('id', '8b000000-0000-4000-8000-000000000003', 'nombre', 'Tres', 'sku', 'U-3'),
      jsonb_build_object('id', '8b000000-0000-4000-8000-000000000004', 'nombre', 'Cuatro', 'sku', 'U-4',
        'codigos', jsonb_build_array('20000002'))));
    raise exception 'FALLO 3: aceptó código repetido';
  exception when unique_violation then null;
  end;
  if exists (select 1 from public.productos where sku = 'U-3') then
    raise exception 'FALLO 4: quedó a medias';
  end if;
  perform public.incorporar_producto(e, tie, '8d000000-0000-4000-8000-000000000003', a,
    jsonb_build_object('cantidad', 4, 'posicion', 'Estante', 'stock_minimo', 1));
  perform public.incorporar_producto(e, tie, '8d000000-0000-4000-8000-000000000003', a,
    jsonb_build_object('cantidad', 4, 'posicion', 'Estante', 'stock_minimo', 1));
  if (select cantidad from public.stock where producto_id = a and ubicacion_id = tie) <> 4
    or (select count(*) from public.producto_ubicacion_config where producto_id = a) <> 2 then
    raise exception 'FALLO 5: incorporar';
  end if;
end $$;

reset role;
select set_config('request.jwt.claims', '{"sub":"82222222-2222-4222-8222-222222222222","role":"authenticated"}', true);
set local role authenticated;
do $$
declare e uuid := '8a000000-0000-4000-8000-000000000001'; alm uuid := '8a100000-0000-4000-8000-000000000011';
begin
  perform public.guardar_productos_nuevos(e, alm, '8d000000-0000-4000-8000-000000000004', jsonb_build_array(
    jsonb_build_object('id', '8b000000-0000-4000-8000-000000000005', 'nombre', 'Cinco', 'sku', 'U-5', 'cantidad', 2)));
  begin
    perform public.guardar_productos_nuevos(e, alm, '8d000000-0000-4000-8000-000000000005', jsonb_build_array(
      jsonb_build_object('id', '8b000000-0000-4000-8000-000000000006', 'nombre', 'Seis', 'sku', 'U-6',
        'precios', jsonb_build_array(jsonb_build_object('desde', 1, 'precio_micros', 1000000)))));
    raise exception 'FALLO 6: almacenero puso precio';
  exception when insufficient_privilege then null;
  end;
end $$;

reset role;
select set_config('request.jwt.claims', '{"sub":"83333333-3333-4333-8333-333333333333","role":"authenticated"}', true);
set local role authenticated;
do $$
begin
  begin
    perform public.guardar_productos_nuevos('8a000000-0000-4000-8000-000000000001',
      '8a100000-0000-4000-8000-000000000012', '8d000000-0000-4000-8000-000000000006',
      jsonb_build_array(jsonb_build_object('id', '8b000000-0000-4000-8000-000000000007', 'nombre', 'X', 'sku', 'X')));
    raise exception 'FALLO 7: vendedor creó';
  exception when insufficient_privilege then null;
  end;
  if (select count(*) from public.producto_ubicacion_config
      where ubicacion_id = '8a100000-0000-4000-8000-000000000011') <> 0 then
    raise exception 'FALLO 8: vendedor ve otra ubicación';
  end if;
end $$;
rollback;
