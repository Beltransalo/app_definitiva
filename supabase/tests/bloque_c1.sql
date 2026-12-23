begin;

-- ============================================================
-- Bloque C1: pruebas de motivos, stock, lotes, movimientos,
-- transferencias, anulaciones, costo copiado, hash_payload
-- ilegible, invariantes de desactivación y aislamiento RLS.
-- Datos inventados; todo se revierte con rollback al final.
-- Sin TRUNCATE ni DROP.
-- ============================================================

insert into auth.users (id, email, email_confirmed_at, aud, role) values
  ('1a000000-0000-4000-8000-000000000001', 'admin.a.c1@example.test', now(), 'authenticated', 'authenticated'),
  ('1b000000-0000-4000-8000-000000000001', 'admin.b.c1@example.test', now(), 'authenticated', 'authenticated'),
  ('1c000000-0000-4000-8000-000000000001', 'vendedor.c1@example.test', now(), 'authenticated', 'authenticated'),
  ('1d000000-0000-4000-8000-000000000001', 'almacenero1.c1@example.test', now(), 'authenticated', 'authenticated'),
  ('1e000000-0000-4000-8000-000000000001', 'almacenero2.c1@example.test', now(), 'authenticated', 'authenticated'),
  ('1f000000-0000-4000-8000-000000000001', 'sin.empresa.c1@example.test', now(), 'authenticated', 'authenticated');

-- Empresa A
reset role;
select set_config('request.jwt.claims', '{"sub":"1a000000-0000-4000-8000-000000000001","role":"authenticated"}', true);
set local role authenticated;
select public.crear_empresa(
  'c0000001-0000-4000-8000-000000000001',
  'Empresa A C1',
  'c1000001-0000-4000-8000-000000000001',
  'c1000001-0000-4000-8000-000000000002',
  'c3000001-0000-4000-8000-000000000001',
  'Ana Admin'
);

-- Tercera ubicación y miembros de Empresa A
insert into public.ubicaciones (id, empresa_id, nombre, tipo) values
  ('c1000001-0000-4000-8000-000000000003', 'c0000001-0000-4000-8000-000000000001', 'Tienda 2', 'tienda');

insert into public.miembros_empresa (id, empresa_id, correo, nombre, rol, ubicacion_principal_id) values
  ('c3000001-0000-4000-8000-000000000002', 'c0000001-0000-4000-8000-000000000001',
   'vendedor.c1@example.test', 'Vero Vendedora', 'vendedor', 'c1000001-0000-4000-8000-000000000002'),
  ('c3000001-0000-4000-8000-000000000003', 'c0000001-0000-4000-8000-000000000001',
   'almacenero1.c1@example.test', 'Alma Sin Costos', 'almacenero', 'c1000001-0000-4000-8000-000000000001'),
  ('c3000001-0000-4000-8000-000000000004', 'c0000001-0000-4000-8000-000000000001',
   'almacenero2.c1@example.test', 'Alba Con Costos', 'almacenero', 'c1000001-0000-4000-8000-000000000001');

update public.miembros_empresa set ver_costos = true
where id = 'c3000001-0000-4000-8000-000000000004';

-- Productos de Empresa A
insert into public.productos (id, empresa_id, nombre, controla_vencimiento) values
  ('c5000001-0000-4000-8000-000000000001', 'c0000001-0000-4000-8000-000000000001', 'Arroz Simple', false),
  ('c5000001-0000-4000-8000-000000000002', 'c0000001-0000-4000-8000-000000000001', 'Leche Lotes', true),
  ('c5000001-0000-4000-8000-000000000003', 'c0000001-0000-4000-8000-000000000001', 'Sal Sin Costo', false),
  ('c5000001-0000-4000-8000-000000000004', 'c0000001-0000-4000-8000-000000000001', 'Producto Baja', false),
  ('c5000001-0000-4000-8000-000000000005', 'c0000001-0000-4000-8000-000000000001', 'Producto Toggle', false),
  ('c5000001-0000-4000-8000-000000000006', 'c0000001-0000-4000-8000-000000000001', 'Producto Inactivo', false);

update public.productos set activo = false
where id = 'c5000001-0000-4000-8000-000000000006';

insert into public.producto_costos (empresa_id, producto_id, costo_centavos) values
  ('c0000001-0000-4000-8000-000000000001', 'c5000001-0000-4000-8000-000000000001', 1250),
  ('c0000001-0000-4000-8000-000000000001', 'c5000001-0000-4000-8000-000000000002', 2500),
  ('c0000001-0000-4000-8000-000000000001', 'c5000001-0000-4000-8000-000000000005', 800);

-- Empresa B
reset role;
select set_config('request.jwt.claims', '{"sub":"1b000000-0000-4000-8000-000000000001","role":"authenticated"}', true);
set local role authenticated;
select public.crear_empresa(
  'd0000001-0000-4000-8000-000000000001',
  'Empresa B C1',
  'd1000001-0000-4000-8000-000000000001',
  'd1000001-0000-4000-8000-000000000002',
  'd3000001-0000-4000-8000-000000000001',
  'Beto Admin'
);

insert into public.productos (id, empresa_id, nombre) values
  ('d5000001-0000-4000-8000-000000000001', 'd0000001-0000-4000-8000-000000000001', 'Producto B');
insert into public.producto_costos (empresa_id, producto_id, costo_centavos) values
  ('d0000001-0000-4000-8000-000000000001', 'd5000001-0000-4000-8000-000000000001', 900);

do $$
declare
  v_compra_b uuid;
begin
  select id into v_compra_b from public.motivos
  where empresa_id = 'd0000001-0000-4000-8000-000000000001'
    and tipo = 'entrada' and codigo = 'compra';

  perform public.registrar_entrada(
    'd0000001-0000-4000-8000-000000000001',
    'd9000001-0000-4000-8000-000000000001',
    'idem-b-1',
    v_compra_b,
    'd1000001-0000-4000-8000-000000000001',
    jsonb_build_array(jsonb_build_object(
      'id', 'd9100001-0000-4000-8000-000000000001',
      'producto_id', 'd5000001-0000-4000-8000-000000000001',
      'cantidad', 15
    ))
  );
end $$;

-- ============================================================
-- C1: motivos base, sistema, propios y desactivación
-- ============================================================
reset role;
select set_config('request.jwt.claims', '{"sub":"1a000000-0000-4000-8000-000000000001","role":"authenticated"}', true);
set local role authenticated;
do $$
declare
  v_emp uuid := 'c0000001-0000-4000-8000-000000000001';
  v_total integer;
  v_base integer;
  v_sistema integer;
  v_otros integer;
  v_id uuid;
