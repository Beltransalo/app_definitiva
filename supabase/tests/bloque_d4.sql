begin;

-- ============================================================
-- Bloque D4: confirmación de sesión de conteo físico.
-- Datos inventados; todo se revierte con rollback al final.
-- Sin TRUNCATE ni DROP.
-- ============================================================

insert into auth.users (id, email, email_confirmed_at, aud, role) values
  ('da000001-0000-4000-8000-000000000001', 'admin.a.d4@example.test', now(), 'authenticated', 'authenticated'),
  ('da000001-0000-4000-8000-000000000002', 'vendedor.a.d4@example.test', now(), 'authenticated', 'authenticated'),
  ('da000001-0000-4000-8000-000000000003', 'admin.b.d4@example.test', now(), 'authenticated', 'authenticated');

reset role;
select set_config(
  'request.jwt.claims',
  '{"sub":"da000001-0000-4000-8000-000000000001","role":"authenticated"}',
  true
);
set local role authenticated;

select public.crear_empresa(
  'd4000001-0000-4000-8000-000000000001',
  'Empresa A D4',
  'd4100001-0000-4000-8000-000000000001',
  'd4100001-0000-4000-8000-000000000002',
  'd4200001-0000-4000-8000-000000000001',
  'Ana Admin D4'
);

reset role;
select set_config(
  'request.jwt.claims',
  '{"sub":"da000001-0000-4000-8000-000000000003","role":"authenticated"}',
  true
);
set local role authenticated;

select public.crear_empresa(
  'd4000001-0000-4000-8000-000000000002',
  'Empresa B D4',
  'd4100001-0000-4000-8000-000000000003',
  'd4100001-0000-4000-8000-000000000004',
  'd4200001-0000-4000-8000-000000000002',
  'Beto Admin D4'
);

reset role;
insert into public.productos (id, empresa_id, nombre, controla_vencimiento) values
  ('d4500001-0000-4000-8000-000000000001', 'd4000001-0000-4000-8000-000000000001', 'Todo confirma A D4', false),
  ('d4500001-0000-4000-8000-000000000002', 'd4000001-0000-4000-8000-000000000001', 'Sin diferencia D4', false),
  ('d4500001-0000-4000-8000-000000000003', 'd4000001-0000-4000-8000-000000000001', 'Conflicto simple D4', false),
  ('d4500001-0000-4000-8000-000000000004', 'd4000001-0000-4000-8000-000000000001', 'Parcial ajusta D4', false),
  ('d4500001-0000-4000-8000-000000000005', 'd4000001-0000-4000-8000-000000000001', 'Conflicto dos lotes D4', true),
  ('d4500001-0000-4000-8000-000000000006', 'd4000001-0000-4000-8000-000000000001', 'Cancelar parcial ajusta D4', false),
  ('d4500001-0000-4000-8000-000000000007', 'd4000001-0000-4000-8000-000000000001', 'Cancelar parcial conflicto D4', false),
  ('d4500001-0000-4000-8000-000000000008', 'd4000001-0000-4000-8000-000000000001', 'Almacenero confirma D4', false);

insert into public.stock (empresa_id, producto_id, ubicacion_id, cantidad) values
  ('d4000001-0000-4000-8000-000000000001', 'd4500001-0000-4000-8000-000000000001',
   'd4100001-0000-4000-8000-000000000001', 5),
  ('d4000001-0000-4000-8000-000000000001', 'd4500001-0000-4000-8000-000000000002',
   'd4100001-0000-4000-8000-000000000001', 5),
  ('d4000001-0000-4000-8000-000000000001', 'd4500001-0000-4000-8000-000000000003',
   'd4100001-0000-4000-8000-000000000001', 10),
  ('d4000001-0000-4000-8000-000000000001', 'd4500001-0000-4000-8000-000000000004',
   'd4100001-0000-4000-8000-000000000001', 5),
  ('d4000001-0000-4000-8000-000000000001', 'd4500001-0000-4000-8000-000000000006',
   'd4100001-0000-4000-8000-000000000001', 5),
  ('d4000001-0000-4000-8000-000000000001', 'd4500001-0000-4000-8000-000000000007',
   'd4100001-0000-4000-8000-000000000001', 10),
  ('d4000001-0000-4000-8000-000000000001', 'd4500001-0000-4000-8000-000000000008',
   'd4100001-0000-4000-8000-000000000001', 5);

insert into public.stock_lotes
  (empresa_id, producto_id, ubicacion_id, fecha_vencimiento, codigo_lote, cantidad)
values
  ('d4000001-0000-4000-8000-000000000001', 'd4500001-0000-4000-8000-000000000005',
   'd4100001-0000-4000-8000-000000000001', '2027-06-01', 'LA', 5),
  ('d4000001-0000-4000-8000-000000000001', 'd4500001-0000-4000-8000-000000000005',
   'd4100001-0000-4000-8000-000000000001', '2027-06-02', 'LB', 5);

