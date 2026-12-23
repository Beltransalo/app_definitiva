begin;

-- ============================================================
-- Bloque D3: ajuste interno de stock por conteo físico.
-- Datos inventados; todo se revierte con rollback al final.
-- Sin TRUNCATE ni DROP.
-- ============================================================

insert into auth.users (id, email, email_confirmed_at, aud, role) values
  ('fa000001-0000-4000-8000-000000000001', 'admin.a.d3@example.test', now(), 'authenticated', 'authenticated');

reset role;
select set_config(
  'request.jwt.claims',
  '{"sub":"fa000001-0000-4000-8000-000000000001","role":"authenticated"}',
  true
);
set local role authenticated;

select public.crear_empresa(
  'f1000001-0000-4000-8000-000000000001',
  'Empresa A D3',
  'f1100001-0000-4000-8000-000000000001',
  'f1100001-0000-4000-8000-000000000002',
  'f1300001-0000-4000-8000-000000000001',
  'Ana Admin D3'
);

reset role;
insert into public.productos (id, empresa_id, nombre, controla_vencimiento) values
  ('f1500001-0000-4000-8000-000000000001', 'f1000001-0000-4000-8000-000000000001', 'Sin lote suma D3', false),
  ('f1500001-0000-4000-8000-000000000002', 'f1000001-0000-4000-8000-000000000001', 'Sin lote resta D3', false),
  ('f1500001-0000-4000-8000-000000000003', 'f1000001-0000-4000-8000-000000000001', 'Sin lote cero D3', false),
  ('f1500001-0000-4000-8000-000000000004', 'f1000001-0000-4000-8000-000000000001', 'Lote suma D3', true),
  ('f1500001-0000-4000-8000-000000000005', 'f1000001-0000-4000-8000-000000000001', 'Lote resta D3', true),
  ('f1500001-0000-4000-8000-000000000006', 'f1000001-0000-4000-8000-000000000001', 'Lote nuevo D3', true),
  ('f1500001-0000-4000-8000-000000000007', 'f1000001-0000-4000-8000-000000000001', 'Lote vencido D3', true),
  ('f1500001-0000-4000-8000-000000000008', 'f1000001-0000-4000-8000-000000000001', 'Conflicto D3', true),
  ('f1500001-0000-4000-8000-000000000009', 'f1000001-0000-4000-8000-000000000001', 'Versión D3', true);

insert into public.stock (empresa_id, producto_id, ubicacion_id, cantidad) values
  ('f1000001-0000-4000-8000-000000000001', 'f1500001-0000-4000-8000-000000000001',
   'f1100001-0000-4000-8000-000000000001', 5),
  ('f1000001-0000-4000-8000-000000000001', 'f1500001-0000-4000-8000-000000000002',
   'f1100001-0000-4000-8000-000000000001', 10),
  ('f1000001-0000-4000-8000-000000000001', 'f1500001-0000-4000-8000-000000000003',
   'f1100001-0000-4000-8000-000000000001', 5);

insert into public.stock_lotes
  (empresa_id, producto_id, ubicacion_id, fecha_vencimiento, codigo_lote, cantidad)
values
  ('f1000001-0000-4000-8000-000000000001', 'f1500001-0000-4000-8000-000000000004',
   'f1100001-0000-4000-8000-000000000001', '2027-03-01', 'L-1', 2),
  ('f1000001-0000-4000-8000-000000000001', 'f1500001-0000-4000-8000-000000000005',
   'f1100001-0000-4000-8000-000000000001', '2027-03-02', 'L-2', 10),
  ('f1000001-0000-4000-8000-000000000001', 'f1500001-0000-4000-8000-000000000007',
   'f1100001-0000-4000-8000-000000000001', '2020-01-01', 'VENC', 1),
  ('f1000001-0000-4000-8000-000000000001', 'f1500001-0000-4000-8000-000000000008',
   'f1100001-0000-4000-8000-000000000001', '2027-04-01', 'LOT-A', 5),
  ('f1000001-0000-4000-8000-000000000001', 'f1500001-0000-4000-8000-000000000008',
   'f1100001-0000-4000-8000-000000000001', '2027-04-02', 'LOT-B', 5),
  ('f1000001-0000-4000-8000-000000000001', 'f1500001-0000-4000-8000-000000000009',
   'f1100001-0000-4000-8000-000000000001', '2027-05-01', 'V1', 5);

