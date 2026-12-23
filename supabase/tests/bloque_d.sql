begin;

-- ============================================================
-- Bloque D1: tablas, restricciones, RLS y triggers de conteo.
-- Datos inventados; todo se revierte con rollback al final.
-- Sin TRUNCATE ni DROP.
-- ============================================================

insert into auth.users (id, email, email_confirmed_at, aud, role) values
  ('da000001-0000-4000-8000-000000000001', 'admin.a.d1@example.test', now(), 'authenticated', 'authenticated'),
  ('db000001-0000-4000-8000-000000000001', 'admin.b.d1@example.test', now(), 'authenticated', 'authenticated'),
  ('dc000001-0000-4000-8000-000000000001', 'vendedor.a.d1@example.test', now(), 'authenticated', 'authenticated'),
  ('dd000001-0000-4000-8000-000000000001', 'almacenero.a.d1@example.test', now(), 'authenticated', 'authenticated');

-- Empresa A, miembros y productos
reset role;
select set_config(
  'request.jwt.claims',
  '{"sub":"da000001-0000-4000-8000-000000000001","role":"authenticated"}',
  true
);
set local role authenticated;

select public.crear_empresa(
  'd1000001-0000-4000-8000-000000000001',
  'Empresa A D1',
  'd1100001-0000-4000-8000-000000000001',
  'd1100001-0000-4000-8000-000000000002',
  'd1300001-0000-4000-8000-000000000001',
  'Ana Admin D1'
);

insert into public.miembros_empresa
  (id, empresa_id, correo, nombre, rol, ubicacion_principal_id)
values
  ('d1300001-0000-4000-8000-000000000002', 'd1000001-0000-4000-8000-000000000001',
   'vendedor.a.d1@example.test', 'Vero Vendedor D1', 'vendedor',
   'd1100001-0000-4000-8000-000000000002'),
  ('d1300001-0000-4000-8000-000000000003', 'd1000001-0000-4000-8000-000000000001',
   'almacenero.a.d1@example.test', 'Alma Almacenero D1', 'almacenero',
   'd1100001-0000-4000-8000-000000000001');

insert into public.productos (id, empresa_id, nombre, controla_vencimiento) values
  ('d1500001-0000-4000-8000-000000000001',
   'd1000001-0000-4000-8000-000000000001', 'Sin Vencimiento D1', false),
  ('d1500001-0000-4000-8000-000000000002',
   'd1000001-0000-4000-8000-000000000001', 'Con Vencimiento D1', true);

-- Empresa B y producto
reset role;
select set_config(
  'request.jwt.claims',
  '{"sub":"db000001-0000-4000-8000-000000000001","role":"authenticated"}',
  true
);
set local role authenticated;

select public.crear_empresa(
  'd2000001-0000-4000-8000-000000000001',
  'Empresa B D1',
  'd2100001-0000-4000-8000-000000000001',
  'd2100001-0000-4000-8000-000000000002',
  'd2300001-0000-4000-8000-000000000001',
  'Beto Admin D1'
);

insert into public.productos (id, empresa_id, nombre) values
  ('d2500001-0000-4000-8000-000000000001',
   'd2000001-0000-4000-8000-000000000001', 'Producto B D1');

-- Movimiento existente para probar la restricción de movimiento_id
reset role;
select set_config(
  'request.jwt.claims',
  '{"sub":"da000001-0000-4000-8000-000000000001","role":"authenticated"}',
  true
);

insert into public.movimientos
  (id, empresa_id, tipo, motivo_id, ubicacion_id, usuario_id, clave_idempotencia)
select
  'd3500001-0000-4000-8000-000000000001',
  'd1000001-0000-4000-8000-000000000001',
  'ajuste',
  m.id,
  'd1100001-0000-4000-8000-000000000001',
  'da000001-0000-4000-8000-000000000001',
  'd1-mov-prueba'
from public.motivos m
where m.empresa_id = 'd1000001-0000-4000-8000-000000000001'
  and m.tipo = 'ajuste'
  and m.codigo = 'correccion_error';

