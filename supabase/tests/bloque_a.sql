begin;

-- Datos inventados; todo se revierte con rollback al final.
insert into auth.users (id, email, email_confirmed_at, aud, role) values
  ('11111111-1111-4111-8111-111111111111', 'admin.a@example.test', now(), 'authenticated', 'authenticated'),
  ('22222222-2222-4222-8222-222222222222', 'admin.b@example.test', now(), 'authenticated', 'authenticated'),
  ('33333333-3333-4333-8333-333333333333', 'vendedor@example.test', now(), 'authenticated', 'authenticated'),
  ('44444444-4444-4444-8444-444444444444', 'almacenero@example.test', now(), 'authenticated', 'authenticated'),
  ('55555555-5555-4555-8555-555555555555', 'pendiente@example.test', null, 'authenticated', 'authenticated');

do $$
begin
  if (select count(*) from public.usuarios) <> 5 then
    raise exception 'FALLO setup: usuarios no sincronizados';
  end if;
  if not exists (
    select 1 from public.usuarios
    where id = '11111111-1111-4111-8111-111111111111'
      and correo = 'admin.a@example.test'
      and correo_verificado_en is not null
  ) or not exists (
    select 1 from public.usuarios
    where id = '55555555-5555-4555-8555-555555555555'
      and correo = 'pendiente@example.test'
      and correo_verificado_en is null
  ) then
    raise exception 'FALLO setup: espejo de auth incorrecto';
  end if;
end $$;

-- Paso 7a: segundo administrador de A sin empresa propia
insert into auth.users (id, email, email_confirmed_at, aud, role) values
  ('9a9a9a9a-9a9a-4a9a-8a9a-9a9a9a9a9a9a', 'admin.c@example.test', now(), 'authenticated', 'authenticated');

-- A1: un correo sin verificar no puede crear empresa
reset role;
select set_config('request.jwt.claims', '{"sub":"55555555-5555-4555-8555-555555555555","role":"authenticated"}', true);
set local role authenticated;
do $$
begin
  begin
    perform public.crear_empresa(
      'd0000000-0000-4000-8000-000000000001',
      'Sin verificar',
      'd1000000-0000-4000-8000-000000000001',
      'd1000000-0000-4000-8000-000000000002',
      'd2000000-0000-4000-8000-000000000001',
      'Dueño'
    );
    raise exception 'FALLO A1: creó empresa sin verificar';
  exception when sqlstate '28000' then
    null;
  end;
end $$;

-- A2: crear Empresa A con nombre de dueño
reset role;
select set_config('request.jwt.claims', '{"sub":"11111111-1111-4111-8111-111111111111","role":"authenticated"}', true);
set local role authenticated;
select public.crear_empresa(
  'a0000000-0000-4000-8000-000000000001',
  'Empresa A',
  'a1000000-0000-4000-8000-000000000001',
  'a1000000-0000-4000-8000-000000000002',
  'c1000000-0000-4000-8000-000000000001',
  'Ana Admin'
);
do $$
declare
  v uuid := 'a0000000-0000-4000-8000-000000000001';
begin
  if not exists (
    select 1 from public.empresas
    where id = v
      and moneda = 'BOB'
      and stock_minimo_por_defecto = 0
      and idioma = 'es'
      and zona_horaria = 'America/La_Paz'
      and almacen_inicial_id = 'a1000000-0000-4000-8000-000000000001'
      and tienda_inicial_id = 'a1000000-0000-4000-8000-000000000002'
      and miembro_inicial_id = 'c1000000-0000-4000-8000-000000000001'
  ) then
    raise exception 'FALLO A2: valores de empresa';
  end if;
  if (select count(*) from public.ubicaciones where empresa_id = v and activa) <> 2 then
    raise exception 'FALLO A2: ubicaciones iniciales';
  end if;
  if not exists (
    select 1 from public.miembros_empresa
    where empresa_id = v
      and usuario_id = '11111111-1111-4111-8111-111111111111'
      and nombre = 'Ana Admin'
      and rol = 'administrador'
      and ver_costos
      and vender
      and acceso_activado_en is not null
      and ubicacion_principal_id = 'a1000000-0000-4000-8000-000000000001'
  ) then
    raise exception 'FALLO A2: membresía inicial';
  end if;
  if not privado.es_miembro_activo(v)
     or not privado.es_administrador(v)
     or privado.mi_rol(v) <> 'administrador'
     or not privado.tiene_permiso_ver_costos(v)
     or not privado.puede_vender(v)
     or privado.mi_ubicacion_principal(v) <> 'a1000000-0000-4000-8000-000000000001' then
    raise exception 'FALLO A2: helpers';
  end if;
  if (select count(*) from public.historial_activacion) <> 0 then
    raise exception 'FALLO A2: historial inicial no vacío';
  end if;
end $$;

-- A3: crear Empresa B
reset role;
select set_config('request.jwt.claims', '{"sub":"22222222-2222-4222-8222-222222222222","role":"authenticated"}', true);
set local role authenticated;
select public.crear_empresa(
  'b0000000-0000-4000-8000-000000000001',
  'Empresa B',
  'b1000000-0000-4000-8000-000000000001',
  'b1000000-0000-4000-8000-000000000002',
  'c2000000-0000-4000-8000-000000000001',
  'Beto Admin'
);

-- A4: aislamiento y edición de la empresa propia
reset role;
select set_config('request.jwt.claims', '{"sub":"11111111-1111-4111-8111-111111111111","role":"authenticated"}', true);
set local role authenticated;
do $$
declare
  v integer;