begin
  select count(*),
         count(*) filter (where origen = 'base'),
         count(*) filter (where origen = 'sistema'),
         count(*) filter (where es_otro)
    into v_total, v_base, v_sistema, v_otros
  from public.motivos
  where empresa_id = v_emp;

  if v_total <> 24 or v_base <> 20 or v_sistema <> 4 or v_otros <> 5 then
    raise exception 'FALLO C1: motivos sembrados incorrectos (%, %, %, %)', v_total, v_base, v_sistema, v_otros;
  end if;

  -- Motivo propio válido
  insert into public.motivos (id, empresa_id, tipo, nombre_es)
  values ('c4000001-0000-4000-8000-000000000001', v_emp, 'entrada', '  Muestra gratis  ');

  if not exists (
    select 1 from public.motivos
    where id = 'c4000001-0000-4000-8000-000000000001'
      and origen = 'propio' and codigo is null and nombre_es = 'Muestra gratis'
      and nombre_en is null and not es_otro and activo
  ) then
    raise exception 'FALLO C1: motivo propio mal normalizado';
  end if;

  -- Nombre de motivo único por empresa y tipo (normaliza mayúsculas, tildes y espacios extremos)
  begin
    insert into public.motivos (id, empresa_id, tipo, nombre_es)
    values ('c4000001-0000-4000-8000-000000000011', v_emp, 'entrada', '  Muestra gratis  ');
    raise exception 'FALLO C1: permitió motivo propio duplicado con espacios distintos';
  exception when unique_violation then
    null;
  end;

  begin
    insert into public.motivos (id, empresa_id, tipo, nombre_es)
    values ('c4000001-0000-4000-8000-000000000012', v_emp, 'entrada', 'MUESTRA GRATIS');
    raise exception 'FALLO C1: permitió motivo propio duplicado con mayúsculas distintas';
  exception when unique_violation then
    null;
  end;

  -- Un motivo propio no puede repetir el nombre de un motivo base
  begin
    insert into public.motivos (id, empresa_id, tipo, nombre_es)
    values ('c4000001-0000-4000-8000-000000000013', v_emp, 'entrada', 'Compra');
    raise exception 'FALLO C1: permitió motivo propio con nombre de motivo base';
  exception when unique_violation then
    null;
  end;

  -- El mismo nombre sí se permite en tipos distintos
  insert into public.motivos (id, empresa_id, tipo, nombre_es)
  values ('c4000001-0000-4000-8000-000000000014', v_emp, 'salida', 'Muestra gratis');

  -- Desactivar motivo propio y un motivo base (no Otro)
  update public.motivos set activo = false
  where id = 'c4000001-0000-4000-8000-000000000001';

  if not exists (
    select 1 from public.motivos
    where id = 'c4000001-0000-4000-8000-000000000001'
      and not activo
      and desactivado_por = '1a000000-0000-4000-8000-000000000001'
      and desactivado_en is not null
  ) then
    raise exception 'FALLO C1: auditoría de desactivación de motivo';
  end if;

  -- Tampoco se repite el nombre de un motivo desactivado
  begin
    insert into public.motivos (id, empresa_id, tipo, nombre_es)
    values ('c4000001-0000-4000-8000-000000000015', v_emp, 'entrada', 'Muestra gratis');
    raise exception 'FALLO C1: permitió motivo con nombre de motivo desactivado';
  exception when unique_violation then
    null;
  end;

  -- El administrador reactiva el motivo y queda la auditoría
  update public.motivos set activo = true
  where id = 'c4000001-0000-4000-8000-000000000001';

  if not exists (
    select 1 from public.motivos
    where id = 'c4000001-0000-4000-8000-000000000001'
      and activo
      and reactivado_por = '1a000000-0000-4000-8000-000000000001'
      and reactivado_en is not null
      and desactivado_en is null
      and desactivado_por is null
  ) then
    raise exception 'FALLO C1: auditoría de reactivación de motivo';
  end if;

  -- No se desactiva Otro ni sistema
  select id into v_id from public.motivos
  where empresa_id = v_emp and tipo = 'entrada' and es_otro;
  begin
    update public.motivos set activo = false where id = v_id;
    raise exception 'FALLO C1: permitió desactivar Otro';
  exception when check_violation then
    null;
  end;

  select id into v_id from public.motivos
  where empresa_id = v_emp and tipo = 'salida' and codigo = 'venta';
  begin
    update public.motivos set activo = false where id = v_id;
    raise exception 'FALLO C1: permitió desactivar motivo de sistema';
  exception when check_violation then
    null;
  end;

  -- No se editan datos base ni se borra
  begin
    update public.motivos set nombre_es = 'Editado'
    where empresa_id = v_emp and tipo = 'entrada' and codigo = 'compra';
    raise exception 'FALLO C1: permitió editar nombre de motivo';
  exception when insufficient_privilege then
    null;
  end;

  begin
    delete from public.motivos
    where id = 'c4000001-0000-4000-8000-000000000001';
    raise exception 'FALLO C1: permitió borrar motivo';
  exception when insufficient_privilege then
    null;
  end;

  -- Otro motivo propio para probar duplicado por tildes y dejarlo desactivado
  insert into public.motivos (id, empresa_id, tipo, nombre_es)
  values ('c4000001-0000-4000-8000-000000000002', v_emp, 'entrada', 'Donación temporal');

  -- Dos motivos propios del mismo tipo que solo difieren en tildes colisionan
  begin
    insert into public.motivos (id, empresa_id, tipo, nombre_es)
    values ('c4000001-0000-4000-8000-000000000016', v_emp, 'entrada', 'Donacion temporal');
    raise exception 'FALLO C1: permitió motivo propio duplicado con tildes distintas';
  exception when unique_violation then
    null;
  end;

  update public.motivos set activo = false
  where id = 'c4000001-0000-4000-8000-000000000002';
end $$;

-- ============================================================
-- C2: entradas, rechazo de precio_compra_centavos, idempotencia y movimiento_costos
-- ============================================================
do $$
declare
  v_emp uuid := 'c0000001-0000-4000-8000-000000000001';
  v_alm uuid := 'c1000001-0000-4000-8000-000000000001';
  v_tda uuid := 'c1000001-0000-4000-8000-000000000002';
  v_compra uuid;
  v_stock_ini uuid;
  v_otro_ent uuid;
  v_venta uuid;
  v_hoy date := (clock_timestamp() at time zone 'America/La_Paz')::date;
  v_ret uuid;