-- ============================================================
-- D1: sesión abierta única, confirmación y línea confirmada inmutable
-- ============================================================
do $$
declare
  v_emp uuid := 'd1000001-0000-4000-8000-000000000001';
  v_alm uuid := 'd1100001-0000-4000-8000-000000000001';
  v_tie uuid := 'd1100001-0000-4000-8000-000000000002';
  v_admin uuid := 'da000001-0000-4000-8000-000000000001';
  v_admin_b uuid := 'db000001-0000-4000-8000-000000000001';
  v_s1 uuid := 'd3100001-0000-4000-8000-000000000001';
  v_sdup uuid := 'd3100001-0000-4000-8000-000000000002';
  v_bads uuid := 'd3100001-0000-4000-8000-000000000003';
  v_s4 uuid := 'd3100001-0000-4000-8000-000000000004';
  v_p1 uuid := 'd1500001-0000-4000-8000-000000000001';
  v_p2 uuid := 'd1500001-0000-4000-8000-000000000002';
  v_l1 uuid := 'd3300001-0000-4000-8000-000000000001';
  v_mov uuid := 'd3500001-0000-4000-8000-000000000001';
begin
  insert into public.sesiones_conteo (id, empresa_id, ubicacion_id, creado_por)
  values (v_s1, v_emp, v_alm, v_admin);

  -- Una sola sesión abierta por ubicación
  begin
    insert into public.sesiones_conteo (id, empresa_id, ubicacion_id, creado_por)
    values (v_sdup, v_emp, v_alm, v_admin);
    raise exception 'FALLO D1: permitió segunda sesión abierta en la ubicación';
  exception when unique_violation then
    null;
  end;

  -- La sesión nace abierta
  begin
    insert into public.sesiones_conteo
      (id, empresa_id, ubicacion_id, estado, creado_por, confirmada_por, confirmada_en)
    values (v_bads, v_emp, v_tie, 'confirmada', v_admin, v_admin, now());
    raise exception 'FALLO D1: aceptó una sesión que no nace abierta';
  exception when check_violation then
    null;
  end;

  -- movimiento_id solo se permite en línea confirmada
  begin
    insert into public.conteo_lineas
      (id, empresa_id, sesion_id, producto_id, controla_vencimiento,
       version_control_vencimiento, stock_momento, cantidad_contada, estado,
       movimiento_id, contado_por)
    values
      ('d3300001-0000-4000-8000-000000000099', v_emp, v_s1, v_p1, false,
       0, 10, 8, 'pendiente', v_mov, v_admin);
    raise exception 'FALLO D1: permitió movimiento_id en una línea pendiente';
  exception when check_violation then
    null;
  end;

  insert into public.conteo_lineas
    (id, empresa_id, sesion_id, producto_id, controla_vencimiento,
     version_control_vencimiento, stock_momento, cantidad_contada, contado_por)
  values
    (v_l1, v_emp, v_s1, v_p1, false, 0, 10, 8, v_admin);

  -- No se confirma con líneas pendientes
  begin
    update public.sesiones_conteo
    set estado = 'confirmada', confirmada_por = v_admin, confirmada_en = now()
    where id = v_s1;
    raise exception 'FALLO D1: confirmó sesión con una línea pendiente';
  exception when check_violation then
    null;
  end;

  -- Los datos base de la sesión son inmutables
  begin
    update public.sesiones_conteo set creado_por = v_admin_b where id = v_s1;
    raise exception 'FALLO D1: permitió cambiar creado_por de la sesión';
  exception when check_violation then
    null;
  end;

  update public.conteo_lineas
  set estado = 'confirmada', movimiento_id = v_mov, actualizado_en = now()
  where id = v_l1;

  -- Una línea confirmada no cambia aunque la sesión siga abierta
  begin
    update public.conteo_lineas set cantidad_contada = 7 where id = v_l1;
    raise exception 'FALLO D1: permitió modificar una línea confirmada';
  exception when check_violation then
    null;
  end;

  update public.sesiones_conteo
  set estado = 'confirmada', confirmada_por = v_admin, confirmada_en = now()
  where id = v_s1;

  -- Una sesión cerrada no admite UPDATE
  begin
    update public.sesiones_conteo set confirmada_en = now() where id = v_s1;
    raise exception 'FALLO D1: permitió actualizar una sesión confirmada';
  exception when check_violation then
    null;
  end;

  -- No se insertan líneas en una sesión confirmada
  begin
    insert into public.conteo_lineas
      (id, empresa_id, sesion_id, producto_id, fecha_vencimiento, codigo_lote,
       controla_vencimiento, version_control_vencimiento, stock_momento,
       cantidad_contada, contado_por)
    values
      ('d3300001-0000-4000-8000-000000000021', v_emp, v_s1, v_p2,
       '2027-04-01', 'CERRADA', true, 0, 1, 1, v_admin);
    raise exception 'FALLO D1: insertó una línea en una sesión confirmada';
  exception when check_violation then
    null;
  end;

  -- Al cerrarse la sesión, la ubicación admite una nueva abierta
  insert into public.sesiones_conteo (id, empresa_id, ubicacion_id, creado_por)
  values (v_s4, v_emp, v_alm, v_admin);

  -- Sin DELETE en sesiones
  begin
    delete from public.sesiones_conteo where id = v_s4;
    raise exception 'FALLO D1: permitió borrar una sesión de conteo';
  exception when check_violation then
    null;
  end;