begin
  if (select count(*) from public.empresas) <> 1
     or (select count(*) from public.usuarios) <> 1
     or not exists (select 1 from public.usuarios where id = '11111111-1111-4111-8111-111111111111')
     or exists (select 1 from public.ubicaciones where empresa_id = 'b0000000-0000-4000-8000-000000000001')
     or exists (select 1 from public.miembros_empresa where empresa_id = 'b0000000-0000-4000-8000-000000000001') then
    raise exception 'FALLO A4: fuga entre empresas';
  end if;

  update public.empresas
  set nombre = 'Empresa A Renombrada', stock_minimo_por_defecto = 3, idioma = 'en'
  where id = 'a0000000-0000-4000-8000-000000000001';
  get diagnostics v = row_count;
  if v <> 1 then
    raise exception 'FALLO A4: no actualizó su empresa';
  end if;
  if not exists (
    select 1 from public.empresas
    where id = 'a0000000-0000-4000-8000-000000000001'
      and nombre = 'Empresa A Renombrada'
      and stock_minimo_por_defecto = 3
      and idioma = 'en'
  ) then
    raise exception 'FALLO A4: cambios no persistidos';
  end if;

  begin
    update public.empresas set moneda = 'USD'
    where id = 'a0000000-0000-4000-8000-000000000001';
    raise exception 'FALLO A4: moneda editable';
  exception when insufficient_privilege then
    null;
  end;

  begin
    update public.empresas set almacen_inicial_id = 'f1000000-0000-4000-8000-000000000009'
    where id = 'a0000000-0000-4000-8000-000000000001';
    raise exception 'FALLO A4: id inicial editable';
  exception when insufficient_privilege then
    null;
  end;

  begin
    insert into public.empresas (id, nombre)
    values ('a0000000-0000-4000-8000-000000000002', 'Directa');
    raise exception 'FALLO A4: insert directo';
  exception when insufficient_privilege then
    null;
  end;

  update public.empresas set nombre = 'Hackeada'
  where id = 'b0000000-0000-4000-8000-000000000001';
  get diagnostics v = row_count;
  if v <> 0 then
    raise exception 'FALLO A4: modificó otra empresa';
  end if;
end $$;

-- A5: ubicaciones, unicidad, auditoría e historial tras varios ciclos
do $$
declare
  v integer;
begin
  insert into public.ubicaciones (id, empresa_id, nombre, tipo)
  values (
    'a1000000-0000-4000-8000-000000000003',
    'a0000000-0000-4000-8000-000000000001',
    '  Sucursal  ',
    'tienda'
  );
  if (select nombre from public.ubicaciones where id = 'a1000000-0000-4000-8000-000000000003') <> 'Sucursal' then
    raise exception 'FALLO A5: no recortó nombre';
  end if;

  begin
    insert into public.ubicaciones (id, empresa_id, nombre, tipo)
    values (
      'a1000000-0000-4000-8000-000000000004',
      'a0000000-0000-4000-8000-000000000001',
      'sucursal',
      'tienda'
    );
    raise exception 'FALLO A5: nombre duplicado';
  exception when unique_violation then
    null;
  end;

  begin
    insert into public.ubicaciones (id, empresa_id, nombre, tipo, activa)
    values (
      'a1000000-0000-4000-8000-000000000005',
      'a0000000-0000-4000-8000-000000000001',
      'Otra',
      'tienda',
      false
    );
    raise exception 'FALLO A5: insertó columna privada';
  exception when insufficient_privilege then
    null;
  end;

  update public.ubicaciones set activa = false
  where id = 'a1000000-0000-4000-8000-000000000003';
  if not exists (
    select 1 from public.ubicaciones
    where id = 'a1000000-0000-4000-8000-000000000003'
      and not activa
      and desactivado_por = '11111111-1111-4111-8111-111111111111'
      and desactivado_en is not null
      and reactivado_en is null
      and reactivado_por is null
  ) then
    raise exception 'FALLO A5: auditoría de desactivación';
  end if;

  begin
    update public.ubicaciones set desactivado_por = '22222222-2222-4222-8222-222222222222'
    where id = 'a1000000-0000-4000-8000-000000000003';
    raise exception 'FALLO A5: auditoría editable';
  exception when insufficient_privilege then
    null;
  end;

  begin
    update public.ubicaciones set activa = false
    where id = 'a1000000-0000-4000-8000-000000000001';
    raise exception 'FALLO A5: desactivó ubicación principal';
  exception when check_violation then
    null;
  end;

  update public.ubicaciones set activa = true
  where id = 'a1000000-0000-4000-8000-000000000003';
  if not exists (
    select 1 from public.ubicaciones
    where id = 'a1000000-0000-4000-8000-000000000003'
      and activa
      and reactivado_por = '11111111-1111-4111-8111-111111111111'
      and reactivado_en is not null
      and desactivado_en is null
      and desactivado_por is null
  ) then
    raise exception 'FALLO A5: auditoría de reactivación';
  end if;

  -- Dos ciclos adicionales: desactivar, reactivar, desactivar
  update public.ubicaciones set activa = false
  where id = 'a1000000-0000-4000-8000-000000000003';
  update public.ubicaciones set activa = true
  where id = 'a1000000-0000-4000-8000-000000000003';
  update public.ubicaciones set activa = false
  where id = 'a1000000-0000-4000-8000-000000000003';

  select count(*) into v from public.historial_activacion
  where empresa_id = 'a0000000-0000-4000-8000-000000000001'
    and tipo = 'ubicacion'
    and registro_id = 'a1000000-0000-4000-8000-000000000003';
  if v <> 5 then
    raise exception 'FALLO A5: historial total %, esperado 5', v;
  end if;
  select count(*) into v from public.historial_activacion
  where registro_id = 'a1000000-0000-4000-8000-000000000003' and accion = 'desactivar';
  if v <> 3 then
    raise exception 'FALLO A5: historial desactivar %', v;
  end if;
  select count(*) into v from public.historial_activacion
  where registro_id = 'a1000000-0000-4000-8000-000000000003' and accion = 'reactivar';
  if v <> 2 then
    raise exception 'FALLO A5: historial reactivar %', v;
  end if;
  if exists (
    select 1 from public.historial_activacion
    where registro_id = 'a1000000-0000-4000-8000-000000000003'
      and (
        empresa_id <> 'a0000000-0000-4000-8000-000000000001'
        or realizado_por <> '11111111-1111-4111-8111-111111111111'
        or realizado_en is null
        or id is null
      )
  ) then
    raise exception 'FALLO A5: datos del historial incorrectos';
  end if;
end $$;

