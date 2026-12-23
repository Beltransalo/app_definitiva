begin;

-- ============================================================
-- Bloque D2: RPC de conteo físico.
-- Datos inventados; todo se revierte con rollback al final.
-- Sin TRUNCATE ni DROP.
-- ============================================================

insert into auth.users (id, email, email_confirmed_at, aud, role) values
  ('ea000001-0000-4000-8000-000000000001', 'admin.a.d2@example.test', now(), 'authenticated', 'authenticated'),
  ('ea000001-0000-4000-8000-000000000002', 'vendedor.a.d2@example.test', now(), 'authenticated', 'authenticated'),
  ('ea000001-0000-4000-8000-000000000003', 'almacenero.a.d2@example.test', now(), 'authenticated', 'authenticated'),
  ('eb000001-0000-4000-8000-000000000001', 'admin.b.d2@example.test', now(), 'authenticated', 'authenticated');

-- Empresa A, miembros
reset role;
select set_config(
  'request.jwt.claims',
  '{"sub":"ea000001-0000-4000-8000-000000000001","role":"authenticated"}',
  true
);
set local role authenticated;

select public.crear_empresa(
  'e1000001-0000-4000-8000-000000000001',
  'Empresa A D2',
  'e1100001-0000-4000-8000-000000000001',
  'e1100001-0000-4000-8000-000000000002',
  'e1300001-0000-4000-8000-000000000001',
  'Ana Admin D2'
);

insert into public.miembros_empresa
  (id, empresa_id, correo, nombre, rol, ubicacion_principal_id)
values
  ('e1300001-0000-4000-8000-000000000002', 'e1000001-0000-4000-8000-000000000001',
   'vendedor.a.d2@example.test', 'Vero Vendedor D2', 'vendedor',
   'e1100001-0000-4000-8000-000000000001'),
  ('e1300001-0000-4000-8000-000000000003', 'e1000001-0000-4000-8000-000000000001',
   'almacenero.a.d2@example.test', 'Alma Almacenero D2', 'almacenero',
   'e1100001-0000-4000-8000-000000000001');

-- Empresa B
reset role;
select set_config(
  'request.jwt.claims',
  '{"sub":"eb000001-0000-4000-8000-000000000001","role":"authenticated"}',
  true
);
set local role authenticated;

select public.crear_empresa(
  'e2000001-0000-4000-8000-000000000001',
  'Empresa B D2',
  'e2100001-0000-4000-8000-000000000001',
  'e2100001-0000-4000-8000-000000000002',
  'e2300001-0000-4000-8000-000000000001',
  'Beto Admin D2'
);

-- Productos y stock semilla (como postgres)
reset role;
insert into public.productos (id, empresa_id, nombre, controla_vencimiento) values
  ('e1500001-0000-4000-8000-000000000001', 'e1000001-0000-4000-8000-000000000001',
   'Sin Vencimiento D2', false),
  ('e1500001-0000-4000-8000-000000000002', 'e1000001-0000-4000-8000-000000000001',
   'Con Vencimiento D2', true),
  ('e1500001-0000-4000-8000-000000000003', 'e1000001-0000-4000-8000-000000000001',
   'Inactivo D2', false),
  ('e2500001-0000-4000-8000-000000000001', 'e2000001-0000-4000-8000-000000000001',
   'Producto B D2', false);

update public.productos set activo = false
 where id = 'e1500001-0000-4000-8000-000000000003';

insert into public.stock (empresa_id, producto_id, ubicacion_id, cantidad) values
  ('e1000001-0000-4000-8000-000000000001', 'e1500001-0000-4000-8000-000000000001',
   'e1100001-0000-4000-8000-000000000001', 10);

insert into public.stock_lotes
  (empresa_id, producto_id, ubicacion_id, fecha_vencimiento, codigo_lote, cantidad)
values
  ('e1000001-0000-4000-8000-000000000001', 'e1500001-0000-4000-8000-000000000002',
   'e1100001-0000-4000-8000-000000000001', '2027-01-15', 'L-1', 7);

select set_config(
  'request.jwt.claims',
  '{"sub":"ea000001-0000-4000-8000-000000000001","role":"authenticated"}',
  true
);
set local role authenticated;