end $$;

-- ============================================================
-- D1: regla de confirmación, cancelación y sesión abierta
-- ============================================================
do $$
declare
  v_emp uuid := 'd1000001-0000-4000-8000-000000000001';
  v_tie uuid := 'd1100001-0000-4000-8000-000000000002';
  v_admin uuid := 'da000001-0000-4000-8000-000000000001';
  v_p1 uuid := 'd1500001-0000-4000-8000-000000000001';
  v_p2 uuid := 'd1500001-0000-4000-8000-000000000002';
  v_s2 uuid := 'd3100001-0000-4000-8000-000000000005';
  v_s3 uuid := 'd3100001-0000-4000-8000-000000000006';
  v_l2 uuid := 'd3300001-0000-4000-8000-000000000002';
begin
  insert into public.sesiones_conteo (id, empresa_id, ubicacion_id, creado_por)
  values (v_s2, v_emp, v_tie, v_admin);

  -- Confirmar exige al menos una línea
  begin
    update public.sesiones_conteo
    set estado = 'confirmada', confirmada_por = v_admin, confirmada_en = now()
    where id = v_s2;
    raise exception 'FALLO D1: confirmó una sesión sin líneas';
  exception when check_violation then
    null;
  end;

  insert into public.conteo_lineas
    (id, empresa_id, sesion_id, producto_id, controla_vencimiento,
     version_control_vencimiento, stock_momento, cantidad_contada, contado_por)
  values
    (v_l2, v_emp, v_s2, v_p1, false, 0, 5, 4, v_admin);

  -- No se confirma con líneas pendientes
  begin
    update public.sesiones_conteo
    set estado = 'confirmada', confirmada_por = v_admin, confirmada_en = now()
    where id = v_s2;
    raise exception 'FALLO D1: confirmó una sesión con línea pendiente';
  exception when check_violation then
    null;
  end;

  update public.conteo_lineas set estado = 'conflicto' where id = v_l2;

  -- Tampoco con líneas en conflicto
  begin
    update public.sesiones_conteo
    set estado = 'confirmada', confirmada_por = v_admin, confirmada_en = now()
    where id = v_s2;
    raise exception 'FALLO D1: confirmó una sesión con línea en conflicto';
  exception when check_violation then
    null;
  end;

  -- Los datos base de la línea son inmutables
  begin
    update public.conteo_lineas set producto_id = v_p2 where id = v_l2;
    raise exception 'FALLO D1: permitió cambiar producto_id de una línea';
  exception when check_violation then
    null;
  end;

  -- Cancelar una sesión abierta no está restringido
  update public.sesiones_conteo
  set estado = 'cancelada', cancelada_por = v_admin, cancelada_en = now()
  where id = v_s2;

  -- Una sesión cancelada no admite UPDATE
  begin
    update public.sesiones_conteo set cancelada_en = now() where id = v_s2;
    raise exception 'FALLO D1: permitió actualizar una sesión cancelada';
  exception when check_violation then
    null;
  end;

  -- Una sesión cancelada no admite cambios en sus líneas
  begin
    update public.conteo_lineas set cantidad_contada = 3 where id = v_l2;
    raise exception 'FALLO D1: actualizó una línea de sesión cancelada';
  exception when check_violation then
    null;
  end;

  -- Una sesión cancelada no admite líneas nuevas
  begin
    insert into public.conteo_lineas
      (id, empresa_id, sesion_id, producto_id, fecha_vencimiento, codigo_lote,
       controla_vencimiento, version_control_vencimiento, stock_momento,
       cantidad_contada, contado_por)
    values
      ('d3300001-0000-4000-8000-000000000022', v_emp, v_s2, v_p2,
       '2027-04-02', 'CANCELADA', true, 0, 1, 1, v_admin);
    raise exception 'FALLO D1: insertó una línea en una sesión cancelada';
  exception when check_violation then
    null;
  end;

  -- Tras cancelar, la ubicación admite una nueva sesión abierta
  insert into public.sesiones_conteo (id, empresa_id, ubicacion_id, creado_por)
  values (v_s3, v_emp, v_tie, v_admin);

  -- La auditoría debe ser coherente con el estado abierto
  begin
    update public.sesiones_conteo set confirmada_por = v_admin where id = v_s3;
    raise exception 'FALLO D1: aceptó auditoría de confirmación en sesión abierta';
  exception when check_violation then
    null;
  end;