select set_config(
  'request.jwt.claims',
  '{"sub":"da000001-0000-4000-8000-000000000001","role":"authenticated"}',
  true
);
set local role authenticated;

-- ------------------------------------------------------------
-- 1) Todo se confirma; reintento con la misma clave.
-- ------------------------------------------------------------
do $$
declare
  v_res jsonb;
  v_res2 jsonb;
begin
  if public.iniciar_sesion_conteo(
    'd4000001-0000-4000-8000-000000000001',
    'd4400001-0000-4000-8000-000000000001',
    'd4-s1-ini',
    'd4100001-0000-4000-8000-000000000001'
  ) is distinct from 'd4400001-0000-4000-8000-000000000001'::uuid then
    raise exception 'S1: iniciar devolvió un id inesperado';
  end if;

  perform public.registrar_linea_conteo(
    'd4000001-0000-4000-8000-000000000001',
    'd4400001-0000-4000-8000-000000000001',
    'd4600001-0000-4000-8000-000000000001',
    'd4-s1-l1',
    'd4500001-0000-4000-8000-000000000001',
    8
  );
  perform public.registrar_linea_conteo(
    'd4000001-0000-4000-8000-000000000001',
    'd4400001-0000-4000-8000-000000000001',
    'd4600001-0000-4000-8000-000000000002',
    'd4-s1-l2',
    'd4500001-0000-4000-8000-000000000002',
    5
  );

  v_res := public.confirmar_sesion_conteo(
    'd4000001-0000-4000-8000-000000000001',
    'd4400001-0000-4000-8000-000000000001',
    'd4-s1-conf'
  );
  if v_res is distinct from jsonb_build_object(
    'estado_sesion', 'confirmada',
    'ajustados', 1,
    'sin_diferencia', 1,
    'conflictos', '[]'::jsonb
  ) then
    raise exception 'S1: resultado inesperado %', v_res;
  end if;

  v_res2 := public.confirmar_sesion_conteo(
    'd4000001-0000-4000-8000-000000000001',
    'd4400001-0000-4000-8000-000000000001',
    'd4-s1-conf'
  );
  if v_res2 is distinct from v_res then
    raise exception 'S1: el reintento idempotente devolvió %', v_res2;
  end if;
end;
$$;

reset role;
do $$
declare
  v_mov uuid;
begin
  if (select cantidad from public.stock
      where empresa_id = 'd4000001-0000-4000-8000-000000000001'
        and producto_id = 'd4500001-0000-4000-8000-000000000001'
        and ubicacion_id = 'd4100001-0000-4000-8000-000000000001') <> 8 then
    raise exception 'S1: stock esperado 8';
  end if;
  if exists (
    select 1 from public.conteo_lineas
    where empresa_id = 'd4000001-0000-4000-8000-000000000001'
      and sesion_id = 'd4400001-0000-4000-8000-000000000001'
      and estado <> 'confirmada'
  ) then
    raise exception 'S1: quedaron líneas sin confirmar';
  end if;
  if not exists (
    select 1 from public.sesiones_conteo
    where empresa_id = 'd4000001-0000-4000-8000-000000000001'
      and id = 'd4400001-0000-4000-8000-000000000001'
      and estado = 'confirmada'
      and confirmada_por is not null
      and confirmada_en is not null
  ) then
    raise exception 'S1: la sesión no quedó confirmada';
  end if;
  select movimiento_id into v_mov
  from public.conteo_lineas
  where empresa_id = 'd4000001-0000-4000-8000-000000000001'
    and sesion_id = 'd4400001-0000-4000-8000-000000000001'
    and producto_id = 'd4500001-0000-4000-8000-000000000001';
  if v_mov is null then
    raise exception 'S1: falta movimiento en la línea ajustada';
  end if;
  if (select count(*) from public.movimientos
      where empresa_id = 'd4000001-0000-4000-8000-000000000001'
        and clave_idempotencia like 'conteo:d4400001-0000-4000-8000-000000000001:%') <> 1 then
    raise exception 'S1: el reintento duplicó movimientos';
  end if;
end;
$$;
set local role authenticated;