-- 1) Iniciar, reintento idempotente, misma clave con otros datos, segunda abierta
do $$
declare
  v_id uuid;
begin
  v_id := public.iniciar_sesion_conteo(
    'e1000001-0000-4000-8000-000000000001',
    'e3000001-0000-4000-8000-000000000001',
    'k-ini-1',
    'e1100001-0000-4000-8000-000000000001'
  );
  if v_id is distinct from 'e3000001-0000-4000-8000-000000000001'::uuid then
    raise exception 'iniciar devolvió %', v_id;
  end if;

  v_id := public.iniciar_sesion_conteo(
    'e1000001-0000-4000-8000-000000000001',
    'e3000001-0000-4000-8000-000000000001',
    'k-ini-1',
    'e1100001-0000-4000-8000-000000000001'
  );
  if v_id is distinct from 'e3000001-0000-4000-8000-000000000001'::uuid then
    raise exception 'reintento iniciar devolvió %', v_id;
  end if;

  begin
    perform public.iniciar_sesion_conteo(
      'e1000001-0000-4000-8000-000000000001',
      'e3000001-0000-4000-8000-000000000001',
      'k-ini-1',
      'e1100001-0000-4000-8000-000000000002'
    );
    raise exception 'Se esperaba error por misma clave con otra ubicación';
  exception when sqlstate '23505' then null;
  end;

  begin
    perform public.iniciar_sesion_conteo(
      'e1000001-0000-4000-8000-000000000001',
      'e3000001-0000-4000-8000-000000000002',
      'k-ini-2',
      'e1100001-0000-4000-8000-000000000001'
    );
    raise exception 'Se esperaba error por sesión abierta en la ubicación';
  exception when sqlstate '23514' then null;
  end;
end $$;

-- 2) Línea nueva sin vencimiento, reintento idempotente y clave con otros datos
do $$
declare
  v_id uuid;
  v_stock integer;
  v_cant integer;
  v_conteo integer;
begin
  v_id := public.registrar_linea_conteo(
    'e1000001-0000-4000-8000-000000000001',
    'e3000001-0000-4000-8000-000000000001',
    'e4000001-0000-4000-8000-000000000001',
    'k-l1',
    'e1500001-0000-4000-8000-000000000001',
    3
  );
  if v_id is distinct from 'e4000001-0000-4000-8000-000000000001'::uuid then
    raise exception 'línea nueva devolvió %', v_id;
  end if;

  select stock_momento, cantidad_contada
    into v_stock, v_cant
  from public.conteo_lineas
  where empresa_id = 'e1000001-0000-4000-8000-000000000001'
    and id = 'e4000001-0000-4000-8000-000000000001';

  if v_stock <> 10 or v_cant <> 3 then
    raise exception 'stock_momento/cantidad inesperados: %, %', v_stock, v_cant;
  end if;

  v_id := public.registrar_linea_conteo(
    'e1000001-0000-4000-8000-000000000001',
    'e3000001-0000-4000-8000-000000000001',
    'e4000001-0000-4000-8000-000000000001',
    'k-l1',
    'e1500001-0000-4000-8000-000000000001',
    3
  );
  if v_id is distinct from 'e4000001-0000-4000-8000-000000000001'::uuid then
    raise exception 'reintento línea devolvió %', v_id;
  end if;

  select count(*)
    into v_conteo
  from public.conteo_lineas
  where empresa_id = 'e1000001-0000-4000-8000-000000000001'
    and sesion_id = 'e3000001-0000-4000-8000-000000000001'
    and producto_id = 'e1500001-0000-4000-8000-000000000001';
  if v_conteo <> 1 then
    raise exception 'El reintento duplicó líneas: %', v_conteo;
  end if;

  begin
    perform public.registrar_linea_conteo(
      'e1000001-0000-4000-8000-000000000001',
      'e3000001-0000-4000-8000-000000000001',
      'e4000001-0000-4000-8000-000000000001',
      'k-l1',
      'e1500001-0000-4000-8000-000000000001',
      4
    );
    raise exception 'Se esperaba error por clave con otros datos';
  exception when sqlstate '23505' then null;
  end;
end $$;