-- A6: membresías, nombre obligatorio, permisos canónicos y pendientes
do $$
begin
  begin
    insert into public.miembros_empresa (id, empresa_id, correo, nombre, rol, ubicacion_principal_id)
    values (
      'c1000000-0000-4000-8000-000000000009',
      'a0000000-0000-4000-8000-000000000001',
      'rechazo@example.test',
      'Rechazo',
      'vendedor',
      'a1000000-0000-4000-8000-000000000003'
    );
    raise exception 'FALLO A6: aceptó ubicación inactiva';
  exception when check_violation then
    null;
  end;

  begin
    insert into public.miembros_empresa (id, empresa_id, correo, rol, ubicacion_principal_id)
    values (
      'c1000000-0000-4000-8000-00000000000a',
      'a0000000-0000-4000-8000-000000000001',
      'sinnombre@example.test',
      'vendedor',
      'a1000000-0000-4000-8000-000000000002'
    );
    raise exception 'FALLO A6: aceptó miembro sin nombre';
  exception when not_null_violation then
    null;
  end;

  insert into public.miembros_empresa (id, empresa_id, correo, nombre, rol, ubicacion_principal_id) values
    ('c1000000-0000-4000-8000-000000000002', 'a0000000-0000-4000-8000-000000000001',
     'vendedor@example.test', 'Vero Vendedora', 'vendedor', 'a1000000-0000-4000-8000-000000000002'),
    ('c1000000-0000-4000-8000-000000000004', 'a0000000-0000-4000-8000-000000000001',
     'pendiente@example.test', 'Pepe Pendiente', 'vendedor', 'a1000000-0000-4000-8000-000000000002'),
    ('c1000000-0000-4000-8000-000000000006', 'a0000000-0000-4000-8000-000000000001',
     'futuro@example.test', 'Futuro Usuario', 'vendedor', 'a1000000-0000-4000-8000-000000000002');

  insert into public.miembros_empresa
    (id, empresa_id, correo, nombre, rol, ver_costos, vender, ubicacion_principal_id)
  values (
    'c1000000-0000-4000-8000-000000000003',
    'a0000000-0000-4000-8000-000000000001',
    'almacenero@example.test',
    'Alma Almacenera',
    'almacenero',
    true,
    true,
    'a1000000-0000-4000-8000-000000000001'
  );

  if not exists (
    select 1 from public.miembros_empresa
    where id = 'c1000000-0000-4000-8000-000000000002'
      and usuario_id = '33333333-3333-4333-8333-333333333333'
      and rol = 'vendedor' and not ver_costos and vender
      and acceso_activado_en is not null
  ) then
    raise exception 'FALLO A6: vendedor incorrecto';
  end if;

  if not exists (
    select 1 from public.miembros_empresa
    where id = 'c1000000-0000-4000-8000-000000000003'
      and usuario_id = '44444444-4444-4444-8444-444444444444'
      and rol = 'almacenero' and not ver_costos and not vender
      and acceso_activado_en is not null
  ) then
    raise exception 'FALLO A6: almacenero de alta debe quedar sin permisos';
  end if;

  if not exists (
    select 1 from public.miembros_empresa
    where id = 'c1000000-0000-4000-8000-000000000004'
      and usuario_id is null and acceso_activado_en is null
  ) then
    raise exception 'FALLO A6: correo sin verificar quedó vinculado';
  end if;

  if not exists (
    select 1 from public.miembros_empresa
    where id = 'c1000000-0000-4000-8000-000000000006'
      and usuario_id is null and acceso_activado_en is null
  ) then
    raise exception 'FALLO A6: correo futuro quedó vinculado';
  end if;

  begin
    insert into public.miembros_empresa (id, empresa_id, correo, nombre, rol, ubicacion_principal_id)
    values (
      'c1000000-0000-4000-8000-000000000008',
      'a0000000-0000-4000-8000-000000000001',
      'vendedor@example.test',
      'Duplicado',
      'vendedor',
      'a1000000-0000-4000-8000-000000000002'
    );
    raise exception 'FALLO A6: correo duplicado en empresa';
  exception when unique_violation then
    null;
  end;

  update public.miembros_empresa set nombre = '  Vero Actualizada  '
  where id = 'c1000000-0000-4000-8000-000000000002';
  if (select nombre from public.miembros_empresa where id = 'c1000000-0000-4000-8000-000000000002') <> 'Vero Actualizada' then
    raise exception 'FALLO A6: no recortó nombre al editar';
  end if;

  if (select count(*) from public.historial_activacion where tipo = 'miembro') <> 0 then
    raise exception 'FALLO A6: historia de miembro inesperada';
  end if;
end $$;

-- A7: vendedor solo ve su ubicación principal y no lista nombres ni historial
reset role;
select set_config('request.jwt.claims', '{"sub":"33333333-3333-4333-8333-333333333333","role":"authenticated"}', true);
set local role authenticated;
do $$
declare
  v integer;
begin
  if (select count(*) from public.empresas) <> 1
     or (select count(*) from public.usuarios) <> 1
     or (select count(*) from public.ubicaciones) <> 1
     or (select count(*) from public.miembros_empresa) <> 1
     or (select count(*) from public.nombres_miembros('a0000000-0000-4000-8000-000000000001')) <> 0
     or (select count(*) from public.historial_activacion) <> 0 then
    raise exception 'FALLO A7: lectura de más';
  end if;

  if not exists (select 1 from public.ubicaciones where id = 'a1000000-0000-4000-8000-000000000002')
     or exists (select 1 from public.ubicaciones where id = 'a1000000-0000-4000-8000-000000000001') then
    raise exception 'FALLO A7: ubicación visible incorrecta';
  end if;

  if privado.mi_rol('a0000000-0000-4000-8000-000000000001') <> 'vendedor'
     or privado.tiene_permiso_ver_costos('a0000000-0000-4000-8000-000000000001')
     or not privado.puede_vender('a0000000-0000-4000-8000-000000000001')
     or privado.mi_ubicacion_principal('a0000000-0000-4000-8000-000000000001') <> 'a1000000-0000-4000-8000-000000000002'
     or privado.mi_rol('b0000000-0000-4000-8000-000000000001') is not null then
    raise exception 'FALLO A7: helpers del vendedor';
  end if;

  update public.empresas set nombre = 'Hackeada' where id = 'a0000000-0000-4000-8000-000000000001';
  get diagnostics v = row_count;
  if v <> 0 then
    raise exception 'FALLO A7: vendedor modificó empresa';
  end if;

  update public.miembros_empresa set ver_costos = true
  where id = 'c1000000-0000-4000-8000-000000000002';
  get diagnostics v = row_count;
  if v <> 0 then
    raise exception 'FALLO A7: vendedor modificó membresía';
  end if;

  begin
    insert into public.ubicaciones (id, empresa_id, nombre, tipo)
    values (
      'a1000000-0000-4000-8000-000000000006',
      'a0000000-0000-4000-8000-000000000001',
      'Otra',
      'tienda'
    );
    raise exception 'FALLO A7: vendedor creó ubicación';
  exception when insufficient_privilege then
    null;
  end;