-- ------------------------------------------------------------
-- 2) Confirmación parcial, conflicto de dos lotes, recontar
--    un lote, segundo lote, segunda confirmación sin duplicar.
-- ------------------------------------------------------------
do $$
begin
  perform public.iniciar_sesion_conteo(
    'd4000001-0000-4000-8000-000000000001',
    'd4400001-0000-4000-8000-000000000002',
    'd4-s2-ini',
    'd4100001-0000-4000-8000-000000000001'
  );
  perform public.registrar_linea_conteo(
    'd4000001-0000-4000-8000-000000000001',
    'd4400001-0000-4000-8000-000000000002',
    'd4600001-0000-4000-8000-000000000003',
    'd4-s2-l1',
    'd4500001-0000-4000-8000-000000000003',
    4
  );
  perform public.registrar_linea_conteo(
    'd4000001-0000-4000-8000-000000000001',
    'd4400001-0000-4000-8000-000000000002',
    'd4600001-0000-4000-8000-000000000004',
    'd4-s2-l2',
    'd4500001-0000-4000-8000-000000000004',
    7
  );
end;
$$;

reset role;
insert into public.conteo_lineas (
  id, empresa_id, sesion_id, producto_id,
  fecha_vencimiento, codigo_lote, controla_vencimiento,
  version_control_vencimiento, stock_momento, cantidad_contada,
  estado, movimiento_id, contado_por, contado_en, actualizado_en
)
select
  'd4600001-0000-4000-8000-000000000005',
  'd4000001-0000-4000-8000-000000000001',
  'd4400001-0000-4000-8000-000000000002',
  'd4500001-0000-4000-8000-000000000005',
  '2027-06-01', 'LA', p.controla_vencimiento,
  p.version_control_vencimiento, 5, 3,
  'pendiente', null,
  (select cl.contado_por from public.conteo_lineas cl
    where cl.empresa_id = 'd4000001-0000-4000-8000-000000000001'
      and cl.sesion_id = 'd4400001-0000-4000-8000-000000000002'
    limit 1),
  now(), now()
from public.productos p
where p.empresa_id = 'd4000001-0000-4000-8000-000000000001'
  and p.id = 'd4500001-0000-4000-8000-000000000005';

insert into public.conteo_lineas (
  id, empresa_id, sesion_id, producto_id,
  fecha_vencimiento, codigo_lote, controla_vencimiento,
  version_control_vencimiento, stock_momento, cantidad_contada,
  estado, movimiento_id, contado_por, contado_en, actualizado_en
)
select
  'd4600001-0000-4000-8000-000000000006',
  'd4000001-0000-4000-8000-000000000001',
  'd4400001-0000-4000-8000-000000000002',
  'd4500001-0000-4000-8000-000000000005',
  '2027-06-02', 'LB', p.controla_vencimiento,
  p.version_control_vencimiento, 5, 4,
  'pendiente', null,
  (select cl.contado_por from public.conteo_lineas cl
    where cl.empresa_id = 'd4000001-0000-4000-8000-000000000001'
      and cl.sesion_id = 'd4400001-0000-4000-8000-000000000002'
    limit 1),
  now(), now()
from public.productos p
where p.empresa_id = 'd4000001-0000-4000-8000-000000000001'
  and p.id = 'd4500001-0000-4000-8000-000000000005';

do $$
declare
  v_usuario uuid;
  v_motivo uuid;
  v_mov uuid := 'd4700001-0000-4000-8000-000000000001';