begin
  select id into v_compra from public.motivos where empresa_id = v_emp and tipo = 'entrada' and codigo = 'compra';
  select id into v_stock_ini from public.motivos where empresa_id = v_emp and tipo = 'entrada' and codigo = 'stock_inicial';
  select id into v_otro_ent from public.motivos where empresa_id = v_emp and tipo = 'entrada' and es_otro;
  select id into v_venta from public.motivos where empresa_id = v_emp and tipo = 'salida' and codigo = 'venta';

  -- C1 rechaza precio_compra_centavos en parámetro y en línea
  begin
    perform public.registrar_entrada(
      v_emp, 'c9000001-0000-4000-8000-000000000099', 'idem-rej-1', v_compra, v_alm,
      jsonb_build_array(jsonb_build_object(
        'id', 'c9100001-0000-4000-8000-000000000099',
        'producto_id', 'c5000001-0000-4000-8000-000000000001',
        'cantidad', 5
      )),
      null,
      '{"c5000001-0000-4000-8000-000000000001": 1000}'::jsonb
    );
    raise exception 'FALLO C2: aceptó p_precio_compra_centavos en C1';
  exception when feature_not_supported then
    null;
  end;

  begin
    perform public.registrar_entrada(
      v_emp, 'c9000001-0000-4000-8000-000000000098', 'idem-rej-2', v_compra, v_alm,
      jsonb_build_array(jsonb_build_object(
        'id', 'c9100001-0000-4000-8000-000000000098',
        'producto_id', 'c5000001-0000-4000-8000-000000000001',
        'cantidad', 5,
        'precio_compra_centavos', 1000
      ))
    );
    raise exception 'FALLO C2: aceptó precio_compra_centavos en línea en C1';
  exception when feature_not_supported then
    null;
  end;

  -- Motivo de sistema o desactivado o Otro sin texto rechazados
  begin
    perform public.registrar_salida(
      v_emp, 'c9000001-0000-4000-8000-000000000097', 'idem-rej-3', v_venta, v_alm,
      jsonb_build_array(jsonb_build_object(
        'id', 'c9100001-0000-4000-8000-000000000097',
        'producto_id', 'c5000001-0000-4000-8000-000000000001',
        'cantidad', 1
      ))
    );
    raise exception 'FALLO C2: aceptó motivo de sistema Venta';
  exception when check_violation then
    null;
  end;

  begin
    perform public.registrar_entrada(
      v_emp, 'c9000001-0000-4000-8000-000000000096', 'idem-rej-4',
      'c4000001-0000-4000-8000-000000000002', v_alm,
      jsonb_build_array(jsonb_build_object(
        'id', 'c9100001-0000-4000-8000-000000000096',
        'producto_id', 'c5000001-0000-4000-8000-000000000001',
        'cantidad', 1
      ))
    );
    raise exception 'FALLO C2: aceptó motivo desactivado';
  exception when check_violation then
    null;
  end;

  begin
    perform public.registrar_entrada(
      v_emp, 'c9000001-0000-4000-8000-000000000095', 'idem-rej-5', v_otro_ent, v_alm,
      jsonb_build_array(jsonb_build_object(
        'id', 'c9100001-0000-4000-8000-000000000095',
        'producto_id', 'c5000001-0000-4000-8000-000000000001',
        'cantidad', 1
      )),
      '   '
    );
    raise exception 'FALLO C2: aceptó Otro sin texto libre';
  exception when check_violation then
    null;
  end;

  -- Entrada inicial válida (prod_simple, prod_sin_costo, prod_baja, prod_toggle)
  v_ret := public.registrar_entrada(
    v_emp, 'c9000001-0000-4000-8000-000000000001', 'idem-ent-1', v_stock_ini, v_alm,
    jsonb_build_array(
      jsonb_build_object('id', 'c9100001-0000-4000-8000-000000000001',
        'producto_id', 'c5000001-0000-4000-8000-000000000001', 'cantidad', 20),
      jsonb_build_object('id', 'c9100001-0000-4000-8000-000000000002',
        'producto_id', 'c5000001-0000-4000-8000-000000000003', 'cantidad', 10),
      jsonb_build_object('id', 'c9100001-0000-4000-8000-000000000003',
        'producto_id', 'c5000001-0000-4000-8000-000000000004', 'cantidad', 5),
      jsonb_build_object('id', 'c9100001-0000-4000-8000-000000000004',
        'producto_id', 'c5000001-0000-4000-8000-000000000005', 'cantidad', 12)
    )
  );
  if v_ret <> 'c9000001-0000-4000-8000-000000000001' then
    raise exception 'FALLO C2: entrada inicial devolvió %', v_ret;
  end if;

  -- Idempotencia exacta no duplica stock; clave repetida con otro payload falla
  v_ret := public.registrar_entrada(
    v_emp, 'c9000001-0000-4000-8000-000000000001', 'idem-ent-1', v_stock_ini, v_alm,
    jsonb_build_array(
      jsonb_build_object('id', 'c9100001-0000-4000-8000-000000000001',
        'producto_id', 'c5000001-0000-4000-8000-000000000001', 'cantidad', 20),
      jsonb_build_object('id', 'c9100001-0000-4000-8000-000000000002',
        'producto_id', 'c5000001-0000-4000-8000-000000000003', 'cantidad', 10),
      jsonb_build_object('id', 'c9100001-0000-4000-8000-000000000003',
        'producto_id', 'c5000001-0000-4000-8000-000000000004', 'cantidad', 5),
      jsonb_build_object('id', 'c9100001-0000-4000-8000-000000000004',
        'producto_id', 'c5000001-0000-4000-8000-000000000005', 'cantidad', 12)
    )
  );
  if (select cantidad from public.stock
      where empresa_id = v_emp and producto_id = 'c5000001-0000-4000-8000-000000000001' and ubicacion_id = v_alm) <> 20 then
    raise exception 'FALLO C2: reintento idempotente duplicó stock';
  end if;

  begin
    perform public.registrar_entrada(
      v_emp, 'c9000001-0000-4000-8000-000000000001', 'idem-ent-1', v_stock_ini, v_alm,
      jsonb_build_array(jsonb_build_object(
        'id', 'c9100001-0000-4000-8000-000000000001',
        'producto_id', 'c5000001-0000-4000-8000-000000000001', 'cantidad', 99
      ))
    );
    raise exception 'FALLO C2: aceptó clave de idempotencia con otro payload';
  exception when unique_violation then
    null;
  end;

  -- Costo copiado desde el inicio (incluye 0 si no existe fila en producto_costos)
  if (select costo_vigente_centavos from public.movimiento_costos
      where movimiento_id = 'c9000001-0000-4000-8000-000000000001'
        and producto_id = 'c5000001-0000-4000-8000-000000000001') <> 1250
     or (select costo_vigente_centavos from public.movimiento_costos
         where movimiento_id = 'c9000001-0000-4000-8000-000000000001'
           and producto_id = 'c5000001-0000-4000-8000-000000000003') <> 0 then
    raise exception 'FALLO C2: movimiento_costos no copió el costo vigente';
  end if;

  -- Cambiar el costo después no altera movimiento_costos ya guardado
  update public.producto_costos set costo_centavos = 1900
  where empresa_id = v_emp and producto_id = 'c5000001-0000-4000-8000-000000000001';

  if (select costo_vigente_centavos from public.movimiento_costos
      where movimiento_id = 'c9000001-0000-4000-8000-000000000001'
        and producto_id = 'c5000001-0000-4000-8000-000000000001') <> 1250 then
    raise exception 'FALLO C2: movimiento_costos cambió al editar producto_costos';
  end if;

  -- Entradas con lote: fecha obligatoria, no vencida, producto sin control rechaza fecha
  begin
    perform public.registrar_entrada(
      v_emp, 'c9000001-0000-4000-8000-000000000094', 'idem-lote-bad-1', v_compra, v_alm,
      jsonb_build_array(jsonb_build_object(
        'id', 'c9100001-0000-4000-8000-000000000094',
        'producto_id', 'c5000001-0000-4000-8000-000000000002', 'cantidad', 5
      ))
    );
    raise exception 'FALLO C2: aceptó entrada con vencimiento sin fecha';
  exception when check_violation then
    null;
  end;

  begin
    perform public.registrar_entrada(
      v_emp, 'c9000001-0000-4000-8000-000000000093', 'idem-lote-bad-2', v_compra, v_alm,
      jsonb_build_array(jsonb_build_object(
        'id', 'c9100001-0000-4000-8000-000000000093',
        'producto_id', 'c5000001-0000-4000-8000-000000000002', 'cantidad', 5,
        'fecha_vencimiento', (v_hoy - 1)::text
      ))
    );
    raise exception 'FALLO C2: aceptó entrada de lote vencido';
  exception when check_violation then
    null;
  end;

  begin
    perform public.registrar_entrada(
      v_emp, 'c9000001-0000-4000-8000-000000000092', 'idem-lote-bad-3', v_compra, v_alm,
      jsonb_build_array(jsonb_build_object(
        'id', 'c9100001-0000-4000-8000-000000000092',
        'producto_id', 'c5000001-0000-4000-8000-000000000001', 'cantidad', 5,
        'fecha_vencimiento', (v_hoy + 30)::text
      ))
    );
    raise exception 'FALLO C2: aceptó fecha en producto sin control de vencimiento';
  exception when check_violation then
    null;
  end;

  -- Entrada con el motivo reactivado que luego se desactiva; y entrada de lotes en almacén y tienda
  perform public.registrar_entrada(
    v_emp, 'c9000001-0000-4000-8000-000000000002', 'idem-ent-2',
    'c4000001-0000-4000-8000-000000000001', v_alm,
    jsonb_build_array(
      jsonb_build_object('id', 'c9100001-0000-4000-8000-000000000005',
        'producto_id', 'c5000001-0000-4000-8000-000000000002', 'cantidad', 10,
        'fecha_vencimiento', (v_hoy + 20)::text, 'codigo_lote', '  L-20  '),
      jsonb_build_object('id', 'c9100001-0000-4000-8000-000000000006',
        'producto_id', 'c5000001-0000-4000-8000-000000000002', 'cantidad', 8,
        'fecha_vencimiento', (v_hoy + 40)::text)
    )
  );
  update public.motivos set activo = false
  where id = 'c4000001-0000-4000-8000-000000000001';

  perform public.registrar_entrada(
    v_emp, 'c9000001-0000-4000-8000-000000000003', 'idem-ent-3', v_compra, v_tda,
    jsonb_build_array(
      jsonb_build_object('id', 'c9100001-0000-4000-8000-000000000007',
        'producto_id', 'c5000001-0000-4000-8000-000000000002', 'cantidad', 4,
        'fecha_vencimiento', (v_hoy + 15)::text, 'codigo_lote', 'T-15')
    )
  );

  if (select cantidad from public.stock_lotes
      where empresa_id = v_emp and producto_id = 'c5000001-0000-4000-8000-000000000002'
        and ubicacion_id = v_alm and fecha_vencimiento = v_hoy + 20 and codigo_lote = 'L-20') <> 10
     or (select cantidad from public.stock_lotes
         where empresa_id = v_emp and producto_id = 'c5000001-0000-4000-8000-000000000002'
           and ubicacion_id = v_alm and fecha_vencimiento = v_hoy + 40 and codigo_lote = '') <> 8 then
    raise exception 'FALLO C2: stock_lotes mal registrado';
  end if;