insert into public.producto_costos (empresa_id, producto_id, costo_centavos) values
  ('f1000001-0000-4000-8000-000000000001', 'f1500001-0000-4000-8000-000000000001', 1234);

select set_config(
  'request.jwt.claims',
  '{"sub":"fa000001-0000-4000-8000-000000000001","role":"authenticated"}',
  true
);
set local role authenticated;

-- Preparar sesión y conteo con las RPC
do $$
declare
  v_id uuid;
begin
  v_id := public.iniciar_sesion_conteo(
    'f1000001-0000-4000-8000-000000000001',
    'f3000001-0000-4000-8000-000000000001',
    'd3-ini',
    'f1100001-0000-4000-8000-000000000001'
  );
  if v_id is distinct from 'f3000001-0000-4000-8000-000000000001'::uuid then
    raise exception 'iniciar devolvió %', v_id;
  end if;

  perform public.registrar_linea_conteo(
    'f1000001-0000-4000-8000-000000000001',
    'f3000001-0000-4000-8000-000000000001',
    'f4000001-0000-4000-8000-000000000001',
    'd3-l01',
    'f1500001-0000-4000-8000-000000000001',
    8
  );
  perform public.registrar_linea_conteo(
    'f1000001-0000-4000-8000-000000000001',
    'f3000001-0000-4000-8000-000000000001',
    'f4000001-0000-4000-8000-000000000002',
    'd3-l02',
    'f1500001-0000-4000-8000-000000000002',
    4
  );
  perform public.registrar_linea_conteo(
    'f1000001-0000-4000-8000-000000000001',
    'f3000001-0000-4000-8000-000000000001',
    'f4000001-0000-4000-8000-000000000003',
    'd3-l03',
    'f1500001-0000-4000-8000-000000000003',
    5
  );
  perform public.registrar_linea_conteo(
    'f1000001-0000-4000-8000-000000000001',
    'f3000001-0000-4000-8000-000000000001',
    'f4000001-0000-4000-8000-000000000004',
    'd3-l04',
    'f1500001-0000-4000-8000-000000000004',
    5,
    null,
    '2027-03-01',
    'L-1'
  );
  perform public.registrar_linea_conteo(
    'f1000001-0000-4000-8000-000000000001',
    'f3000001-0000-4000-8000-000000000001',
    'f4000001-0000-4000-8000-000000000005',
    'd3-l05',
    'f1500001-0000-4000-8000-000000000005',
    4,
    null,
    '2027-03-02',
    'L-2'
  );
  perform public.registrar_linea_conteo(
    'f1000001-0000-4000-8000-000000000001',
    'f3000001-0000-4000-8000-000000000001',
    'f4000001-0000-4000-8000-000000000006',
    'd3-l06',
    'f1500001-0000-4000-8000-000000000006',
    3,
    null,
    '2027-12-31',
    'NUEVO'
  );
  perform public.registrar_linea_conteo(
    'f1000001-0000-4000-8000-000000000001',
    'f3000001-0000-4000-8000-000000000001',
    'f4000001-0000-4000-8000-000000000007',
    'd3-l07',
    'f1500001-0000-4000-8000-000000000007',
    4,
    null,
    '2020-01-01',
    'VENC'
  );
  perform public.registrar_linea_conteo(
    'f1000001-0000-4000-8000-000000000001',
    'f3000001-0000-4000-8000-000000000001',
    'f4000001-0000-4000-8000-000000000008',
    'd3-l08',
    'f1500001-0000-4000-8000-000000000008',
    8,
    null,
    '2027-04-01',
    'LOT-A'
  );
  perform public.registrar_linea_conteo(
    'f1000001-0000-4000-8000-000000000001',
    'f3000001-0000-4000-8000-000000000001',
    'f4000001-0000-4000-8000-000000000009',
    'd3-l09',
    'f1500001-0000-4000-8000-000000000008',
    0,
    null,
    '2027-04-02',
    'LOT-B'
  );
  perform public.registrar_linea_conteo(
    'f1000001-0000-4000-8000-000000000001',
    'f3000001-0000-4000-8000-000000000001',
    'f4000001-0000-4000-8000-000000000010',
    'd3-l10',
    'f1500001-0000-4000-8000-000000000009',
    3,
    null,
    '2027-05-01',
    'V1'
  );