begin
  select creado_por into v_usuario
  from public.sesiones_conteo
  where empresa_id = 'd4000001-0000-4000-8000-000000000001'
    and id = 'd4400001-0000-4000-8000-000000000002';
  select id into v_motivo
  from public.motivos
  where empresa_id = 'd4000001-0000-4000-8000-000000000001'
    and codigo = 'conteo_fisico';

  insert into public.movimientos (
    id, empresa_id, tipo, motivo_id, ubicacion_id, usuario_id, clave_idempotencia
  )
  values (
    v_mov, 'd4000001-0000-4000-8000-000000000001', 'ajuste', v_motivo,
    'd4100001-0000-4000-8000-000000000001', v_usuario, 'd4-s2-mov-real'
  );

  insert into public.movimiento_costos (
    empresa_id, movimiento_id, producto_id, costo_vigente_centavos
  ) values
    ('d4000001-0000-4000-8000-000000000001', v_mov,
     'd4500001-0000-4000-8000-000000000003', 0),
    ('d4000001-0000-4000-8000-000000000001', v_mov,
     'd4500001-0000-4000-8000-000000000005', 0);

  insert into public.movimiento_lineas (
    id, empresa_id, movimiento_id, producto_id, ubicacion_id,
    cantidad, fecha_vencimiento, codigo_lote,
    controla_vencimiento, version_control_vencimiento
  )
  select
    'd4800001-0000-4000-8000-000000000001',
    'd4000001-0000-4000-8000-000000000001', v_mov,
    'd4500001-0000-4000-8000-000000000003',
    'd4100001-0000-4000-8000-000000000001', -8,
    null, null, p.controla_vencimiento, p.version_control_vencimiento
  from public.productos p
  where p.empresa_id = 'd4000001-0000-4000-8000-000000000001'
    and p.id = 'd4500001-0000-4000-8000-000000000003';

  insert into public.movimiento_lineas (
    id, empresa_id, movimiento_id, producto_id, ubicacion_id,
    cantidad, fecha_vencimiento, codigo_lote,
    controla_vencimiento, version_control_vencimiento
  )
  select
    'd4800001-0000-4000-8000-000000000002',
    'd4000001-0000-4000-8000-000000000001', v_mov,
    'd4500001-0000-4000-8000-000000000005',
    'd4100001-0000-4000-8000-000000000001', -5,
    '2027-06-01', 'LA', p.controla_vencimiento, p.version_control_vencimiento
  from public.productos p
  where p.empresa_id = 'd4000001-0000-4000-8000-000000000001'
    and p.id = 'd4500001-0000-4000-8000-000000000005';

  insert into public.movimiento_lineas (
    id, empresa_id, movimiento_id, producto_id, ubicacion_id,
    cantidad, fecha_vencimiento, codigo_lote,
    controla_vencimiento, version_control_vencimiento
  )
  select
    'd4800001-0000-4000-8000-000000000003',
    'd4000001-0000-4000-8000-000000000001', v_mov,
    'd4500001-0000-4000-8000-000000000005',
    'd4100001-0000-4000-8000-000000000001', -5,
    '2027-06-02', 'LB', p.controla_vencimiento, p.version_control_vencimiento
  from public.productos p
  where p.empresa_id = 'd4000001-0000-4000-8000-000000000001'
    and p.id = 'd4500001-0000-4000-8000-000000000005';

  perform privado.restar_stock(
    'd4000001-0000-4000-8000-000000000001',
    'd4500001-0000-4000-8000-000000000003',
    'd4100001-0000-4000-8000-000000000001',
    false, null, null, 8
  );
  perform privado.restar_stock(
    'd4000001-0000-4000-8000-000000000001',
    'd4500001-0000-4000-8000-000000000005',
    'd4100001-0000-4000-8000-000000000001',
    true, '2027-06-01'::date, 'LA', 5
  );
  perform privado.restar_stock(
    'd4000001-0000-4000-8000-000000000001',
    'd4500001-0000-4000-8000-000000000005',
    'd4100001-0000-4000-8000-000000000001',
    true, '2027-06-02'::date, 'LB', 5
  );
end;
$$;
set local role authenticated;

do $$
declare
  v_res jsonb;
begin
  v_res := public.confirmar_sesion_conteo(
    'd4000001-0000-4000-8000-000000000001',
    'd4400001-0000-4000-8000-000000000002',
    'd4-s2-a'
  );
  if v_res is distinct from jsonb_build_object(
    'estado_sesion', 'abierta',
    'ajustados', 1,
    'sin_diferencia', 0,
    'conflictos', jsonb_build_array(
      'd4500001-0000-4000-8000-000000000003',
      'd4500001-0000-4000-8000-000000000005'
    )
  ) then
    raise exception 'S2a: resultado inesperado %', v_res;
  end if;
end;
$$;

reset role;
do $$
begin
  if (select cantidad from public.stock
      where empresa_id = 'd4000001-0000-4000-8000-000000000001'
        and producto_id = 'd4500001-0000-4000-8000-000000000004'
        and ubicacion_id = 'd4100001-0000-4000-8000-000000000001') <> 7 then
    raise exception 'S2a: stock esperado 7 en producto ajustado';
  end if;
  if (select estado from public.conteo_lineas
      where empresa_id = 'd4000001-0000-4000-8000-000000000001'
        and sesion_id = 'd4400001-0000-4000-8000-000000000002'
        and producto_id = 'd4500001-0000-4000-8000-000000000003') <> 'conflicto' then
    raise exception 'S2a: línea simple no quedó en conflicto';
  end if;
  if (select estado from public.conteo_lineas
      where empresa_id = 'd4000001-0000-4000-8000-000000000001'
        and sesion_id = 'd4400001-0000-4000-8000-000000000002'
        and producto_id = 'd4500001-0000-4000-8000-000000000004') <> 'confirmada' then
    raise exception 'S2a: línea ajustada no quedó confirmada';
  end if;
  if (select count(*) from public.conteo_lineas
      where empresa_id = 'd4000001-0000-4000-8000-000000000001'
        and sesion_id = 'd4400001-0000-4000-8000-000000000002'
        and producto_id = 'd4500001-0000-4000-8000-000000000005'
        and estado = 'conflicto') <> 2 then
    raise exception 'S2a: los dos lotes debían quedar en conflicto';
  end if;
  if (select count(*) from public.movimientos
      where empresa_id = 'd4000001-0000-4000-8000-000000000001'
        and clave_idempotencia like 'conteo:d4400001-0000-4000-8000-000000000002:%') <> 1 then
    raise exception 'S2a: cantidad inesperada de movimientos';
  end if;