end $$;

-- ============================================================
-- Simular lote vencido (tiempo transcurrido desde una entrada previa)
-- ============================================================
reset role;
do $$
declare
  v_vencida date := (clock_timestamp() at time zone 'America/La_Paz')::date - 1;
begin
  perform privado.sumar_stock(
    'c0000001-0000-4000-8000-000000000001',
    'c5000001-0000-4000-8000-000000000002',
    'c1000001-0000-4000-8000-000000000002',
    true,
    v_vencida,
    'VENC-01',
    6
  );
end $$;

-- ============================================================
-- C3: salidas, ajustes, vencidos, transferencias atómicas y decisión 7
-- ============================================================
reset role;
select set_config('request.jwt.claims', '{"sub":"1a000000-0000-4000-8000-000000000001","role":"authenticated"}', true);
set local role authenticated;
do $$
declare
  v_emp uuid := 'c0000001-0000-4000-8000-000000000001';
  v_alm uuid := 'c1000001-0000-4000-8000-000000000001';
  v_tda uuid := 'c1000001-0000-4000-8000-000000000002';
  v_tda2 uuid := 'c1000001-0000-4000-8000-000000000003';
  v_hoy date := (clock_timestamp() at time zone 'America/La_Paz')::date;
  v_vencida date := (clock_timestamp() at time zone 'America/La_Paz')::date - 1;
  v_danado uuid;
  v_vencido uuid;
  v_dev_prov uuid;
  v_repo uuid;
  v_dev_alm uuid;
  v_corr uuid;
  v_err_anu uuid;