end $$;

-- A8: almacenero ve todas las ubicaciones (también inactivas) y nombres para historial
reset role;
select set_config('request.jwt.claims', '{"sub":"44444444-4444-4444-8444-444444444444","role":"authenticated"}', true);
set local role authenticated;
do $$
declare
  v integer;
begin
  select count(*) into v from public.ubicaciones;
  if v <> 3 then
    raise exception 'FALLO A8: almacenero debe ver 3 ubicaciones, vio %', v;
  end if;
  if not exists (select 1 from public.ubicaciones where id = 'a1000000-0000-4000-8000-000000000003' and not activa)
     or exists (select 1 from public.ubicaciones where empresa_id = 'b0000000-0000-4000-8000-000000000001') then
    raise exception 'FALLO A8: ubicaciones visibles incorrectas';
  end if;

  select count(*) into v from public.nombres_miembros('a0000000-0000-4000-8000-000000000001');
  if v <> 3 then
    raise exception 'FALLO A8: nombres_miembros debe devolver 3, devolvió %', v;
  end if;
  if not exists (
    select 1 from public.nombres_miembros('a0000000-0000-4000-8000-000000000001')
    where usuario_id = '11111111-1111-4111-8111-111111111111' and nombre = 'Ana Admin'
  ) or not exists (
    select 1 from public.nombres_miembros('a0000000-0000-4000-8000-000000000001')
    where usuario_id = '33333333-3333-4333-8333-333333333333' and nombre = 'Vero Actualizada'
  ) then
    raise exception 'FALLO A8: nombres incorrectos';
  end if;

  begin
    execute 'select correo from public.nombres_miembros(''a0000000-0000-4000-8000-000000000001'')';
    raise exception 'FALLO A8: nombres_miembros expone correo';
  exception when undefined_column then
    null;
  end;
  begin
    execute 'select rol from public.nombres_miembros(''a0000000-0000-4000-8000-000000000001'')';
    raise exception 'FALLO A8: nombres_miembros expone rol';
  exception when undefined_column then
    null;
  end;

  if (select count(*) from public.historial_activacion) <> 0 then
    raise exception 'FALLO A8: almacenero leyó historial';
  end if;

  if privado.mi_rol('a0000000-0000-4000-8000-000000000001') <> 'almacenero'
     or privado.tiene_permiso_ver_costos('a0000000-0000-4000-8000-000000000001')
     or privado.puede_vender('a0000000-0000-4000-8000-000000000001') then
    raise exception 'FALLO A8: permisos iniciales del almacenero';
  end if;

  update public.empresas set nombre = 'Hackeada' where id = 'a0000000-0000-4000-8000-000000000001';
  get diagnostics v = row_count;
  if v <> 0 then
    raise exception 'FALLO A8: almacenero modificó empresa';
  end if;
end $$;

-- A8b: administrador activa permisos del almacenero y no puede romper los del vendedor
reset role;
select set_config('request.jwt.claims', '{"sub":"11111111-1111-4111-8111-111111111111","role":"authenticated"}', true);
set local role authenticated;
update public.miembros_empresa set ver_costos = true, vender = true
where id = 'c1000000-0000-4000-8000-000000000003';
update public.miembros_empresa set ver_costos = true
where id = 'c1000000-0000-4000-8000-000000000002';
do $$
begin
  if not exists (
    select 1 from public.miembros_empresa
    where id = 'c1000000-0000-4000-8000-000000000002' and not ver_costos and vender
  ) then
    raise exception 'FALLO A8b: vendedor con ver_costos=true';
  end if;
end $$;

reset role;
select set_config('request.jwt.claims', '{"sub":"44444444-4444-4444-8444-444444444444","role":"authenticated"}', true);
set local role authenticated;
do $$
begin
  if not privado.tiene_permiso_ver_costos('a0000000-0000-4000-8000-000000000001')
     or not privado.puede_vender('a0000000-0000-4000-8000-000000000001') then
    raise exception 'FALLO A8b: permisos activados del almacenero';
  end if;
end $$;