-- 3) Línea con vencimiento (lote existente y sin fila), validaciones
do $$
declare
  v_id uuid;
  v_stock integer;
  v_codigo text;
begin
  v_id := public.registrar_linea_conteo(
    'e1000001-0000-4000-8000-000000000001',
    'e3000001-0000-4000-8000-000000000001',
    'e4000001-0000-4000-8000-000000000002',
    'k-l2',
    'e1500001-0000-4000-8000-000000000002',
    4,
    'ignorado',
    '2027-01-15',
    '  L-1  '
  );
  if v_id is distinct from 'e4000001-0000-4000-8000-000000000002'::uuid then
    raise exception 'línea con lote devolvió %', v_id;
  end if;

  select stock_momento, codigo_lote
    into v_stock, v_codigo
  from public.conteo_lineas
  where empresa_id = 'e1000001-0000-4000-8000-000000000001'
    and id = 'e4000001-0000-4000-8000-000000000002';
  if v_stock <> 7 or v_codigo <> 'L-1' then
    raise exception 'lote inesperado: stock %, código %', v_stock, v_codigo;
  end if;

  v_id := public.registrar_linea_conteo(
    'e1000001-0000-4000-8000-000000000001',
    'e3000001-0000-4000-8000-000000000001',
    'e4000001-0000-4000-8000-000000000003',
    'k-l3',
    'e1500001-0000-4000-8000-000000000002',
    1,
    null,
    '2027-01-16',
    'L-2'
  );
  select stock_momento
    into v_stock
  from public.conteo_lineas
  where empresa_id = 'e1000001-0000-4000-8000-000000000001'
    and id = 'e4000001-0000-4000-8000-000000000003';
  if v_stock <> 0 then
    raise exception 'lote sin fila debía dar stock 0, dio %', v_stock;
  end if;

  begin
    perform public.registrar_linea_conteo(
      'e1000001-0000-4000-8000-000000000001',
      'e3000001-0000-4000-8000-000000000001',
      'e4000001-0000-4000-8000-000000000011',
      'k-err-1',
      'e1500001-0000-4000-8000-000000000002',
      1,
      null,
      null,
      'L-X'
    );
    raise exception 'Se esperaba error por falta de fecha de vencimiento';
  exception when sqlstate '23514' then null;
  end;

  begin
    perform public.registrar_linea_conteo(
      'e1000001-0000-4000-8000-000000000001',
      'e3000001-0000-4000-8000-000000000001',
      'e4000001-0000-4000-8000-000000000012',
      'k-err-2',
      'e1500001-0000-4000-8000-000000000001',
      1,
      null,
      null,
      'L-X'
    );
    raise exception 'Se esperaba error por código en producto sin vencimiento';
  exception when sqlstate '23514' then null;
  end;

  begin
    perform public.registrar_linea_conteo(
      'e1000001-0000-4000-8000-000000000001',
      'e3000001-0000-4000-8000-000000000001',
      'e4000001-0000-4000-8000-000000000013',
      'k-err-3',
      'e1500001-0000-4000-8000-000000000001',
      -1
    );
    raise exception 'Se esperaba error por cantidad negativa';
  exception when sqlstate '22023' then null;
  end;
end $$;

-- 4) Sumar idempotente no duplica
do $$
declare
  v_id uuid;
  v_cant integer;
  v_stock integer;
begin
  v_id := public.registrar_linea_conteo(
    'e1000001-0000-4000-8000-000000000001',
    'e3000001-0000-4000-8000-000000000001',
    'e4000001-0000-4000-8000-000000000001',
    'k-sum-1',
    'e1500001-0000-4000-8000-000000000001',
    2,
    'sumar'
  );
  if v_id is distinct from 'e4000001-0000-4000-8000-000000000001'::uuid then
    raise exception 'sumar devolvió %', v_id;
  end if;

  v_id := public.registrar_linea_conteo(
    'e1000001-0000-4000-8000-000000000001',
    'e3000001-0000-4000-8000-000000000001',
    'e4000001-0000-4000-8000-000000000001',
    'k-sum-1',
    'e1500001-0000-4000-8000-000000000001',
    2,
    'sumar'
  );

  select cantidad_contada, stock_momento
    into v_cant, v_stock
  from public.conteo_lineas
  where empresa_id = 'e1000001-0000-4000-8000-000000000001'
    and id = 'e4000001-0000-4000-8000-000000000001';
  if v_cant <> 5 or v_stock <> 10 then
    raise exception 'sumar/retry inesperado: cantidad %, stock %', v_cant, v_stock;
  end if;