end;
$$;
set local role authenticated;

do $$
declare
  v_res jsonb;
begin
  v_res := public.confirmar_sesion_conteo(
    'd4000001-0000-4000-8000-000000000001',
    'd4400001-0000-4000-8000-000000000002',
    'd4-s2-b'
  );
  if v_res is distinct from jsonb_build_object(
    'estado_sesion', 'abierta',
    'ajustados', 0,
    'sin_diferencia', 0,
    'conflictos', jsonb_build_array(
      'd4500001-0000-4000-8000-000000000003',
      'd4500001-0000-4000-8000-000000000005'
    )
  ) then
    raise exception 'S2b: resultado inesperado %', v_res;
  end if;
end;
$$;

reset role;
do $$
begin
  if (select count(*) from public.movimientos
      where empresa_id = 'd4000001-0000-4000-8000-000000000001'
        and clave_idempotencia like 'conteo:d4400001-0000-4000-8000-000000000002:%') <> 1 then
    raise exception 'S2b: la segunda confirmación duplicó movimientos';
  end if;
  if (select cantidad from public.stock
      where empresa_id = 'd4000001-0000-4000-8000-000000000001'
        and producto_id = 'd4500001-0000-4000-8000-000000000004'
        and ubicacion_id = 'd4100001-0000-4000-8000-000000000001') <> 7 then
    raise exception 'S2b: el stock ajustado cambió tras reintentar';
  end if;
end;
$$;

-- Recontar solo el lote LA: queda pendiente porque LB sigue en conflicto.
update public.conteo_lineas
   set estado = 'pendiente',
       stock_momento = 0,
       cantidad_contada = 2,
       actualizado_en = now()
 where empresa_id = 'd4000001-0000-4000-8000-000000000001'
   and sesion_id = 'd4400001-0000-4000-8000-000000000002'
   and producto_id = 'd4500001-0000-4000-8000-000000000005'
   and fecha_vencimiento = '2027-06-01'
   and codigo_lote = 'LA';
set local role authenticated;

do $$
declare
  v_res jsonb;
begin
  v_res := public.confirmar_sesion_conteo(
    'd4000001-0000-4000-8000-000000000001',
    'd4400001-0000-4000-8000-000000000002',
    'd4-s2-c'
  );
  if v_res is distinct from jsonb_build_object(
    'estado_sesion', 'abierta',
    'ajustados', 0,
    'sin_diferencia', 0,
    'conflictos', jsonb_build_array(
      'd4500001-0000-4000-8000-000000000003',
      'd4500001-0000-4000-8000-000000000005'
    )
  ) then
    raise exception 'S2c: resultado inesperado %', v_res;
  end if;
end;
$$;

reset role;
do $$
begin
  if (select estado from public.conteo_lineas
      where empresa_id = 'd4000001-0000-4000-8000-000000000001'
        and sesion_id = 'd4400001-0000-4000-8000-000000000002'
        and producto_id = 'd4500001-0000-4000-8000-000000000005'
        and codigo_lote = 'LA') <> 'pendiente' then
    raise exception 'S2c: LA recontado debía seguir pendiente';
  end if;
  if (select estado from public.conteo_lineas
      where empresa_id = 'd4000001-0000-4000-8000-000000000001'
        and sesion_id = 'd4400001-0000-4000-8000-000000000002'
        and producto_id = 'd4500001-0000-4000-8000-000000000005'
        and codigo_lote = 'LB') <> 'conflicto' then
    raise exception 'S2c: LB debía seguir en conflicto';
  end if;
end;
$$;

-- Recontar el otro lote (LB) y también la línea simple pendiente de resolver.
update public.conteo_lineas
   set estado = 'pendiente',
       stock_momento = 0,
       cantidad_contada = 3,
       actualizado_en = now()
 where empresa_id = 'd4000001-0000-4000-8000-000000000001'
   and sesion_id = 'd4400001-0000-4000-8000-000000000002'
   and producto_id = 'd4500001-0000-4000-8000-000000000005'
   and fecha_vencimiento = '2027-06-02'
   and codigo_lote = 'LB';

update public.conteo_lineas
   set estado = 'pendiente',
       stock_momento = 2,
       cantidad_contada = 1,
       actualizado_en = now()
 where empresa_id = 'd4000001-0000-4000-8000-000000000001'
   and sesion_id = 'd4400001-0000-4000-8000-000000000002'
   and producto_id = 'd4500001-0000-4000-8000-000000000003';
set local role authenticated;

do $$
declare
  v_res jsonb;
  v_res2 jsonb;
