begin;

-- ============================================================
-- Bloque C2: pruebas de precio de compra por línea y por producto,
-- promedio ponderado sobre todo el stock, redondeo half-up,
-- líneas sin precio, retroceso al anular compras, cambios manuales,
-- avisos revisables, precios de compra protegidos e idempotencia.
-- Datos inventados; todo se revierte con rollback al final.
-- Sin TRUNCATE ni DROP.
-- ============================================================

insert into auth.users (id, email, email_confirmed_at, aud, role) values
  ('ea000000-0000-4000-8000-000000000001', 'admin.a.c2@example.test', now(), 'authenticated', 'authenticated'),
  ('eb000000-0000-4000-8000-000000000001', 'admin.b.c2@example.test', now(), 'authenticated', 'authenticated'),
  ('ec000000-0000-4000-8000-000000000001', 'vendedor.c2@example.test', now(), 'authenticated', 'authenticated'),
  ('ed000000-0000-4000-8000-000000000001', 'almacenero1.c2@example.test', now(), 'authenticated', 'authenticated'),
  ('ee000000-0000-4000-8000-000000000001', 'almacenero2.c2@example.test', now(), 'authenticated', 'authenticated');

-- Empresa A y usuarios
reset role;
select set_config('request.jwt.claims', '{"sub":"ea000000-0000-4000-8000-000000000001","role":"authenticated"}', true);
set local role authenticated;

select public.crear_empresa(
  'a2000001-0000-4000-8000-000000000001',
  'Empresa A C2',
  'a2100001-0000-4000-8000-000000000001',
  'a2100001-0000-4000-8000-000000000002',
  'a2300001-0000-4000-8000-000000000001',
  'Ana Admin C2'
);

insert into public.ubicaciones (id, empresa_id, nombre, tipo) values
  ('a2100001-0000-4000-8000-000000000003', 'a2000001-0000-4000-8000-000000000001', 'Tienda 2 C2', 'tienda');

insert into public.miembros_empresa
  (id, empresa_id, correo, nombre, rol, ubicacion_principal_id)
values
  ('a2300001-0000-4000-8000-000000000002', 'a2000001-0000-4000-8000-000000000001',
   'vendedor.c2@example.test', 'Vero Vendedora C2', 'vendedor', 'a2100001-0000-4000-8000-000000000002'),
  ('a2300001-0000-4000-8000-000000000003', 'a2000001-0000-4000-8000-000000000001',
   'almacenero1.c2@example.test', 'Alma Sin Costos C2', 'almacenero', 'a2100001-0000-4000-8000-000000000001'),
  ('a2300001-0000-4000-8000-000000000004', 'a2000001-0000-4000-8000-000000000001',
   'almacenero2.c2@example.test', 'Alba Con Costos C2', 'almacenero', 'a2100001-0000-4000-8000-000000000001');

update public.miembros_empresa set ver_costos = true
where id = 'a2300001-0000-4000-8000-000000000004';

insert into public.productos (id, empresa_id, nombre, controla_vencimiento) values
  ('a2500001-0000-4000-8000-000000000001', 'a2000001-0000-4000-8000-000000000001', 'Promedio Multiubicación', false),
  ('a2500001-0000-4000-8000-000000000002', 'a2000001-0000-4000-8000-000000000001', 'Redondeo Half Up', false),
  ('a2500001-0000-4000-8000-000000000003', 'a2000001-0000-4000-8000-000000000001', 'Promedio Con Vencidos', true),
  ('a2500001-0000-4000-8000-000000000004', 'a2000001-0000-4000-8000-000000000001', 'Varias Líneas con Precio', true),
  ('a2500001-0000-4000-8000-000000000005', 'a2000001-0000-4000-8000-000000000001', 'Líneas Sin Precio con Costo', true),
  ('a2500001-0000-4000-8000-000000000006', 'a2000001-0000-4000-8000-000000000001', 'Sin Fila de Costo', false),
  ('a2500001-0000-4000-8000-000000000007', 'a2000001-0000-4000-8000-000000000001', 'Costo Cero', true),
  ('a2500001-0000-4000-8000-000000000008', 'a2000001-0000-4000-8000-000000000001', 'Compra Que No Cambia Promedio', false),
  ('a2500001-0000-4000-8000-000000000009', 'a2000001-0000-4000-8000-000000000001', 'Cambio Manual Posterior', false),
  ('a2500001-0000-4000-8000-000000000010', 'a2000001-0000-4000-8000-000000000001', 'Compra Sin Precio', false),
  ('a2500001-0000-4000-8000-000000000011', 'a2000001-0000-4000-8000-000000000001', 'Retroceso Orden Inverso', false),
  ('a2500001-0000-4000-8000-000000000012', 'a2000001-0000-4000-8000-000000000001', 'Compra de Almacenero', false);

insert into public.producto_costos (empresa_id, producto_id, costo_centavos) values
  ('a2000001-0000-4000-8000-000000000001', 'a2500001-0000-4000-8000-000000000001', 1250),
  ('a2000001-0000-4000-8000-000000000001', 'a2500001-0000-4000-8000-000000000002', 100),
  ('a2000001-0000-4000-8000-000000000001', 'a2500001-0000-4000-8000-000000000003', 2500),
  ('a2000001-0000-4000-8000-000000000001', 'a2500001-0000-4000-8000-000000000004', 2000),
  ('a2000001-0000-4000-8000-000000000001', 'a2500001-0000-4000-8000-000000000005', 500),
  ('a2000001-0000-4000-8000-000000000001', 'a2500001-0000-4000-8000-000000000007', 0),
  ('a2000001-0000-4000-8000-000000000001', 'a2500001-0000-4000-8000-000000000008', 1000),
  ('a2000001-0000-4000-8000-000000000001', 'a2500001-0000-4000-8000-000000000009', 1000),
  ('a2000001-0000-4000-8000-000000000001', 'a2500001-0000-4000-8000-000000000010', 700),
  ('a2000001-0000-4000-8000-000000000001', 'a2500001-0000-4000-8000-000000000011', 1000),
  ('a2000001-0000-4000-8000-000000000001', 'a2500001-0000-4000-8000-000000000012', 500);

-- Empresa B para aislamiento
reset role;
select set_config('request.jwt.claims', '{"sub":"eb000000-0000-4000-8000-000000000001","role":"authenticated"}', true);
set local role authenticated;

select public.crear_empresa(
  'b2000001-0000-4000-8000-000000000001',
  'Empresa B C2',
  'b2100001-0000-4000-8000-000000000001',
  'b2100001-0000-4000-8000-000000000002',
  'b2300001-0000-4000-8000-000000000001',
  'Beto Admin C2'
);

insert into public.productos (id, empresa_id, nombre) values
  ('b2500001-0000-4000-8000-000000000001', 'b2000001-0000-4000-8000-000000000001', 'Producto B C2');

insert into public.producto_costos (empresa_id, producto_id, costo_centavos) values
  ('b2000001-0000-4000-8000-000000000001', 'b2500001-0000-4000-8000-000000000001', 900);

-- Stock inicial de prueba (incluye lote vencido para probar que el promedio lo incluye)
reset role;
do $$
declare
  v_hoy date := (clock_timestamp() at time zone 'America/La_Paz')::date;