end $$;

-- 5) Sumar conserva stock_momento y reemplazar toma los actuales tras movimiento
reset role;
update public.stock set cantidad = 15
 where empresa_id = 'e1000001-0000-4000-8000-000000000001'
   and producto_id = 'e1500001-0000-4000-8000-000000000001'
   and ubicacion_id = 'e1100001-0000-4000-8000-000000000001';
select set_config(
  'request.jwt.claims',
  '{"sub":"ea000001-0000-4000-8000-000000000001","role":"authenticated"}',
  true
);
set local role authenticated;

do $$
declare
  v_cant integer;
  v_stock integer;
begin
  perform public.registrar_linea_conteo(
    'e1000001-0000-4000-8000-000000000001',
    'e3000001-0000-4000-8000-000000000001',
    'e4000001-0000-4000-8000-000000000001',
    'k-sum-2',
    'e1500001-0000-4000-8000-000000000001',
    1,
    'sumar'
  );
  select cantidad_contada, stock_momento
    into v_cant, v_stock
  from public.conteo_lineas
  where empresa_id = 'e1000001-0000-4000-8000-000000000001'
    and id = 'e4000001-0000-4000-8000-000000000001';
  if v_cant <> 6 or v_stock <> 10 then
    raise exception 'sumar tras movimiento: cantidad %, stock %', v_cant, v_stock;
  end if;

  perform public.registrar_linea_conteo(
    'e1000001-0000-4000-8000-000000000001',
    'e3000001-0000-4000-8000-000000000001',
    'e4000001-0000-4000-8000-000000000001',
    'k-reempl-1',
    'e1500001-0000-4000-8000-000000000001',
    9,
    'reemplazar'
  );
  select cantidad_contada, stock_momento
    into v_cant, v_stock
  from public.conteo_lineas
  where empresa_id = 'e1000001-0000-4000-8000-000000000001'
    and id = 'e4000001-0000-4000-8000-000000000001';
  if v_cant <> 9 or v_stock <> 15 then
    raise exception 'reemplazar tras movimiento: cantidad %, stock %', v_cant, v_stock;
  end if;
end $$;

-- 6) Línea en conflicto: solo admite reemplazar y vuelve a pendiente
reset role;
update public.conteo_lineas set estado = 'conflicto'
 where empresa_id = 'e1000001-0000-4000-8000-000000000001'
   and id = 'e4000001-0000-4000-8000-000000000003';

insert into public.stock_lotes
  (empresa_id, producto_id, ubicacion_id, fecha_vencimiento, codigo_lote, cantidad)
values
  ('e1000001-0000-4000-8000-000000000001', 'e1500001-0000-4000-8000-000000000002',
   'e1100001-0000-4000-8000-000000000001', '2027-01-16', 'L-2', 5);

select set_config(
  'request.jwt.claims',
  '{"sub":"ea000001-0000-4000-8000-000000000001","role":"authenticated"}',
  true
);
set local role authenticated;

do $$
declare
  v_estado text;
  v_cant integer;
  v_stock integer;
begin
  begin
    perform public.registrar_linea_conteo(
      'e1000001-0000-4000-8000-000000000001',
      'e3000001-0000-4000-8000-000000000001',
      'e4000001-0000-4000-8000-000000000003',
      'k-conf-sum',
      'e1500001-0000-4000-8000-000000000002',
      1,
      'sumar',
      '2027-01-16',
      'L-2'
    );
    raise exception 'Se esperaba error por sumar en línea en conflicto';
  exception when sqlstate '23514' then null;
  end;

  perform public.registrar_linea_conteo(
    'e1000001-0000-4000-8000-000000000001',
    'e3000001-0000-4000-8000-000000000001',
    'e4000001-0000-4000-8000-000000000003',
    'k-conf-repl',
    'e1500001-0000-4000-8000-000000000002',
    2,
    'reemplazar',
    '2027-01-16',
    'L-2'
  );

  select estado, cantidad_contada, stock_momento
    into v_estado, v_cant, v_stock
  from public.conteo_lineas
  where empresa_id = 'e1000001-0000-4000-8000-000000000001'
    and id = 'e4000001-0000-4000-8000-000000000003';
  if v_estado <> 'pendiente' or v_cant <> 2 or v_stock <> 5 then
    raise exception 'conflicto tras reemplazar: %, %, %', v_estado, v_cant, v_stock;
  end if;