begin
  v_res := public.confirmar_sesion_conteo(
    'd4000001-0000-4000-8000-000000000001',
    'd4400001-0000-4000-8000-000000000002',
    'd4-s2-d'
  );
  if v_res is distinct from jsonb_build_object(
    'estado_sesion', 'confirmada',
    'ajustados', 2,
    'sin_diferencia', 0,
    'conflictos', '[]'::jsonb
  ) then
    raise exception 'S2d: resultado inesperado %', v_res;
  end if;

  v_res2 := public.confirmar_sesion_conteo(
    'd4000001-0000-4000-8000-000000000001',
    'd4400001-0000-4000-8000-000000000002',
    'd4-s2-d'
  );
  if v_res2 is distinct from v_res then
    raise exception 'S2d: reintento idempotente devolvió %', v_res2;
  end if;
end;
$$;

reset role;
do $$
begin
  if (select cantidad from public.stock
      where empresa_id = 'd4000001-0000-4000-8000-000000000001'
        and producto_id = 'd4500001-0000-4000-8000-000000000003'
        and ubicacion_id = 'd4100001-0000-4000-8000-000000000001') <> 1 then
    raise exception 'S2d: stock esperado 1 para conflicto simple';
  end if;
  if (select cantidad from public.stock_lotes
      where empresa_id = 'd4000001-0000-4000-8000-000000000001'
        and producto_id = 'd4500001-0000-4000-8000-000000000005'
        and ubicacion_id = 'd4100001-0000-4000-8000-000000000001'
        and codigo_lote = 'LA') <> 2 then
    raise exception 'S2d: stock esperado 2 para LA';
  end if;
  if (select cantidad from public.stock_lotes
      where empresa_id = 'd4000001-0000-4000-8000-000000000001'
        and producto_id = 'd4500001-0000-4000-8000-000000000005'
        and ubicacion_id = 'd4100001-0000-4000-8000-000000000001'
        and codigo_lote = 'LB') <> 3 then
    raise exception 'S2d: stock esperado 3 para LB';
  end if;
  if exists (
    select 1 from public.conteo_lineas
    where empresa_id = 'd4000001-0000-4000-8000-000000000001'
      and sesion_id = 'd4400001-0000-4000-8000-000000000002'
      and estado <> 'confirmada'
  ) then
    raise exception 'S2d: quedaron líneas sin confirmar';
  end if;
  if not exists (
    select 1 from public.sesiones_conteo
    where empresa_id = 'd4000001-0000-4000-8000-000000000001'
      and id = 'd4400001-0000-4000-8000-000000000002'
      and estado = 'confirmada'
      and confirmada_por is not null
      and confirmada_en is not null
  ) then
    raise exception 'S2d: la sesión no quedó confirmada';
  end if;
  if (select count(*) from public.movimientos
      where empresa_id = 'd4000001-0000-4000-8000-000000000001'
        and clave_idempotencia like 'conteo:d4400001-0000-4000-8000-000000000002:%') <> 3 then
    raise exception 'S2d: cantidad inesperada de movimientos';
  end if;
end;
$$;
set local role authenticated;

-- ------------------------------------------------------------
-- 3) Sesión sin líneas: error y no queda confirmada.
-- ------------------------------------------------------------
do $$
begin
  perform public.iniciar_sesion_conteo(
    'd4000001-0000-4000-8000-000000000001',
    'd4400001-0000-4000-8000-000000000003',
    'd4-s3-ini',
    'd4100001-0000-4000-8000-000000000001'
  );

  begin
    perform public.confirmar_sesion_conteo(
      'd4000001-0000-4000-8000-000000000001',
      'd4400001-0000-4000-8000-000000000003',
      'd4-s3-conf'
    );
    raise exception 'S3: se esperaba error por sesión sin líneas';
  exception
    when sqlstate '23514' then
      null;
  end;

  perform public.cancelar_sesion_conteo(
    'd4000001-0000-4000-8000-000000000001',
    'd4400001-0000-4000-8000-000000000003',
    'd4-s3-cancel'
  );
end;
$$;

reset role;
do $$
begin
  if (select estado from public.sesiones_conteo
      where empresa_id = 'd4000001-0000-4000-8000-000000000001'
        and id = 'd4400001-0000-4000-8000-000000000003') <> 'cancelada' then
    raise exception 'S3: la sesión sin líneas no pudo cancelarse';
  end if;
end;
$$;
set local role authenticated;