begin
  perform privado.sumar_stock('a2000001-0000-4000-8000-000000000001', 'a2500001-0000-4000-8000-000000000001', 'a2100001-0000-4000-8000-000000000001', false, null, null, 10);
  perform privado.sumar_stock('a2000001-0000-4000-8000-000000000001', 'a2500001-0000-4000-8000-000000000001', 'a2100001-0000-4000-8000-000000000002', false, null, null, 5);
  perform privado.sumar_stock('a2000001-0000-4000-8000-000000000001', 'a2500001-0000-4000-8000-000000000001', 'a2100001-0000-4000-8000-000000000003', false, null, null, 5);

  perform privado.sumar_stock('a2000001-0000-4000-8000-000000000001', 'a2500001-0000-4000-8000-000000000002', 'a2100001-0000-4000-8000-000000000001', false, null, null, 1);

  perform privado.sumar_stock('a2000001-0000-4000-8000-000000000001', 'a2500001-0000-4000-8000-000000000003', 'a2100001-0000-4000-8000-000000000001', true, v_hoy + 30, '', 10);
  perform privado.sumar_stock('a2000001-0000-4000-8000-000000000001', 'a2500001-0000-4000-8000-000000000003', 'a2100001-0000-4000-8000-000000000001', true, v_hoy - 1, 'VEN-C2', 2);

  perform privado.sumar_stock('a2000001-0000-4000-8000-000000000001', 'a2500001-0000-4000-8000-000000000004', 'a2100001-0000-4000-8000-000000000001', true, v_hoy + 30, 'M0', 6);
  perform privado.sumar_stock('a2000001-0000-4000-8000-000000000001', 'a2500001-0000-4000-8000-000000000005', 'a2100001-0000-4000-8000-000000000001', true, v_hoy + 50, '', 4);
  perform privado.sumar_stock('a2000001-0000-4000-8000-000000000001', 'a2500001-0000-4000-8000-000000000006', 'a2100001-0000-4000-8000-000000000001', false, null, null, 5);
  perform privado.sumar_stock('a2000001-0000-4000-8000-000000000001', 'a2500001-0000-4000-8000-000000000007', 'a2100001-0000-4000-8000-000000000001', true, v_hoy + 60, '', 4);
  perform privado.sumar_stock('a2000001-0000-4000-8000-000000000001', 'a2500001-0000-4000-8000-000000000008', 'a2100001-0000-4000-8000-000000000001', false, null, null, 10);
  perform privado.sumar_stock('a2000001-0000-4000-8000-000000000001', 'a2500001-0000-4000-8000-000000000009', 'a2100001-0000-4000-8000-000000000001', false, null, null, 10);
  perform privado.sumar_stock('a2000001-0000-4000-8000-000000000001', 'a2500001-0000-4000-8000-000000000010', 'a2100001-0000-4000-8000-000000000001', false, null, null, 3);
  perform privado.sumar_stock('a2000001-0000-4000-8000-000000000001', 'a2500001-0000-4000-8000-000000000011', 'a2100001-0000-4000-8000-000000000001', false, null, null, 10);
  perform privado.sumar_stock('a2000001-0000-4000-8000-000000000001', 'a2500001-0000-4000-8000-000000000012', 'a2100001-0000-4000-8000-000000000001', false, null, null, 5);

  perform privado.sumar_stock('b2000001-0000-4000-8000-000000000001', 'b2500001-0000-4000-8000-000000000001', 'b2100001-0000-4000-8000-000000000001', false, null, null, 2);
end $$;

-- ============================================================
-- C1: validación de precio de compra (solo motivo base Compra)
-- ============================================================
reset role;
select set_config('request.jwt.claims', '{"sub":"ea000000-0000-4000-8000-000000000001","role":"authenticated"}', true);
set local role authenticated;
do $$
declare
  v_emp uuid := 'a2000001-0000-4000-8000-000000000001';
  v_alm uuid := 'a2100001-0000-4000-8000-000000000001';
  v_p10 uuid := 'a2500001-0000-4000-8000-000000000010';
  v_p9 uuid := 'a2500001-0000-4000-8000-000000000009';
  v_compra uuid;
  v_stock_ini uuid;
  v_danado uuid;
begin
  select id into v_compra from public.motivos
  where empresa_id = v_emp and tipo = 'entrada' and codigo = 'compra';
  select id into v_stock_ini from public.motivos
  where empresa_id = v_emp and tipo = 'entrada' and codigo = 'stock_inicial';
  select id into v_danado from public.motivos
  where empresa_id = v_emp and tipo = 'salida' and codigo = 'danado';

  -- El parámetro por producto debe ser un objeto JSON
  begin
    perform public.registrar_entrada(
      v_emp, 'ea600001-0000-4000-8000-000000000001', 'idem-c2-val-1', v_compra, v_alm,
      jsonb_build_array(jsonb_build_object(
        'id', 'ea610001-0000-4000-8000-000000000001',
        'producto_id', v_p10, 'cantidad', 1
      )),
      null, '[]'::jsonb
    );
    raise exception 'FALLO C2: aceptó precio por producto que no es objeto';
  exception when invalid_parameter_value then
    null;
  end;

  -- Precio por línea: cero, negativo, decimal y texto rechazados
  begin
    perform public.registrar_entrada(
      v_emp, 'ea600001-0000-4000-8000-000000000002', 'idem-c2-val-2', v_compra, v_alm,
      jsonb_build_array(jsonb_build_object(
        'id', 'ea610001-0000-4000-8000-000000000002',
        'producto_id', v_p10, 'cantidad', 1, 'precio_compra_centavos', 0
      ))
    );
    raise exception 'FALLO C2: aceptó precio de línea cero';
  exception when invalid_parameter_value then
    null;
  end;

  begin
    perform public.registrar_entrada(
      v_emp, 'ea600001-0000-4000-8000-000000000003', 'idem-c2-val-3', v_compra, v_alm,
      jsonb_build_array(jsonb_build_object(
        'id', 'ea610001-0000-4000-8000-000000000003',
        'producto_id', v_p10, 'cantidad', 1, 'precio_compra_centavos', -5
      ))
    );
    raise exception 'FALLO C2: aceptó precio de línea negativo';
  exception when invalid_parameter_value then
    null;
  end;

  begin
    perform public.registrar_entrada(
      v_emp, 'ea600001-0000-4000-8000-000000000004', 'idem-c2-val-4', v_compra, v_alm,
      jsonb_build_array(jsonb_build_object(
        'id', 'ea610001-0000-4000-8000-000000000004',
        'producto_id', v_p10, 'cantidad', 1, 'precio_compra_centavos', 1000.5
      ))
    );
    raise exception 'FALLO C2: aceptó precio de línea decimal';
  exception when invalid_parameter_value then
    null;
  end;

  begin
    perform public.registrar_entrada(
      v_emp, 'ea600001-0000-4000-8000-000000000005', 'idem-c2-val-5', v_compra, v_alm,
      jsonb_build_array(jsonb_build_object(
        'id', 'ea610001-0000-4000-8000-000000000005',
        'producto_id', v_p10, 'cantidad', 1, 'precio_compra_centavos', '1000'
      ))
    );
    raise exception 'FALLO C2: aceptó precio de línea como texto';
  exception when invalid_parameter_value then
    null;
  end;

  -- Clave de producto en el parámetro debe ser UUID
  begin
    perform public.registrar_entrada(
      v_emp, 'ea600001-0000-4000-8000-000000000006', 'idem-c2-val-6', v_compra, v_alm,
      jsonb_build_array(jsonb_build_object(
        'id', 'ea610001-0000-4000-8000-000000000006',
        'producto_id', v_p10, 'cantidad', 1
      )),
      null, '{"no-es-uuid": 1000}'::jsonb
    );
    raise exception 'FALLO C2: aceptó clave de producto no UUID en precio';
  exception when invalid_parameter_value then
    null;
  end;

  -- Precio por producto debe corresponder a una línea
  begin
    perform public.registrar_entrada(
      v_emp, 'ea600001-0000-4000-8000-000000000007', 'idem-c2-val-7', v_compra, v_alm,
      jsonb_build_array(jsonb_build_object(
        'id', 'ea610001-0000-4000-8000-000000000007',
        'producto_id', v_p10, 'cantidad', 1
      )),
      null, jsonb_build_object(v_p9::text, 1000)
    );
    raise exception 'FALLO C2: aceptó precio para producto ausente de las líneas';
  exception when invalid_parameter_value then
    null;
  end;

  -- No se envía precio por producto y por línea para el mismo producto
  begin
    perform public.registrar_entrada(
      v_emp, 'ea600001-0000-4000-8000-000000000008', 'idem-c2-val-8', v_compra, v_alm,
      jsonb_build_array(jsonb_build_object(
        'id', 'ea610001-0000-4000-8000-000000000008',
        'producto_id', v_p10, 'cantidad', 1, 'precio_compra_centavos', 500
      )),
      null, jsonb_build_object(v_p10::text, 1000)
    );
    raise exception 'FALLO C2: aceptó precio por producto y por línea a la vez';
  exception when check_violation then
    null;
  end;

  -- Precio solo se permite en entrada con motivo base Compra (no Stock inicial)
  begin
    perform public.registrar_entrada(
      v_emp, 'ea600001-0000-4000-8000-000000000009', 'idem-c2-val-9', v_stock_ini, v_alm,
      jsonb_build_array(jsonb_build_object(
        'id', 'ea610001-0000-4000-8000-000000000009',
        'producto_id', v_p10, 'cantidad', 1
      )),
      null, jsonb_build_object(v_p10::text, 1000)
    );
    raise exception 'FALLO C2: aceptó precio por producto en Stock inicial';
  exception when check_violation then
    null;
  end;

  begin
    perform public.registrar_entrada(
      v_emp, 'ea600001-0000-4000-8000-000000000010', 'idem-c2-val-10', v_stock_ini, v_alm,
      jsonb_build_array(jsonb_build_object(
        'id', 'ea610001-0000-4000-8000-000000000010',
        'producto_id', v_p10, 'cantidad', 1, 'precio_compra_centavos', 1000
      ))
    );
    raise exception 'FALLO C2: aceptó precio de línea en Stock inicial';
  exception when check_violation then
    null;
  end;

  begin
    perform public.registrar_salida(
      v_emp, 'ea600001-0000-4000-8000-000000000011', 'idem-c2-val-11', v_danado, v_alm,
      jsonb_build_array(jsonb_build_object(
        'id', 'ea610001-0000-4000-8000-000000000011',
        'producto_id', v_p10, 'cantidad', 1, 'precio_compra_centavos', 1000
      ))
    );
    raise exception 'FALLO C2: aceptó precio de línea en salida';
  exception when check_violation then
    null;
  end;

  -- Ningún intento rechazado movió stock ni costo
  if (select costo_centavos from public.producto_costos
      where empresa_id = v_emp and producto_id = v_p10) <> 700 then
    raise exception 'FALLO C2: una validación rechazada modificó el costo';
  end if;