-- A9: bajada de rol (vendedor a almacenero y administrador a almacenero)
reset role;
select set_config('request.jwt.claims', '{"sub":"11111111-1111-4111-8111-111111111111","role":"authenticated"}', true);
set local role authenticated;
do $$
begin
  update public.miembros_empresa set rol = 'almacenero'
  where id = 'c1000000-0000-4000-8000-000000000002';
  if not exists (
    select 1 from public.miembros_empresa
    where id = 'c1000000-0000-4000-8000-000000000002'
      and rol = 'almacenero' and not ver_costos and not vender
  ) then
    raise exception 'FALLO A9: vendedor a almacenero no limpió permisos';
  end if;

  update public.miembros_empresa set ver_costos = true, vender = true
  where id = 'c1000000-0000-4000-8000-000000000002';

  update public.miembros_empresa set rol = 'vendedor'
  where id = 'c1000000-0000-4000-8000-000000000002';
  if not exists (
    select 1 from public.miembros_empresa
    where id = 'c1000000-0000-4000-8000-000000000002'
      and rol = 'vendedor' and not ver_costos and vender
  ) then
    raise exception 'FALLO A9: almacenero a vendedor';
  end if;

  update public.miembros_empresa set rol = 'almacenero'
  where id = 'c1000000-0000-4000-8000-000000000002';
  if not exists (
    select 1 from public.miembros_empresa
    where id = 'c1000000-0000-4000-8000-000000000002'
      and rol = 'almacenero' and not ver_costos and not vender
  ) then
    raise exception 'FALLO A9: vendedor a almacenero de nuevo';
  end if;

  -- Almacenero que sigue siendo almacenero conserva lo que ya tenía activado
  update public.miembros_empresa set rol = 'almacenero'
  where id = 'c1000000-0000-4000-8000-000000000003';
  if not exists (
    select 1 from public.miembros_empresa
    where id = 'c1000000-0000-4000-8000-000000000003' and ver_costos and vender
  ) then
    raise exception 'FALLO A9: almacenero a almacenero perdió permisos';
  end if;

  -- Alta de administrador B en Empresa A
  insert into public.miembros_empresa (id, empresa_id, correo, nombre, rol, ubicacion_principal_id)
  values (
    'c1000000-0000-4000-8000-000000000005',
    'a0000000-0000-4000-8000-000000000001',
    'admin.c@example.test',
    '  Beto Admin  ',
    'administrador',
    'a1000000-0000-4000-8000-000000000001'
  );
  if not exists (
    select 1 from public.miembros_empresa
    where id = 'c1000000-0000-4000-8000-000000000005'
      and usuario_id = '9a9a9a9a-9a9a-4a9a-8a9a-9a9a9a9a9a9a'
      and nombre = 'Beto Admin'
      and rol = 'administrador' and ver_costos and vender
      and acceso_activado_en is not null
  ) then
    raise exception 'FALLO A9: alta de administrador B';
  end if;

  update public.miembros_empresa set rol = 'almacenero'
  where id = 'c1000000-0000-4000-8000-000000000005';
  if not exists (
    select 1 from public.miembros_empresa
    where id = 'c1000000-0000-4000-8000-000000000005'
      and rol = 'almacenero' and not ver_costos and not vender
  ) then
    raise exception 'FALLO A9: administrador a almacenero no limpió permisos';
  end if;

  update public.miembros_empresa set rol = 'administrador'
  where id = 'c1000000-0000-4000-8000-000000000005';
  if not exists (
    select 1 from public.miembros_empresa
    where id = 'c1000000-0000-4000-8000-000000000005'
      and rol = 'administrador' and ver_costos and vender
  ) then
    raise exception 'FALLO A9: almacenero a administrador';
  end if;
end $$;

-- A10: acceso pendiente solo se activa cuando el correo verificado coincide
reset role;
select set_config('request.jwt.claims', '{"sub":"55555555-5555-4555-8555-555555555555","role":"authenticated"}', true);
set local role authenticated;
do $$
begin
  if (select count(*) from public.empresas) <> 0
     or (select count(*) from public.ubicaciones) <> 0
     or (select count(*) from public.miembros_empresa) <> 0
     or (select count(*) from public.historial_activacion) <> 0
     or (select count(*) from public.nombres_miembros('a0000000-0000-4000-8000-000000000001')) <> 0 then
    raise exception 'FALLO A10: usuario pendiente tiene acceso';
  end if;
end $$;

reset role;
update auth.users
set email = 'desviado@example.test', email_confirmed_at = now()
where id = '55555555-5555-4555-8555-555555555555';
do $$
begin
  if not exists (
    select 1 from public.miembros_empresa
    where id = 'c1000000-0000-4000-8000-000000000004'
      and correo = 'pendiente@example.test'
      and usuario_id is null
      and acceso_activado_en is null
  ) then
    raise exception 'FALLO A10: activó con correo verificado distinto';
  end if;
end $$;

update auth.users
set email = 'pendiente@example.test', email_confirmed_at = now()
where id = '55555555-5555-4555-8555-555555555555';
do $$
begin
  if not exists (
    select 1 from public.miembros_empresa
    where id = 'c1000000-0000-4000-8000-000000000004'
      and correo = 'pendiente@example.test'
      and usuario_id = '55555555-5555-4555-8555-555555555555'
      and acceso_activado_en is not null
  ) then
    raise exception 'FALLO A10: no activó al coincidir correo verificado';
  end if;
end $$;

select set_config('request.jwt.claims', '{"sub":"55555555-5555-4555-8555-555555555555","role":"authenticated"}', true);
set local role authenticated;
do $$
begin
  if (select count(*) from public.empresas) <> 1
     or (select count(*) from public.ubicaciones) <> 1
     or (select count(*) from public.miembros_empresa) <> 1
     or privado.mi_rol('a0000000-0000-4000-8000-000000000001') <> 'vendedor' then
    raise exception 'FALLO A10: acceso activado incorrecto';
  end if;
end $$;

-- A11: cambio de correo actualiza membresías vinculadas y resuelve choque sin fallar
reset role;
insert into auth.users (id, email, email_confirmed_at, aud, role)
values (
  '66666666-6666-4666-8666-666666666666',
  'futuro@example.test',
  now(),
  'authenticated',
  'authenticated'
);
do $$
begin
  if not exists (
    select 1 from public.miembros_empresa
    where id = 'c1000000-0000-4000-8000-000000000006'
      and usuario_id = '66666666-6666-4666-8666-666666666666'
      and acceso_activado_en is not null
  ) then
    raise exception 'FALLO A11: no vinculó al verificar futuro@';
  end if;
end $$;

select set_config('request.jwt.claims', '{"sub":"11111111-1111-4111-8111-111111111111","role":"authenticated"}', true);
set local role authenticated;
insert into public.miembros_empresa (id, empresa_id, correo, nombre, rol, ubicacion_principal_id)
values (
  'c1000000-0000-4000-8000-000000000007',
  'a0000000-0000-4000-8000-000000000001',
  'destino@example.test',
  'Destino Pendiente',
  'almacenero',
  'a1000000-0000-4000-8000-000000000002'
);

reset role;
update auth.users
set email = 'destino@example.test', email_confirmed_at = now()
where id = '66666666-6666-4666-8666-666666666666';
do $$
begin
  if not exists (
    select 1 from public.miembros_empresa
    where id = 'c1000000-0000-4000-8000-000000000006'
      and usuario_id = '66666666-6666-4666-8666-666666666666'
      and correo = 'futuro@example.test'
      and rol = 'vendedor' and not ver_costos and vender
      and acceso_activado_en is not null
  ) then
    raise exception 'FALLO A11: choque alteró la membresía vinculada';
  end if;
  if not exists (
    select 1 from public.miembros_empresa
    where id = 'c1000000-0000-4000-8000-000000000007'
      and correo = 'destino@example.test'
      and usuario_id is null
      and acceso_activado_en is null
      and rol = 'almacenero' and not ver_costos and not vender
  ) then
    raise exception 'FALLO A11: choque activó o mezcló la asignación pendiente';
  end if;