end $$;

-- 7) Línea confirmada preparada como postgres
do $$
begin
  perform public.registrar_linea_conteo(
    'e1000001-0000-4000-8000-000000000001',
    'e3000001-0000-4000-8000-000000000001',
    'e4000001-0000-4000-8000-000000000005',
    'k-l5',
    'e1500001-0000-4000-8000-000000000002',
    1,
    null,
    '2027-02-01',
    'L-3'
  );
end $$;

reset role;
update public.conteo_lineas set estado = 'confirmada'
 where empresa_id = 'e1000001-0000-4000-8000-000000000001'
   and id = 'e4000001-0000-4000-8000-000000000005';
select set_config(
  'request.jwt.claims',
  '{"sub":"ea000001-0000-4000-8000-000000000001","role":"authenticated"}',
  true
);
set local role authenticated;

do $$
declare
  v_estado text;
  v_cant integer;
begin
  begin
    perform public.registrar_linea_conteo(
      'e1000001-0000-4000-8000-000000000001',
      'e3000001-0000-4000-8000-000000000001',
      'e4000001-0000-4000-8000-000000000005',
      'k-confirmada-1',
      'e1500001-0000-4000-8000-000000000002',
      3,
      'reemplazar',
      '2027-02-01',
      'L-3'
    );
    raise exception 'Se esperaba error por línea confirmada';
  exception when sqlstate '23514' then null;
  end;

  select estado, cantidad_contada
    into v_estado, v_cant
  from public.conteo_lineas
  where empresa_id = 'e1000001-0000-4000-8000-000000000001'
    and id = 'e4000001-0000-4000-8000-000000000005';
  if v_estado <> 'confirmada' or v_cant <> 1 then
    raise exception 'línea confirmada cambió: %, %', v_estado, v_cant;
  end if;
end $$;

-- 8) Producto inactivo y ubicación inactiva
do $$
begin
  begin
    perform public.registrar_linea_conteo(
      'e1000001-0000-4000-8000-000000000001',
      'e3000001-0000-4000-8000-000000000001',
      'e4000001-0000-4000-8000-000000000006',
      'k-inactivo',
      'e1500001-0000-4000-8000-000000000003',
      1
    );
    raise exception 'Se esperaba error por producto inactivo';
  exception when sqlstate '23514' then null;
  end;
end $$;

reset role;
update public.ubicaciones set activo = false
 where empresa_id = 'e1000001-0000-4000-8000-000000000001'
   and id = 'e1100001-0000-4000-8000-000000000002';
select set_config(
  'request.jwt.claims',
  '{"sub":"ea000001-0000-4000-8000-000000000001","role":"authenticated"}',
  true
);
set local role authenticated;

do $$
begin
  begin
    perform public.iniciar_sesion_conteo(
      'e1000001-0000-4000-8000-000000000001',
      'e3000001-0000-4000-8000-000000000004',
      'k-ubi-inactiva',
      'e1100001-0000-4000-8000-000000000002'
    );
    raise exception 'Se esperaba error por ubicación inactiva';
  exception when sqlstate '23514' then null;
  end;
end $$;

reset role;
update public.ubicaciones set activo = true
 where empresa_id = 'e1000001-0000-4000-8000-000000000001'
   and id = 'e1100001-0000-4000-8000-000000000002';
select set_config(
  'request.jwt.claims',
  '{"sub":"ea000001-0000-4000-8000-000000000002","role":"authenticated"}',
  true
);
set local role authenticated;

-- 9) Vendedor rechazado
do $$
begin
  begin
    perform public.iniciar_sesion_conteo(
      'e1000001-0000-4000-8000-000000000001',
      'e3000001-0000-4000-8000-000000000005',
      'k-vendedor',
      'e1100001-0000-4000-8000-000000000002'
    );
    raise exception 'Se esperaba error por vendedor';
  exception when sqlstate '42501' then null;
  end;