end $$;

-- ============================================================
-- C2: promedio sobre stock de todas las ubicaciones, idempotencia
-- con precio, copia de costo y retroceso al anular
-- ============================================================
do $$
declare
  v_emp uuid := 'a2000001-0000-4000-8000-000000000001';
  v_alm uuid := 'a2100001-0000-4000-8000-000000000001';
  v_p1 uuid := 'a2500001-0000-4000-8000-000000000001';
  v_p2 uuid := 'a2500001-0000-4000-8000-000000000002';
  v_p3 uuid := 'a2500001-0000-4000-8000-000000000003';
  v_p4 uuid := 'a2500001-0000-4000-8000-000000000004';
  v_p5 uuid := 'a2500001-0000-4000-8000-000000000005';
  v_p6 uuid := 'a2500001-0000-4000-8000-000000000006';
  v_p7 uuid := 'a2500001-0000-4000-8000-000000000007';
  v_compra uuid;
  v_err_anu uuid;
  v_mov uuid := 'ea900001-0000-4000-8000-000000000001';
  v_anu uuid := 'ea900002-0000-4000-8000-000000000001';
  v_lineas jsonb;
  v_ret uuid;
  v_hoy date := (clock_timestamp() at time zone 'America/La_Paz')::date;
begin
  select id into v_compra from public.motivos
  where empresa_id = v_emp and tipo = 'entrada' and codigo = 'compra';
  select id into v_err_anu from public.motivos
  where empresa_id = v_emp and tipo = 'anulacion' and codigo = 'error_registro';

  -- P1: promedio sobre 20 unidades en 3 ubicaciones + 10 compradas a 1500
  -- (20*1250 + 10*1500) / 30 = 1333.33 -> 1333
  v_lineas := jsonb_build_array(jsonb_build_object(
    'id', 'ea910001-0000-4000-8000-000000000001',
    'producto_id', v_p1, 'cantidad', 10
  ));
  v_ret := public.registrar_entrada(
    v_emp, v_mov, 'idem-c2-p1', v_compra, v_alm, v_lineas, null,
    jsonb_build_object(v_p1::text, 1500)
  );
  if v_ret <> v_mov then
    raise exception 'FALLO C2: registro de compra P1 devolvió %', v_ret;
  end if;
  if (select costo_centavos from public.producto_costos
      where empresa_id = v_emp and producto_id = v_p1) is distinct from 1333 then
    raise exception 'FALLO C2: promedio multiubicación de P1 incorrecto';
  end if;
  if (select costo_vigente_centavos from public.movimiento_costos
      where empresa_id = v_emp and movimiento_id = v_mov and producto_id = v_p1)
     is distinct from 1333 then
    raise exception 'FALLO C2: movimiento_costos de compra P1 incorrecto';
  end if;
  if not exists (
    select 1 from public.movimiento_precios_compra
    where empresa_id = v_emp and movimiento_id = v_mov
      and linea_id = 'ea910001-0000-4000-8000-000000000001'
      and producto_id = v_p1 and precio_compra_centavos = 1500
  ) then
    raise exception 'FALLO C2: no guardó el precio pagado de la línea P1';
  end if;
  if not exists (
    select 1 from public.avisos_costo
    where empresa_id = v_emp and producto_id = v_p1 and tipo = 'compra'
      and movimiento_compra_id = v_mov
      and costo_anterior_centavos = 1250 and costo_nuevo_centavos = 1333
      and movimiento_anulacion_id is null and costo_sugerido_centavos is null
      and revisado_en is null and revisado_por is null
  ) then
    raise exception 'FALLO C2: aviso de compra P1 incorrecto';
  end if;

  -- Reintento exacto con precio es idempotente y no duplica precio, aviso ni stock
  v_ret := public.registrar_entrada(
    v_emp, v_mov, 'idem-c2-p1', v_compra, v_alm, v_lineas, null,
    jsonb_build_object(v_p1::text, 1500)
  );
  if v_ret <> v_mov then
    raise exception 'FALLO C2: reintento con precio devolvió %', v_ret;
  end if;
  if (select costo_centavos from public.producto_costos
      where empresa_id = v_emp and producto_id = v_p1) is distinct from 1333
     or (select count(*) from public.movimiento_precios_compra
         where empresa_id = v_emp and movimiento_id = v_mov) <> 1
     or (select count(*) from public.avisos_costo
         where empresa_id = v_emp and movimiento_compra_id = v_mov) <> 1
     or (select coalesce(sum(cantidad), 0) from public.stock
         where empresa_id = v_emp and producto_id = v_p1) <> 30 then
    raise exception 'FALLO C2: reintento idempotente con precio duplicó o alteró datos';
  end if;

  -- La misma clave con otro precio debe fallar (el precio entra en hash_payload)
  begin
    perform public.registrar_entrada(
      v_emp, v_mov, 'idem-c2-p1', v_compra, v_alm, v_lineas, null,
      jsonb_build_object(v_p1::text, 1600)
    );
    raise exception 'FALLO C2: aceptó misma clave de idempotencia con otro precio';
  exception when unique_violation then
    null;
  end;
  if (select costo_centavos from public.producto_costos
      where empresa_id = v_emp and producto_id = v_p1) is distinct from 1333 then
    raise exception 'FALLO C2: reintento con otro precio alteró el costo';
  end if;

  -- Anular la compra de P1 retrocede al costo anterior y copia el resultado
  v_ret := public.anular_movimiento(
    v_emp, v_anu, 'idem-c2-anu-p1', v_mov, v_err_anu, null
  );
  if v_ret <> v_anu then
    raise exception 'FALLO C2: anulación P1 devolvió %', v_ret;
  end if;
  if (select costo_centavos from public.producto_costos
      where empresa_id = v_emp and producto_id = v_p1) is distinct from 1250
     or (select costo_vigente_centavos from public.movimiento_costos
         where empresa_id = v_emp and movimiento_id = v_anu and producto_id = v_p1)
        is distinct from 1250
     or exists (select 1 from public.avisos_costo
                where empresa_id = v_emp and movimiento_anulacion_id = v_anu)
     or (select coalesce(sum(cantidad), 0) from public.stock
         where empresa_id = v_emp and producto_id = v_p1) <> 20 then
    raise exception 'FALLO C2: retroceso o copia de costo al anular P1 incorrecto';
  end if;

  -- P2: 1 unidad a 100 + 1 unidad a 101 => 100.5 redondea half-up a 101
  v_lineas := jsonb_build_array(jsonb_build_object(
    'id', 'ea910002-0000-4000-8000-000000000001',
    'producto_id', v_p2, 'cantidad', 1
  ));
  perform public.registrar_entrada(
    v_emp, 'ea900001-0000-4000-8000-000000000002', 'idem-c2-p2',
    v_compra, v_alm, v_lineas, null,
    jsonb_build_object(v_p2::text, 101)
  );
  if (select costo_centavos from public.producto_costos
      where empresa_id = v_emp and producto_id = v_p2) is distinct from 101
     or (select precio_compra_centavos from public.movimiento_precios_compra
         where empresa_id = v_emp and movimiento_id = 'ea900001-0000-4000-8000-000000000002'
           and linea_id = 'ea910002-0000-4000-8000-000000000001')
        is distinct from 101
     or not exists (
       select 1 from public.avisos_costo
       where empresa_id = v_emp and producto_id = v_p2 and tipo = 'compra'
         and movimiento_compra_id = 'ea900001-0000-4000-8000-000000000002'
         and costo_anterior_centavos = 100 and costo_nuevo_centavos = 101
     ) then
    raise exception 'FALLO C2: redondeo half-up o aviso de P2 incorrecto';
  end if;

  -- P3: stock total = 10 vigente + 2 vencido = 12; compra 3 a 2800
  -- (12*2500 + 3*2800) / 15 = 2560 (incluye el lote vencido en existencia)
  perform public.registrar_entrada(
    v_emp, 'ea900001-0000-4000-8000-000000000003', 'idem-c2-p3',
    v_compra, v_alm,
    jsonb_build_array(jsonb_build_object(
      'id', 'ea910003-0000-4000-8000-000000000001',
      'producto_id', v_p3, 'cantidad', 3,
      'fecha_vencimiento', (v_hoy + 10)::text, 'codigo_lote', 'C2P3',
      'precio_compra_centavos', 2800
    ))
  );
  if (select costo_centavos from public.producto_costos
      where empresa_id = v_emp and producto_id = v_p3) is distinct from 2560
     or not exists (
       select 1 from public.avisos_costo
       where empresa_id = v_emp and producto_id = v_p3 and tipo = 'compra'
         and movimiento_compra_id = 'ea900001-0000-4000-8000-000000000003'
         and costo_anterior_centavos = 2500 and costo_nuevo_centavos = 2560
     ) then
    raise exception 'FALLO C2: promedio con lote vencido de P3 incorrecto';
  end if;

  -- P4: varias líneas del mismo producto con precios distintos y una sin precio
  -- stock 6 @2000 + 2 @3000 + 3 @2400 + 1 @2000 = 27200 / 12 = 2266.67 -> 2267
  perform public.registrar_entrada(
    v_emp, 'ea900001-0000-4000-8000-000000000004', 'idem-c2-p4',
    v_compra, v_alm,
    jsonb_build_array(
      jsonb_build_object(
        'id', 'ea910004-0000-4000-8000-000000000001',
        'producto_id', v_p4, 'cantidad', 2,
        'fecha_vencimiento', (v_hoy + 10)::text, 'codigo_lote', 'M1',
        'precio_compra_centavos', 3000
      ),
      jsonb_build_object(
        'id', 'ea910004-0000-4000-8000-000000000002',
        'producto_id', v_p4, 'cantidad', 3,
        'fecha_vencimiento', (v_hoy + 20)::text, 'codigo_lote', 'M2',
        'precio_compra_centavos', 2400
      ),
      jsonb_build_object(
        'id', 'ea910004-0000-4000-8000-000000000003',
        'producto_id', v_p4, 'cantidad', 1,
        'fecha_vencimiento', (v_hoy + 30)::text, 'codigo_lote', 'M3'
      )
    )
  );
  if (select costo_centavos from public.producto_costos
      where empresa_id = v_emp and producto_id = v_p4) is distinct from 2267
     or (select costo_vigente_centavos from public.movimiento_costos
         where empresa_id = v_emp
           and movimiento_id = 'ea900001-0000-4000-8000-000000000004'
           and producto_id = v_p4) is distinct from 2267
     or (select array_agg(precio_compra_centavos order by precio_compra_centavos)
         from public.movimiento_precios_compra
         where empresa_id = v_emp
           and movimiento_id = 'ea900001-0000-4000-8000-000000000004')
        is distinct from array[2400, 3000]::bigint[]
     or exists (
       select 1 from public.movimiento_precios_compra
       where empresa_id = v_emp
         and linea_id = 'ea910004-0000-4000-8000-000000000003'
     )
     or not exists (
       select 1 from public.avisos_costo
       where empresa_id = v_emp and producto_id = v_p4 and tipo = 'compra'
         and movimiento_compra_id = 'ea900001-0000-4000-8000-000000000004'
         and costo_anterior_centavos = 2000 and costo_nuevo_centavos = 2267
     ) then
    raise exception 'FALLO C2: promedio de múltiples líneas de P4 incorrecto';
  end if;

  -- P5: línea sin precio entra al costo vigente cuando es > 0
  -- stock 4 @500 + 3 @800 + 2 @500 = 5400 / 9 = 600
  perform public.registrar_entrada(
    v_emp, 'ea900001-0000-4000-8000-000000000005', 'idem-c2-p5',
    v_compra, v_alm,
    jsonb_build_array(
      jsonb_build_object(
        'id', 'ea910005-0000-4000-8000-000000000001',
        'producto_id', v_p5, 'cantidad', 3,
        'fecha_vencimiento', (v_hoy + 10)::text, 'codigo_lote', 'L1',
        'precio_compra_centavos', 800
      ),
      jsonb_build_object(
        'id', 'ea910005-0000-4000-8000-000000000002',
        'producto_id', v_p5, 'cantidad', 2,
        'fecha_vencimiento', (v_hoy + 20)::text, 'codigo_lote', 'L2'
      )
    )
  );
  if (select costo_centavos from public.producto_costos
      where empresa_id = v_emp and producto_id = v_p5) is distinct from 600
     or (select precio_compra_centavos from public.movimiento_precios_compra
         where empresa_id = v_emp
           and movimiento_id = 'ea900001-0000-4000-8000-000000000005'
           and linea_id = 'ea910005-0000-4000-8000-000000000001') is distinct from 800
     or exists (
       select 1 from public.movimiento_precios_compra
       where empresa_id = v_emp
         and linea_id = 'ea910005-0000-4000-8000-000000000002'
     )
     or not exists (
       select 1 from public.avisos_costo
       where empresa_id = v_emp and producto_id = v_p5 and tipo = 'compra'
         and movimiento_compra_id = 'ea900001-0000-4000-8000-000000000005'
         and costo_anterior_centavos = 500 and costo_nuevo_centavos = 600
     ) then
    raise exception 'FALLO C2: línea sin precio con costo vigente P5 incorrecto';
  end if;

  -- P6: sin fila de costo (stock 5 se ignora) y precio por producto 400 => costo 400
  perform public.registrar_entrada(
    v_emp, 'ea900001-0000-4000-8000-000000000006', 'idem-c2-p6',
    v_compra, v_alm,
    jsonb_build_array(jsonb_build_object(
      'id', 'ea910006-0000-4000-8000-000000000001',
      'producto_id', v_p6, 'cantidad', 4
    )),
    null,
    jsonb_build_object(v_p6::text, 400)
  );
  if (select costo_centavos from public.producto_costos
      where empresa_id = v_emp and producto_id = v_p6) is distinct from 400
     or (select costo_vigente_centavos from public.movimiento_costos
         where empresa_id = v_emp
           and movimiento_id = 'ea900001-0000-4000-8000-000000000006'
           and producto_id = v_p6) is distinct from 400
     or (select precio_compra_centavos from public.movimiento_precios_compra
         where empresa_id = v_emp
           and movimiento_id = 'ea900001-0000-4000-8000-000000000006'
           and linea_id = 'ea910006-0000-4000-8000-000000000001') is distinct from 400
     or not exists (
       select 1 from public.avisos_costo
       where empresa_id = v_emp and producto_id = v_p6 and tipo = 'compra'
         and movimiento_compra_id = 'ea900001-0000-4000-8000-000000000006'
         and costo_anterior_centavos = 0 and costo_nuevo_centavos = 400
     ) then
    raise exception 'FALLO C2: compra sin fila de costo P6 incorrecta';
  end if;

  -- P7: costo 0 y líneas sin precio se excluyen; solo líneas con precio
  -- (2 @700) => 700, sin diluir con stock 4 ni la línea sin precio
  perform public.registrar_entrada(
    v_emp, 'ea900001-0000-4000-8000-000000000007', 'idem-c2-p7',
    v_compra, v_alm,
    jsonb_build_array(
      jsonb_build_object(
        'id', 'ea910007-0000-4000-8000-000000000001',
        'producto_id', v_p7, 'cantidad', 2,
        'fecha_vencimiento', (v_hoy + 10)::text, 'codigo_lote', 'C1',
        'precio_compra_centavos', 700
      ),
      jsonb_build_object(
        'id', 'ea910007-0000-4000-8000-000000000002',
        'producto_id', v_p7, 'cantidad', 3,
        'fecha_vencimiento', (v_hoy + 20)::text, 'codigo_lote', 'C2'
      )
    )
  );
  if (select costo_centavos from public.producto_costos
      where empresa_id = v_emp and producto_id = v_p7) is distinct from 700
     or (select count(*) from public.movimiento_precios_compra
         where empresa_id = v_emp
           and movimiento_id = 'ea900001-0000-4000-8000-000000000007') <> 1
     or not exists (
       select 1 from public.avisos_costo
       where empresa_id = v_emp and producto_id = v_p7 and tipo = 'compra'
         and movimiento_compra_id = 'ea900001-0000-4000-8000-000000000007'
         and costo_anterior_centavos = 0 and costo_nuevo_centavos = 700
     ) then
    raise exception 'FALLO C2: compra con costo 0 P7 incorrecta';
  end if;