end $$;

update auth.users
set email = 'final@example.test', email_confirmed_at = now()
where id = '66666666-6666-4666-8666-666666666666';
do $$
begin
  if not exists (
    select 1 from public.miembros_empresa
    where id = 'c1000000-0000-4000-8000-000000000006'
      and usuario_id = '66666666-6666-4666-8666-666666666666'
      and correo = 'final@example.test'
      and rol = 'vendedor' and not ver_costos and vender
      and acceso_activado_en is not null
  ) then
    raise exception 'FALLO A11: no actualizó correo de membresía vinculada';
  end if;
  if not exists (
    select 1 from public.miembros_empresa
    where id = 'c1000000-0000-4000-8000-000000000007'
      and correo = 'destino@example.test'
      and usuario_id is null
      and acceso_activado_en is null
  ) then
    raise exception 'FALLO A11: asignación pendiente cambió tras correo libre';
  end if;
end $$;

-- A12: crear_empresa idempotente solo con los mismos identificadores y administrador
reset role;
select set_config('request.jwt.claims', '{"sub":"11111111-1111-4111-8111-111111111111","role":"authenticated"}', true);
set local role authenticated;
do $$
declare
  v uuid;
  n1 integer;
  n2 integer;
  n3 integer;
  n4 integer;
begin
  select count(*) into n1 from public.ubicaciones;
  select count(*) into n2 from public.miembros_empresa;

  v := public.crear_empresa(
    'a0000000-0000-4000-8000-000000000001',
    'Empresa A',
    'a1000000-0000-4000-8000-000000000001',
    'a1000000-0000-4000-8000-000000000002',
    'c1000000-0000-4000-8000-000000000001',
    'Ana Admin'
  );
  if v is distinct from 'a0000000-0000-4000-8000-000000000001' then
    raise exception 'FALLO A12: no devolvió el id en reintento';
  end if;
  select count(*) into n3 from public.ubicaciones;
  select count(*) into n4 from public.miembros_empresa;
  if n1 <> n3 or n2 <> n4 then
    raise exception 'FALLO A12: duplicó filas en reintento';
  end if;

  begin
    perform public.crear_empresa(
      'a0000000-0000-4000-8000-000000000001',
      'Empresa A',
      'a1000000-0000-4000-8000-000000000001',
      'a1000000-0000-4000-8000-000000000003',
      'c1000000-0000-4000-8000-000000000001',
      'Ana Admin'
    );
    raise exception 'FALLO A12: aceptó tienda distinta';
  exception when unique_violation then
    null;
  end;

  begin
    perform public.crear_empresa(
      'a0000000-0000-4000-8000-000000000001',
      'Empresa A',
      'a1000000-0000-4000-8000-000000000001',
      'a1000000-0000-4000-8000-000000000002',
      'c1000000-0000-4000-8000-000000000005',
      'Ana Admin'
    );
    raise exception 'FALLO A12: aceptó miembro distinto';
  exception when unique_violation then
    null;
  end;

  begin
    perform public.crear_empresa(
      'f0000000-0000-4000-8000-000000000001',
      'Empresa C',
      'a1000000-0000-4000-8000-000000000001',
      'f1000000-0000-4000-8000-000000000001',
      'f2000000-0000-4000-8000-000000000001',
      'Dueño C'
    );
    raise exception 'FALLO A12: aceptó almacén ya existente';
  exception when unique_violation then
    null;
  end;
end $$;

reset role;
select set_config('request.jwt.claims', '{"sub":"22222222-2222-4222-8222-222222222222","role":"authenticated"}', true);
set local role authenticated;
do $$
begin
  begin
    perform public.crear_empresa(
      'a0000000-0000-4000-8000-000000000001',
      'Empresa A',
      'a1000000-0000-4000-8000-000000000001',
      'a1000000-0000-4000-8000-000000000002',
      'c1000000-0000-4000-8000-000000000001',
      'Ana Admin'
    );
    raise exception 'FALLO A12: otro administrador reutilizó identificadores';
  exception when unique_violation then
    null;
  end;
end $$;

-- A13: último administrador, ciclos de desactivación y auditoría de miembros
reset role;
select set_config('request.jwt.claims', '{"sub":"22222222-2222-4222-8222-222222222222","role":"authenticated"}', true);
set local role authenticated;
do $$
begin
  begin
    update public.miembros_empresa set rol = 'vendedor'
    where id = 'c2000000-0000-4000-8000-000000000001';
    raise exception 'FALLO A13: quitó rol al único admin de B';
  exception when check_violation then
    null;
  end;
  begin
    update public.miembros_empresa set activo = false
    where id = 'c2000000-0000-4000-8000-000000000001';
    raise exception 'FALLO A13: desactivó al único admin de B';
  exception when check_violation then
    null;
  end;
end $$;

reset role;
select set_config('request.jwt.claims', '{"sub":"11111111-1111-4111-8111-111111111111","role":"authenticated"}', true);
set local role authenticated;
do $$
declare
  v integer;