begin
  select id into v_danado from public.motivos where empresa_id = v_emp and tipo = 'salida' and codigo = 'danado';
  select id into v_vencido from public.motivos where empresa_id = v_emp and tipo = 'salida' and codigo = 'vencido';
  select id into v_dev_prov from public.motivos where empresa_id = v_emp and tipo = 'salida' and codigo = 'devolucion_proveedor';
  select id into v_repo from public.motivos where empresa_id = v_emp and tipo = 'transferencia' and codigo = 'reposicion_tienda';
  select id into v_dev_alm from public.motivos where empresa_id = v_emp and tipo = 'transferencia' and codigo = 'devolucion_almacen';
  select id into v_corr from public.motivos where empresa_id = v_emp and tipo = 'ajuste' and codigo = 'correccion_error';
  select id into v_err_anu from public.motivos where empresa_id = v_emp and tipo = 'anulacion' and codigo = 'error_registro';

  -- Stock insuficiente nunca queda negativo
  begin
    perform public.registrar_salida(
      v_emp, 'c9000001-0000-4000-8000-000000000091', 'idem-sal-bad-1', v_danado, v_alm,
      jsonb_build_array(jsonb_build_object(
        'id', 'c9100001-0000-4000-8000-000000000091',
        'producto_id', 'c5000001-0000-4000-8000-000000000001', 'cantidad', 999
      ))
    );
    raise exception 'FALLO C3: permitió salida con stock insuficiente';
  exception when check_violation then
    null;
  end;

  -- Lote vencido solo sale con Vencido o Devolución a proveedor
  begin
    perform public.registrar_salida(
      v_emp, 'c9000001-0000-4000-8000-000000000090', 'idem-sal-bad-2', v_danado, v_tda,
      jsonb_build_array(jsonb_build_object(
        'id', 'c9100001-0000-4000-8000-000000000090',
        'producto_id', 'c5000001-0000-4000-8000-000000000002', 'cantidad', 2,
        'fecha_vencimiento', v_vencida::text, 'codigo_lote', 'VENC-01'
      ))
    );
    raise exception 'FALLO C3: permitió salida de vencido con motivo Dañado';
  exception when check_violation then
    null;
  end;

  perform public.registrar_salida(
    v_emp, 'c9000001-0000-4000-8000-000000000004', 'idem-sal-1', v_vencido, v_tda,
    jsonb_build_array(jsonb_build_object(
      'id', 'c9100001-0000-4000-8000-000000000008',
      'producto_id', 'c5000001-0000-4000-8000-000000000002', 'cantidad', 2,
      'fecha_vencimiento', v_vencida::text, 'codigo_lote', 'VENC-01'
    ))
  );

  -- Transferencia de lote vencido solo con Devolución a almacén
  begin
    perform public.registrar_transferencia(
      v_emp, 'c9000001-0000-4000-8000-000000000089', 'idem-tr-bad-1', v_repo, v_tda, v_alm,
      jsonb_build_array(jsonb_build_object(
        'id', 'c9100001-0000-4000-8000-000000000089',
        'producto_id', 'c5000001-0000-4000-8000-000000000002', 'cantidad', 2,
        'fecha_vencimiento', v_vencida::text, 'codigo_lote', 'VENC-01'
      ))
    );
    raise exception 'FALLO C3: permitió transferir vencido sin Devolución a almacén';
  exception when check_violation then
    null;
  end;

  -- Transferencia de vencidos válida y DECISIÓN 7: se permite anular transferencia de vencidos
  perform public.registrar_transferencia(
    v_emp, 'c9000001-0000-4000-8000-000000000005', 'idem-tr-venc', v_dev_alm, v_tda, v_alm,
    jsonb_build_array(jsonb_build_object(
      'id', 'c9100001-0000-4000-8000-000000000009',
      'producto_id', 'c5000001-0000-4000-8000-000000000002', 'cantidad', 4,
      'fecha_vencimiento', v_vencida::text, 'codigo_lote', 'VENC-01'
    ))
  );

  if (select cantidad from public.stock_lotes
      where empresa_id = v_emp and producto_id = 'c5000001-0000-4000-8000-000000000002'
        and ubicacion_id = v_alm and fecha_vencimiento = v_vencida and codigo_lote = 'VENC-01') <> 4
     or (select cantidad from public.stock_lotes
         where empresa_id = v_emp and producto_id = 'c5000001-0000-4000-8000-000000000002'
           and ubicacion_id = v_tda and fecha_vencimiento = v_vencida and codigo_lote = 'VENC-01') <> 0 then
    raise exception 'FALLO C3: transferencia de vencidos no movió stock';
  end if;

  -- DECISIÓN 7: anular la transferencia de vencidos funciona y restaura origen/destino
  perform public.anular_movimiento(
    v_emp, 'c9000001-0000-4000-8000-000000000006', 'idem-anu-tr-venc',
    'c9000001-0000-4000-8000-000000000005', v_err_anu
  );

  if (select cantidad from public.stock_lotes
      where empresa_id = v_emp and producto_id = 'c5000001-0000-4000-8000-000000000002'
        and ubicacion_id = v_alm and fecha_vencimiento = v_vencida and codigo_lote = 'VENC-01') <> 0
     or (select cantidad from public.stock_lotes
         where empresa_id = v_emp and producto_id = 'c5000001-0000-4000-8000-000000000002'
           and ubicacion_id = v_tda and fecha_vencimiento = v_vencida and codigo_lote = 'VENC-01') <> 4 then
    raise exception 'FALLO C3 (Decisión 7): anular transferencia de vencidos no revirtió lote';
  end if;

  -- Transferencia atómica falla todo si la segunda línea excede stock
  begin
    perform public.registrar_transferencia(
      v_emp, 'c9000001-0000-4000-8000-000000000088', 'idem-tr-atom', v_repo, v_alm, v_tda,
      jsonb_build_array(
        jsonb_build_object('id', 'c9100001-0000-4000-8000-000000000088',
          'producto_id', 'c5000001-0000-4000-8000-000000000001', 'cantidad', 3),
        jsonb_build_object('id', 'c9100001-0000-4000-8000-000000000087',
          'producto_id', 'c5000001-0000-4000-8000-000000000003', 'cantidad', 999)
      )
    );
    raise exception 'FALLO C3: transferencia parcial no hizo rollback';
  exception when check_violation then
    null;
  end;
  if (select cantidad from public.stock
      where empresa_id = v_emp and producto_id = 'c5000001-0000-4000-8000-000000000001' and ubicacion_id = v_alm) <> 20 then
    raise exception 'FALLO C3: transferencia fallida alteró línea 1';
  end if;

  -- Transferencia multi-línea válida hacia Tienda 2 (producto simple + lote vigente)
  perform public.registrar_transferencia(
    v_emp, 'c9000001-0000-4000-8000-000000000007', 'idem-tr-ok', v_repo, v_alm, v_tda2,
    jsonb_build_array(
      jsonb_build_object('id', 'c9100001-0000-4000-8000-000000000010',
        'producto_id', 'c5000001-0000-4000-8000-000000000001', 'cantidad', 4),
      jsonb_build_object('id', 'c9100001-0000-4000-8000-000000000011',
        'producto_id', 'c5000001-0000-4000-8000-000000000002', 'cantidad', 3,
        'fecha_vencimiento', (v_hoy + 20)::text, 'codigo_lote', 'L-20')
    )
  );
  if (select cantidad from public.stock
      where empresa_id = v_emp and producto_id = 'c5000001-0000-4000-8000-000000000001' and ubicacion_id = v_tda2) <> 4
     or (select cantidad from public.stock_lotes
         where empresa_id = v_emp and producto_id = 'c5000001-0000-4000-8000-000000000002'
           and ubicacion_id = v_tda2 and fecha_vencimiento = v_hoy + 20 and codigo_lote = 'L-20') <> 3 then
    raise exception 'FALLO C3: transferencia multi-línea no sumó destino';
  end if;

  -- Ajuste positivo con fecha vencida rechazado; ajuste positivo simple permitido
  begin
    perform public.registrar_ajuste(
      v_emp, 'c9000001-0000-4000-8000-000000000086', 'idem-aj-bad', v_corr, v_alm,
      jsonb_build_array(jsonb_build_object(
        'id', 'c9100001-0000-4000-8000-000000000086',
        'producto_id', 'c5000001-0000-4000-8000-000000000002', 'cantidad', 2,
        'fecha_vencimiento', v_vencida::text, 'codigo_lote', 'VENC-01'
      ))
    );
    raise exception 'FALLO C3: ajuste positivo aceptó fecha vencida';
  exception when check_violation then
    null;
  end;

  perform public.registrar_ajuste(
    v_emp, 'c9000001-0000-4000-8000-000000000008', 'idem-aj-ok', v_corr, v_alm,
    jsonb_build_array(jsonb_build_object(
      'id', 'c9100001-0000-4000-8000-000000000012',
      'producto_id', 'c5000001-0000-4000-8000-000000000001', 'cantidad', 2
    ))
  );

  -- Apagar controla vencimiento con lote vencido con stock debe fallar; luego retirar con Devolución a proveedor
  begin
    perform public.apagar_control_vencimiento(
      v_emp, 'c5000001-0000-4000-8000-000000000002',
      'c9000001-0000-4000-8000-000000000085', 'idem-apagar-venc'
    );
    raise exception 'FALLO C3: apagó controla vencimiento con lotes vencidos con stock';
  exception when check_violation then
    null;
  end;

  perform public.registrar_salida(
    v_emp, 'c9000001-0000-4000-8000-000000000009', 'idem-sal-2', v_dev_prov, v_tda,
    jsonb_build_array(jsonb_build_object(
      'id', 'c9100001-0000-4000-8000-000000000013',
      'producto_id', 'c5000001-0000-4000-8000-000000000002', 'cantidad', 4,
      'fecha_vencimiento', v_vencida::text, 'codigo_lote', 'VENC-01'
    ))
  );
end $$;

-- ============================================================
-- C4: anulaciones, reglas de motivo, y decisiones 5 y 6
-- ============================================================
do $$
declare
  v_emp uuid := 'c0000001-0000-4000-8000-000000000001';
  v_alm uuid := 'c1000001-0000-4000-8000-000000000001';
  v_tda2 uuid := 'c1000001-0000-4000-8000-000000000003';
  v_hoy date := (clock_timestamp() at time zone 'America/La_Paz')::date;
  v_err_anu uuid;
  v_compra uuid;
  v_anu_asig uuid;
  v_anu_cons uuid;
  v_mov_antes uuid := 'c9000001-0000-4000-8000-000000000001';
  v_mov_lote_v3 uuid := 'c9000001-0000-4000-8000-000000000014';