end $$;

-- ============================================================
-- C3: compra que no cambia el promedio cuenta como cambio posterior
-- ============================================================
do $$
declare
  v_emp uuid := 'a2000001-0000-4000-8000-000000000001';
  v_alm uuid := 'a2100001-0000-4000-8000-000000000001';
  v_p8 uuid := 'a2500001-0000-4000-8000-000000000008';
  v_compra uuid;
  v_err_anu uuid;
  v_a uuid := 'ea900001-0000-4000-8000-000000000008';
  v_b uuid := 'ea900001-0000-4000-8000-000000000009';
  v_anu_a uuid := 'ea900002-0000-4000-8000-000000000008';
  v_anu_b uuid := 'ea900002-0000-4000-8000-000000000009';
begin
  select id into v_compra from public.motivos
  where empresa_id = v_emp and tipo = 'entrada' and codigo = 'compra';
  select id into v_err_anu from public.motivos
  where empresa_id = v_emp and tipo = 'anulacion' and codigo = 'error_registro';

  -- Compra A: 10 @1000 + 10 @1200 => 1100
  perform public.registrar_entrada(
    v_emp, v_a, 'idem-c2-p8-a', v_compra, v_alm,
    jsonb_build_array(jsonb_build_object(
      'id', 'ea910008-0000-4000-8000-000000000001',
      'producto_id', v_p8, 'cantidad', 10
    )),
    null, jsonb_build_object(v_p8::text, 1200)
  );
  if (select costo_centavos from public.producto_costos
      where empresa_id = v_emp and producto_id = v_p8) is distinct from 1100 then
    raise exception 'FALLO C2: compra A de P8 no fijó costo 1100';
  end if;

  -- Compra B: 5 @1100 sobre stock 20 @1100 => promedio sigue 1100, sin aviso
  perform public.registrar_entrada(
    v_emp, v_b, 'idem-c2-p8-b', v_compra, v_alm,
    jsonb_build_array(jsonb_build_object(
      'id', 'ea910009-0000-4000-8000-000000000001',
      'producto_id', v_p8, 'cantidad', 5
    )),
    null, jsonb_build_object(v_p8::text, 1100)
  );
  if (select costo_centavos from public.producto_costos
      where empresa_id = v_emp and producto_id = v_p8) is distinct from 1100
     or (select costo_vigente_centavos from public.movimiento_costos
         where empresa_id = v_emp and movimiento_id = v_b and producto_id = v_p8)
        is distinct from 1100
     or (select precio_compra_centavos from public.movimiento_precios_compra
         where empresa_id = v_emp and movimiento_id = v_b
           and linea_id = 'ea910009-0000-4000-8000-000000000001')
        is distinct from 1100
     or exists (select 1 from public.avisos_costo
                where empresa_id = v_emp and movimiento_compra_id = v_b) then
    raise exception 'FALLO C2: compra sin cambio de promedio P8 incorrecta';
  end if;

  -- Anular A mientras B sigue activa: no retrocede, avisa con sugerido 1000
  perform public.anular_movimiento(
    v_emp, v_anu_a, 'idem-c2-anu-p8-a', v_a, v_err_anu, null
  );
  if (select costo_centavos from public.producto_costos
      where empresa_id = v_emp and producto_id = v_p8) is distinct from 1100
     or (select costo_vigente_centavos from public.movimiento_costos
         where empresa_id = v_emp and movimiento_id = v_anu_a and producto_id = v_p8)
        is distinct from 1100
     or not exists (
       select 1 from public.avisos_costo
       where empresa_id = v_emp and producto_id = v_p8
         and tipo = 'anulacion_sin_retroceso'
         and movimiento_compra_id = v_a and movimiento_anulacion_id = v_anu_a
         and costo_anterior_centavos = 1100 and costo_nuevo_centavos = 1100
         and costo_sugerido_centavos = 1000
     ) then
    raise exception 'FALLO C2: anulación de A con B posterior P8 incorrecta';
  end if;

  -- Anular B: ignora A ya anulada y su registro de anulación; retrocede a 1000
  perform public.anular_movimiento(
    v_emp, v_anu_b, 'idem-c2-anu-p8-b', v_b, v_err_anu, null
  );
  if (select costo_centavos from public.producto_costos
      where empresa_id = v_emp and producto_id = v_p8) is distinct from 1000
     or (select costo_vigente_centavos from public.movimiento_costos
         where empresa_id = v_emp and movimiento_id = v_anu_b and producto_id = v_p8)
        is distinct from 1000
     or exists (select 1 from public.avisos_costo
                where empresa_id = v_emp and movimiento_anulacion_id = v_anu_b) then
    raise exception 'FALLO C2: anulación de B tras anular A P8 incorrecta';
  end if;