end $$;

-- 10) Otra empresa rechazada
reset role;
select set_config(
  'request.jwt.claims',
  '{"sub":"eb000001-0000-4000-8000-000000000001","role":"authenticated"}',
  true
);
set local role authenticated;

do $$
begin
  begin
    perform public.registrar_linea_conteo(
      'e1000001-0000-4000-8000-000000000001',
      'e3000001-0000-4000-8000-000000000001',
      'e4000001-0000-4000-8000-000000000007',
      'k-otra-1',
      'e2500001-0000-4000-8000-000000000001',
      1
    );
    raise exception 'Se esperaba error por empresa ajena';
  exception when sqlstate '42501' then null;
  end;

  begin
    perform public.registrar_linea_conteo(
      'e2000001-0000-4000-8000-000000000001',
      'e3000001-0000-4000-8000-000000000001',
      'e4000001-0000-4000-8000-000000000007',
      'k-otra-2',
      'e2500001-0000-4000-8000-000000000001',
      1
    );
    raise exception 'Se esperaba error por sesión de otra empresa';
  exception when sqlstate '23503' then null;
  end;
end $$;

-- 11) Cancelar como almacenero con líneas confirmadas
reset role;
select set_config(
  'request.jwt.claims',
  '{"sub":"ea000001-0000-4000-8000-000000000003","role":"authenticated"}',
  true
);
set local role authenticated;

do $$
declare
  v_id uuid;
  v_estado text;
  v_cancelada_por uuid;
  v_linea_estado text;
  v_linea_cant integer;
begin
  v_id := public.cancelar_sesion_conteo(
    'e1000001-0000-4000-8000-000000000001',
    'e3000001-0000-4000-8000-000000000001',
    'k-cancel-1'
  );
  if v_id is distinct from 'e3000001-0000-4000-8000-000000000001'::uuid then
    raise exception 'cancelar devolvió %', v_id;
  end if;

  select estado, cancelada_por
    into v_estado, v_cancelada_por
  from public.sesiones_conteo
  where empresa_id = 'e1000001-0000-4000-8000-000000000001'
    and id = 'e3000001-0000-4000-8000-000000000001';
  if v_estado <> 'cancelada'
     or v_cancelada_por is distinct from 'ea000001-0000-4000-8000-000000000003'::uuid then
    raise exception 'sesión cancelada inesperada: %, %', v_estado, v_cancelada_por;
  end if;

  select estado, cantidad_contada
    into v_linea_estado, v_linea_cant
  from public.conteo_lineas
  where empresa_id = 'e1000001-0000-4000-8000-000000000001'
    and id = 'e4000001-0000-4000-8000-000000000005';
  if v_linea_estado <> 'confirmada' or v_linea_cant <> 1 then
    raise exception 'cancelar tocó la línea confirmada: %, %', v_linea_estado, v_linea_cant;
  end if;

  v_id := public.cancelar_sesion_conteo(
    'e1000001-0000-4000-8000-000000000001',
    'e3000001-0000-4000-8000-000000000001',
    'k-cancel-1'
  );
  if v_id is distinct from 'e3000001-0000-4000-8000-000000000001'::uuid then
    raise exception 'reintento cancelar devolvió %', v_id;
  end if;

  begin
    perform public.cancelar_sesion_conteo(
      'e1000001-0000-4000-8000-000000000001',
      'e3000001-0000-4000-8000-000000000002',
      'k-cancel-1'
    );
    raise exception 'Se esperaba error por clave de cancelar con otros datos';
  exception when sqlstate '23505' then null;
  end;

  begin
    perform public.registrar_linea_conteo(
      'e1000001-0000-4000-8000-000000000001',
      'e3000001-0000-4000-8000-000000000001',
      'e4000001-0000-4000-8000-000000000001',
      'k-post-cancel',
      'e1500001-0000-4000-8000-000000000001',
      1,
      'sumar'
    );
    raise exception 'Se esperaba error al registrar en sesión cancelada';
  exception when sqlstate '23514' then null;
  end;
end $$;

rollback;