end $$;

-- ============================================================
-- D1: unicidad de líneas, lote, cantidades, DELETE e idempotencia
-- ============================================================
do $$
declare
  v_emp uuid := 'd1000001-0000-4000-8000-000000000001';
  v_s3 uuid := 'd3100001-0000-4000-8000-000000000006';
  v_admin uuid := 'da000001-0000-4000-8000-000000000001';
  v_p1 uuid := 'd1500001-0000-4000-8000-000000000001';
  v_p2 uuid := 'd1500001-0000-4000-8000-000000000002';
  v_l3 uuid := 'd3300001-0000-4000-8000-000000000003';
begin
  insert into public.conteo_lineas
    (id, empresa_id, sesion_id, producto_id, controla_vencimiento,
     version_control_vencimiento, stock_momento, cantidad_contada, contado_por)
  values
    (v_l3, v_emp, v_s3, v_p1, false, 0, 9, 9, v_admin);

  -- Unicidad con lote nulo: no se repite producto sin lote en la sesión
  begin
    insert into public.conteo_lineas
      (id, empresa_id, sesion_id, producto_id, controla_vencimiento,
       version_control_vencimiento, stock_momento, cantidad_contada, contado_por)
    values
      ('d3300001-0000-4000-8000-000000000004', v_emp, v_s3, v_p1, false,
       0, 1, 1, v_admin);
    raise exception 'FALLO D1: permitió repetir producto sin lote en la sesión';
  exception when unique_violation then
    null;
  end;

  -- Línea por lote válida y su unicidad
  insert into public.conteo_lineas
    (id, empresa_id, sesion_id, producto_id, fecha_vencimiento, codigo_lote,
     controla_vencimiento, version_control_vencimiento, stock_momento,
     cantidad_contada, contado_por)
  values
    ('d3300001-0000-4000-8000-000000000005', v_emp, v_s3, v_p2,
     '2027-01-15', 'LOTE-A', true, 0, 4, 4, v_admin);

  begin
    insert into public.conteo_lineas
      (id, empresa_id, sesion_id, producto_id, fecha_vencimiento, codigo_lote,
       controla_vencimiento, version_control_vencimiento, stock_momento,
       cantidad_contada, contado_por)
    values
      ('d3300001-0000-4000-8000-000000000006', v_emp, v_s3, v_p2,
       '2027-01-15', 'LOTE-A', true, 0, 1, 1, v_admin);
    raise exception 'FALLO D1: permitió repetir producto y lote en la sesión';
  exception when unique_violation then
    null;
  end;

  -- Código de lote vacío y cantidades en cero son válidos
  insert into public.conteo_lineas
    (id, empresa_id, sesion_id, producto_id, fecha_vencimiento, codigo_lote,
     controla_vencimiento, version_control_vencimiento, stock_momento,
     cantidad_contada, contado_por)
  values
    ('d3300001-0000-4000-8000-000000000007', v_emp, v_s3, v_p2,
     '2027-05-01', '', true, 0, 1, 1, v_admin),
    ('d3300001-0000-4000-8000-000000000008', v_emp, v_s3, v_p2,
     '2027-06-01', 'CERO', true, 0, 0, 0, v_admin);

  -- Lote obligatorio cuando controla vencimiento
  begin
    insert into public.conteo_lineas
      (id, empresa_id, sesion_id, producto_id, fecha_vencimiento, codigo_lote,
       controla_vencimiento, version_control_vencimiento, stock_momento,
       cantidad_contada, contado_por)
    values
      ('d3300001-0000-4000-8000-000000000010', v_emp, v_s3, v_p2,
       null, 'X', true, 0, 1, 1, v_admin);
    raise exception 'FALLO D1: aceptó lote sin fecha de vencimiento';
  exception when check_violation then
    null;
  end;

  begin
    insert into public.conteo_lineas
      (id, empresa_id, sesion_id, producto_id, fecha_vencimiento, codigo_lote,
       controla_vencimiento, version_control_vencimiento, stock_momento,
       cantidad_contada, contado_por)
    values
      ('d3300001-0000-4000-8000-000000000011', v_emp, v_s3, v_p2,
       '2027-02-01', null, true, 0, 1, 1, v_admin);
    raise exception 'FALLO D1: aceptó lote con código nulo';
  exception when check_violation then
    null;
  end;

  begin
    insert into public.conteo_lineas
      (id, empresa_id, sesion_id, producto_id, fecha_vencimiento, codigo_lote,
       controla_vencimiento, version_control_vencimiento, stock_momento,
       cantidad_contada, contado_por)
    values
      ('d3300001-0000-4000-8000-000000000012', v_emp, v_s3, v_p2,
       '2027-02-02', ' LOTE ', true, 0, 1, 1, v_admin);
    raise exception 'FALLO D1: aceptó código de lote sin recortar';
  exception when check_violation then
    null;
  end;

  begin
    insert into public.conteo_lineas
      (id, empresa_id, sesion_id, producto_id, fecha_vencimiento, codigo_lote,
       controla_vencimiento, version_control_vencimiento, stock_momento,
       cantidad_contada, contado_por)
    values
      ('d3300001-0000-4000-8000-000000000013', v_emp, v_s3, v_p2,
       '2027-02-03', repeat('x', 81), true, 0, 1, 1, v_admin);
    raise exception 'FALLO D1: aceptó código de lote de más de 80 caracteres';
  exception when check_violation then
    null;
  end;

  -- Sin control de vencimiento, fecha y código deben ser nulos
  begin
    insert into public.conteo_lineas
      (id, empresa_id, sesion_id, producto_id, fecha_vencimiento, codigo_lote,
       controla_vencimiento, version_control_vencimiento, stock_momento,
       cantidad_contada, contado_por)
    values
      ('d3300001-0000-4000-8000-000000000014', v_emp, v_s3, v_p1,
       '2027-02-04', null, false, 0, 1, 1, v_admin);
    raise exception 'FALLO D1: aceptó fecha en producto sin control de vencimiento';
  exception when check_violation then
    null;
  end;

  begin
    insert into public.conteo_lineas
      (id, empresa_id, sesion_id, producto_id, fecha_vencimiento, codigo_lote,
       controla_vencimiento, version_control_vencimiento, stock_momento,
       cantidad_contada, contado_por)
    values
      ('d3300001-0000-4000-8000-000000000015', v_emp, v_s3, v_p1,
       null, 'X', false, 0, 1, 1, v_admin);
    raise exception 'FALLO D1: aceptó código de lote sin control de vencimiento';
  exception when check_violation then
    null;
  end;

  -- Versión y cantidades no negativas
  begin
    insert into public.conteo_lineas
      (id, empresa_id, sesion_id, producto_id, controla_vencimiento,
       version_control_vencimiento, stock_momento, cantidad_contada, contado_por)
    values
      ('d3300001-0000-4000-8000-000000000018', v_emp, v_s3, v_p2,
       false, -1, 1, 1, v_admin);
    raise exception 'FALLO D1: aceptó versión de vencimiento negativa';
  exception when check_violation then
    null;
  end;

  begin
    insert into public.conteo_lineas
      (id, empresa_id, sesion_id, producto_id, controla_vencimiento,
       version_control_vencimiento, stock_momento, cantidad_contada, contado_por)
    values
      ('d3300001-0000-4000-8000-000000000016', v_emp, v_s3, v_p2,
       false, 0, -1, 1, v_admin);
    raise exception 'FALLO D1: aceptó stock_momento negativo';
  exception when check_violation then
    null;
  end;

  begin
    insert into public.conteo_lineas
      (id, empresa_id, sesion_id, producto_id, fecha_vencimiento, codigo_lote,
       controla_vencimiento, version_control_vencimiento, stock_momento,
       cantidad_contada, contado_por)
    values
      ('d3300001-0000-4000-8000-000000000017', v_emp, v_s3, v_p2,
       '2027-03-01', 'NEG', true, 0, 0, -1, v_admin);
    raise exception 'FALLO D1: aceptó cantidad contada negativa';
  exception when check_violation then
    null;
  end;

  -- Sin DELETE en líneas
  begin
    delete from public.conteo_lineas where id = v_l3;
    raise exception 'FALLO D1: permitió borrar una línea de conteo';
  exception when check_violation then
    null;
  end;

  -- Idempotencia privada: solo agregar
  insert into privado.conteo_operaciones_idempotencia
    (empresa_id, clave_idempotencia, hash_payload, sesion_id, resultado)
  values
    (v_emp, 'd1-idem-prueba', 'hash-d1', v_s3, '{"ok":true}'::jsonb);

  begin
    insert into privado.conteo_operaciones_idempotencia
      (empresa_id, clave_idempotencia, hash_payload, sesion_id, resultado)
    values
      (v_emp, 'd1-idem-prueba', 'hash-d1', v_s3, '{"ok":true}'::jsonb);
    raise exception 'FALLO D1: permitió repetir la clave de idempotencia de conteo';
  exception when unique_violation then
    null;
  end;

  begin
    update privado.conteo_operaciones_idempotencia
    set resultado = '{}'::jsonb
    where empresa_id = v_emp and clave_idempotencia = 'd1-idem-prueba';
    raise exception 'FALLO D1: permitió actualizar la idempotencia de conteo';
  exception when check_violation then
    null;
  end;

  begin
    delete from privado.conteo_operaciones_idempotencia
    where empresa_id = v_emp and clave_idempotencia = 'd1-idem-prueba';
    raise exception 'FALLO D1: permitió borrar la idempotencia de conteo';
  exception when check_violation then
    null;
  end;