end $$;

-- ============================================================
-- C4: edición manual posterior impide retroceso; compra sin precio no cambia
-- ============================================================
do $$
declare
  v_emp uuid := 'a2000001-0000-4000-8000-000000000001';
  v_alm uuid := 'a2100001-0000-4000-8000-000000000001';
  v_p9 uuid := 'a2500001-0000-4000-8000-000000000009';
  v_p10 uuid := 'a2500001-0000-4000-8000-000000000010';
  v_compra uuid;
  v_err_anu uuid;
  v_mov uuid := 'ea900001-0000-4000-8000-000000000010';
  v_anu uuid := 'ea900002-0000-4000-8000-000000000010';
  v_mov10 uuid := 'ea900001-0000-4000-8000-000000000011';
  v_anu10 uuid := 'ea900002-0000-4000-8000-000000000011';
begin
  select id into v_compra from public.motivos
  where empresa_id = v_emp and tipo = 'entrada' and codigo = 'compra';
  select id into v_err_anu from public.motivos
  where empresa_id = v_emp and tipo = 'anulacion' and codigo = 'error_registro';

  -- P9: compra 10 @1400 sobre 10 @1000 => 1200
  perform public.registrar_entrada(
    v_emp, v_mov, 'idem-c2-p9', v_compra, v_alm,
    jsonb_build_array(jsonb_build_object(
      'id', 'ea910010-0000-4000-8000-000000000001',
      'producto_id', v_p9, 'cantidad', 10
    )),
    null, jsonb_build_object(v_p9::text, 1400)
  );
  if (select costo_centavos from public.producto_costos
      where empresa_id = v_emp and producto_id = v_p9) is distinct from 1200 then
    raise exception 'FALLO C2: compra de P9 no fijó costo 1200';
  end if;

  -- Edición manual posterior a 1500
  update public.producto_costos set costo_centavos = 1500
  where empresa_id = v_emp and producto_id = v_p9;
  if (select costo_centavos from public.producto_costos
      where empresa_id = v_emp and producto_id = v_p9) is distinct from 1500 then
    raise exception 'FALLO C2: edición manual de P9 no se guardó';
  end if;

  -- Anular la compra no pisa la edición manual; avisa con sugerido 1000
  perform public.anular_movimiento(
    v_emp, v_anu, 'idem-c2-anu-p9', v_mov, v_err_anu, null
  );
  if (select costo_centavos from public.producto_costos
      where empresa_id = v_emp and producto_id = v_p9) is distinct from 1500
     or (select costo_vigente_centavos from public.movimiento_costos
         where empresa_id = v_emp and movimiento_id = v_anu and producto_id = v_p9)
        is distinct from 1500
     or not exists (
       select 1 from public.avisos_costo
       where empresa_id = v_emp and producto_id = v_p9
         and tipo = 'anulacion_sin_retroceso'
         and movimiento_compra_id = v_mov and movimiento_anulacion_id = v_anu
         and costo_anterior_centavos = 1500 and costo_nuevo_centavos = 1500
         and costo_sugerido_centavos = 1000
     ) then
    raise exception 'FALLO C2: anulación con edición manual posterior P9 incorrecta';
  end if;

  -- P10: precio vacío no cambia costo 700 ni crea precio/aviso
  perform public.registrar_entrada(
    v_emp, v_mov10, 'idem-c2-p10', v_compra, v_alm,
    jsonb_build_array(jsonb_build_object(
      'id', 'ea910011-0000-4000-8000-000000000001',
      'producto_id', v_p10, 'cantidad', 2
    )),
    null, '{}'::jsonb
  );
  if (select costo_centavos from public.producto_costos
      where empresa_id = v_emp and producto_id = v_p10) is distinct from 700
     or (select costo_vigente_centavos from public.movimiento_costos
         where empresa_id = v_emp and movimiento_id = v_mov10 and producto_id = v_p10)
        is distinct from 700
     or exists (select 1 from public.movimiento_precios_compra
                where empresa_id = v_emp and movimiento_id = v_mov10)
     or exists (select 1 from public.avisos_costo
                where empresa_id = v_emp and movimiento_compra_id = v_mov10) then
    raise exception 'FALLO C2: compra con precio vacío P10 modificó datos';
  end if;

  -- Anular compra sin precio no genera cambios de costo ni aviso
  perform public.anular_movimiento(
    v_emp, v_anu10, 'idem-c2-anu-p10', v_mov10, v_err_anu, null
  );
  if (select costo_centavos from public.producto_costos
      where empresa_id = v_emp and producto_id = v_p10) is distinct from 700
     or (select costo_vigente_centavos from public.movimiento_costos
         where empresa_id = v_emp and movimiento_id = v_anu10 and producto_id = v_p10)
        is distinct from 700
     or exists (select 1 from public.avisos_costo
                where empresa_id = v_emp and movimiento_anulacion_id = v_anu10) then
    raise exception 'FALLO C2: anulación de compra sin precio P10 incorrecta';
  end if;