end $$;

-- Movimientos simulados entre contar y ajustar, y cambio de versión
reset role;
update public.stock set cantidad = 12
 where empresa_id = 'f1000001-0000-4000-8000-000000000001'
   and producto_id = 'f1500001-0000-4000-8000-000000000002'
   and ubicacion_id = 'f1100001-0000-4000-8000-000000000001';

update public.stock_lotes set cantidad = 1
 where empresa_id = 'f1000001-0000-4000-8000-000000000001'
   and producto_id = 'f1500001-0000-4000-8000-000000000008'
   and ubicacion_id = 'f1100001-0000-4000-8000-000000000001'
   and fecha_vencimiento = '2027-04-02'
   and codigo_lote = 'LOT-B';

update public.productos
   set version_control_vencimiento = version_control_vencimiento + 1
 where empresa_id = 'f1000001-0000-4000-8000-000000000001'
   and id = 'f1500001-0000-4000-8000-000000000009';

-- authenticated no puede ejecutar la función interna
select set_config(
  'request.jwt.claims',
  '{"sub":"fa000001-0000-4000-8000-000000000001","role":"authenticated"}',
  true
);
set local role authenticated;

do $$
begin
  begin
    perform privado.ajustar_stock_por_conteo(
      'f1000001-0000-4000-8000-000000000001',
      'f3000001-0000-4000-8000-000000000001',
      'f1500001-0000-4000-8000-000000000003'
    );
    raise exception 'Se esperaba error de permiso para authenticated';
  exception when sqlstate '42501' then null;
  end;
end $$;

reset role;
select set_config(
  'test.motivo_anulacion',
  (
    select m.id::text
    from public.motivos m
    where m.empresa_id = 'f1000001-0000-4000-8000-000000000001'
      and m.tipo = 'anulacion'
      and m.activo
    order by m.codigo
    limit 1
  ),
  true
);

-- Ajustes como postgres con request.jwt.claims del usuario
select set_config(
  'request.jwt.claims',
  '{"sub":"fa000001-0000-4000-8000-000000000001","role":"authenticated"}',
  true
);

do $$
declare
  v_res jsonb;
  v_mov uuid;
  v_mov2 uuid;
  v_stock integer;
  v_estado text;
  v_linea_mov uuid;
  v_tipo text;
  v_motivo uuid;
  v_ubic uuid;
  v_usuario uuid;
  v_clave text;
  v_codigo text;
  v_codigo_motivo text;
  v_cant integer;
  v_fecha date;
  v_controla boolean;
  v_version integer;
  v_linea_version integer;
  v_costo integer;
  v_count integer;