end $$;

-- ============================================================
-- D1: datos de empresa B para pruebas de aislamiento RLS
-- ============================================================
insert into public.sesiones_conteo (id, empresa_id, ubicacion_id, creado_por)
values
  ('d3200001-0000-4000-8000-000000000001',
   'd2000001-0000-4000-8000-000000000001',
   'd2100001-0000-4000-8000-000000000001',
   'db000001-0000-4000-8000-000000000001');

insert into public.conteo_lineas
  (id, empresa_id, sesion_id, producto_id, controla_vencimiento,
   version_control_vencimiento, stock_momento, cantidad_contada, contado_por)
values
  ('d3400001-0000-4000-8000-000000000001',
   'd2000001-0000-4000-8000-000000000001',
   'd3200001-0000-4000-8000-000000000001',
   'd2500001-0000-4000-8000-000000000001',
   false, 0, 0, 0, 'db000001-0000-4000-8000-000000000001');

-- ============================================================
-- D1: RLS de lectura y denegación de escrituras para authenticated
-- ============================================================
reset role;
select set_config(
  'request.jwt.claims',
  '{"sub":"da000001-0000-4000-8000-000000000001","role":"authenticated"}',
  true
);
set local role authenticated;
do $$
declare
  v_emp uuid := 'd1000001-0000-4000-8000-000000000001';
  v_emp_b uuid := 'd2000001-0000-4000-8000-000000000001';
  v_admin uuid := 'da000001-0000-4000-8000-000000000001';
  v_s3 uuid := 'd3100001-0000-4000-8000-000000000006';
  v_s4 uuid := 'd3100001-0000-4000-8000-000000000004';
  v_l3 uuid := 'd3300001-0000-4000-8000-000000000003';