end $$;

-- ============================================================
-- C5: anulación fuera de orden ignora cambios anulados y registros de anulación
-- ============================================================
do $$
declare
  v_emp uuid := 'a2000001-0000-4000-8000-000000000001';
  v_alm uuid := 'a2100001-0000-4000-8000-000000000001';
  v_p11 uuid := 'a2500001-0000-4000-8000-000000000011';
  v_compra uuid;
  v_err_anu uuid;
  v_a uuid := 'ea900001-0000-4000-8000-000000000012';
  v_b uuid := 'ea900001-0000-4000-8000-000000000013';
  v_anu_a uuid := 'ea900002-0000-4000-8000-000000000012';
  v_anu_b uuid := 'ea900002-0000-4000-8000-000000000013';
begin
  select id into v_compra from public.motivos
  where empresa_id = v_emp and tipo = 'entrada' and codigo = 'compra';
  select id into v_err_anu from public.motivos
  where empresa_id = v_emp and tipo = 'anulacion' and codigo = 'error_registro';

  -- Compra A: 10 @1000 + 10 @1400 => 1200
  perform public.registrar_entrada(
    v_emp, v_a, 'idem-c2-p11-a', v_compra, v_alm,
    jsonb_build_array(jsonb_build_object(
      'id', 'ea910012-0000-4000-8000-000000000001',
      'producto_id', v_p11, 'cantidad', 10
    )),
    null, jsonb_build_object(v_p11::text, 1400)
  );
  -- Compra B: 20 @1200 + 10 @1800 => 1400
  perform public.registrar_entrada(
    v_emp, v_b, 'idem-c2-p11-b', v_compra, v_alm,
    jsonb_build_array(jsonb_build_object(
      'id', 'ea910013-0000-4000-8000-000000000001',
      'producto_id', v_p11, 'cantidad', 10
    )),
    null, jsonb_build_object(v_p11::text, 1800)
  );
  if (select costo_centavos from public.producto_costos
      where empresa_id = v_emp and producto_id = v_p11) is distinct from 1400 then
    raise exception 'FALLO C2: compras de P11 no fijaron costo 1400';
  end if;

  -- Anular A mientras B está activa: sin retroceso, sugerido 1000
  perform public.anular_movimiento(
    v_emp, v_anu_a, 'idem-c2-anu-p11-a', v_a, v_err_anu, null
  );
  if (select costo_centavos from public.producto_costos
      where empresa_id = v_emp and producto_id = v_p11) is distinct from 1400
     or not exists (
       select 1 from public.avisos_costo
       where empresa_id = v_emp and producto_id = v_p11
         and tipo = 'anulacion_sin_retroceso'
         and movimiento_compra_id = v_a and movimiento_anulacion_id = v_anu_a
         and costo_anterior_centavos = 1400 and costo_nuevo_centavos = 1400
         and costo_sugerido_centavos = 1000
     ) then
    raise exception 'FALLO C2: anulación fuera de orden de A P11 incorrecta';
  end if;

  -- Anular B: A ya anulada y el registro de anulación de A no impiden retroceder a 1000
  perform public.anular_movimiento(
    v_emp, v_anu_b, 'idem-c2-anu-p11-b', v_b, v_err_anu, null
  );
  if (select costo_centavos from public.producto_costos
      where empresa_id = v_emp and producto_id = v_p11) is distinct from 1000
     or (select costo_vigente_centavos from public.movimiento_costos
         where empresa_id = v_emp and movimiento_id = v_anu_b and producto_id = v_p11)
        is distinct from 1000
     or exists (select 1 from public.avisos_costo
                where empresa_id = v_emp and movimiento_anulacion_id = v_anu_b) then
    raise exception 'FALLO C2: anulación de B P11 no retrocedió a 1000';
  end if;
end $$;

-- ============================================================
-- C6: verificación interna del historial de cambios e inmutabilidad
-- ============================================================
reset role;
do $$
declare
  v_emp uuid := 'a2000001-0000-4000-8000-000000000001';
  v_p1 uuid := 'a2500001-0000-4000-8000-000000000001';
  v_p4 uuid := 'a2500001-0000-4000-8000-000000000004';
  v_p6 uuid := 'a2500001-0000-4000-8000-000000000006';
  v_p7 uuid := 'a2500001-0000-4000-8000-000000000007';
  v_p8 uuid := 'a2500001-0000-4000-8000-000000000008';
  v_p9 uuid := 'a2500001-0000-4000-8000-000000000009';
  v_p10 uuid := 'a2500001-0000-4000-8000-000000000010';
  v_p11 uuid := 'a2500001-0000-4000-8000-000000000011';
  v_a uuid := 'ea900001-0000-4000-8000-000000000008';
  v_b uuid := 'ea900001-0000-4000-8000-000000000009';
  v_anu_a uuid := 'ea900002-0000-4000-8000-000000000008';
  v_p11_a uuid := 'ea900001-0000-4000-8000-000000000012';
  v_p11_b uuid := 'ea900001-0000-4000-8000-000000000013';
  v_anu_p11_a uuid := 'ea900002-0000-4000-8000-000000000012';
  v_anu_p11_b uuid := 'ea900002-0000-4000-8000-000000000013';
  v_mov10 uuid := 'ea900001-0000-4000-8000-000000000011';
  v_anu10 uuid := 'ea900002-0000-4000-8000-000000000011';
  v_id bigint;
  v_aviso_id uuid;