begin
  -- Suma sin lote y copia de costo
  v_res := privado.ajustar_stock_por_conteo(
    'f1000001-0000-4000-8000-000000000001',
    'f3000001-0000-4000-8000-000000000001',
    'f1500001-0000-4000-8000-000000000001'
  );
  if coalesce(v_res->>'resultado', '') <> 'ajustado'
     or v_res->>'movimiento_id' is null then
    raise exception 'suma sin lote devolvió %', v_res;
  end if;
  v_mov := (v_res->>'movimiento_id')::uuid;
  perform set_config('test.mov_sin_pos', v_mov::text, true);

  select cantidad into v_stock
  from public.stock
  where empresa_id = 'f1000001-0000-4000-8000-000000000001'
    and producto_id = 'f1500001-0000-4000-8000-000000000001'
    and ubicacion_id = 'f1100001-0000-4000-8000-000000000001';
  if v_stock <> 8 then
    raise exception 'stock suma sin lote: %', v_stock;
  end if;

  select estado, movimiento_id into v_estado, v_linea_mov
  from public.conteo_lineas
  where empresa_id = 'f1000001-0000-4000-8000-000000000001'
    and id = 'f4000001-0000-4000-8000-000000000001';
  if v_estado <> 'confirmada' or v_linea_mov is distinct from v_mov then
    raise exception 'línea suma sin lote: %, %', v_estado, v_linea_mov;
  end if;

  select tipo, motivo_id, ubicacion_id, usuario_id, clave_idempotencia
    into v_tipo, v_motivo, v_ubic, v_usuario, v_clave
  from public.movimientos
  where empresa_id = 'f1000001-0000-4000-8000-000000000001'
    and id = v_mov;
  if v_tipo <> 'ajuste'
     or v_ubic is distinct from 'f1100001-0000-4000-8000-000000000001'::uuid
     or v_usuario is distinct from 'fa000001-0000-4000-8000-000000000001'::uuid
     or v_clave not like 'conteo:f3000001-0000-4000-8000-000000000001:%' then
    raise exception 'cabecera de movimiento inesperada';
  end if;

  select codigo into v_codigo_motivo
  from public.motivos
  where empresa_id = 'f1000001-0000-4000-8000-000000000001'
    and id = v_motivo;
  if v_codigo_motivo <> 'conteo_fisico' then
    raise exception 'motivo inesperado: %', v_codigo_motivo;
  end if;

  select count(*) into v_count
  from public.movimiento_lineas
  where empresa_id = 'f1000001-0000-4000-8000-000000000001'
    and movimiento_id = v_mov;
  if v_count <> 1 then
    raise exception 'líneas de movimiento inesperadas: %', v_count;
  end if;

  select version_control_vencimiento into v_linea_version
  from public.conteo_lineas
  where empresa_id = 'f1000001-0000-4000-8000-000000000001'
    and id = 'f4000001-0000-4000-8000-000000000001';

  select cantidad, fecha_vencimiento, codigo_lote, controla_vencimiento,
         version_control_vencimiento
    into v_cant, v_fecha, v_codigo, v_controla, v_version
  from public.movimiento_lineas
  where empresa_id = 'f1000001-0000-4000-8000-000000000001'
    and movimiento_id = v_mov;
  if v_cant <> 3 or v_fecha is not null or v_codigo is not null
     or v_controla or v_version <> v_linea_version then
    raise exception 'movimiento_linea suma sin lote inesperada';
  end if;

  select costo_vigente_centavos into v_costo
  from public.movimiento_costos
  where empresa_id = 'f1000001-0000-4000-8000-000000000001'
    and movimiento_id = v_mov
    and producto_id = 'f1500001-0000-4000-8000-000000000001';
  if v_costo <> 1234 then
    raise exception 'costo copiado inesperado: %', v_costo;
  end if;

  select costo_centavos into v_costo
  from public.producto_costos
  where empresa_id = 'f1000001-0000-4000-8000-000000000001'
    and producto_id = 'f1500001-0000-4000-8000-000000000001';
  if v_costo <> 1234 then
    raise exception 'producto_costos cambió: %', v_costo;
  end if;

  -- Resta sin lote aplicada sobre el stock actual tras un movimiento
  v_res := privado.ajustar_stock_por_conteo(
    'f1000001-0000-4000-8000-000000000001',
    'f3000001-0000-4000-8000-000000000001',
    'f1500001-0000-4000-8000-000000000002'
  );
  if coalesce(v_res->>'resultado', '') <> 'ajustado' then
    raise exception 'resta sin lote devolvió %', v_res;
  end if;
  v_mov2 := (v_res->>'movimiento_id')::uuid;

  select cantidad into v_stock
  from public.stock
  where empresa_id = 'f1000001-0000-4000-8000-000000000001'
    and producto_id = 'f1500001-0000-4000-8000-000000000002'
    and ubicacion_id = 'f1100001-0000-4000-8000-000000000001';
  if v_stock <> 6 then
    raise exception 'stock resta sin lote: %', v_stock;
  end if;

  select estado, movimiento_id into v_estado, v_linea_mov
  from public.conteo_lineas
  where empresa_id = 'f1000001-0000-4000-8000-000000000001'
    and id = 'f4000001-0000-4000-8000-000000000002';
  if v_estado <> 'confirmada' or v_linea_mov is distinct from v_mov2 then
    raise exception 'línea resta sin lote inesperada';
  end if;

  select cantidad, fecha_vencimiento, codigo_lote
    into v_cant, v_fecha, v_codigo
  from public.movimiento_lineas
  where empresa_id = 'f1000001-0000-4000-8000-000000000001'
    and movimiento_id = v_mov2;
  if v_cant <> -6 or v_fecha is not null or v_codigo is not null then
    raise exception 'movimiento_linea resta sin lote inesperada';
  end if;

  select costo_vigente_centavos into v_costo
  from public.movimiento_costos
  where empresa_id = 'f1000001-0000-4000-8000-000000000001'
    and movimiento_id = v_mov2;
  if v_costo <> 0 then
    raise exception 'costo sin fila debía ser 0, fue %', v_costo;
  end if;

  -- Diferencia 0
  v_res := privado.ajustar_stock_por_conteo(
    'f1000001-0000-4000-8000-000000000001',
    'f3000001-0000-4000-8000-000000000001',
    'f1500001-0000-4000-8000-000000000003'
  );
  if coalesce(v_res->>'resultado', '') <> 'sin_diferencia'
     or v_res->>'movimiento_id' is not null then
    raise exception 'diferencia 0 devolvió %', v_res;
  end if;

  select estado, movimiento_id into v_estado, v_linea_mov
  from public.conteo_lineas
  where empresa_id = 'f1000001-0000-4000-8000-000000000001'
    and id = 'f4000001-0000-4000-8000-000000000003';
  if v_estado <> 'confirmada' or v_linea_mov is not null then
    raise exception 'línea diferencia 0 inesperada';
  end if;

  select cantidad into v_stock
  from public.stock
  where empresa_id = 'f1000001-0000-4000-8000-000000000001'
    and producto_id = 'f1500001-0000-4000-8000-000000000003'
    and ubicacion_id = 'f1100001-0000-4000-8000-000000000001';
  if v_stock <> 5 then
    raise exception 'stock diferencia 0: %', v_stock;
  end if;

  select count(*) into v_count
  from public.movimiento_costos
  where empresa_id = 'f1000001-0000-4000-8000-000000000001'
    and producto_id = 'f1500001-0000-4000-8000-000000000003';
  if v_count <> 0 then
    raise exception 'diferencia 0 creó movimiento';
  end if;

  -- Suma con lote
  v_res := privado.ajustar_stock_por_conteo(
    'f1000001-0000-4000-8000-000000000001',
    'f3000001-0000-4000-8000-000000000001',
    'f1500001-0000-4000-8000-000000000004'
  );
  if coalesce(v_res->>'resultado', '') <> 'ajustado' then
    raise exception 'suma con lote devolvió %', v_res;
  end if;
  v_mov := (v_res->>'movimiento_id')::uuid;

  select cantidad into v_stock
  from public.stock_lotes
  where empresa_id = 'f1000001-0000-4000-8000-000000000001'
    and producto_id = 'f1500001-0000-4000-8000-000000000004'
    and ubicacion_id = 'f1100001-0000-4000-8000-000000000001'
    and fecha_vencimiento = '2027-03-01'
    and codigo_lote = 'L-1';
  if v_stock <> 5 then
    raise exception 'stock_lotes suma: %', v_stock;
  end if;

  select cantidad, fecha_vencimiento, codigo_lote, controla_vencimiento
    into v_cant, v_fecha, v_codigo, v_controla
  from public.movimiento_lineas
  where empresa_id = 'f1000001-0000-4000-8000-000000000001'
    and movimiento_id = v_mov;
  if v_cant <> 3 or v_fecha <> date '2027-03-01'
     or v_codigo <> 'L-1' or not v_controla then
    raise exception 'movimiento_linea suma con lote inesperada';
  end if;

  -- Resta con lote
  v_res := privado.ajustar_stock_por_conteo(
    'f1000001-0000-4000-8000-000000000001',
    'f3000001-0000-4000-8000-000000000001',
    'f1500001-0000-4000-8000-000000000005'
  );
  if coalesce(v_res->>'resultado', '') <> 'ajustado' then
    raise exception 'resta con lote devolvió %', v_res;
  end if;
  v_mov := (v_res->>'movimiento_id')::uuid;

  select cantidad into v_stock
  from public.stock_lotes
  where empresa_id = 'f1000001-0000-4000-8000-000000000001'
    and producto_id = 'f1500001-0000-4000-8000-000000000005'
    and ubicacion_id = 'f1100001-0000-4000-8000-000000000001'
    and fecha_vencimiento = '2027-03-02'
    and codigo_lote = 'L-2';
  if v_stock <> 4 then
    raise exception 'stock_lotes resta: %', v_stock;
  end if;

  select cantidad, fecha_vencimiento, codigo_lote
    into v_cant, v_fecha, v_codigo
  from public.movimiento_lineas
  where empresa_id = 'f1000001-0000-4000-8000-000000000001'
    and movimiento_id = v_mov;
  if v_cant <> -6 or v_fecha <> date '2027-03-02' or v_codigo <> 'L-2' then
    raise exception 'movimiento_linea resta con lote inesperada';
  end if;

  -- Lote nuevo
  v_res := privado.ajustar_stock_por_conteo(
    'f1000001-0000-4000-8000-000000000001',
    'f3000001-0000-4000-8000-000000000001',
    'f1500001-0000-4000-8000-000000000006'
  );
  if coalesce(v_res->>'resultado', '') <> 'ajustado' then
    raise exception 'lote nuevo devolvió %', v_res;
  end if;
  v_mov := (v_res->>'movimiento_id')::uuid;

  select cantidad into v_stock
  from public.stock_lotes
  where empresa_id = 'f1000001-0000-4000-8000-000000000001'
    and producto_id = 'f1500001-0000-4000-8000-000000000006'
    and ubicacion_id = 'f1100001-0000-4000-8000-000000000001'
    and fecha_vencimiento = '2027-12-31'
    and codigo_lote = 'NUEVO';
  if v_stock is distinct from 3 then
    raise exception 'lote nuevo no creado con 3: %', v_stock;
  end if;

  select cantidad into v_cant
  from public.movimiento_lineas
  where empresa_id = 'f1000001-0000-4000-8000-000000000001'
    and movimiento_id = v_mov;
  if v_cant <> 3 then
    raise exception 'movimiento_linea lote nuevo: %', v_cant;
  end if;

  -- Lote vencido aumenta
  v_res := privado.ajustar_stock_por_conteo(
    'f1000001-0000-4000-8000-000000000001',
    'f3000001-0000-4000-8000-000000000001',
    'f1500001-0000-4000-8000-000000000007'
  );
  if coalesce(v_res->>'resultado', '') <> 'ajustado' then
    raise exception 'lote vencido devolvió %', v_res;
  end if;
  v_mov := (v_res->>'movimiento_id')::uuid;

  select cantidad into v_stock
  from public.stock_lotes
  where empresa_id = 'f1000001-0000-4000-8000-000000000001'
    and producto_id = 'f1500001-0000-4000-8000-000000000007'
    and ubicacion_id = 'f1100001-0000-4000-8000-000000000001'
    and fecha_vencimiento = '2020-01-01'
    and codigo_lote = 'VENC';
  if v_stock <> 4 then
    raise exception 'stock lote vencido: %', v_stock;
  end if;

  select cantidad into v_cant
  from public.movimiento_lineas
  where empresa_id = 'f1000001-0000-4000-8000-000000000001'
    and movimiento_id = v_mov;
  if v_cant <> 3 then
    raise exception 'movimiento_linea lote vencido: %', v_cant;
  end if;

  -- Conflicto con un lote: no modifica nada
  v_res := privado.ajustar_stock_por_conteo(
    'f1000001-0000-4000-8000-000000000001',
    'f3000001-0000-4000-8000-000000000001',
    'f1500001-0000-4000-8000-000000000008'
  );
  if coalesce(v_res->>'resultado', '') <> 'conflicto'
     or v_res->>'movimiento_id' is not null then
    raise exception 'conflicto devolvió %', v_res;
  end if;

  select cantidad into v_stock
  from public.stock_lotes
  where empresa_id = 'f1000001-0000-4000-8000-000000000001'
    and producto_id = 'f1500001-0000-4000-8000-000000000008'
    and ubicacion_id = 'f1100001-0000-4000-8000-000000000001'
    and fecha_vencimiento = '2027-04-01'
    and codigo_lote = 'LOT-A';
  if v_stock <> 5 then
    raise exception 'conflicto modificó LOT-A: %', v_stock;
  end if;

  select cantidad into v_stock
  from public.stock_lotes
  where empresa_id = 'f1000001-0000-4000-8000-000000000001'
    and producto_id = 'f1500001-0000-4000-8000-000000000008'
    and ubicacion_id = 'f1100001-0000-4000-8000-000000000001'
    and fecha_vencimiento = '2027-04-02'
    and codigo_lote = 'LOT-B';
  if v_stock <> 1 then
    raise exception 'conflicto modificó LOT-B: %', v_stock;
  end if;

  select count(*) into v_count
  from public.conteo_lineas
  where empresa_id = 'f1000001-0000-4000-8000-000000000001'
    and sesion_id = 'f3000001-0000-4000-8000-000000000001'
    and producto_id = 'f1500001-0000-4000-8000-000000000008'
    and estado = 'pendiente'
    and movimiento_id is null;
  if v_count <> 2 then
    raise exception 'conflicto cambió líneas: %', v_count;
  end if;

  select count(*) into v_count
  from public.movimiento_lineas
  where empresa_id = 'f1000001-0000-4000-8000-000000000001'
    and producto_id = 'f1500001-0000-4000-8000-000000000008';
  if v_count <> 0 then
    raise exception 'conflicto creó movimiento_lineas: %', v_count;
  end if;

  -- Versión de vencimiento distinta
  begin
    perform privado.ajustar_stock_por_conteo(
      'f1000001-0000-4000-8000-000000000001',
      'f3000001-0000-4000-8000-000000000001',
      'f1500001-0000-4000-8000-000000000009'
    );
    raise exception 'Se esperaba error por versión de vencimiento distinta';
  exception when sqlstate '23514' then null;
  end;

  select cantidad into v_stock
  from public.stock_lotes
  where empresa_id = 'f1000001-0000-4000-8000-000000000001'
    and producto_id = 'f1500001-0000-4000-8000-000000000009'
    and ubicacion_id = 'f1100001-0000-4000-8000-000000000001'
    and fecha_vencimiento = '2027-05-01'
    and codigo_lote = 'V1';
  if v_stock <> 5 then
    raise exception 'versión distinta modificó stock: %', v_stock;
  end if;

  select count(*) into v_count
  from public.conteo_lineas
  where empresa_id = 'f1000001-0000-4000-8000-000000000001'
    and sesion_id = 'f3000001-0000-4000-8000-000000000001'
    and producto_id = 'f1500001-0000-4000-8000-000000000009'
    and estado = 'pendiente'
    and movimiento_id is null;
  if v_count <> 1 then
    raise exception 'versión distinta cambió la línea';
  end if;