begin
  select id into v_err_anu from public.motivos where empresa_id = v_emp and tipo = 'anulacion' and codigo = 'error_registro';
  select id into v_compra from public.motivos where empresa_id = v_emp and tipo = 'entrada' and codigo = 'compra';

  -- Anular primero la transferencia: devuelve al almacén el lote que la entrada ingresó
  perform public.anular_movimiento(
    v_emp, 'c9000001-0000-4000-8000-000000000011', 'idem-anu-tr-ok',
    'c9000001-0000-4000-8000-000000000007', v_err_anu
  );

  -- Anular entrada cuyo motivo propio ya fue desactivado (debe permitirse)
  perform public.anular_movimiento(
    v_emp, 'c9000001-0000-4000-8000-000000000010', 'idem-anu-ent2',
    'c9000001-0000-4000-8000-000000000002', v_err_anu
  );

  -- No se anula dos veces ni se anula una anulación
  begin
    perform public.anular_movimiento(
      v_emp, 'c9000001-0000-4000-8000-000000000084', 'idem-anu-dup',
      'c9000001-0000-4000-8000-000000000002', v_err_anu
    );
    raise exception 'FALLO C4: permitió doble anulación';
  exception when unique_violation then
    null;
  end;

  begin
    perform public.anular_movimiento(
      v_emp, 'c9000001-0000-4000-8000-000000000083', 'idem-anu-anu',
      'c9000001-0000-4000-8000-000000000010', v_err_anu
    );
    raise exception 'FALLO C4: permitió anular una anulación';
  exception when check_violation then
    null;
  end;

  -- Dejar Tienda 2 vacía, desactivarla, verificar que no se puede anular un movimiento suyo mientras esté inactiva, reactivar y anular
  -- Verificar costo copiado también en la anulación
  if (select costo_vigente_centavos from public.movimiento_costos
      where movimiento_id = 'c9000001-0000-4000-8000-000000000011'
        and producto_id = 'c5000001-0000-4000-8000-000000000001') <> 1900 then
    raise exception 'FALLO C4: movimiento_costos de anulación incorrecto';
  end if;

  -- Invariante: no se puede desactivar ubicación con stock; tampoco anular si ubicación está desactivada
  begin
    update public.ubicaciones set activa = false where id = v_alm;
    raise exception 'FALLO C4: desactivó ubicación con stock';
  exception when check_violation then
    null;
  end;

  perform public.registrar_entrada(
    v_emp, 'c9000001-0000-4000-8000-000000000020', 'idem-ent-t2', v_compra, v_tda2,
    jsonb_build_array(jsonb_build_object(
      'id', 'c9100001-0000-4000-8000-000000000021',
      'producto_id', 'c5000001-0000-4000-8000-000000000001', 'cantidad', 1
    ))
  );
  perform public.registrar_salida(
    v_emp, 'c9000001-0000-4000-8000-000000000021', 'idem-sal-t2',
    (select id from public.motivos where empresa_id = v_emp and tipo = 'salida' and codigo = 'danado'),
    v_tda2,
    jsonb_build_array(jsonb_build_object(
      'id', 'c9100001-0000-4000-8000-000000000022',
      'producto_id', 'c5000001-0000-4000-8000-000000000001', 'cantidad', 1
    ))
  );

  update public.ubicaciones set activa = false where id = v_tda2;
  begin
    perform public.anular_movimiento(
      v_emp, 'c9000001-0000-4000-8000-000000000082', 'idem-anu-inact-loc',
      'c9000001-0000-4000-8000-000000000021', v_err_anu
    );
    raise exception 'FALLO C4: permitió anular movimiento de ubicación desactivada';
  exception when check_violation then
    null;
  end;
  update public.ubicaciones set activa = true where id = v_tda2;
  perform public.anular_movimiento(
    v_emp, 'c9000001-0000-4000-8000-000000000022', 'idem-anu-react-loc',
    'c9000001-0000-4000-8000-000000000021', v_err_anu
  );
  perform public.anular_movimiento(
    v_emp, 'c9000001-0000-4000-8000-000000000023', 'idem-anu-react-loc-2',
    'c9000001-0000-4000-8000-000000000020', v_err_anu
  );

  -- Activar controla vencimiento en prod_toggle (stock = 12 en almacén -> versión pasa 0 -> 1)
  v_anu_asig := public.activar_control_vencimiento(
    v_emp, 'c5000001-0000-4000-8000-000000000005',
    'c9000001-0000-4000-8000-000000000012', 'idem-act-toggle-1',
    jsonb_build_array(
      jsonb_build_object('id', 'c9100001-0000-4000-8000-000000000014',
        'ubicacion_id', v_alm, 'cantidad', 7, 'fecha_vencimiento', (v_hoy + 10)::text, 'codigo_lote', 'A1'),
      jsonb_build_object('id', 'c9100001-0000-4000-8000-000000000015',
        'ubicacion_id', v_alm, 'cantidad', 5, 'fecha_vencimiento', (v_hoy + 30)::text)
    )
  );

  -- DECISIÓN 6: Asignación de vencimiento no se anula
  begin
    perform public.anular_movimiento(
      v_emp, 'c9000001-0000-4000-8000-000000000080', 'idem-anu-asig',
      v_anu_asig, v_err_anu
    );
    raise exception 'FALLO C4 (Decisión 6): permitió anular Asignación de vencimiento';
  exception when check_violation then
    null;
  end;

  -- DECISIÓN 5 (caso 1): no se anula v_mov_antes porque prod_toggle cambió controla_vencimiento (0 -> 1)
  begin
    perform public.anular_movimiento(
      v_emp, 'c9000001-0000-4000-8000-000000000079', 'idem-anu-dec5-a',
      v_mov_antes, v_err_anu
    );
    raise exception 'FALLO C4 (Decisión 5a): permitió anular movimiento previo a activar vencimiento';
  exception when check_violation then
    null;
  end;

  -- Apagar controla vencimiento (consolidación -> versión pasa 1 -> 2, controla vuelve a false)
  v_anu_cons := public.apagar_control_vencimiento(
    v_emp, 'c5000001-0000-4000-8000-000000000005',
    'c9000001-0000-4000-8000-000000000013', 'idem-apa-toggle-1'
  );

  -- DECISIÓN 6: Consolidación de vencimiento no se anula
  begin
    perform public.anular_movimiento(
      v_emp, 'c9000001-0000-4000-8000-000000000078', 'idem-anu-cons',
      v_anu_cons, v_err_anu
    );
    raise exception 'FALLO C4 (Decisión 6): permitió anular Consolidación de vencimiento';
  exception when check_violation then
    null;
  end;

  -- DECISIÓN 5 (caso 2): aunque controla_vencimiento volvió a false, v_mov_antes (version 0 vs 2) sigue sin poderse anular
  begin
    perform public.anular_movimiento(
      v_emp, 'c9000001-0000-4000-8000-000000000077', 'idem-anu-dec5-b',
      v_mov_antes, v_err_anu
    );
    raise exception 'FALLO C4 (Decisión 5b): permitió anular tras encender y volver a apagar vencimiento';
  exception when check_violation then
    null;
  end;

  -- DECISIÓN 5 (caso 3): volver a encender (version 3), registrar entrada con lote, apagar (4) y volver a encender (5)
  perform public.activar_control_vencimiento(
    v_emp, 'c5000001-0000-4000-8000-000000000005',
    'c9000001-0000-4000-8000-000000000015', 'idem-act-toggle-2',
    jsonb_build_array(
      jsonb_build_object('id', 'c9100001-0000-4000-8000-000000000016',
        'ubicacion_id', v_alm, 'cantidad', 12, 'fecha_vencimiento', (v_hoy + 25)::text, 'codigo_lote', 'B1')
    )
  );
  perform public.registrar_entrada(
    v_emp, v_mov_lote_v3, 'idem-ent-v3', v_compra, v_alm,
    jsonb_build_array(
      jsonb_build_object('id', 'c9100001-0000-4000-8000-000000000017',
        'producto_id', 'c5000001-0000-4000-8000-000000000005', 'cantidad', 3,
        'fecha_vencimiento', (v_hoy + 50)::text, 'codigo_lote', 'B2')
    )
  );
  perform public.apagar_control_vencimiento(
    v_emp, 'c5000001-0000-4000-8000-000000000005',
    'c9000001-0000-4000-8000-000000000016', 'idem-apa-toggle-2'
  );
  perform public.activar_control_vencimiento(
    v_emp, 'c5000001-0000-4000-8000-000000000005',
    'c9000001-0000-4000-8000-000000000017', 'idem-act-toggle-3',
    jsonb_build_array(
      jsonb_build_object('id', 'c9100001-0000-4000-8000-000000000018',
        'ubicacion_id', v_alm, 'cantidad', 15, 'fecha_vencimiento', (v_hoy + 25)::text, 'codigo_lote', 'B1')
    )
  );
  begin
    perform public.anular_movimiento(
      v_emp, 'c9000001-0000-4000-8000-000000000076', 'idem-anu-dec5-c',
      v_mov_lote_v3, v_err_anu
    );
    raise exception 'FALLO C4 (Decisión 5c): permitió anular tras apagar y volver a encender vencimiento';
  exception when check_violation then
    null;
  end;