-- ------------------------------------------------------------
-- 4) Sesión cancelada: confirmar debe fallar.
-- ------------------------------------------------------------
do $$
begin
  perform public.iniciar_sesion_conteo(
    'd4000001-0000-4000-8000-000000000001',
    'd4400001-0000-4000-8000-000000000004',
    'd4-s4-ini',
    'd4100001-0000-4000-8000-000000000001'
  );
  perform public.registrar_linea_conteo(
    'd4000001-0000-4000-8000-000000000001',
    'd4400001-0000-4000-8000-000000000004',
    'd4600001-0000-4000-8000-000000000007',
    'd4-s4-l1',
    'd4500001-0000-4000-8000-000000000002',
    5
  );
  perform public.cancelar_sesion_conteo(
    'd4000001-0000-4000-8000-000000000001',
    'd4400001-0000-4000-8000-000000000004',
    'd4-s4-cancel'
  );

  begin
    perform public.confirmar_sesion_conteo(
      'd4000001-0000-4000-8000-000000000001',
      'd4400001-0000-4000-8000-000000000004',
      'd4-s4-conf'
    );
    raise exception 'S4: se esperaba error por sesión cancelada';
  exception
    when sqlstate '23514' then
      null;
  end;
end;
$$;

reset role;
do $$
begin
  if (select estado from public.sesiones_conteo
      where empresa_id = 'd4000001-0000-4000-8000-000000000001'
        and id = 'd4400001-0000-4000-8000-000000000004') <> 'cancelada' then
    raise exception 'S4: la sesión cancelada cambió de estado';
  end if;
end;
$$;
set local role authenticated;

-- ------------------------------------------------------------
-- 5) Cancelar tras confirmación parcial conserva los ajustes.
-- ------------------------------------------------------------
do $$
begin
  perform public.iniciar_sesion_conteo(
    'd4000001-0000-4000-8000-000000000001',
    'd4400001-0000-4000-8000-000000000005',
    'd4-s5-ini',
    'd4100001-0000-4000-8000-000000000001'
  );
  perform public.registrar_linea_conteo(
    'd4000001-0000-4000-8000-000000000001',
    'd4400001-0000-4000-8000-000000000005',
    'd4600001-0000-4000-8000-000000000008',
    'd4-s5-l1',
    'd4500001-0000-4000-8000-000000000006',
    8
  );
  perform public.registrar_linea_conteo(
    'd4000001-0000-4000-8000-000000000001',
    'd4400001-0000-4000-8000-000000000005',
    'd4600001-0000-4000-8000-000000000009',
    'd4-s5-l2',
    'd4500001-0000-4000-8000-000000000007',
    4
  );
end;
$$;

reset role;
do $$
declare
  v_usuario uuid;
  v_motivo uuid;
  v_mov uuid := 'd4700001-0000-4000-8000-000000000002';
begin
  select creado_por into v_usuario
  from public.sesiones_conteo
  where empresa_id = 'd4000001-0000-4000-8000-000000000001'
    and id = 'd4400001-0000-4000-8000-000000000005';
  select id into v_motivo
  from public.motivos
  where empresa_id = 'd4000001-0000-4000-8000-000000000001'
    and codigo = 'conteo_fisico';

  insert into public.movimientos (
    id, empresa_id, tipo, motivo_id, ubicacion_id, usuario_id, clave_idempotencia
  )
  values (
    v_mov, 'd4000001-0000-4000-8000-000000000001', 'ajuste', v_motivo,
    'd4100001-0000-4000-8000-000000000001', v_usuario, 'd4-s5-mov-real'
  );
  insert into public.movimiento_costos (
    empresa_id, movimiento_id, producto_id, costo_vigente_centavos
  ) values (
    'd4000001-0000-4000-8000-000000000001', v_mov,
    'd4500001-0000-4000-8000-000000000007', 0
  );
  insert into public.movimiento_lineas (
    id, empresa_id, movimiento_id, producto_id, ubicacion_id,
    cantidad, fecha_vencimiento, codigo_lote,
    controla_vencimiento, version_control_vencimiento
  )
  select
    'd4800001-0000-4000-8000-000000000004',
    'd4000001-0000-4000-8000-000000000001', v_mov,
    'd4500001-0000-4000-8000-000000000007',
    'd4100001-0000-4000-8000-000000000001', -8,
    null, null, p.controla_vencimiento, p.version_control_vencimiento
  from public.productos p
  where p.empresa_id = 'd4000001-0000-4000-8000-000000000001'
    and p.id = 'd4500001-0000-4000-8000-000000000007';

  perform privado.restar_stock(
    'd4000001-0000-4000-8000-000000000001',
    'd4500001-0000-4000-8000-000000000007',
    'd4100001-0000-4000-8000-000000000001',
    false, null, null, 8
  );
end;
$$;
set local role authenticated;

do $$
declare
  v_res jsonb;
begin
  v_res := public.confirmar_sesion_conteo(
    'd4000001-0000-4000-8000-000000000001',
    'd4400001-0000-4000-8000-000000000005',
    'd4-s5-a'
  );
  if v_res is distinct from jsonb_build_object(
    'estado_sesion', 'abierta',
    'ajustados', 1,
    'sin_diferencia', 0,
    'conflictos', jsonb_build_array('d4500001-0000-4000-8000-000000000007')
  ) then
    raise exception 'S5a: resultado inesperado %', v_res;
  end if;

  perform public.cancelar_sesion_conteo(
    'd4000001-0000-4000-8000-000000000001',
    'd4400001-0000-4000-8000-000000000005',
    'd4-s5-cancel'
  );