begin
  begin
    update public.miembros_empresa set activo = false
    where empresa_id = 'a0000000-0000-4000-8000-000000000001'
      and rol = 'administrador'
      and activo;
    raise exception 'FALLO A13: desactivó a todos los admin en lote';
  exception when check_violation then
    null;
  end;
  if not exists (
    select 1 from public.miembros_empresa
    where id = 'c1000000-0000-4000-8000-000000000001' and activo
  ) or not exists (
    select 1 from public.miembros_empresa
    where id = 'c1000000-0000-4000-8000-000000000005' and activo
  ) then
    raise exception 'FALLO A13: el lote fallido alteró administradores';
  end if;

  -- Dos ciclos completos con el administrador B
  update public.miembros_empresa set activo = false
  where id = 'c1000000-0000-4000-8000-000000000005';
  if not exists (
    select 1 from public.miembros_empresa
    where id = 'c1000000-0000-4000-8000-000000000005'
      and not activo
      and desactivado_por = '11111111-1111-4111-8111-111111111111'
      and desactivado_en is not null
      and reactivado_en is null
  ) then
    raise exception 'FALLO A13: auditoría de desactivación de miembro';
  end if;

  update public.miembros_empresa set activo = true
  where id = 'c1000000-0000-4000-8000-000000000005';
  if not exists (
    select 1 from public.miembros_empresa
    where id = 'c1000000-0000-4000-8000-000000000005'
      and activo
      and reactivado_por = '11111111-1111-4111-8111-111111111111'
      and reactivado_en is not null
      and desactivado_en is null
  ) then
    raise exception 'FALLO A13: auditoría de reactivación de miembro';
  end if;

  update public.miembros_empresa set activo = false
  where id = 'c1000000-0000-4000-8000-000000000005';
  update public.miembros_empresa set activo = true
  where id = 'c1000000-0000-4000-8000-000000000005';
  update public.miembros_empresa set activo = false
  where id = 'c1000000-0000-4000-8000-000000000005';

  if not exists (
    select 1 from public.miembros_empresa
    where id = 'c1000000-0000-4000-8000-000000000005'
      and not activo
      and desactivado_por = '11111111-1111-4111-8111-111111111111'
      and desactivado_en is not null
      and reactivado_en is null
  ) then
    raise exception 'FALLO A13: estado final del miembro desactivado';
  end if;

  select count(*) into v from public.historial_activacion
  where empresa_id = 'a0000000-0000-4000-8000-000000000001'
    and tipo = 'miembro'
    and registro_id = 'c1000000-0000-4000-8000-000000000005';
  if v <> 5 then
    raise exception 'FALLO A13: historial miembro total %, esperado 5', v;
  end if;
  select count(*) into v from public.historial_activacion
  where registro_id = 'c1000000-0000-4000-8000-000000000005' and accion = 'desactivar';
  if v <> 3 then
    raise exception 'FALLO A13: historial miembro desactivar %', v;
  end if;
  select count(*) into v from public.historial_activacion
  where registro_id = 'c1000000-0000-4000-8000-000000000005' and accion = 'reactivar';
  if v <> 2 then
    raise exception 'FALLO A13: historial miembro reactivar %', v;
  end if;
  if exists (
    select 1 from public.historial_activacion
    where registro_id = 'c1000000-0000-4000-8000-000000000005'
      and (realizado_por <> '11111111-1111-4111-8111-111111111111' or realizado_en is null)
  ) then
    raise exception 'FALLO A13: historial miembro con actor incorrecto';
  end if;

  -- Ahora el único admin activo de A es el administrador A
  begin
    update public.miembros_empresa set rol = 'vendedor'
    where id = 'c1000000-0000-4000-8000-000000000001';
    raise exception 'FALLO A13: A se quitó su rol';
  exception when check_violation then
    null;
  end;
  begin
    update public.miembros_empresa set activo = false
    where id = 'c1000000-0000-4000-8000-000000000001';
    raise exception 'FALLO A13: A se desactivó';
  exception when check_violation then
    null;
  end;
end $$;

-- A14: RLS del historial, nombres de miembros y solo-agregar
reset role;
select set_config('request.jwt.claims', '{"sub":"22222222-2222-4222-8222-222222222222","role":"authenticated"}', true);
set local role authenticated;
update public.ubicaciones set activa = false
where id = 'b1000000-0000-4000-8000-000000000002';
do $$
begin
  if (select count(*) from public.historial_activacion) <> 1
     or not exists (
       select 1 from public.historial_activacion
       where empresa_id = 'b0000000-0000-4000-8000-000000000001'
         and tipo = 'ubicacion'
         and registro_id = 'b1000000-0000-4000-8000-000000000002'
         and accion = 'desactivar'
         and realizado_por = '22222222-2222-4222-8222-222222222222'
     ) then
    raise exception 'FALLO A14: historial de B';
  end if;
end $$;

reset role;
select set_config('request.jwt.claims', '{"sub":"11111111-1111-4111-8111-111111111111","role":"authenticated"}', true);
set local role authenticated;
do $$
declare
  v integer;
begin
  select count(*) into v from public.historial_activacion;
  if v <> 10 then
    raise exception 'FALLO A14: admin A debe ver 10 filas de historial, vio %', v;
  end if;
  if exists (select 1 from public.historial_activacion where empresa_id = 'b0000000-0000-4000-8000-000000000001') then
    raise exception 'FALLO A14: fuga de historial de B a A';
  end if;
  select count(distinct id) into v from public.historial_activacion;
  if v <> 10 then
    raise exception 'FALLO A14: UUID de historial inválidos';
  end if;

  select count(*) into v from public.nombres_miembros('a0000000-0000-4000-8000-000000000001');
  if v <> 6 then
    raise exception 'FALLO A14: nombres de A debe devolver 6, devolvió %', v;
  end if;
  if not exists (
    select 1 from public.nombres_miembros('a0000000-0000-4000-8000-000000000001')
    where usuario_id = '9a9a9a9a-9a9a-4a9a-8a9a-9a9a9a9a9a9a' and nombre = 'Beto Admin'
  ) then
    raise exception 'FALLO A14: nombres no incluye miembro desactivado';
  end if;
  if exists (
    select 1 from public.nombres_miembros('a0000000-0000-4000-8000-000000000001')
    where usuario_id is null
  ) then
    raise exception 'FALLO A14: nombres incluye pendientes sin usuario';
  end if;

  begin
    insert into public.historial_activacion (empresa_id, tipo, registro_id, accion, realizado_por)
    values (
      'a0000000-0000-4000-8000-000000000001',
      'miembro',
      'c1000000-0000-4000-8000-000000000001',
      'desactivar',
      '11111111-1111-4111-8111-111111111111'
    );
    raise exception 'FALLO A14: admin insertó historial';
  exception when insufficient_privilege then
    null;
  end;
  begin
    update public.historial_activacion set accion = 'reactivar';
    raise exception 'FALLO A14: admin editó historial';
  exception when insufficient_privilege then
    null;
  end;
  begin
    delete from public.historial_activacion;
    raise exception 'FALLO A14: admin borró historial';
  exception when insufficient_privilege then
    null;
  end;

  if has_table_privilege('authenticated', 'public.historial_activacion', 'TRUNCATE')
     or has_table_privilege('anon', 'public.historial_activacion', 'TRUNCATE')
     or has_table_privilege('authenticated', 'public.historial_activacion', 'INSERT')
     or has_table_privilege('authenticated', 'public.historial_activacion', 'UPDATE')
     or has_table_privilege('authenticated', 'public.historial_activacion', 'DELETE')
     or has_table_privilege('anon', 'public.historial_activacion', 'SELECT') then
    raise exception 'FALLO A14: permisos indebidos sobre historial';
  end if;

  if not exists (
    select 1
    from pg_trigger t
    where t.tgrelid = 'public.historial_activacion'::regclass
      and t.tgname = 'historial_activacion_inmutable_truncate'
      and not t.tgisinternal
      and (t.tgtype & 2) = 2
      and (t.tgtype & 32) = 32
      and t.tgfoid = 'privado.impedir_modificacion_historial()'::regprocedure
  ) then
    raise exception 'FALLO A14: falta trigger de bloqueo para TRUNCATE';
  end if;