end $$;

-- ============================================================
-- C5: invariantes de desactivación de producto con stock y retiro previo
-- ============================================================
do $$
declare
  v_emp uuid := 'c0000001-0000-4000-8000-000000000001';
  v_alm uuid := 'c1000001-0000-4000-8000-000000000001';
  v_danado uuid;
begin
  select id into v_danado from public.motivos where empresa_id = v_emp and tipo = 'salida' and codigo = 'danado';

  begin
    update public.productos set activo = false
    where id = 'c5000001-0000-4000-8000-000000000004';
    raise exception 'FALLO C5: desactivó producto con stock';
  exception when check_violation then
    null;
  end;

  begin
    update public.productos set activo = false
    where id = 'c5000001-0000-4000-8000-000000000002';
    raise exception 'FALLO C5: desactivó producto con stock en lotes';
  exception when check_violation then
    null;
  end;

  perform public.registrar_salida(
    v_emp, 'c9000001-0000-4000-8000-000000000018', 'idem-sal-baja', v_danado, v_alm,
    jsonb_build_array(jsonb_build_object(
      'id', 'c9100001-0000-4000-8000-000000000019',
      'producto_id', 'c5000001-0000-4000-8000-000000000004', 'cantidad', 5
    ))
  );
  update public.productos set activo = false
  where id = 'c5000001-0000-4000-8000-000000000004';
end $$;

-- ============================================================
-- C6: permisos por rol, movimiento_costos, hash_payload ilegible, aislamiento y anon
-- ============================================================

-- Administrador A: ve movimiento_costos de A (0 de B), no puede leer hash_payload
do $$
declare
  v integer;
begin
  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'movimientos' and column_name = 'hash_payload'
  ) then
    raise exception 'FALLO C6: public.movimientos expone hash_payload';
  end if;

  begin
    perform 1 from privado.operaciones_idempotencia;
    raise exception 'FALLO C6: administrador pudo leer operaciones_idempotencia (hash_payload)';
  exception when insufficient_privilege then
    null;
  end;

  select count(*) into v from public.movimiento_costos;
  if v = 0 then
    raise exception 'FALLO C6: administrador no vio movimiento_costos propios';
  end if;
  if exists (
    select 1 from public.movimiento_costos
    where empresa_id = 'd0000001-0000-4000-8000-000000000001'
  ) then
    raise exception 'FALLO C6: administrador A vio movimiento_costos de B';
  end if;
end $$;

-- Almacenero SIN Ver costos: opera movimientos y activa vencimientos, pero no anula, no apaga, no ve movimiento_costos ni hash_payload
reset role;
select set_config('request.jwt.claims', '{"sub":"1d000000-0000-4000-8000-000000000001","role":"authenticated"}', true);
set local role authenticated;
do $$
declare
  v_emp uuid := 'c0000001-0000-4000-8000-000000000001';
  v_alm uuid := 'c1000001-0000-4000-8000-000000000001';
  v_compra uuid;
  v_err_anu uuid;
  v integer;
begin
  select id into v_compra from public.motivos where empresa_id = v_emp and tipo = 'entrada' and codigo = 'compra';
  select id into v_err_anu from public.motivos where empresa_id = v_emp and tipo = 'anulacion' and codigo = 'error_registro';

  select count(*) into v from public.movimiento_costos;
  if v <> 0 then
    raise exception 'FALLO C6: almacenero sin Ver costos vio % filas de movimiento_costos', v;
  end if;

  begin
    perform 1 from privado.operaciones_idempotencia;
    raise exception 'FALLO C6: almacenero sin costos leyó hash_payload';
  exception when insufficient_privilege then
    null;
  end;

  perform public.registrar_entrada(
    v_emp, 'c9000001-0000-4000-8000-000000000019', 'idem-alm-ent', v_compra, v_alm,
    jsonb_build_array(jsonb_build_object(
      'id', 'c9100001-0000-4000-8000-000000000020',
      'producto_id', 'c5000001-0000-4000-8000-000000000001', 'cantidad', 1
    ))
  );

  begin
    perform public.anular_movimiento(
      v_emp, 'c9000001-0000-4000-8000-000000000075', 'idem-alm-anu',
      'c9000001-0000-4000-8000-000000000019', v_err_anu
    );
    raise exception 'FALLO C6: almacenero pudo anular movimiento';
  exception when insufficient_privilege then
    null;
  end;

  begin
    perform public.apagar_control_vencimiento(
      v_emp, 'c5000001-0000-4000-8000-000000000005',
      'c9000001-0000-4000-8000-000000000074', 'idem-alm-apagar'
    );
    raise exception 'FALLO C6: almacenero pudo apagar controla vencimiento';
  exception when insufficient_privilege then
    null;
  end;

  -- Almacenero no puede reactivar motivos
  begin
    update public.motivos set activo = true
    where id = 'c4000001-0000-4000-8000-000000000001';
    get diagnostics v = row_count;
    exception when insufficient_privilege then
      v := 0;
  end;
  if v <> 0 then
    raise exception 'FALLO C6: almacenero reactivó motivo';
  end if;
  if exists (
    select 1 from public.motivos
    where id = 'c4000001-0000-4000-8000-000000000001'
      and (activo or reactivado_en is not null or reactivado_por is not null)
  ) then
    raise exception 'FALLO C6: almacenero alteró auditoría de motivo';
  end if;