begin
  -- P8: cada compra con precio registra cambio, incluso sin cambiar el promedio
  if not exists (
    select 1 from privado.cambios_costo
    where empresa_id = v_emp and producto_id = v_p8
      and movimiento_id = v_b and origen = 'compra'
      and costo_anterior_centavos = 1100 and costo_nuevo_centavos = 1100
  ) then
    raise exception 'FALLO C2: compra sin cambio de P8 no quedó en cambios_costo';
  end if;
  if (select count(*) from privado.cambios_costo
      where empresa_id = v_emp and producto_id = v_p8
        and origen = 'compra' and movimiento_id = v_a) <> 1 then
    raise exception 'FALLO C2: P8 compra A no tiene un único cambio';
  end if;

  -- P8: anulación de B retrocedió a 1000 e ignoró A anulada
  if not exists (
    select 1 from privado.cambios_costo
    where empresa_id = v_emp and producto_id = v_p8
      and movimiento_id = v_anu_a and origen = 'anulacion'
      and cambio_anulado_id = (
        select id from privado.cambios_costo
        where empresa_id = v_emp and producto_id = v_p8
          and movimiento_id = v_a and origen = 'compra'
      )
      and costo_anterior_centavos = 1100 and costo_nuevo_centavos = 1100
  ) then
    raise exception 'FALLO C2: registro de anulación sin retroceso P8 incorrecto';
  end if;
  if not exists (
    select 1 from privado.cambios_costo
    where empresa_id = v_emp and producto_id = v_p8
      and movimiento_id = v_anu_a and origen = 'anulacion'
      and costo_nuevo_centavos = 1100
  ) then
    raise exception 'FALLO C2: anulación de A en P8 no mantuvo costo';
  end if;
  if not exists (
    select 1 from privado.cambios_costo
    where empresa_id = v_emp and producto_id = v_p8
      and movimiento_id = v_anu_a and origen = 'anulacion'
      and not exists (
        select 1 from privado.cambios_costo a2
        where a2.origen = 'anulacion' and a2.cambio_anulado_id = cambios_costo.id
      )
  ) then
    raise exception 'FALLO C2: no se encontró el registro de anulación de P8';
  end if;
  -- La compra A de P8 tiene su fila de anulación y B no quedó anulada antes de anularla
  if not exists (
    select 1 from privado.cambios_costo
    where empresa_id = v_emp and producto_id = v_p8
      and movimiento_id = v_anu_a and origen = 'anulacion'
  ) then
    raise exception 'FALLO C2: falta anulación de P8 A';
  end if;
  if not exists (
    select 1 from privado.cambios_costo
    where empresa_id = v_emp and producto_id = v_p8
      and movimiento_id = v_anu_a and origen = 'anulacion'
      and cambio_anulado_id = (
        select id from privado.cambios_costo
        where empresa_id = v_emp and producto_id = v_p8
          and origen = 'compra' and movimiento_id = v_a
      )
  ) then
    raise exception 'FALLO C2: anulación de P8 A no referencia a su compra';
  end if;
  if not exists (
    select 1 from privado.cambios_costo
    where empresa_id = v_emp and producto_id = v_p8
      and movimiento_id = 'ea900002-0000-4000-8000-000000000009' and origen = 'anulacion'
      and costo_anterior_centavos = 1100 and costo_nuevo_centavos = 1000
  ) then
    raise exception 'FALLO C2: retroceso de P8 B no quedó en cambios_costo';
  end if;

  -- P1: anulación retrocede 1333 -> 1250
  if not exists (
    select 1 from privado.cambios_costo
    where empresa_id = v_emp and producto_id = v_p1
      and origen = 'anulacion'
      and movimiento_id = 'ea900002-0000-4000-8000-000000000001'
      and costo_anterior_centavos = 1333 and costo_nuevo_centavos = 1250
  ) then
    raise exception 'FALLO C2: retroceso de P1 no quedó en cambios_costo';
  end if;

  -- P4: varias líneas del mismo producto generan un solo cambio de compra
  if (select count(*) from privado.cambios_costo
      where empresa_id = v_emp and producto_id = v_p4 and origen = 'compra'
        and movimiento_id = 'ea900001-0000-4000-8000-000000000004') <> 1 then
    raise exception 'FALLO C2: P4 no tiene un único cambio de compra';
  end if;

  -- P6 y P7 no deben tener cambios manuales fantasma por el costo inicial
  if exists (
    select 1 from privado.cambios_costo
    where empresa_id = v_emp and producto_id in (v_p6, v_p7) and origen = 'manual'
  ) then
    raise exception 'FALLO C2: P6 o P7 registró un cambio manual inexistente';
  end if;

  -- P9: la edición manual posterior quedó registrada
  if not exists (
    select 1 from privado.cambios_costo
    where empresa_id = v_emp and producto_id = v_p9 and origen = 'manual'
      and costo_anterior_centavos = 1200 and costo_nuevo_centavos = 1500
  ) then
    raise exception 'FALLO C2: edición manual posterior de P9 no quedó registrada';
  end if;

  -- P10: compra sin precio no generó cambio de compra ni de anulación
  if exists (
    select 1 from privado.cambios_costo
    where empresa_id = v_emp and producto_id = v_p10
      and (origen = 'compra' or movimiento_id in (v_mov10, v_anu10))
  ) then
    raise exception 'FALLO C2: compra sin precio P10 generó cambios de costo';
  end if;

  -- P11: A se anuló sin retroceso; B retrocedió a 1000 saltando A anulada
  if not exists (
    select 1 from privado.cambios_costo
    where empresa_id = v_emp and producto_id = v_p11
      and origen = 'anulacion' and movimiento_id = v_anu_p11_a
      and costo_anterior_centavos = 1400 and costo_nuevo_centavos = 1400
  ) or not exists (
    select 1 from privado.cambios_costo
    where empresa_id = v_emp and producto_id = v_p11
      and origen = 'anulacion' and movimiento_id = v_anu_p11_b
      and costo_anterior_centavos = 1400 and costo_nuevo_centavos = 1000
  ) then
    raise exception 'FALLO C2: registros de anulación fuera de orden P11 incorrectos';
  end if;
  if not exists (
    select 1 from privado.cambios_costo
    where empresa_id = v_emp and producto_id = v_p11
      and origen = 'compra' and movimiento_id = v_p11_a
  ) or not exists (
    select 1 from privado.cambios_costo
    where empresa_id = v_emp and producto_id = v_p11
      and origen = 'compra' and movimiento_id = v_p11_b
  ) then
    raise exception 'FALLO C2: faltan cambios de compra de P11';
  end if;

  -- Inmutabilidad de las tablas de C2 incluso como dueño de la base
  select id into v_id from privado.cambios_costo limit 1;
  begin
    update privado.cambios_costo set costo_nuevo_centavos = costo_nuevo_centavos where id = v_id;
    raise exception 'FALLO C2: permitió actualizar cambios_costo';
  exception when check_violation then
    null;
  end;
  begin
    delete from privado.cambios_costo where id = v_id;
    raise exception 'FALLO C2: permitió borrar cambios_costo';
  exception when check_violation then
    null;
  end;

  begin
    update public.movimiento_precios_compra
    set precio_compra_centavos = precio_compra_centavos
    where empresa_id = v_emp and movimiento_id = 'ea900001-0000-4000-8000-000000000001';
    raise exception 'FALLO C2: permitió actualizar movimiento_precios_compra';
  exception when check_violation then
    null;
  end;
  begin
    delete from public.movimiento_precios_compra
    where empresa_id = v_emp and movimiento_id = 'ea900001-0000-4000-8000-000000000001';
    raise exception 'FALLO C2: permitió borrar movimiento_precios_compra';
  exception when check_violation then
    null;
  end;

  select id into v_aviso_id from public.avisos_costo limit 1;
  begin
    update public.avisos_costo
    set costo_nuevo_centavos = costo_nuevo_centavos
    where id = v_aviso_id;
    raise exception 'FALLO C2: permitió actualizar datos de avisos_costo';
  exception when check_violation then
    null;
  end;
  begin
    delete from public.avisos_costo where id = v_aviso_id;
    raise exception 'FALLO C2: permitió borrar avisos_costo';
  exception when check_violation then
    null;
  end;
end $$;

-- ============================================================
-- C7: revisión de avisos, privilegios directos y aislamiento RLS
-- ============================================================
reset role;
select set_config('request.jwt.claims', '{"sub":"ea000000-0000-4000-8000-000000000001","role":"authenticated"}', true);
set local role authenticated;
do $$
declare
  v_emp uuid := 'a2000001-0000-4000-8000-000000000001';
  v_p1 uuid := 'a2500001-0000-4000-8000-000000000001';
  v_aviso uuid;
  v_rev_en timestamptz;
begin
  if (select count(*) from public.avisos_costo) = 0
     or (select count(*) from public.movimiento_precios_compra) = 0 then
    raise exception 'FALLO C2: administrador no ve avisos o precios de su empresa';
  end if;

  select a.id into v_aviso
  from public.avisos_costo a
  where a.empresa_id = v_emp
    and a.producto_id = v_p1
    and a.tipo = 'compra'
    and a.movimiento_compra_id = 'ea900001-0000-4000-8000-000000000001';
  if v_aviso is null then
    raise exception 'FALLO C2: no se encontró el aviso de compra P1';
  end if;
  perform set_config('test.aviso_c2_a', v_aviso::text, true);

  -- El administrador marca revisado; queda quién y cuándo
  perform public.marcar_aviso_costo_revisado(v_emp, v_aviso);
  select a.revisado_en into v_rev_en
  from public.avisos_costo a where a.id = v_aviso;
  if v_rev_en is null
     or (select a.revisado_por from public.avisos_costo a where a.id = v_aviso)
        is distinct from 'ea000000-0000-4000-8000-000000000001' then
    raise exception 'FALLO C2: revisión de aviso no registró usuario y fecha';
  end if;

  -- Repetir la revisión es idempotente y no altera la marca original
  perform public.marcar_aviso_costo_revisado(v_emp, v_aviso);
  if (select a.revisado_en from public.avisos_costo a where a.id = v_aviso)
     is distinct from v_rev_en then
    raise exception 'FALLO C2: revisión repetida alteró la fecha de revisión';
  end if;

  -- Aviso inexistente de la propia empresa
  begin
    perform public.marcar_aviso_costo_revisado(
      v_emp, 'eeeeeeee-eeee-4eee-8eee-eeeeeeeeeeee'
    );
    raise exception 'FALLO C2: revisó un aviso inexistente';
  exception when foreign_key_violation then
    null;
  end;

  -- Sin privilegios directos de escritura aunque sea administrador
  begin
    insert into public.avisos_costo
      (empresa_id, producto_id, tipo, movimiento_compra_id,
       costo_anterior_centavos, costo_nuevo_centavos)
    values
      (v_emp, v_p1, 'compra', 'ea900001-0000-4000-8000-000000000001', 100, 200);
    raise exception 'FALLO C2: administrador insertó aviso directamente';
  exception when insufficient_privilege then
    null;
  end;
  begin
    update public.avisos_costo set costo_nuevo_centavos = costo_nuevo_centavos
    where id = v_aviso;
    raise exception 'FALLO C2: administrador actualizó aviso directamente';
  exception when insufficient_privilege then
    null;
  end;
  begin
    delete from public.avisos_costo where id = v_aviso;
    raise exception 'FALLO C2: administrador borró aviso directamente';
  exception when insufficient_privilege then
    null;
  end;
  begin
    insert into public.movimiento_precios_compra
      (empresa_id, movimiento_id, linea_id, producto_id, precio_compra_centavos)
    values
      (v_emp, 'ea900001-0000-4000-8000-000000000001',
       'ea910001-0000-4000-8000-000000000001', v_p1, 1500);
    raise exception 'FALLO C2: administrador insertó precio directamente';
  exception when insufficient_privilege then
    null;
  end;
  begin
    update public.movimiento_precios_compra
    set precio_compra_centavos = precio_compra_centavos
    where empresa_id = v_emp;
    raise exception 'FALLO C2: administrador actualizó precio directamente';
  exception when insufficient_privilege then
    null;
  end;
  begin
    delete from public.movimiento_precios_compra where empresa_id = v_emp;
    raise exception 'FALLO C2: administrador borró precio directamente';
  exception when insufficient_privilege then
    null;
  end;
  begin
    perform 1 from privado.cambios_costo limit 1;
    raise exception 'FALLO C2: administrador leyó cambios_costo';
  exception when insufficient_privilege then
    null;
  end;