end $$;

reset role;
select set_config('request.jwt.claims', '{"sub":"44444444-4444-4444-8444-444444444444","role":"authenticated"}', true);
set local role authenticated;
do $$
begin
  if (select count(*) from public.historial_activacion) <> 0 then
    raise exception 'FALLO A14: almacenero leyó historial';
  end if;
  if (select count(*) from public.nombres_miembros('a0000000-0000-4000-8000-000000000001')) <> 6 then
    raise exception 'FALLO A14: almacenero no ve nombres de empresa';
  end if;
end $$;

reset role;
select set_config('request.jwt.claims', '{"sub":"55555555-5555-4555-8555-555555555555","role":"authenticated"}', true);
set local role authenticated;
do $$
begin
  if (select count(*) from public.historial_activacion) <> 0
     or (select count(*) from public.nombres_miembros('a0000000-0000-4000-8000-000000000001')) <> 0
     or (select count(*) from public.ubicaciones) <> 1 then
    raise exception 'FALLO A14: vendedor leyó nombres, historial o ubicaciones de más';
  end if;
end $$;

-- A15: borrados bloqueados e inmutabilidad del historial en base
reset role;
select set_config('request.jwt.claims', '{"sub":"11111111-1111-4111-8111-111111111111","role":"authenticated"}', true);
set local role authenticated;
do $$
begin
  begin
    delete from public.empresas where id = 'a0000000-0000-4000-8000-000000000001';
    raise exception 'FALLO A15: admin borró empresa';
  exception when insufficient_privilege then
    null;
  end;
  begin
    delete from public.ubicaciones where id = 'a1000000-0000-4000-8000-000000000003';
    raise exception 'FALLO A15: admin borró ubicación';
  exception when insufficient_privilege then
    null;
  end;
  begin
    delete from public.miembros_empresa where id = 'c1000000-0000-4000-8000-000000000002';
    raise exception 'FALLO A15: admin borró miembro';
  exception when insufficient_privilege then
    null;
  end;
  begin
    delete from public.historial_activacion;
    raise exception 'FALLO A15: admin borró historial';
  exception when insufficient_privilege then
    null;
  end;
end $$;

reset role;
do $$
begin
  begin
    delete from public.empresas where id = 'a0000000-0000-4000-8000-000000000001';
    raise exception 'FALLO A15: trigger no bloqueó borrado de empresa';
  exception when check_violation then
    null;
  end;
  begin
    delete from public.ubicaciones where id = 'a1000000-0000-4000-8000-000000000003';
    raise exception 'FALLO A15: trigger no bloqueó borrado de ubicación';
  exception when check_violation then
    null;
  end;
  begin
    delete from public.miembros_empresa where id = 'c1000000-0000-4000-8000-000000000002';
    raise exception 'FALLO A15: trigger no bloqueó borrado de miembro';
  exception when check_violation then
    null;
  end;
  begin
    update public.historial_activacion set accion = 'reactivar';
    raise exception 'FALLO A15: trigger no bloqueó edición de historial';
  exception when check_violation then
    null;
  end;
  begin
    delete from public.historial_activacion;
    raise exception 'FALLO A15: trigger no bloqueó borrado de historial';
  exception when check_violation then
    null;
  end;

  if (select count(*) from public.empresas) <> 2
     or (select count(*) from public.historial_activacion) <> 11 then
    raise exception 'FALLO A15: los intentos fallidos alteraron datos';
  end if;
end $$;

-- A16: anónimo sin acceso
reset role;
select set_config('request.jwt.claims', '', true);
set local role anon;
do $$
begin
  begin
    perform 1 from public.empresas;
    raise exception 'FALLO A16: anon leyó empresas';
  exception when insufficient_privilege then
    null;
  end;
  begin
    perform 1 from public.ubicaciones;
    raise exception 'FALLO A16: anon leyó ubicaciones';
  exception when insufficient_privilege then
    null;
  end;
  begin
    perform 1 from public.miembros_empresa;
    raise exception 'FALLO A16: anon leyó miembros';
  exception when insufficient_privilege then
    null;
  end;
  begin
    perform 1 from public.usuarios;
    raise exception 'FALLO A16: anon leyó usuarios';
  exception when insufficient_privilege then
    null;
  end;
  begin
    perform 1 from public.historial_activacion;
    raise exception 'FALLO A16: anon leyó historial';
  exception when insufficient_privilege then
    null;
  end;
  begin
    perform 1 from public.nombres_miembros('a0000000-0000-4000-8000-000000000001');
    raise exception 'FALLO A16: anon ejecutó nombres_miembros';
  exception when insufficient_privilege then
    null;
  end;
  begin
    perform public.crear_empresa(
      'd0000000-0000-4000-8000-000000000009',
      'Anónima',
      'd1000000-0000-4000-8000-000000000009',
      'd1000000-0000-4000-8000-00000000000a',
      'd2000000-0000-4000-8000-000000000009',
      'Anónimo'
    );
    raise exception 'FALLO A16: anon ejecutó crear_empresa';
  exception when insufficient_privilege then
    null;
  end;
  begin
    insert into public.historial_activacion (empresa_id, tipo, registro_id, accion, realizado_por)
    values (
      'a0000000-0000-4000-8000-000000000001',
      'miembro',
      'c1000000-0000-4000-8000-000000000001',
      'desactivar',
      '11111111-1111-4111-8111-111111111111'
    );
    raise exception 'FALLO A16: anon insertó historial';
  exception when insufficient_privilege then
    null;
  end;
end $$;

rollback;