begin
  if not exists (
    select 1 from public.sesiones_conteo where empresa_id = v_emp
  ) then
    raise exception 'FALLO D1 RLS: administrador no lee sesiones de su empresa';
  end if;
  if exists (
    select 1 from public.sesiones_conteo where empresa_id = v_emp_b
  ) then
    raise exception 'FALLO D1 RLS: administrador lee sesiones de otra empresa';
  end if;
  if not exists (
    select 1 from public.conteo_lineas where empresa_id = v_emp
  ) then
    raise exception 'FALLO D1 RLS: administrador no lee líneas de su empresa';
  end if;
  if exists (
    select 1 from public.conteo_lineas where empresa_id = v_emp_b
  ) then
    raise exception 'FALLO D1 RLS: administrador lee líneas de otra empresa';
  end if;

  begin
    insert into public.sesiones_conteo (id, empresa_id, ubicacion_id, creado_por)
    values ('d3100001-0000-4000-8000-000000000098', v_emp,
            'd1100001-0000-4000-8000-000000000002', v_admin);
    raise exception 'FALLO D1 RLS: authenticated insertó una sesión';
  exception when insufficient_privilege then
    null;
  end;

  begin
    update public.sesiones_conteo
    set estado = 'cancelada', cancelada_por = v_admin, cancelada_en = now()
    where id = v_s3;
    raise exception 'FALLO D1 RLS: authenticated actualizó una sesión';
  exception when insufficient_privilege then
    null;
  end;

  begin
    delete from public.sesiones_conteo where id = v_s4;
    raise exception 'FALLO D1 RLS: authenticated borró una sesión';
  exception when insufficient_privilege then
    null;
  end;

  begin
    insert into public.conteo_lineas
      (id, empresa_id, sesion_id, producto_id, controla_vencimiento,
       version_control_vencimiento, stock_momento, cantidad_contada, contado_por)
    values
      ('d3300001-0000-4000-8000-000000000098', v_emp, v_s3,
       'd1500001-0000-4000-8000-000000000002', false, 0, 0, 0, v_admin);
    raise exception 'FALLO D1 RLS: authenticated insertó una línea';
  exception when insufficient_privilege then
    null;
  end;

  begin
    update public.conteo_lineas set cantidad_contada = 1 where id = v_l3;
    raise exception 'FALLO D1 RLS: authenticated actualizó una línea';
  exception when insufficient_privilege then
    null;
  end;

  begin
    delete from public.conteo_lineas where id = v_l3;
    raise exception 'FALLO D1 RLS: authenticated borró una línea';
  exception when insufficient_privilege then
    null;
  end;

  begin
    perform 1 from privado.conteo_operaciones_idempotencia limit 1;
    raise exception 'FALLO D1 RLS: authenticated leyó la idempotencia privada';
  exception when insufficient_privilege then
    null;
  end;