end $$;

-- Administrador de otra empresa: aislamiento total y sin revisión cruzada
reset role;
select set_config('request.jwt.claims', '{"sub":"eb000000-0000-4000-8000-000000000001","role":"authenticated"}', true);
set local role authenticated;
do $$
declare
  v_emp_b uuid := 'b2000001-0000-4000-8000-000000000001';
  v_emp_a uuid := 'a2000001-0000-4000-8000-000000000001';
  v_prod_b uuid := 'b2500001-0000-4000-8000-000000000001';
  v_aviso_a uuid := current_setting('test.aviso_c2_a')::uuid;
begin
  if exists (select 1 from public.avisos_costo)
     or exists (select 1 from public.avisos_costo where id = v_aviso_a)
     or exists (select 1 from public.movimiento_precios_compra) then
    raise exception 'FALLO C2: administrador B vio avisos o precios de A';
  end if;

  if (select count(*) from public.producto_costos) <> 1
     or not exists (select 1 from public.producto_costos
                    where empresa_id = v_emp_b and producto_id = v_prod_b) then
    raise exception 'FALLO C2: administrador B vio costos de otra empresa';
  end if;

  begin
    perform 1 from privado.cambios_costo limit 1;
    raise exception 'FALLO C2: administrador B leyó cambios_costo';
  exception when insufficient_privilege then
    null;
  end;

  begin
    perform public.marcar_aviso_costo_revisado(v_emp_a, v_aviso_a);
    raise exception 'FALLO C2: administrador B revisó aviso de A';
  exception when insufficient_privilege then
    null;
  end;

  begin
    perform public.marcar_aviso_costo_revisado(v_emp_b, v_aviso_a);
    raise exception 'FALLO C2: administrador B revisó aviso de A en su empresa';
  exception when foreign_key_violation then
    null;
  end;
end $$;

-- Almacenero CON Ver costos: ve precios, no avisos ni cambios internos, no revisa
reset role;
select set_config('request.jwt.claims', '{"sub":"ee000000-0000-4000-8000-000000000001","role":"authenticated"}', true);
set local role authenticated;
do $$
declare
  v_emp_a uuid := 'a2000001-0000-4000-8000-000000000001';
  v_aviso_a uuid := current_setting('test.aviso_c2_a')::uuid;
begin
  if (select count(*) from public.movimiento_precios_compra) = 0
     or (select count(*) from public.producto_costos) = 0 then
    raise exception 'FALLO C2: almacenero con Ver costos no vio precios o costos';
  end if;
  if exists (select 1 from public.avisos_costo) then
    raise exception 'FALLO C2: almacenero con Ver costos vio avisos de costo';
  end if;

  begin
    perform 1 from privado.cambios_costo limit 1;
    raise exception 'FALLO C2: almacenero con Ver costos leyó cambios_costo';
  exception when insufficient_privilege then
    null;
  end;

  begin
    perform public.marcar_aviso_costo_revisado(v_emp_a, v_aviso_a);
    raise exception 'FALLO C2: almacenero con Ver costos revisó un aviso';
  exception when insufficient_privilege then
    null;
  end;

  begin
    delete from public.avisos_costo where id = v_aviso_a;
    raise exception 'FALLO C2: almacenero con Ver costos borró un aviso';
  exception when insufficient_privilege then
    null;
  end;
end $$;

-- Almacenero SIN Ver costos: registra compra con precio pero no ve costo, precio ni aviso
reset role;
select set_config('request.jwt.claims', '{"sub":"ed000000-0000-4000-8000-000000000001","role":"authenticated"}', true);
set local role authenticated;
do $$
declare
  v_emp uuid := 'a2000001-0000-4000-8000-000000000001';
  v_alm uuid := 'a2100001-0000-4000-8000-000000000001';
  v_p12 uuid := 'a2500001-0000-4000-8000-000000000012';
  v_compra uuid;
  v_mov uuid := 'ea900001-0000-4000-8000-000000000014';
begin
  select id into v_compra from public.motivos
  where empresa_id = v_emp and tipo = 'entrada' and codigo = 'compra';

  if exists (select 1 from public.producto_costos)
     or exists (select 1 from public.movimiento_precios_compra)
     or exists (select 1 from public.avisos_costo) then
    raise exception 'FALLO C2: almacenero sin Ver costos vio costos, precios o avisos';
  end if;

  begin
    perform 1 from privado.cambios_costo limit 1;
    raise exception 'FALLO C2: almacenero sin Ver costos leyó cambios_costo';
  exception when insufficient_privilege then
    null;
  end;

  begin
    perform public.marcar_aviso_costo_revisado(
      v_emp, 'eeeeeeee-eeee-4eee-8eee-eeeeeeeeeeee'
    );
    raise exception 'FALLO C2: almacenero sin Ver costos intentó revisar aviso';
  exception when insufficient_privilege then
    null;
  end;

  perform public.registrar_entrada(
    v_emp, v_mov, 'idem-c2-p12-alm', v_compra, v_alm,
    jsonb_build_array(jsonb_build_object(
      'id', 'ea910014-0000-4000-8000-000000000001',
      'producto_id', v_p12, 'cantidad', 5
    )),
    null, jsonb_build_object(v_p12::text, 700)
  );

  if exists (select 1 from public.producto_costos)
     or exists (select 1 from public.movimiento_precios_compra)
     or exists (select 1 from public.avisos_costo) then
    raise exception 'FALLO C2: almacenero sin Ver costos vio datos tras registrar compra';
  end if;
end $$;

-- Administrador A verifica que la compra del almacenero actualizó el costo
reset role;
select set_config('request.jwt.claims', '{"sub":"ea000000-0000-4000-8000-000000000001","role":"authenticated"}', true);
set local role authenticated;
do $$
declare
  v_emp uuid := 'a2000001-0000-4000-8000-000000000001';
  v_p12 uuid := 'a2500001-0000-4000-8000-000000000012';
  v_mov uuid := 'ea900001-0000-4000-8000-000000000014';
begin
  if (select costo_centavos from public.producto_costos
      where empresa_id = v_emp and producto_id = v_p12) is distinct from 600
     or (select costo_vigente_centavos from public.movimiento_costos
         where empresa_id = v_emp and movimiento_id = v_mov and producto_id = v_p12)
        is distinct from 600
     or (select precio_compra_centavos from public.movimiento_precios_compra
         where empresa_id = v_emp and movimiento_id = v_mov
           and linea_id = 'ea910014-0000-4000-8000-000000000001')
        is distinct from 700
     or not exists (
       select 1 from public.avisos_costo
       where empresa_id = v_emp and producto_id = v_p12 and tipo = 'compra'
         and movimiento_compra_id = v_mov
         and costo_anterior_centavos = 500 and costo_nuevo_centavos = 600
     ) then
    raise exception 'FALLO C2: compra registrada por almacenero P12 incorrecta';
  end if;
end $$;

-- Vendedor: no ve costos, precios, avisos ni cambios internos; no revisa
reset role;
select set_config('request.jwt.claims', '{"sub":"ec000000-0000-4000-8000-000000000001","role":"authenticated"}', true);
set local role authenticated;
do $$
declare
  v_emp_a uuid := 'a2000001-0000-4000-8000-000000000001';
begin
  if exists (select 1 from public.producto_costos)
     or exists (select 1 from public.movimiento_precios_compra)
     or exists (select 1 from public.avisos_costo) then
    raise exception 'FALLO C2: vendedor vio costos, precios o avisos';
  end if;

  begin
    perform 1 from privado.cambios_costo limit 1;
    raise exception 'FALLO C2: vendedor leyó cambios_costo';
  exception when insufficient_privilege then
    null;
  end;

  begin
    perform public.marcar_aviso_costo_revisado(
      v_emp_a, 'eeeeeeee-eeee-4eee-8eee-eeeeeeeeeeee'
    );
    raise exception 'FALLO C2: vendedor intentó revisar aviso';
  exception when insufficient_privilege then
    null;
  end;
end $$;

rollback;