end;
$$;

reset role;
do $$
begin
  if (select estado from public.sesiones_conteo
      where empresa_id = 'd4000001-0000-4000-8000-000000000001'
        and id = 'd4400001-0000-4000-8000-000000000005') <> 'cancelada' then
    raise exception 'S5: la sesión no quedó cancelada';
  end if;
  if not exists (
    select 1 from public.conteo_lineas
    where empresa_id = 'd4000001-0000-4000-8000-000000000001'
      and sesion_id = 'd4400001-0000-4000-8000-000000000005'
      and producto_id = 'd4500001-0000-4000-8000-000000000006'
      and estado = 'confirmada'
      and movimiento_id is not null
  ) then
    raise exception 'S5: cancelar perdió la línea ya confirmada';
  end if;
  if (select cantidad from public.stock
      where empresa_id = 'd4000001-0000-4000-8000-000000000001'
        and producto_id = 'd4500001-0000-4000-8000-000000000006'
        and ubicacion_id = 'd4100001-0000-4000-8000-000000000001') <> 8 then
    raise exception 'S5: cancelar revirtió el ajuste de stock';
  end if;
  if (select count(*) from public.movimientos
      where empresa_id = 'd4000001-0000-4000-8000-000000000001'
        and clave_idempotencia like 'conteo:d4400001-0000-4000-8000-000000000005:%') <> 1 then
    raise exception 'S5: cancelar eliminó o duplicó el ajuste';
  end if;
end;
$$;
set local role authenticated;

-- ------------------------------------------------------------
-- 6) Almacenero confirma (usuario con permiso de gestión).
-- ------------------------------------------------------------
do $$
declare
  v_res jsonb;
begin
  perform public.iniciar_sesion_conteo(
    'd4000001-0000-4000-8000-000000000001',
    'd4400001-0000-4000-8000-000000000006',
    'd4-s6-ini',
    'd4100001-0000-4000-8000-000000000001'
  );
  perform public.registrar_linea_conteo(
    'd4000001-0000-4000-8000-000000000001',
    'd4400001-0000-4000-8000-000000000006',
    'd4600001-0000-4000-8000-000000000010',
    'd4-s6-l1',
    'd4500001-0000-4000-8000-000000000008',
    7
  );
  v_res := public.confirmar_sesion_conteo(
    'd4000001-0000-4000-8000-000000000001',
    'd4400001-0000-4000-8000-000000000006',
    'd4-s6-conf'
  );
  if v_res is distinct from jsonb_build_object(
    'estado_sesion', 'confirmada',
    'ajustados', 1,
    'sin_diferencia', 0,
    'conflictos', '[]'::jsonb
  ) then
    raise exception 'S6: resultado inesperado %', v_res;
  end if;
end;
$$;

reset role;
do $$
begin
  if (select cantidad from public.stock
      where empresa_id = 'd4000001-0000-4000-8000-000000000001'
        and producto_id = 'd4500001-0000-4000-8000-000000000008'
        and ubicacion_id = 'd4100001-0000-4000-8000-000000000001') <> 7 then
    raise exception 'S6: stock esperado 7';
  end if;
end;
$$;

-- ------------------------------------------------------------
-- 7) Vendedor (sin permiso de gestión) rechazado.
-- ------------------------------------------------------------
select set_config(
  'request.jwt.claims',
  '{"sub":"da000001-0000-4000-8000-000000000002","role":"authenticated"}',
  true
);
set local role authenticated;

do $$
begin
  begin
    perform public.confirmar_sesion_conteo(
      'd4000001-0000-4000-8000-000000000001',
      'd4400001-0000-4000-8000-000000000006',
      'd4-s7-conf'
    );
    raise exception 'S7: se esperaba error de permiso para vendedor';
  exception
    when sqlstate '42501' then
      null;
  end;
end;
$$;

-- ------------------------------------------------------------
-- 8) Otra empresa rechazada.
-- ------------------------------------------------------------
reset role;
select set_config(
  'request.jwt.claims',
  '{"sub":"da000001-0000-4000-8000-000000000003","role":"authenticated"}',
  true
);
set local role authenticated;

do $$
begin
  begin
    perform public.confirmar_sesion_conteo(
      'd4000001-0000-4000-8000-000000000001',
      'd4400001-0000-4000-8000-000000000006',
      'd4-s8-conf'
    );
    raise exception 'S8: se esperaba error de permiso para otra empresa';
  exception
    when sqlstate '42501' then
      null;
  end;
end;
$$;

reset role;
rollback;