end $$;

-- Admin anula el ajuste y el stock vuelve
select set_config(
  'request.jwt.claims',
  '{"sub":"fa000001-0000-4000-8000-000000000001","role":"authenticated"}',
  true
);
set local role authenticated;

do $$
declare
  v_anulacion uuid;
  v_stock integer;
  v_costo integer;
begin
  v_anulacion := public.anular_movimiento(
    'f1000001-0000-4000-8000-000000000001',
    'f5000001-0000-4000-8000-000000000001',
    'd3-anular',
    current_setting('test.mov_sin_pos')::uuid,
    current_setting('test.motivo_anulacion')::uuid,
    'Anulación de ajuste de conteo'
  );
  if v_anulacion is null then
    raise exception 'anular_movimiento no devolvió id';
  end if;

  select cantidad into v_stock
  from public.stock
  where empresa_id = 'f1000001-0000-4000-8000-000000000001'
    and producto_id = 'f1500001-0000-4000-8000-000000000001'
    and ubicacion_id = 'f1100001-0000-4000-8000-000000000001';
  if v_stock <> 5 then
    raise exception 'anular no devolvió el stock: %', v_stock;
  end if;

  select costo_centavos into v_costo
  from public.producto_costos
  where empresa_id = 'f1000001-0000-4000-8000-000000000001'
    and producto_id = 'f1500001-0000-4000-8000-000000000001';
  if v_costo <> 1234 then
    raise exception 'anular tocó producto_costos: %', v_costo;
  end if;
end $$;

rollback;