end $$;

-- Almacenero CON Ver costos: sí lee movimiento_costos propios, pero no hash_payload
reset role;
select set_config('request.jwt.claims', '{"sub":"1e000000-0000-4000-8000-000000000001","role":"authenticated"}', true);
set local role authenticated;
do $$
declare
  v integer;
begin
  select count(*) into v from public.movimiento_costos;
  if v = 0 then
    raise exception 'FALLO C6: almacenero con Ver costos no vio movimiento_costos';
  end if;

  begin
    perform 1 from privado.operaciones_idempotencia;
    raise exception 'FALLO C6: almacenero con costos leyó hash_payload';
  exception when insufficient_privilege then
    null;
  end;
end $$;

-- Vendedor: solo ve stock de su ubicación (Tienda) y productos activos; 0 motivos/movimientos/costos; sin RPCs ni hash_payload
reset role;
select set_config('request.jwt.claims', '{"sub":"1c000000-0000-4000-8000-000000000001","role":"authenticated"}', true);
set local role authenticated;
do $$
declare
  v integer;
  v_emp uuid := 'c0000001-0000-4000-8000-000000000001';
  v_tda uuid := 'c1000001-0000-4000-8000-000000000002';
begin
  select count(*) into v from public.motivos;
  if v <> 0 then raise exception 'FALLO C6: vendedor vio motivos'; end if;
  select count(*) into v from public.movimientos;
  if v <> 0 then raise exception 'FALLO C6: vendedor vio movimientos'; end if;
  select count(*) into v from public.movimiento_lineas;
  if v <> 0 then raise exception 'FALLO C6: vendedor vio movimiento_lineas'; end if;
  select count(*) into v from public.movimiento_costos;
  if v <> 0 then raise exception 'FALLO C6: vendedor vio movimiento_costos'; end if;
  select count(*) into v from public.stock;
  if v <> 0 then raise exception 'FALLO C6: vendedor vio stock de almacén (%)', v; end if;
  if not exists (
    select 1 from public.stock_lotes
    where ubicacion_id = v_tda and producto_id = 'c5000001-0000-4000-8000-000000000002' and cantidad = 4
  ) then
    raise exception 'FALLO C6: vendedor no vio su stock de tienda';
  end if;
  if exists (
    select 1 from public.stock_lotes
    where ubicacion_id <> v_tda
  ) then
    raise exception 'FALLO C6: vendedor vio lotes de otra ubicación';
  end if;

  begin
    perform 1 from privado.operaciones_idempotencia;
    raise exception 'FALLO C6: vendedor leyó hash_payload';
  exception when insufficient_privilege then
    null;
  end;

  begin
    perform public.registrar_entrada(
      v_emp, 'c9000001-0000-4000-8000-000000000073', 'idem-vend-ent',
      '00000000-0000-0000-0000-000000000000', v_tda,
      jsonb_build_array(jsonb_build_object(
        'id', 'c9100001-0000-4000-8000-000000000073',
        'producto_id', 'c5000001-0000-4000-8000-000000000001', 'cantidad', 1
      ))
    );
    raise exception 'FALLO C6: vendedor ejecutó registrar_entrada';
  exception when insufficient_privilege then
    null;
  end;

  -- Vendedor no puede reactivar motivos
  begin
    update public.motivos set activo = true
    where id = 'c4000001-0000-4000-8000-000000000001';
    get diagnostics v = row_count;
    exception when insufficient_privilege then
      v := 0;
  end;
  if v <> 0 then
    raise exception 'FALLO C6: vendedor reactivó motivo';
  end if;
end $$;

-- Admin B: aislamiento multiempresa (0 filas de A y RPC sobre A denegado)
reset role;
select set_config('request.jwt.claims', '{"sub":"1b000000-0000-4000-8000-000000000001","role":"authenticated"}', true);
set local role authenticated;
do $$
declare
  v_emp_a uuid := 'c0000001-0000-4000-8000-000000000001';
begin
  if exists (select 1 from public.motivos where empresa_id = v_emp_a)
     or exists (select 1 from public.stock where empresa_id = v_emp_a)
     or exists (select 1 from public.stock_lotes where empresa_id = v_emp_a)
     or exists (select 1 from public.movimientos where empresa_id = v_emp_a)
     or exists (select 1 from public.movimiento_lineas where empresa_id = v_emp_a)
     or exists (select 1 from public.movimiento_costos where empresa_id = v_emp_a) then
    raise exception 'FALLO C6: admin B vio datos de Empresa A';
  end if;

  begin
    perform 1 from privado.operaciones_idempotencia;
    raise exception 'FALLO C6: admin B leyó hash_payload';
  exception when insufficient_privilege then
    null;
  end;

  begin
    perform public.registrar_entrada(
      v_emp_a, 'c9000001-0000-4000-8000-000000000072', 'idem-b-intruso',
      '00000000-0000-0000-0000-000000000000', 'c1000001-0000-4000-8000-000000000001',
      jsonb_build_array(jsonb_build_object(
        'id', 'c9100001-0000-4000-8000-000000000072',
        'producto_id', 'c5000001-0000-4000-8000-000000000001', 'cantidad', 1
      ))
    );
    raise exception 'FALLO C6: admin B registró entrada en Empresa A';
  exception when insufficient_privilege then
    null;
  end;
end $$;

-- Usuario sin empresa y anónimo: cero filas y sin hash_payload
reset role;
select set_config('request.jwt.claims', '{"sub":"1f000000-0000-4000-8000-000000000001","role":"authenticated"}', true);
set local role authenticated;
do $$
declare
  v integer;
begin
  select count(*) into v from public.motivos; if v <> 0 then raise exception 'FALLO C6: sin empresa vio motivos'; end if;
  select count(*) into v from public.stock; if v <> 0 then raise exception 'FALLO C6: sin empresa vio stock'; end if;
  select count(*) into v from public.stock_lotes; if v <> 0 then raise exception 'FALLO C6: sin empresa vio stock_lotes'; end if;
  select count(*) into v from public.movimientos; if v <> 0 then raise exception 'FALLO C6: sin empresa vio movimientos'; end if;
  select count(*) into v from public.movimiento_lineas; if v <> 0 then raise exception 'FALLO C6: sin empresa vio lineas'; end if;
  select count(*) into v from public.movimiento_costos; if v <> 0 then raise exception 'FALLO C6: sin empresa vio costos'; end if;

  begin
    perform 1 from privado.operaciones_idempotencia;
    raise exception 'FALLO C6: sin empresa leyó hash_payload';
  exception when insufficient_privilege then
    null;
  end;
end $$;

reset role;
select set_config('request.jwt.claims', '', true);
set local role anon;
do $$
begin
  begin
    perform 1 from public.movimientos;
    raise exception 'FALLO C6: anon leyó movimientos';
  exception when insufficient_privilege then
    null;
  end;
  begin
    perform 1 from public.movimiento_costos;
    raise exception 'FALLO C6: anon leyó movimiento_costos';
  exception when insufficient_privilege then
    null;
  end;
  begin
    perform 1 from privado.operaciones_idempotencia;
    raise exception 'FALLO C6: anon leyó hash_payload';
  exception when insufficient_privilege then
    null;
  end;
end $$;

rollback;