end $$;

-- Almacenero de la empresa A: lee su empresa, no la B
reset role;
select set_config(
  'request.jwt.claims',
  '{"sub":"dd000001-0000-4000-8000-000000000001","role":"authenticated"}',
  true
);
set local role authenticated;
do $$
declare
  v_emp uuid := 'd1000001-0000-4000-8000-000000000001';
  v_emp_b uuid := 'd2000001-0000-4000-8000-000000000001';
begin
  if not exists (
    select 1 from public.sesiones_conteo where empresa_id = v_emp
  ) or not exists (
    select 1 from public.conteo_lineas where empresa_id = v_emp
  ) then
    raise exception 'FALLO D1 RLS: almacenero no lee datos de su empresa';
  end if;

  if exists (
    select 1 from public.sesiones_conteo where empresa_id = v_emp_b
  ) or exists (
    select 1 from public.conteo_lineas where empresa_id = v_emp_b
  ) then
    raise exception 'FALLO D1 RLS: almacenero lee datos de otra empresa';
  end if;
end $$;

-- Vendedor de la empresa A: no lee conteos
reset role;
select set_config(
  'request.jwt.claims',
  '{"sub":"dc000001-0000-4000-8000-000000000001","role":"authenticated"}',
  true
);
set local role authenticated;
do $$
begin
  if exists (select 1 from public.sesiones_conteo) then
    raise exception 'FALLO D1 RLS: vendedor lee sesiones de conteo';
  end if;
  if exists (select 1 from public.conteo_lineas) then
    raise exception 'FALLO D1 RLS: vendedor lee líneas de conteo';
  end if;
end $$;

-- Administrador de la empresa B: lee su empresa, no la A
reset role;
select set_config(
  'request.jwt.claims',
  '{"sub":"db000001-0000-4000-8000-000000000001","role":"authenticated"}',
  true
);
set local role authenticated;
do $$
declare
  v_emp_a uuid := 'd1000001-0000-4000-8000-000000000001';
  v_emp_b uuid := 'd2000001-0000-4000-8000-000000000001';
begin
  if not exists (
    select 1 from public.sesiones_conteo where empresa_id = v_emp_b
  ) or not exists (
    select 1 from public.conteo_lineas where empresa_id = v_emp_b
  ) then
    raise exception 'FALLO D1 RLS: administrador B no lee datos de su empresa';
  end if;

  if exists (
    select 1 from public.sesiones_conteo where empresa_id = v_emp_a
  ) or exists (
    select 1 from public.conteo_lineas where empresa_id = v_emp_a
  ) then
    raise exception 'FALLO D1 RLS: administrador B lee datos de la empresa A';
  end if;
end $$;

reset role;
rollback;
