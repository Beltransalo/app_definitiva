begin;

-- ============================================================
-- Bloque B: pruebas de catálogo, roles, RLS, precios, costo,
-- búsqueda, foto en Storage y aislamiento multiempresa.
-- Datos inventados; todo se revierte con rollback al final.
-- ============================================================

insert into auth.users (id, email, email_confirmed_at, aud, role) values
  ('0a000000-0000-4000-8000-000000000001', 'admin.a.cat@example.test', now(), 'authenticated', 'authenticated'),
  ('0b000000-0000-4000-8000-000000000001', 'admin.b.cat@example.test', now(), 'authenticated', 'authenticated'),
  ('0c000000-0000-4000-8000-000000000001', 'vendedor.cat@example.test', now(), 'authenticated', 'authenticated'),
  ('0d000000-0000-4000-8000-000000000001', 'almacenero.cat@example.test', now(), 'authenticated', 'authenticated'),
  ('0e000000-0000-4000-8000-000000000001', 'almacenero2.cat@example.test', now(), 'authenticated', 'authenticated'),
  ('0f000000-0000-4000-8000-000000000001', 'sin.empresa.cat@example.test', now(), 'authenticated', 'authenticated');

do $$
begin
  if (select count(*) from public.usuarios) <> 6 then
    raise exception 'FALLO B0: usuarios no sincronizados';
  end if;
end $$;

-- Empresa A
reset role;
select set_config('request.jwt.claims', '{"sub":"0a000000-0000-4000-8000-000000000001","role":"authenticated"}', true);
set local role authenticated;
select public.crear_empresa(
  'a0000001-0000-4000-8000-000000000001',
  'Empresa A Catalogo',
  'a1000001-0000-4000-8000-000000000001',
  'a1000001-0000-4000-8000-000000000002',
  'a3000001-0000-4000-8000-000000000001',
  'Ana Admin'
);

-- Empresa B
reset role;
select set_config('request.jwt.claims', '{"sub":"0b000000-0000-4000-8000-000000000001","role":"authenticated"}', true);
set local role authenticated;
select public.crear_empresa(
  'b0000001-0000-4000-8000-000000000001',
  'Empresa B Catalogo',
  'b1000001-0000-4000-8000-000000000001',
  'b1000001-0000-4000-8000-000000000002',
  'b3000001-0000-4000-8000-000000000001',
  'Beto Admin'
);

-- Miembros de Empresa A: vendedor y dos almaceneros (uno con Ver costos)
reset role;
select set_config('request.jwt.claims', '{"sub":"0a000000-0000-4000-8000-000000000001","role":"authenticated"}', true);
set local role authenticated;
insert into public.miembros_empresa (id, empresa_id, correo, nombre, rol, ubicacion_principal_id) values
  ('a3000001-0000-4000-8000-000000000002', 'a0000001-0000-4000-8000-000000000001',
   'vendedor.cat@example.test', 'Vero Vendedora', 'vendedor', 'a1000001-0000-4000-8000-000000000002'),
  ('a3000001-0000-4000-8000-000000000003', 'a0000001-0000-4000-8000-000000000001',
   'almacenero.cat@example.test', 'Alma Almacenera', 'almacenero', 'a1000001-0000-4000-8000-000000000001'),
  ('a3000001-0000-4000-8000-000000000004', 'a0000001-0000-4000-8000-000000000001',
   'almacenero2.cat@example.test', 'Alba Almacenera', 'almacenero', 'a1000001-0000-4000-8000-000000000001');
update public.miembros_empresa set ver_costos = true
where id = 'a3000001-0000-4000-8000-000000000004';

do $$
begin
  if not exists (
    select 1 from public.miembros_empresa
    where id = 'a3000001-0000-4000-8000-000000000002'
      and usuario_id = '0c000000-0000-4000-8000-000000000001'
      and rol = 'vendedor' and not ver_costos and vender
  ) then
    raise exception 'FALLO B0: vendedor mal configurado';
  end if;
  if not exists (
    select 1 from public.miembros_empresa
    where id = 'a3000001-0000-4000-8000-000000000003'
      and usuario_id = '0d000000-0000-4000-8000-000000000001'
      and rol = 'almacenero' and not ver_costos and not vender
  ) then
    raise exception 'FALLO B0: almacenero 1 mal configurado';
  end if;
  if not exists (
    select 1 from public.miembros_empresa
    where id = 'a3000001-0000-4000-8000-000000000004'
      and usuario_id = '0e000000-0000-4000-8000-000000000001'
      and rol = 'almacenero' and ver_costos and not vender
  ) then
    raise exception 'FALLO B0: almacenero 2 mal configurado';
  end if;
end $$;

-- Empresa B: datos base (categoria, proveedor, producto, precio, costo, boton, posicion)
reset role;
select set_config('request.jwt.claims', '{"sub":"0b000000-0000-4000-8000-000000000001","role":"authenticated"}', true);
set local role authenticated;
do $$
begin
  insert into public.categorias (id, empresa_id, nombre)
  values ('b4000001-0000-4000-8000-000000000001', 'b0000001-0000-4000-8000-000000000001', 'Bebidas');

  insert into public.proveedores (id, empresa_id, nombre, celular)
  values ('b4100001-0000-4000-8000-000000000001', 'b0000001-0000-4000-8000-000000000001', 'Proveedor B', '79990001');

  insert into public.productos
    (id, empresa_id, nombre, sku, codigo_barras, categoria_id, proveedor_id)
  values (
    'b5000001-0000-4000-8000-000000000001',
    'b0000001-0000-4000-8000-000000000001',
    'Producto B',
    'SKU-B',
    '12345678',
    'b4000001-0000-4000-8000-000000000001',
    'b4100001-0000-4000-8000-000000000001'
  );

  insert into public.producto_costos (empresa_id, producto_id, costo_centavos)
  values ('b0000001-0000-4000-8000-000000000001', 'b5000001-0000-4000-8000-000000000001', 400);

  insert into public.producto_precios (id, empresa_id, producto_id, desde, precio_micros)
  values (
    'b6000001-0000-4000-8000-000000000001',
    'b0000001-0000-4000-8000-000000000001',
    'b5000001-0000-4000-8000-000000000001',
    1,
    777000
  );

  insert into public.producto_venta_rapida (id, empresa_id, producto_id, etiqueta, cantidad, orden)
  values (
    'b7000001-0000-4000-8000-000000000001',
    'b0000001-0000-4000-8000-000000000001',
    'b5000001-0000-4000-8000-000000000001',
    'B3',
    3,
    0
  );

  insert into public.producto_posiciones (id, empresa_id, producto_id, ubicacion_id, posicion)
  values (
    'b8000001-0000-4000-8000-000000000001',
    'b0000001-0000-4000-8000-000000000001',
    'b5000001-0000-4000-8000-000000000001',
    'b1000001-0000-4000-8000-000000000002',
    'B1'
  );

  if (select count(*) from public.productos) <> 1
     or (select count(*) from public.producto_precios) <> 1
     or (select count(*) from public.producto_costos) <> 1
     or (select count(*) from public.producto_venta_rapida) <> 1
     or (select count(*) from public.producto_posiciones) <> 1 then
    raise exception 'FALLO B0: datos base de Empresa B';
  end if;
end $$;

-- ============================================================
-- B1: categorias y proveedores (administrador)
-- ============================================================
reset role;
select set_config('request.jwt.claims', '{"sub":"0a000000-0000-4000-8000-000000000001","role":"authenticated"}', true);
set local role authenticated;
do $$
declare
  v integer;
begin
  insert into public.categorias (id, empresa_id, nombre)
  values ('a4000001-0000-4000-8000-000000000001', 'a0000001-0000-4000-8000-000000000001', '  Bebidas  ');
  if (select nombre from public.categorias where id = 'a4000001-0000-4000-8000-000000000001') <> 'Bebidas' then
    raise exception 'FALLO B1: nombre de categoria sin recortar';
  end if;

  insert into public.categorias (id, empresa_id, nombre) values
    ('a4000001-0000-4000-8000-000000000002', 'a0000001-0000-4000-8000-000000000001', 'Lacteos'),
    ('a4000001-0000-4000-8000-000000000003', 'a0000001-0000-4000-8000-000000000001', 'Cafe'),
    ('a4000001-0000-4000-8000-000000000006', 'a0000001-0000-4000-8000-000000000001', 'Temporal'),
    ('a4000001-0000-4000-8000-000000000008', 'a0000001-0000-4000-8000-000000000001', 'Referencia');

  insert into public.categorias (id, empresa_id, categoria_padre_id, nombre) values
    ('a4000001-0000-4000-8000-000000000004', 'a0000001-0000-4000-8000-000000000001',
     'a4000001-0000-4000-8000-000000000001', 'Gaseosas'),
    ('a4000001-0000-4000-8000-000000000005', 'a0000001-0000-4000-8000-000000000001',
     'a4000001-0000-4000-8000-000000000002', 'GASEOSAS'),
    ('a4000001-0000-4000-8000-000000000007', 'a0000001-0000-4000-8000-000000000001',
     'a4000001-0000-4000-8000-000000000006', 'Sub temporal'),
    ('a4000001-0000-4000-8000-000000000009', 'a0000001-0000-4000-8000-000000000001',
     'a4000001-0000-4000-8000-000000000008', 'Sub referencia');

  -- nombre duplicado en raiz ignorando mayusculas y tildes
  begin
    insert into public.categorias (id, empresa_id, nombre)
    values ('a4000001-0000-4000-8000-00000000000a', 'a0000001-0000-4000-8000-000000000001', 'bebidas');
    raise exception 'FALLO B1: permitio categoria raiz duplicada';
  exception when unique_violation then
    null;
  end;
  begin
    insert into public.categorias (id, empresa_id, nombre)
    values ('a4000001-0000-4000-8000-00000000000a', 'a0000001-0000-4000-8000-000000000001', 'CAFÉ');
    raise exception 'FALLO B1: permitio duplicado con tilde';
  exception when unique_violation then
    null;
  end;
  begin
    insert into public.categorias (id, empresa_id, categoria_padre_id, nombre)
    values ('a4000001-0000-4000-8000-00000000000a', 'a0000001-0000-4000-8000-000000000001',
     'a4000001-0000-4000-8000-000000000001', 'gaseosas');
    raise exception 'FALLO B1: permitio subcategoria duplicada';
  exception when unique_violation then
    null;
  end;
  -- tercer nivel no permitido
  begin
    insert into public.categorias (id, empresa_id, categoria_padre_id, nombre)
    values ('a4000001-0000-4000-8000-00000000000a', 'a0000001-0000-4000-8000-000000000001',
     'a4000001-0000-4000-8000-000000000004', 'Tercer nivel');
    raise exception 'FALLO B1: permitio tercer nivel';
  exception when check_violation then
    null;
  end;
  -- no puede ser su propia madre
  begin
    insert into public.categorias (id, empresa_id, categoria_padre_id, nombre)
    values ('a4000001-0000-4000-8000-00000000000a', 'a0000001-0000-4000-8000-000000000001',
     'a4000001-0000-4000-8000-00000000000a', 'Ciclo');
    raise exception 'FALLO B1: permitio categoria ciclica';
  exception when check_violation then
    null;
  end;
  -- madre de otra empresa
  begin
    insert into public.categorias (id, empresa_id, categoria_padre_id, nombre)
    values ('a4000001-0000-4000-8000-00000000000a', 'a0000001-0000-4000-8000-000000000001',
     'b4000001-0000-4000-8000-000000000001', 'Hija de B');
    raise exception 'FALLO B1: permitio madre de otra empresa';
  exception when check_violation then
    null;
  end;

  -- desactivar categoria oculta subcategorias sin cambiarles el estado
  update public.categorias set activa = false
  where id = 'a4000001-0000-4000-8000-000000000006';
  if not exists (
    select 1 from public.categorias
    where id = 'a4000001-0000-4000-8000-000000000006'
      and not activa
      and desactivado_por = '0a000000-0000-4000-8000-000000000001'
      and desactivado_en is not null
      and reactivado_en is null
      and reactivado_por is null
  ) then
    raise exception 'FALLO B1: auditoria de desactivacion de categoria';
  end if;
  if not exists (
    select 1 from public.categorias
    where id = 'a4000001-0000-4000-8000-000000000007' and activa
  ) then
    raise exception 'FALLO B1: desactivar madre cambio el estado de la hija';
  end if;
  begin
    insert into public.categorias (id, empresa_id, categoria_padre_id, nombre)
    values ('a4000001-0000-4000-8000-00000000000a', 'a0000001-0000-4000-8000-000000000001',
     'a4000001-0000-4000-8000-000000000006', 'Hija de inactiva');
    raise exception 'FALLO B1: permitio hija de categoria inactiva';
  exception when check_violation then
    null;
  end;

  -- madre fija tras alta y duplicado al renombrar
  begin
    update public.categorias set categoria_padre_id = 'a4000001-0000-4000-8000-000000000001'
    where id = 'a4000001-0000-4000-8000-000000000005';
    raise exception 'FALLO B1: padre editable';
  exception when insufficient_privilege then
    null;
  end;
  begin
    update public.categorias set nombre = 'BEBIDAS'
    where id = 'a4000001-0000-4000-8000-000000000002';
    raise exception 'FALLO B1: renombro a nombre duplicado';
  exception when unique_violation then
    null;
  end;
  update public.categorias set nombre = '  Lacteos y derivados  '
  where id = 'a4000001-0000-4000-8000-000000000002';
  if (select nombre from public.categorias where id = 'a4000001-0000-4000-8000-000000000002') <> 'Lacteos y derivados' then
    raise exception 'FALLO B1: no recorto nombre al editar';
  end if;
  begin
    update public.categorias set desactivado_por = '0a000000-0000-4000-8000-000000000001'
    where id = 'a4000001-0000-4000-8000-000000000006';
    raise exception 'FALLO B1: auditoria de categoria editable';
  exception when insufficient_privilege then
    null;
  end;

  -- reactivacion de categoria con auditoria
  update public.categorias set activa = false
  where id = 'a4000001-0000-4000-8000-000000000003';
  update public.categorias set activa = true
  where id = 'a4000001-0000-4000-8000-000000000003';
  if not exists (
    select 1 from public.categorias
    where id = 'a4000001-0000-4000-8000-000000000003'
      and activa
      and reactivado_por = '0a000000-0000-4000-8000-000000000001'
      and reactivado_en is not null
      and desactivado_en is null
      and desactivado_por is null
  ) then
    raise exception 'FALLO B1: auditoria de reactivacion de categoria';
  end if;

  -- proveedores
  insert into public.proveedores
    (id, empresa_id, nombre, celular, nit, persona_contacto, email, direccion, rubro, notas)
  values (
    'a4100001-0000-4000-8000-000000000001',
    'a0000001-0000-4000-8000-000000000001',
    '  Distribuidora Uno  ',
    '  70000001 ',
    '1234567',
    '   ',
    '  PROVEEDOR@EXAMPLE.TEST ',
    '  Calle 1 ',
    '  Alimentos ',
    '  Nota '
  );
  if not exists (
    select 1 from public.proveedores
    where id = 'a4100001-0000-4000-8000-000000000001'
      and nombre = 'Distribuidora Uno'
      and celular = '70000001'
      and nit = '1234567'
      and persona_contacto is null
      and email = 'proveedor@example.test'
      and direccion = 'Calle 1'
      and rubro = 'Alimentos'
      and notas = 'Nota'
      and activo
  ) then
    raise exception 'FALLO B1: normalizacion de proveedor';
  end if;

  insert into public.proveedores (id, empresa_id, nombre, celular, nit) values
    ('a4100001-0000-4000-8000-000000000002', 'a0000001-0000-4000-8000-000000000001', 'Distribuidora Dos', '70000002', '1234567'),
    ('a4100001-0000-4000-8000-000000000003', 'a0000001-0000-4000-8000-000000000001', 'Proveedor Referencia', '70000003', null),
    ('a4100001-0000-4000-8000-000000000005', 'a0000001-0000-4000-8000-000000000001', 'Proveedor Inactivo', '70000005', null);

  begin
    insert into public.proveedores (id, empresa_id, celular)
    values ('a4100001-0000-4000-8000-00000000000a', 'a0000001-0000-4000-8000-000000000001', '70000010');
    raise exception 'FALLO B1: acepto proveedor sin nombre';
  exception when not_null_violation then
    null;
  end;
  begin
    insert into public.proveedores (id, empresa_id, nombre)
    values ('a4100001-0000-4000-8000-00000000000a', 'a0000001-0000-4000-8000-000000000001', 'Sin celular');
    raise exception 'FALLO B1: acepto proveedor sin celular';
  exception when not_null_violation then
    null;
  end;
  begin
    insert into public.proveedores (id, empresa_id, nombre, celular)
    values ('a4100001-0000-4000-8000-00000000000a', 'a0000001-0000-4000-8000-000000000001', '   ', '70000011');
    raise exception 'FALLO B1: acepto proveedor con nombre vacio';
  exception when check_violation then
    null;
  end;
  begin
    insert into public.proveedores (id, empresa_id, nombre, celular)
    values ('a4100001-0000-4000-8000-00000000000a', 'a0000001-0000-4000-8000-000000000001', 'Sin celular real', '   ');
    raise exception 'FALLO B1: acepto proveedor con celular vacio';
  exception when check_violation then
    null;
  end;

  -- ciclos de desactivacion y reactivacion de proveedor
  update public.proveedores set activo = false
  where id = 'a4100001-0000-4000-8000-000000000005';
  if not exists (
    select 1 from public.proveedores
    where id = 'a4100001-0000-4000-8000-000000000005'
      and not activo
      and desactivado_por = '0a000000-0000-4000-8000-000000000001'
      and desactivado_en is not null
      and reactivado_en is null
  ) then
    raise exception 'FALLO B1: auditoria de desactivacion de proveedor';
  end if;
  update public.proveedores set activo = true
  where id = 'a4100001-0000-4000-8000-000000000005';
  if not exists (
    select 1 from public.proveedores
    where id = 'a4100001-0000-4000-8000-000000000005'
      and activo
      and reactivado_por = '0a000000-0000-4000-8000-000000000001'
      and reactivado_en is not null
      and desactivado_en is null
      and desactivado_por is null
  ) then
    raise exception 'FALLO B1: auditoria de reactivacion de proveedor';
  end if;
  update public.proveedores set activo = false
  where id = 'a4100001-0000-4000-8000-000000000005';

  update public.proveedores set nombre = '  Distribuidora Uno SA  ', persona_contacto = '  Juan  '
  where id = 'a4100001-0000-4000-8000-000000000001';
  if not exists (
    select 1 from public.proveedores
    where id = 'a4100001-0000-4000-8000-000000000001'
      and nombre = 'Distribuidora Uno SA'
      and persona_contacto = 'Juan'
  ) then
    raise exception 'FALLO B1: edicion de proveedor';
  end if;
  begin
    update public.proveedores set desactivado_por = '0a000000-0000-4000-8000-000000000001'
    where id = 'a4100001-0000-4000-8000-000000000005';
    raise exception 'FALLO B1: auditoria de proveedor editable';
  exception when insufficient_privilege then
    null;
  end;
  begin
    delete from public.proveedores where id = 'a4100001-0000-4000-8000-000000000003';
    raise exception 'FALLO B1: borro proveedor';
  exception when insufficient_privilege then
    null;
  end;
  begin
    delete from public.categorias where id = 'a4000001-0000-4000-8000-000000000008';
    raise exception 'FALLO B1: borro categoria';
  exception when insufficient_privilege then
    null;
  end;

  select count(*) into v from public.proveedores;
  if v <> 4 then
    raise exception 'FALLO B1: proveedores esperados 4, vio %', v;
  end if;
end $$;

-- ============================================================
-- B2: productos y busqueda normalizada (administrador)
-- ============================================================
do $$
declare
  v integer;
  v_unidad text;
begin
  insert into public.productos
    (id, empresa_id, nombre, sku, codigo_barras, categoria_id, subcategoria_id, proveedor_id)
  values (
    'a5000001-0000-4000-8000-000000000001',
    'a0000001-0000-4000-8000-000000000001',
    '  Café Ñandú  ',
    '  SKU-Á  ',
    '12345678',
    'a4000001-0000-4000-8000-000000000001',
    'a4000001-0000-4000-8000-000000000004',
    'a4100001-0000-4000-8000-000000000001'
  );
  if not exists (
    select 1 from public.productos
    where id = 'a5000001-0000-4000-8000-000000000001'
      and nombre = 'Café Ñandú'
      and sku = 'SKU-Á'
      and codigo_barras = '12345678'
      and unidad_medida = 'unidad'
      and not controla_vencimiento
      and stock_minimo is null
      and activo
      and desactivado_en is null
      and desactivado_por is null
      and reactivado_en is null
      and reactivado_por is null
      and nombre_normalizado = 'cafe nandu'
      and busqueda = 'cafe nandu sku-a 12345678'
  ) then
    raise exception 'FALLO B2: producto principal o busqueda normalizada';
  end if;

  if privado.normalizar_texto('  CAFÉ ÑANDÚ ') <> 'cafe nandu' then
    raise exception 'FALLO B2: normalizar_texto';
  end if;
  if not exists (
    select 1 from public.productos
    where empresa_id = 'a0000001-0000-4000-8000-000000000001'
      and nombre_normalizado = privado.normalizar_texto('CAFÉ ÑANDÚ')
  ) then
    raise exception 'FALLO B2: busqueda por nombre normalizado';
  end if;
  if not exists (
    select 1 from public.productos
    where id = 'a5000001-0000-4000-8000-000000000001'
      and to_tsvector('simple', busqueda) @@ plainto_tsquery('simple', 'cafe nandu')
  ) then
    raise exception 'FALLO B2: indice de texto no encuentra nombre';
  end if;

  insert into public.productos
    (id, empresa_id, nombre, sku, codigo_barras, categoria_id, controla_vencimiento, stock_minimo, unidad_medida)
  values (
    'a5000001-0000-4000-8000-000000000002',
    'a0000001-0000-4000-8000-000000000001',
    'Yerba',
    'SKU-B',
    '12345678901234',
    'a4000001-0000-4000-8000-000000000001',
    true,
    5,
    'kg'
  );

  insert into public.productos (id, empresa_id, nombre)
  values ('a5000001-0000-4000-8000-000000000003', 'a0000001-0000-4000-8000-000000000001', 'Producto sin precio');

  insert into public.productos
    (id, empresa_id, nombre, sku, codigo_barras, categoria_id, subcategoria_id, proveedor_id)
  values (
    'a5000001-0000-4000-8000-000000000004',
    'a0000001-0000-4000-8000-000000000001',
    'Producto a desactivar',
    'SKU-INACTIVO',
    '87654321',
    'a4000001-0000-4000-8000-000000000001',
    'a4000001-0000-4000-8000-000000000004',
    'a4100001-0000-4000-8000-000000000001'
  );

  insert into public.productos
    (id, empresa_id, nombre, sku, codigo_barras, categoria_id, subcategoria_id, proveedor_id)
  values (
    'a5000001-0000-4000-8000-000000000005',
    'a0000001-0000-4000-8000-000000000001',
    'Producto con referencias',
    'SKU-REF',
    '55667788',
    'a4000001-0000-4000-8000-000000000008',
    'a4000001-0000-4000-8000-000000000009',
    'a4100001-0000-4000-8000-000000000003'
  );

  -- mismas SKU y codigo de barras que Empresa B: permitido porque son por empresa
  if not exists (
    select 1 from public.productos
    where id = 'a5000001-0000-4000-8000-000000000002'
      and sku = 'SKU-B' and codigo_barras = '12345678901234'
      and controla_vencimiento and stock_minimo = 5 and unidad_medida = 'kg'
  ) then
    raise exception 'FALLO B2: producto alterno';
  end if;

  -- validaciones de campos
  begin
    insert into public.productos (id, empresa_id, nombre)
    values ('a5000001-0000-4000-8000-00000000000b', 'a0000001-0000-4000-8000-000000000001', '   ');
    raise exception 'FALLO B2: acepto nombre vacio';
  exception when check_violation then
    null;
  end;
  begin
    insert into public.productos (id, empresa_id, nombre, sku)
    values ('a5000001-0000-4000-8000-00000000000b', 'a0000001-0000-4000-8000-000000000001', 'Dup SKU', '  sku-b  ');
    raise exception 'FALLO B2: permitio SKU duplicada ignorando mayusculas';
  exception when unique_violation then
    null;
  end;
  begin
    insert into public.productos (id, empresa_id, nombre, codigo_barras)
    values ('a5000001-0000-4000-8000-00000000000b', 'a0000001-0000-4000-8000-000000000001', 'Dup Bar', '12345678');
    raise exception 'FALLO B2: permitio codigo de barras duplicado';
  exception when unique_violation then
    null;
  end;
  begin
    insert into public.productos (id, empresa_id, nombre, codigo_barras)
    values ('a5000001-0000-4000-8000-00000000000b', 'a0000001-0000-4000-8000-000000000001', 'Bar 7', '1234567');
    raise exception 'FALLO B2: acepto codigo de 7 digitos';
  exception when check_violation then
    null;
  end;
  begin
    insert into public.productos (id, empresa_id, nombre, codigo_barras)
    values ('a5000001-0000-4000-8000-00000000000b', 'a0000001-0000-4000-8000-000000000001', 'Bar 15', '123456789012345');
    raise exception 'FALLO B2: acepto codigo de 15 digitos';
  exception when check_violation then
    null;
  end;
  begin
    insert into public.productos (id, empresa_id, nombre, codigo_barras)
    values ('a5000001-0000-4000-8000-00000000000b', 'a0000001-0000-4000-8000-000000000001', 'Bar alpha', '1234ABCD');
    raise exception 'FALLO B2: acepto codigo no numerico';
  exception when check_violation then
    null;
  end;
  begin
    insert into public.productos (id, empresa_id, nombre, unidad_medida)
    values ('a5000001-0000-4000-8000-00000000000b', 'a0000001-0000-4000-8000-000000000001', 'Unidad mala', 'docena');
    raise exception 'FALLO B2: acepto unidad de medida fuera de lista';
  exception when check_violation then
    null;
  end;
  begin
    insert into public.productos (id, empresa_id, nombre, stock_minimo)
    values ('a5000001-0000-4000-8000-00000000000b', 'a0000001-0000-4000-8000-000000000001', 'Stock negativo', -1);
    raise exception 'FALLO B2: acepto stock minimo negativo';
  exception when check_violation then
    null;
  end;

  -- categoria sin subcategoria permitida; subcategoria exige categoria y coherencia
  begin
    insert into public.productos (id, empresa_id, nombre, subcategoria_id)
    values ('a5000001-0000-4000-8000-00000000000b', 'a0000001-0000-4000-8000-000000000001',
     'Sub sin categoria', 'a4000001-0000-4000-8000-000000000004');
    raise exception 'FALLO B2: acepto subcategoria sin categoria';
  exception when check_violation then
    null;
  end;
  begin
    insert into public.productos (id, empresa_id, nombre, categoria_id, subcategoria_id)
    values ('a5000001-0000-4000-8000-00000000000b', 'a0000001-0000-4000-8000-000000000001',
     'Sub ajena', 'a4000001-0000-4000-8000-000000000002', 'a4000001-0000-4000-8000-000000000004');
    raise exception 'FALLO B2: acepto subcategoria de otra categoria';
  exception when check_violation then
    null;
  end;
  begin
    insert into public.productos (id, empresa_id, nombre, categoria_id)
    values ('a5000001-0000-4000-8000-00000000000b', 'a0000001-0000-4000-8000-000000000001',
     'Cat inactiva', 'a4000001-0000-4000-8000-000000000006');
    raise exception 'FALLO B2: acepto categoria inactiva en producto nuevo';
  exception when check_violation then
    null;
  end;
  begin
    insert into public.productos (id, empresa_id, nombre, proveedor_id)
    values ('a5000001-0000-4000-8000-00000000000b', 'a0000001-0000-4000-8000-000000000001',
     'Prov inactivo', 'a4100001-0000-4000-8000-000000000005');
    raise exception 'FALLO B2: acepto proveedor inactivo en producto nuevo';
  exception when check_violation then
    null;
  end;
  begin
    insert into public.productos (id, empresa_id, nombre, categoria_id)
    values ('a5000001-0000-4000-8000-00000000000b', 'a0000001-0000-4000-8000-000000000001',
     'Cat de B', 'b4000001-0000-4000-8000-000000000001');
    raise exception 'FALLO B2: acepto categoria de otra empresa';
  exception when check_violation then
    null;
  end;
  begin
    insert into public.productos (id, empresa_id, nombre, proveedor_id)
    values ('a5000001-0000-4000-8000-00000000000b', 'a0000001-0000-4000-8000-000000000001',
     'Prov de B', 'b4100001-0000-4000-8000-000000000001');
    raise exception 'FALLO B2: acepto proveedor de otra empresa';
  exception when check_violation then
    null;
  end;

  -- referencias existentes se conservan al desactivar categoria y proveedor
  update public.categorias set activa = false
  where id = 'a4000001-0000-4000-8000-000000000008';
  update public.proveedores set activo = false
  where id = 'a4100001-0000-4000-8000-000000000003';
  update public.productos set nombre = '  Té Verde  '
  where id = 'a5000001-0000-4000-8000-000000000005';
  if not exists (
    select 1 from public.productos
    where id = 'a5000001-0000-4000-8000-000000000005'
      and nombre = 'Té Verde'
      and nombre_normalizado = 'te verde'
      and categoria_id = 'a4000001-0000-4000-8000-000000000008'
      and subcategoria_id = 'a4000001-0000-4000-8000-000000000009'
      and proveedor_id = 'a4100001-0000-4000-8000-000000000003'
  ) then
    raise exception 'FALLO B2: producto existente perdio referencias inactivas';
  end if;
  begin
    update public.productos set categoria_id = 'a4000001-0000-4000-8000-000000000006'
    where id = 'a5000001-0000-4000-8000-000000000001';
    raise exception 'FALLO B2: reasigno categoria inactiva';
  exception when check_violation then
    null;
  end;
  begin
    update public.productos set subcategoria_id = 'a4000001-0000-4000-8000-000000000005'
    where id = 'a5000001-0000-4000-8000-000000000001';
    raise exception 'FALLO B2: reasigno subcategoria ajena';
  exception when check_violation then
    null;
  end;
  begin
    update public.productos set proveedor_id = 'a4100001-0000-4000-8000-000000000005'
    where id = 'a5000001-0000-4000-8000-000000000001';
    raise exception 'FALLO B2: reasigno proveedor inactivo';
  exception when check_violation then
    null;
  end;
  begin
    update public.productos set subcategoria_id = 'a4000001-0000-4000-8000-000000000004'
    where id = 'a5000001-0000-4000-8000-000000000003';
    raise exception 'FALLO B2: asigne subcategoria a producto sin categoria';
  exception when check_violation then
    null;
  end;

  -- desactivar y reactivar productos con auditoria
  update public.productos set activo = false
  where id = 'a5000001-0000-4000-8000-000000000004';
  if not exists (
    select 1 from public.productos
    where id = 'a5000001-0000-4000-8000-000000000004'
      and not activo
      and desactivado_por = '0a000000-0000-4000-8000-000000000001'
      and desactivado_en is not null
      and reactivado_en is null
      and reactivado_por is null
  ) then
    raise exception 'FALLO B2: auditoria de desactivacion de producto';
  end if;
  update public.productos set activo = true
  where id = 'a5000001-0000-4000-8000-000000000004';
  if not exists (
    select 1 from public.productos
    where id = 'a5000001-0000-4000-8000-000000000004'
      and activo
      and reactivado_por = '0a000000-0000-4000-8000-000000000001'
      and reactivado_en is not null
      and desactivado_en is null
      and desactivado_por is null
  ) then
    raise exception 'FALLO B2: auditoria de reactivacion de producto';
  end if;
  update public.productos set activo = false
  where id = 'a5000001-0000-4000-8000-000000000004';

  -- SKU y codigo de barras reservados en producto desactivado
  begin
    insert into public.productos (id, empresa_id, nombre, sku)
    values ('a5000001-0000-4000-8000-00000000000b', 'a0000001-0000-4000-8000-000000000001', 'SKU reservada', '  sku-inactivo  ');
    raise exception 'FALLO B2: reutilizo SKU de producto inactivo';
  exception when unique_violation then
    null;
  end;
  begin
    insert into public.productos (id, empresa_id, nombre, codigo_barras)
    values ('a5000001-0000-4000-8000-00000000000b', 'a0000001-0000-4000-8000-000000000001', 'Bar reservado', '87654321');
    raise exception 'FALLO B2: reutilizo codigo de barras de producto inactivo';
  exception when unique_violation then
    null;
  end;

  -- unidades de medida validas
  foreach v_unidad in array array['unidad', 'caja', 'paquete', 'kg', 'litro', 'metro'] loop
    update public.productos set unidad_medida = v_unidad
    where id = 'a5000001-0000-4000-8000-000000000003';
    if (select unidad_medida from public.productos where id = 'a5000001-0000-4000-8000-000000000003') <> v_unidad then
      raise exception 'FALLO B2: unidad valida rechazada %', v_unidad;
    end if;
  end loop;

  -- stock minimo nulo usa el de la empresa y cambia con el
  update public.empresas set stock_minimo_por_defecto = 7
  where id = 'a0000001-0000-4000-8000-000000000001';
  if (select coalesce(p.stock_minimo, e.stock_minimo_por_defecto)
      from public.productos p join public.empresas e on e.id = p.empresa_id
      where p.id = 'a5000001-0000-4000-8000-000000000001') <> 7 then
    raise exception 'FALLO B2: stock minimo de empresa no aplicado';
  end if;
  if (select coalesce(p.stock_minimo, e.stock_minimo_por_defecto)
      from public.productos p join public.empresas e on e.id = p.empresa_id
      where p.id = 'a5000001-0000-4000-8000-000000000002') <> 5 then
    raise exception 'FALLO B2: stock minimo propio alterado';
  end if;
  update public.empresas set stock_minimo_por_defecto = 9
  where id = 'a0000001-0000-4000-8000-000000000001';
  if (select coalesce(p.stock_minimo, e.stock_minimo_por_defecto)
      from public.productos p join public.empresas e on e.id = p.empresa_id
      where p.id = 'a5000001-0000-4000-8000-000000000001') <> 9 then
    raise exception 'FALLO B2: stock minimo de empresa no dinamico';
  end if;

  -- foto_ruta canonica: una sola ruta exacta por producto, sin extension
  update public.productos
  set foto_ruta = 'a0000001-0000-4000-8000-000000000001/a5000001-0000-4000-8000-000000000001/foto'
  where id = 'a5000001-0000-4000-8000-000000000001';
  begin
    update public.productos set foto_ruta = 'otra/foto'
    where id = 'a5000001-0000-4000-8000-000000000001';
    raise exception 'FALLO B2: acepto ruta de foto invalida';
  exception when check_violation then
    null;
  end;
  begin
    update public.productos set foto_ruta = 'a0000001-0000-4000-8000-000000000001/a5000001-0000-4000-8000-000000000001/foto.jpg'
    where id = 'a5000001-0000-4000-8000-000000000001';
    raise exception 'FALLO B2: acepto extension en ruta de foto';
  exception when check_violation then
    null;
  end;
  if (select foto_ruta from public.productos where id = 'a5000001-0000-4000-8000-000000000001')
     <> 'a0000001-0000-4000-8000-000000000001/a5000001-0000-4000-8000-000000000001/foto' then
    raise exception 'FALLO B2: foto_ruta valida no persistio';
  end if;
  begin
    update public.productos set nombre_normalizado = 'hackeado'
    where id = 'a5000001-0000-4000-8000-000000000001';
    raise exception 'FALLO B2: columna generada editable';
  exception when generated_always then
    null;
  end;

  select count(*) into v from public.productos;
  if v <> 5 then
    raise exception 'FALLO B2: productos esperados 5, vio %', v;
  end if;
end $$;

-- ============================================================
-- B3: costo, niveles de precio, botones y posiciones (administrador)
-- ============================================================
do $$
begin
  insert into public.producto_costos (empresa_id, producto_id, costo_centavos)
  values ('a0000001-0000-4000-8000-000000000001', 'a5000001-0000-4000-8000-000000000001', 1500);
  if not exists (
    select 1 from public.producto_costos
    where producto_id = 'a5000001-0000-4000-8000-000000000001'
      and empresa_id = 'a0000001-0000-4000-8000-000000000001'
      and costo_centavos = 1500
      and actualizado_por = '0a000000-0000-4000-8000-000000000001'
      and actualizado_en is not null
  ) then
    raise exception 'FALLO B3: costo inicial o auditoria';
  end if;
  begin
    insert into public.producto_costos (empresa_id, producto_id, costo_centavos)
    values ('a0000001-0000-4000-8000-000000000001', 'a5000001-0000-4000-8000-000000000001', 100);
    raise exception 'FALLO B3: permitio dos costos por producto';
  exception when unique_violation then
    null;
  end;
  begin
    insert into public.producto_costos (empresa_id, producto_id, costo_centavos)
    values ('a0000001-0000-4000-8000-000000000001', 'a5000001-0000-4000-8000-000000000002', -1);
    raise exception 'FALLO B3: acepto costo negativo';
  exception when check_violation then
    null;
  end;
  insert into public.producto_costos (empresa_id, producto_id, costo_centavos)
  values ('a0000001-0000-4000-8000-000000000001', 'a5000001-0000-4000-8000-000000000002', 2500);
  update public.producto_costos set costo_centavos = 1800
  where producto_id = 'a5000001-0000-4000-8000-000000000001';
  if not exists (
    select 1 from public.producto_costos
    where producto_id = 'a5000001-0000-4000-8000-000000000001'
      and costo_centavos = 1800
      and actualizado_por = '0a000000-0000-4000-8000-000000000001'
  ) then
    raise exception 'FALLO B3: actualizacion de costo';
  end if;
  begin
    update public.producto_costos set actualizado_por = '0a000000-0000-4000-8000-000000000001'
    where producto_id = 'a5000001-0000-4000-8000-000000000001';
    raise exception 'FALLO B3: auditoria de costo editable';
  exception when insufficient_privilege then
    null;
  end;
  begin
    delete from public.producto_costos where producto_id = 'a5000001-0000-4000-8000-000000000001';
    raise exception 'FALLO B3: borro costo';
  exception when insufficient_privilege then
    null;
  end;

  -- precios: sin nivel 1 no se permiten niveles
  begin
    insert into public.producto_precios (id, empresa_id, producto_id, desde, precio_micros)
    values ('a6000001-0000-4000-8000-00000000000b', 'a0000001-0000-4000-8000-000000000001',
     'a5000001-0000-4000-8000-000000000003', 2, 500000);
    raise exception 'FALLO B3: acepto precio sin nivel 1';
  exception when check_violation then
    null;
  end;
  begin
    insert into public.producto_precios (id, empresa_id, producto_id, desde, precio_micros)
    values ('a6000001-0000-4000-8000-00000000000b', 'a0000001-0000-4000-8000-000000000001',
     'a5000001-0000-4000-8000-000000000003', 0, 500000);
    raise exception 'FALLO B3: acepto desde 0';
  exception when check_violation then
    null;
  end;
  begin
    insert into public.producto_precios (id, empresa_id, producto_id, desde, precio_micros)
    values ('a6000001-0000-4000-8000-00000000000b', 'a0000001-0000-4000-8000-000000000001',
     'a5000001-0000-4000-8000-000000000003', 1, 0);
    raise exception 'FALLO B3: acepto precio 0';
  exception when check_violation then
    null;
  end;
  begin
    insert into public.producto_precios (id, empresa_id, producto_id, desde, precio_micros)
    values ('a6000001-0000-4000-8000-00000000000b', 'a0000001-0000-4000-8000-000000000001',
     'a5000001-0000-4000-8000-000000000003', 1, -5);
    raise exception 'FALLO B3: acepto precio negativo';
  exception when check_violation then
    null;
  end;

  -- insercion multi-fila del nivel 1 y 12 en una sentencia
  insert into public.producto_precios (id, empresa_id, producto_id, desde, precio_micros) values
    ('a6000001-0000-4000-8000-000000000005', 'a0000001-0000-4000-8000-000000000001',
     'a5000001-0000-4000-8000-000000000003', 1, 500000),
    ('a6000001-0000-4000-8000-000000000006', 'a0000001-0000-4000-8000-000000000001',
     'a5000001-0000-4000-8000-000000000003', 12, 450000);
  if (select count(*) from public.producto_precios where producto_id = 'a5000001-0000-4000-8000-000000000003') <> 2 then
    raise exception 'FALLO B3: insercion multi-fila de precios';
  end if;
  begin
    insert into public.producto_precios (id, empresa_id, producto_id, desde, precio_micros)
    values ('a6000001-0000-4000-8000-00000000000b', 'a0000001-0000-4000-8000-000000000001',
     'a5000001-0000-4000-8000-000000000003', 1, 400000);
    raise exception 'FALLO B3: permitio desde duplicado';
  exception when unique_violation then
    null;
  end;
  begin
    delete from public.producto_precios where id = 'a6000001-0000-4000-8000-000000000005';
    raise exception 'FALLO B3: permitio borrar nivel 1 con otros niveles';
  exception when check_violation then
    null;
  end;
  delete from public.producto_precios where id = 'a6000001-0000-4000-8000-000000000006';
  delete from public.producto_precios where id = 'a6000001-0000-4000-8000-000000000005';
  if exists (select 1 from public.producto_precios where producto_id = 'a5000001-0000-4000-8000-000000000003') then
    raise exception 'FALLO B3: producto sin precio conservo niveles';
  end if;

  -- precios finales para pruebas de roles
  insert into public.producto_precios (id, empresa_id, producto_id, desde, precio_micros) values
    ('a6000001-0000-4000-8000-000000000001', 'a0000001-0000-4000-8000-000000000001',
     'a5000001-0000-4000-8000-000000000001', 1, 1000000),
    ('a6000001-0000-4000-8000-000000000002', 'a0000001-0000-4000-8000-000000000001',
     'a5000001-0000-4000-8000-000000000001', 6, 900000),
    ('a6000001-0000-4000-8000-000000000003', 'a0000001-0000-4000-8000-000000000001',
     'a5000001-0000-4000-8000-000000000002', 1, 500000),
    ('a6000001-0000-4000-8000-000000000004', 'a0000001-0000-4000-8000-000000000001',
     'a5000001-0000-4000-8000-000000000004', 1, 300000);

  update public.producto_precios set precio_micros = 850000
  where id = 'a6000001-0000-4000-8000-000000000002';
  begin
    update public.producto_precios set desde = 2
    where id = 'a6000001-0000-4000-8000-000000000003';
    raise exception 'FALLO B3: permitio quitar nivel 1 actualizando';
  exception when check_violation then
    null;
  end;
  begin
    delete from public.producto_precios where id = 'a6000001-0000-4000-8000-000000000001';
    raise exception 'FALLO B3: permitio borrar nivel 1 de producto con nivel 6';
  exception when check_violation then
    null;
  end;
  if not exists (
    select 1 from public.producto_precios
    where id = 'a6000001-0000-4000-8000-000000000002' and precio_micros = 850000
  ) then
    raise exception 'FALLO B3: precio actualizado no persistio';
  end if;

  -- botones de venta rapida y posiciones: el administrador escribe
  insert into public.producto_venta_rapida (id, empresa_id, producto_id, etiqueta, cantidad, orden)
  values ('a7000001-0000-4000-8000-000000000003', 'a0000001-0000-4000-8000-000000000001',
   'a5000001-0000-4000-8000-000000000002', '  Docena  ', 12, 0);
  update public.producto_venta_rapida set etiqueta = 'Docena', cantidad = 10, orden = 1
  where id = 'a7000001-0000-4000-8000-000000000003';
  delete from public.producto_venta_rapida where id = 'a7000001-0000-4000-8000-000000000003';

  insert into public.producto_posiciones (id, empresa_id, producto_id, ubicacion_id, posicion)
  values ('a8000001-0000-4000-8000-000000000005', 'a0000001-0000-4000-8000-000000000001',
   'a5000001-0000-4000-8000-000000000002', 'a1000001-0000-4000-8000-000000000001', '  Estante B  ');
  update public.producto_posiciones set posicion = 'Estante C'
  where id = 'a8000001-0000-4000-8000-000000000005';
  delete from public.producto_posiciones where id = 'a8000001-0000-4000-8000-000000000005';
end $$;

-- ============================================================
-- B4: almacenero sin Ver costos
-- ============================================================
reset role;
select set_config('request.jwt.claims', '{"sub":"0d000000-0000-4000-8000-000000000001","role":"authenticated"}', true);
set local role authenticated;
do $$
declare
  v integer;
begin
  if not privado.puede_gestionar_catalogo('a0000001-0000-4000-8000-000000000001')
     or privado.puede_gestionar_catalogo('b0000001-0000-4000-8000-000000000001')
     or privado.tiene_permiso_ver_costos('a0000001-0000-4000-8000-000000000001') then
    raise exception 'FALLO B4: helpers del almacenero';
  end if;

  insert into public.productos
    (id, empresa_id, nombre, descripcion, sku, codigo_barras, categoria_id, subcategoria_id,
     proveedor_id, controla_vencimiento, stock_minimo, marca, notas, unidad_medida)
  values (
    'a5000001-0000-4000-8000-000000000006',
    'a0000001-0000-4000-8000-000000000001',
    '  Galleta  ',
    '  Rica  ',
    'ALM-1',
    '22334455',
    'a4000001-0000-4000-8000-000000000001',
    'a4000001-0000-4000-8000-000000000004',
    'a4100001-0000-4000-8000-000000000001',
    true,
    2,
    'Marca A',
    'Notas A',
    'paquete'
  );
  if not exists (
    select 1 from public.productos
    where id = 'a5000001-0000-4000-8000-000000000006'
      and nombre = 'Galleta'
      and descripcion = 'Rica'
      and sku = 'ALM-1'
      and unidad_medida = 'paquete'
      and controla_vencimiento
      and stock_minimo = 2
      and activo
      and desactivado_en is null
  ) then
    raise exception 'FALLO B4: alta de producto por almacenero';
  end if;

  begin
    insert into public.productos (id, empresa_id, nombre, activo)
    values ('a5000001-0000-4000-8000-00000000000b', 'a0000001-0000-4000-8000-000000000001', 'Con activo', false);
    raise exception 'FALLO B4: almacenero inserto columna activo';
  exception when insufficient_privilege then
    null;
  end;

  update public.productos set
    nombre = '  Galleta Edicion  ',
    descripcion = '',
    marca = null,
    notas = '  ',
    stock_minimo = 4,
    unidad_medida = 'metro',
    codigo_barras = '33445566',
    proveedor_id = 'a4100001-0000-4000-8000-000000000002',
    categoria_id = 'a4000001-0000-4000-8000-000000000001',
    subcategoria_id = null
  where id = 'a5000001-0000-4000-8000-000000000006';
  get diagnostics v = row_count;
  if v <> 1 then
    raise exception 'FALLO B4: almacenero no edito producto';
  end if;
  if not exists (
    select 1 from public.productos
    where id = 'a5000001-0000-4000-8000-000000000006'
      and nombre = 'Galleta Edicion'
      and descripcion is null
      and marca is null
      and notas is null
      and stock_minimo = 4
      and unidad_medida = 'metro'
      and codigo_barras = '33445566'
      and proveedor_id = 'a4100001-0000-4000-8000-000000000002'
      and subcategoria_id is null
  ) then
    raise exception 'FALLO B4: edicion de producto por almacenero';
  end if;

  begin
    update public.productos set activo = false
    where id = 'a5000001-0000-4000-8000-000000000006';
    raise exception 'FALLO B4: almacenero desactivo producto';
  exception when check_violation then
    null;
  end;
  begin
    update public.productos set activo = true
    where id = 'a5000001-0000-4000-8000-000000000004';
    raise exception 'FALLO B4: almacenero reactivo producto';
  exception when check_violation then
    null;
  end;
  begin
    update public.productos set controla_vencimiento = false
    where id = 'a5000001-0000-4000-8000-000000000006';
    raise exception 'FALLO B4: almacenero apago controla vencimiento';
  exception when check_violation then
    null;
  end;
  update public.productos set controla_vencimiento = true
  where id = 'a5000001-0000-4000-8000-000000000003';
  if not exists (
    select 1 from public.productos
    where id = 'a5000001-0000-4000-8000-000000000003' and controla_vencimiento
  ) then
    raise exception 'FALLO B4: almacenero no pudo activar controla vencimiento';
  end if;
  begin
    update public.productos set controla_vencimiento = false
    where id = 'a5000001-0000-4000-8000-000000000003';
    raise exception 'FALLO B4: almacenero apago controla recien activado';
  exception when check_violation then
    null;
  end;
  begin
    update public.productos set desactivado_por = '0d000000-0000-4000-8000-000000000001'
    where id = 'a5000001-0000-4000-8000-000000000006';
    raise exception 'FALLO B4: almacenero edito auditoria';
  exception when insufficient_privilege then
    null;
  end;
  begin
    update public.productos set sku = 'SKU-B'
    where id = 'a5000001-0000-4000-8000-000000000006';
    raise exception 'FALLO B4: almacenero duplico SKU';
  exception when unique_violation then
    null;
  end;
  begin
    delete from public.productos where id = 'a5000001-0000-4000-8000-000000000006';
    raise exception 'FALLO B4: almacenero borro producto';
  exception when insufficient_privilege then
    null;
  end;

  -- costo: sin Ver costos no lee ni edita
  if (select count(*) from public.producto_costos) <> 0 then
    raise exception 'FALLO B4: almacenero sin permiso leyo costos';
  end if;
  update public.producto_costos set costo_centavos = 9999
  where producto_id = 'a5000001-0000-4000-8000-000000000001';
  get diagnostics v = row_count;
  if v <> 0 then
    raise exception 'FALLO B4: almacenero sin permiso edito costo';
  end if;
  begin
    insert into public.producto_costos (empresa_id, producto_id, costo_centavos)
    values ('a0000001-0000-4000-8000-000000000001', 'a5000001-0000-4000-8000-000000000006', 100);
    raise exception 'FALLO B4: almacenero inserto costo';
  exception when insufficient_privilege then
    null;
  end;

  -- precios: lectura propia, escritura denegada
  select count(*) into v from public.producto_precios;
  if v <> 4 then
    raise exception 'FALLO B4: almacenero debe ver 4 precios, vio %', v;
  end if;
  begin
    insert into public.producto_precios (id, empresa_id, producto_id, desde, precio_micros)
    values ('a6000001-0000-4000-8000-00000000000b', 'a0000001-0000-4000-8000-000000000001',
     'a5000001-0000-4000-8000-000000000006', 1, 100000);
    raise exception 'FALLO B4: almacenero inserto precio';
  exception when insufficient_privilege then
    null;
  end;
  update public.producto_precios set precio_micros = 1
  where id = 'a6000001-0000-4000-8000-000000000001';
  get diagnostics v = row_count;
  if v <> 0 then
    raise exception 'FALLO B4: almacenero edito precio';
  end if;
  delete from public.producto_precios where id = 'a6000001-0000-4000-8000-000000000001';
  get diagnostics v = row_count;
  if v <> 0 then
    raise exception 'FALLO B4: almacenero borro precio';
  end if;
end $$;

do $$
declare
  v integer;
begin
  -- categorias y proveedores: alta, edicion, desactivacion y reactivacion
  insert into public.categorias (id, empresa_id, nombre)
  values ('a4000001-0000-4000-8000-00000000000a', 'a0000001-0000-4000-8000-000000000001', '  Categoria Almacenero  ');
  update public.categorias set nombre = 'Categoria Almacenero Editada'
  where id = 'a4000001-0000-4000-8000-00000000000a';
  update public.categorias set activa = false
  where id = 'a4000001-0000-4000-8000-00000000000a';
  if not exists (
    select 1 from public.categorias
    where id = 'a4000001-0000-4000-8000-00000000000a'
      and not activa and desactivado_por = '0d000000-0000-4000-8000-000000000001'
  ) then
    raise exception 'FALLO B4: almacenero desactivo categoria sin auditoria';
  end if;
  update public.categorias set activa = true
  where id = 'a4000001-0000-4000-8000-00000000000a';
  if not exists (
    select 1 from public.categorias
    where id = 'a4000001-0000-4000-8000-00000000000a'
      and activa and reactivado_por = '0d000000-0000-4000-8000-000000000001'
      and desactivado_en is null
  ) then
    raise exception 'FALLO B4: almacenero reactivo categoria sin auditoria';
  end if;
  begin
    insert into public.categorias (id, empresa_id, nombre)
    values ('a4000001-0000-4000-8000-00000000000b', 'b0000001-0000-4000-8000-000000000001', 'Categoria en B');
    raise exception 'FALLO B4: almacenero creo categoria en otra empresa';
  exception when insufficient_privilege then
    null;
  end;
  begin
    delete from public.categorias where id = 'a4000001-0000-4000-8000-00000000000a';
    raise exception 'FALLO B4: almacenero borro categoria';
  exception when insufficient_privilege then
    null;
  end;

  insert into public.proveedores (id, empresa_id, nombre, celular)
  values ('a4100001-0000-4000-8000-000000000004', 'a0000001-0000-4000-8000-000000000001', '  Proveedor Almacenero  ', '70000004');
  update public.proveedores set nombre = 'Proveedor Almacenero Editado', celular = '70000044'
  where id = 'a4100001-0000-4000-8000-000000000004';
  update public.proveedores set activo = false
  where id = 'a4100001-0000-4000-8000-000000000004';
  if not exists (
    select 1 from public.proveedores
    where id = 'a4100001-0000-4000-8000-000000000004'
      and not activo and desactivado_por = '0d000000-0000-4000-8000-000000000001'
  ) then
    raise exception 'FALLO B4: almacenero desactivo proveedor sin auditoria';
  end if;
  update public.proveedores set activo = true
  where id = 'a4100001-0000-4000-8000-000000000004';
  if not exists (
    select 1 from public.proveedores
    where id = 'a4100001-0000-4000-8000-000000000004'
      and activo and reactivado_por = '0d000000-0000-4000-8000-000000000001'
      and desactivado_en is null
  ) then
    raise exception 'FALLO B4: almacenero reactivo proveedor sin auditoria';
  end if;
  begin
    insert into public.proveedores (id, empresa_id, nombre, celular)
    values ('a4100001-0000-4000-8000-00000000000b', 'b0000001-0000-4000-8000-000000000001', 'Proveedor B mal', '70000099');
    raise exception 'FALLO B4: almacenero creo proveedor en otra empresa';
  exception when insufficient_privilege then
    null;
  end;
  begin
    delete from public.proveedores where id = 'a4100001-0000-4000-8000-000000000004';
    raise exception 'FALLO B4: almacenero borro proveedor';
  exception when insufficient_privilege then
    null;
  end;

  -- botones de venta rapida
  insert into public.producto_venta_rapida (id, empresa_id, producto_id, etiqueta, cantidad, orden) values
    ('a7000001-0000-4000-8000-000000000001', 'a0000001-0000-4000-8000-000000000001',
     'a5000001-0000-4000-8000-000000000001', '  Media docena  ', 6, 1),
    ('a7000001-0000-4000-8000-000000000002', 'a0000001-0000-4000-8000-000000000001',
     'a5000001-0000-4000-8000-000000000006', null, 3, 0);
  if (select etiqueta from public.producto_venta_rapida where id = 'a7000001-0000-4000-8000-000000000001') <> 'Media docena' then
    raise exception 'FALLO B4: etiqueta de boton sin recortar';
  end if;
  begin
    insert into public.producto_venta_rapida (id, empresa_id, producto_id, cantidad)
    values ('a7000001-0000-4000-8000-00000000000b', 'a0000001-0000-4000-8000-000000000001',
     'a5000001-0000-4000-8000-000000000001', 6);
    raise exception 'FALLO B4: permitio boton con cantidad duplicada';
  exception when unique_violation then
    null;
  end;
  update public.producto_venta_rapida set etiqueta = 'Docena', orden = 2
  where id = 'a7000001-0000-4000-8000-000000000001';
  delete from public.producto_venta_rapida where id = 'a7000001-0000-4000-8000-000000000002';
  get diagnostics v = row_count;
  if v <> 1 then
    raise exception 'FALLO B4: almacenero no borro boton';
  end if;

  -- posiciones
  insert into public.producto_posiciones (id, empresa_id, producto_id, ubicacion_id, posicion) values
    ('a8000001-0000-4000-8000-000000000001', 'a0000001-0000-4000-8000-000000000001',
     'a5000001-0000-4000-8000-000000000001', 'a1000001-0000-4000-8000-000000000002', '  Pasillo 1  '),
    ('a8000001-0000-4000-8000-000000000002', 'a0000001-0000-4000-8000-000000000001',
     'a5000001-0000-4000-8000-000000000001', 'a1000001-0000-4000-8000-000000000001', 'Estante A'),
    ('a8000001-0000-4000-8000-000000000003', 'a0000001-0000-4000-8000-000000000001',
     'a5000001-0000-4000-8000-000000000004', 'a1000001-0000-4000-8000-000000000002', 'Oculto'),
    ('a8000001-0000-4000-8000-000000000004', 'a0000001-0000-4000-8000-000000000001',
     'a5000001-0000-4000-8000-000000000003', 'a1000001-0000-4000-8000-000000000001', 'Temp');
  if (select posicion from public.producto_posiciones where id = 'a8000001-0000-4000-8000-000000000001') <> 'Pasillo 1' then
    raise exception 'FALLO B4: posicion sin recortar';
  end if;
  begin
    insert into public.producto_posiciones (id, empresa_id, producto_id, ubicacion_id, posicion)
    values ('a8000001-0000-4000-8000-00000000000b', 'a0000001-0000-4000-8000-000000000001',
     'a5000001-0000-4000-8000-000000000001', 'a1000001-0000-4000-8000-000000000002', 'Duplicada');
    raise exception 'FALLO B4: permitio posicion duplicada producto-ubicacion';
  exception when unique_violation then
    null;
  end;
  update public.producto_posiciones set posicion = '  Pasillo 2  '
  where id = 'a8000001-0000-4000-8000-000000000001';
  if (select posicion from public.producto_posiciones where id = 'a8000001-0000-4000-8000-000000000001') <> 'Pasillo 2' then
    raise exception 'FALLO B4: edicion de posicion';
  end if;
  delete from public.producto_posiciones where id = 'a8000001-0000-4000-8000-000000000004';
  get diagnostics v = row_count;
  if v <> 1 then
    raise exception 'FALLO B4: almacenero no borro posicion';
  end if;
  begin
    insert into public.producto_posiciones (id, empresa_id, producto_id, ubicacion_id, posicion)
    values ('a8000001-0000-4000-8000-00000000000b', 'a0000001-0000-4000-8000-000000000001',
     'a5000001-0000-4000-8000-000000000001', 'b1000001-0000-4000-8000-000000000002', 'Ubicacion B');
    raise exception 'FALLO B4: permitio posicion con ubicacion de otra empresa';
  exception when foreign_key_violation then
    null;
  end;
end $$;

-- ============================================================
-- B5: almacenero con Ver costos
-- ============================================================
reset role;
select set_config('request.jwt.claims', '{"sub":"0e000000-0000-4000-8000-000000000001","role":"authenticated"}', true);
set local role authenticated;
do $$
declare
  v integer;
begin
  if not privado.tiene_permiso_ver_costos('a0000001-0000-4000-8000-000000000001') then
    raise exception 'FALLO B5: helper Ver costos';
  end if;
  select count(*) into v from public.producto_costos;
  if v <> 2 then
    raise exception 'FALLO B5: almacenero con permiso debe ver 2 costos, vio %', v;
  end if;
  if not exists (
    select 1 from public.producto_costos
    where producto_id = 'a5000001-0000-4000-8000-000000000001'
      and costo_centavos = 1800
  ) then
    raise exception 'FALLO B5: costo visible incorrecto';
  end if;
  update public.producto_costos set costo_centavos = 777
  where producto_id = 'a5000001-0000-4000-8000-000000000001';
  get diagnostics v = row_count;
  if v <> 0 then
    raise exception 'FALLO B5: almacenero con Ver costos edito costo';
  end if;
  begin
    insert into public.producto_costos (empresa_id, producto_id, costo_centavos)
    values ('a0000001-0000-4000-8000-000000000001', 'a5000001-0000-4000-8000-000000000006', 100);
    raise exception 'FALLO B5: almacenero con Ver costos inserto costo';
  exception when insufficient_privilege then
    null;
  end;
end $$;

-- ============================================================
-- B5b: codigo de barras EAN-13 y foto en Storage (administrador)
-- ============================================================
reset role;
do $$
begin
  -- bucket privado con limite y tipos permitidos (requiere rol sin RLS)
  if not exists (
    select 1 from storage.buckets
    where id = 'productos'
      and name = 'productos'
      and not public
      and file_size_limit = 2097152
      and allowed_mime_types @> array['image/jpeg', 'image/png', 'image/webp']
      and allowed_mime_types <@ array['image/jpeg', 'image/png', 'image/webp']
  ) then
    raise exception 'FALLO B5b: configuracion del bucket productos';
  end if;
end $$;
select set_config('request.jwt.claims', '{"sub":"0a000000-0000-4000-8000-000000000001","role":"authenticated"}', true);
set local role authenticated;
do $$
declare
  v_codigo text;
  v_suma integer;
  v_digito integer;
  v_i integer;
  v_empresa text := 'a0000001-0000-4000-8000-000000000001';
  v_producto_activo text := 'a5000001-0000-4000-8000-000000000001';
  v_producto_inactivo text := 'a5000001-0000-4000-8000-000000000004';
begin
  v_codigo := public.generar_codigo_barras(v_empresa::uuid);
  if v_codigo !~ '^20[0-9]{11}$' then
    raise exception 'FALLO B5b: codigo generado con formato o prefijo invalido: %', v_codigo;
  end if;

  v_suma := 0;
  for v_i in 1..12 loop
    if v_i % 2 = 1 then
      v_suma := v_suma + substr(v_codigo, v_i, 1)::integer;
    else
      v_suma := v_suma + 3 * substr(v_codigo, v_i, 1)::integer;
    end if;
  end loop;
  v_digito := (10 - (v_suma % 10)) % 10;
  if substr(v_codigo, 13, 1)::integer <> v_digito then
    raise exception 'FALLO B5b: digito verificador EAN-13 invalido para %', v_codigo;
  end if;
  if exists (
    select 1 from public.productos
    where empresa_id = v_empresa::uuid and codigo_barras = v_codigo
  ) then
    raise exception 'FALLO B5b: codigo generado ya existia';
  end if;

  -- alta de fotos canonicas (sin extension) para un producto activo y uno inactivo
  insert into storage.objects (id, bucket_id, name, metadata) values
    ('a9000001-0000-4000-8000-000000000001', 'productos',
     v_empresa || '/' || v_producto_activo || '/foto',
     '{"mimetype":"image/jpeg"}'::jsonb),
    ('a9000001-0000-4000-8000-000000000002', 'productos',
     v_empresa || '/' || v_producto_inactivo || '/foto',
     '{"mimetype":"image/jpeg"}'::jsonb);
  if (select count(*) from storage.objects where bucket_id = 'productos') <> 2 then
    raise exception 'FALLO B5b: administrador no vio sus fotos';
  end if;

  begin
    insert into storage.objects (id, bucket_id, name, metadata)
    values ('a9000001-0000-4000-8000-000000000003', 'productos',
      'otra-empresa/foto', '{"mimetype":"image/jpeg"}'::jsonb);
    raise exception 'FALLO B5b: acepto foto fuera de la ruta canonica';
  exception when insufficient_privilege then
    null;
  end;
  begin
    insert into storage.objects (id, bucket_id, name, metadata)
    values ('a9000001-0000-4000-8000-000000000003', 'productos',
      v_empresa || '/' || v_producto_activo || '/foto.jpg',
      '{"mimetype":"image/jpeg"}'::jsonb);
    raise exception 'FALLO B5b: acepto foto con extension';
  exception when insufficient_privilege then
    null;
  end;

  begin
    perform public.generar_codigo_barras('b0000001-0000-4000-8000-000000000001');
    raise exception 'FALLO B5b: administrador de A genero codigo en B';
  exception when insufficient_privilege then
    null;
  end;
end $$;

-- ============================================================
-- B6: vendedor (solo lectura de lo permitido)
-- ============================================================
reset role;
do $$
begin
  -- Supabase bloquea borrar storage.objects con SQL directo: la politica
  -- de borrado se comprueba leyendo pg_policies sin rol authenticated.
  if not exists (
    select 1 from pg_catalog.pg_policies
    where schemaname = 'storage'
      and tablename = 'objects'
      and policyname = 'productos_foto_delete'
      and cmd = 'DELETE'
      and 'authenticated' = any(roles)
      and qual like '%puede_gestionar_catalogo%'
  ) then
    raise exception 'FALLO B6: politica de borrado de fotos';
  end if;
end $$;
select set_config('request.jwt.claims', '{"sub":"0c000000-0000-4000-8000-000000000001","role":"authenticated"}', true);
set local role authenticated;
do $$
declare
  v integer;
  v_empresa text := 'a0000001-0000-4000-8000-000000000001';
  v_empresa_b text := 'b0000001-0000-4000-8000-000000000001';
begin
  if privado.mi_rol(v_empresa::uuid) <> 'vendedor'
     or privado.puede_gestionar_catalogo(v_empresa::uuid)
     or privado.es_administrador(v_empresa::uuid)
     or privado.tiene_permiso_ver_costos(v_empresa::uuid)
     or not privado.es_miembro_activo(v_empresa::uuid) then
    raise exception 'FALLO B6: helpers del vendedor';
  end if;
  if privado.es_miembro_activo(v_empresa_b::uuid)
     or privado.categoria_visible('b4000001-0000-4000-8000-000000000001')
     or privado.producto_activo('b5000001-0000-4000-8000-000000000001') then
    raise exception 'FALLO B6: vendedor de A alcanzo datos de B';
  end if;
  if not privado.producto_activo('a5000001-0000-4000-8000-000000000001')
     or privado.producto_activo('a5000001-0000-4000-8000-000000000004')
     or not privado.categoria_visible('a4000001-0000-4000-8000-000000000001')
     or privado.categoria_visible('a4000001-0000-4000-8000-000000000006')
     or privado.categoria_visible('a4000001-0000-4000-8000-000000000007')
     or privado.categoria_visible('a4000001-0000-4000-8000-000000000008')
     or privado.categoria_visible('a4000001-0000-4000-8000-000000000009') then
    raise exception 'FALLO B6: categoria_visible o producto_activo';
  end if;

  -- categorias visibles: activas y con madre activa
  select count(*) into v from public.categorias;
  if v <> 6 then
    raise exception 'FALLO B6: vendedor debe ver 6 categorias, vio %', v;
  end if;
  select count(*) into v from public.categorias
  where id in (
    'a4000001-0000-4000-8000-000000000006',
    'a4000001-0000-4000-8000-000000000007',
    'a4000001-0000-4000-8000-000000000008',
    'a4000001-0000-4000-8000-000000000009'
  );
  if v <> 0 then
    raise exception 'FALLO B6: vendedor vio categorias ocultas';
  end if;
  if not exists (
    select 1 from public.categorias
    where id = 'a4000001-0000-4000-8000-000000000001'
      and nombre = 'Bebidas' and activa
  ) then
    raise exception 'FALLO B6: categoria visible no encontrada';
  end if;

  -- productos: solo activos; conserva referencias ocultas
  select count(*) into v from public.productos;
  if v <> 5 then
    raise exception 'FALLO B6: vendedor debe ver 5 productos activos, vio %', v;
  end if;
  select count(*) into v from public.productos
  where id = 'a5000001-0000-4000-8000-000000000004';
  if v <> 0 then
    raise exception 'FALLO B6: vendedor vio producto inactivo';
  end if;
  if not exists (
    select 1 from public.productos
    where id = 'a5000001-0000-4000-8000-000000000005'
      and nombre = 'Té Verde' and activo
      and categoria_id = 'a4000001-0000-4000-8000-000000000008'
      and subcategoria_id = 'a4000001-0000-4000-8000-000000000009'
  ) then
    raise exception 'FALLO B6: producto activo perdio referencias de categoria oculta';
  end if;

  -- escritura del vendedor denegada o sin efecto
  begin
    insert into public.categorias (id, empresa_id, nombre)
    values ('a4000001-0000-4000-8000-00000000000c', v_empresa::uuid, 'Vendedor');
    raise exception 'FALLO B6: vendedor creo categoria';
  exception when insufficient_privilege then
    null;
  end;
  update public.categorias set nombre = 'Hackeada'
  where id = 'a4000001-0000-4000-8000-000000000001';
  get diagnostics v = row_count;
  if v <> 0 then
    raise exception 'FALLO B6: vendedor edito categoria';
  end if;
  begin
    insert into public.proveedores (id, empresa_id, nombre, celular)
    values ('a4100001-0000-4000-8000-00000000000b', v_empresa::uuid, 'Vendedor', '70000099');
    raise exception 'FALLO B6: vendedor creo proveedor';
  exception when insufficient_privilege then
    null;
  end;
  begin
    insert into public.productos (id, empresa_id, nombre)
    values ('a5000001-0000-4000-8000-00000000000b', v_empresa::uuid, 'Vendedor');
    raise exception 'FALLO B6: vendedor creo producto';
  exception when insufficient_privilege then
    null;
  end;
  update public.productos set nombre = 'Hackeado'
  where id = 'a5000001-0000-4000-8000-000000000001';
  get diagnostics v = row_count;
  if v <> 0 then
    raise exception 'FALLO B6: vendedor edito producto';
  end if;
  begin
    delete from public.productos where id = 'a5000001-0000-4000-8000-000000000001';
    raise exception 'FALLO B6: vendedor borro producto';
  exception when insufficient_privilege then
    null;
  end;

  -- proveedores: cero filas
  select count(*) into v from public.proveedores;
  if v <> 0 then
    raise exception 'FALLO B6: vendedor vio % proveedores', v;
  end if;
  select count(*) into v from public.proveedores
  where id = 'a4100001-0000-4000-8000-000000000001';
  if v <> 0 then
    raise exception 'FALLO B6: vendedor accedio a proveedor por id';
  end if;
  update public.proveedores set nombre = 'Hackeado'
  where id = 'a4100001-0000-4000-8000-000000000001';
  get diagnostics v = row_count;
  if v <> 0 then
    raise exception 'FALLO B6: vendedor edito proveedor';
  end if;

  -- costo: cero filas
  select count(*) into v from public.producto_costos;
  if v <> 0 then
    raise exception 'FALLO B6: vendedor vio % costos', v;
  end if;
  update public.producto_costos set costo_centavos = 1
  where producto_id = 'a5000001-0000-4000-8000-000000000001';
  get diagnostics v = row_count;
  if v <> 0 then
    raise exception 'FALLO B6: vendedor edito costo';
  end if;

  -- precios: solo de productos activos
  select count(*) into v from public.producto_precios;
  if v <> 3 then
    raise exception 'FALLO B6: vendedor debe ver 3 precios, vio %', v;
  end if;
  select count(*) into v from public.producto_precios
  where producto_id = 'a5000001-0000-4000-8000-000000000004';
  if v <> 0 then
    raise exception 'FALLO B6: vendedor vio precio de producto inactivo';
  end if;
  update public.producto_precios set precio_micros = 1
  where id = 'a6000001-0000-4000-8000-000000000001';
  get diagnostics v = row_count;
  if v <> 0 then
    raise exception 'FALLO B6: vendedor edito precio';
  end if;
  delete from public.producto_precios
  where id = 'a6000001-0000-4000-8000-000000000001';
  get diagnostics v = row_count;
  if v <> 0 then
    raise exception 'FALLO B6: vendedor borro precio';
  end if;

  -- botones de venta rapida: cero filas
  select count(*) into v from public.producto_venta_rapida;
  if v <> 0 then
    raise exception 'FALLO B6: vendedor vio % botones', v;
  end if;
  update public.producto_venta_rapida set etiqueta = 'Hackeado'
  where id = 'a7000001-0000-4000-8000-000000000001';
  get diagnostics v = row_count;
  if v <> 0 then
    raise exception 'FALLO B6: vendedor edito boton';
  end if;
  delete from public.producto_venta_rapida
  where id = 'a7000001-0000-4000-8000-000000000001';
  get diagnostics v = row_count;
  if v <> 0 then
    raise exception 'FALLO B6: vendedor borro boton';
  end if;
  begin
    insert into public.producto_venta_rapida (id, empresa_id, producto_id, cantidad)
    values ('a7000001-0000-4000-8000-00000000000b', v_empresa::uuid,
      'a5000001-0000-4000-8000-000000000001', 9);
    raise exception 'FALLO B6: vendedor creo boton';
  exception when insufficient_privilege then
    null;
  end;

  -- posiciones: solo la de su ubicacion y de productos activos
  select count(*) into v from public.producto_posiciones;
  if v <> 1 then
    raise exception 'FALLO B6: vendedor debe ver 1 posicion, vio %', v;
  end if;
  if not exists (
    select 1 from public.producto_posiciones
    where id = 'a8000001-0000-4000-8000-000000000001'
      and producto_id = 'a5000001-0000-4000-8000-000000000001'
      and ubicacion_id = 'a1000001-0000-4000-8000-000000000002'
      and posicion = 'Pasillo 2'
  ) then
    raise exception 'FALLO B6: posicion propia no encontrada';
  end if;
  select count(*) into v from public.producto_posiciones
  where id in (
    'a8000001-0000-4000-8000-000000000002',
    'a8000001-0000-4000-8000-000000000003'
  );
  if v <> 0 then
    raise exception 'FALLO B6: vendedor vio posicion ajena o de producto inactivo';
  end if;
  update public.producto_posiciones set posicion = 'Hackeada'
  where id = 'a8000001-0000-4000-8000-000000000001';
  get diagnostics v = row_count;
  if v <> 0 then
    raise exception 'FALLO B6: vendedor edito posicion';
  end if;
  delete from public.producto_posiciones
  where id = 'a8000001-0000-4000-8000-000000000001';
  get diagnostics v = row_count;
  if v <> 0 then
    raise exception 'FALLO B6: vendedor borro posicion';
  end if;

  -- codigo de barras: no puede generar
  begin
    perform public.generar_codigo_barras(v_empresa::uuid);
    raise exception 'FALLO B6: vendedor genero codigo de barras';
  exception when insufficient_privilege then
    null;
  end;

  -- fotos: solo de productos activos; no puede escribir
  select count(*) into v from storage.objects where bucket_id = 'productos';
  if v <> 1 then
    raise exception 'FALLO B6: vendedor debe ver 1 foto activa, vio %', v;
  end if;
  if exists (
    select 1 from storage.objects
    where bucket_id = 'productos'
      and name like '%a5000001-0000-4000-8000-000000000004%'
  ) then
    raise exception 'FALLO B6: vendedor vio foto de producto inactivo';
  end if;
  begin
    insert into storage.objects (id, bucket_id, name, metadata)
    values ('a9000001-0000-4000-8000-00000000000b', 'productos',
      v_empresa || '/' || 'a5000001-0000-4000-8000-000000000001' || '/foto',
      '{"mimetype":"image/jpeg"}'::jsonb);
    raise exception 'FALLO B6: vendedor subio foto';
  exception when insufficient_privilege then
    null;
  end;
end $$;

-- ============================================================
-- B7: aislamiento entre empresas y usuario sin empresa
-- ============================================================
reset role;
select set_config('request.jwt.claims', '{"sub":"0a000000-0000-4000-8000-000000000001","role":"authenticated"}', true);
set local role authenticated;
do $$
declare
  v integer;
  v_empresa text := 'a0000001-0000-4000-8000-000000000001';
  v_empresa_b text := 'b0000001-0000-4000-8000-000000000001';
begin
  -- administrador de A cuenta solo sus filas
  select count(*) into v from public.categorias where empresa_id = v_empresa_b::uuid;
  if v <> 0 then raise exception 'FALLO B7: admin A vio categorias de B'; end if;
  select count(*) into v from public.proveedores where empresa_id = v_empresa_b::uuid;
  if v <> 0 then raise exception 'FALLO B7: admin A vio proveedores de B'; end if;
  select count(*) into v from public.productos where empresa_id = v_empresa_b::uuid;
  if v <> 0 then raise exception 'FALLO B7: admin A vio productos de B'; end if;
  select count(*) into v from public.producto_costos where empresa_id = v_empresa_b::uuid;
  if v <> 0 then raise exception 'FALLO B7: admin A vio costos de B'; end if;
  select count(*) into v from public.producto_precios where empresa_id = v_empresa_b::uuid;
  if v <> 0 then raise exception 'FALLO B7: admin A vio precios de B'; end if;
  select count(*) into v from public.producto_venta_rapida where empresa_id = v_empresa_b::uuid;
  if v <> 0 then raise exception 'FALLO B7: admin A vio botones de B'; end if;
  select count(*) into v from public.producto_posiciones where empresa_id = v_empresa_b::uuid;
  if v <> 0 then raise exception 'FALLO B7: admin A vio posiciones de B'; end if;

  -- tampoco puede modificarlas
  update public.categorias set nombre = 'Hackeada'
  where id = 'b4000001-0000-4000-8000-000000000001';
  get diagnostics v = row_count;
  if v <> 0 then raise exception 'FALLO B7: admin A edito categoria de B'; end if;
  update public.proveedores set nombre = 'Hackeado'
  where id = 'b4100001-0000-4000-8000-000000000001';
  get diagnostics v = row_count;
  if v <> 0 then raise exception 'FALLO B7: admin A edito proveedor de B'; end if;
  update public.productos set nombre = 'Hackeado'
  where id = 'b5000001-0000-4000-8000-000000000001';
  get diagnostics v = row_count;
  if v <> 0 then raise exception 'FALLO B7: admin A edito producto de B'; end if;
  update public.producto_costos set costo_centavos = 1
  where producto_id = 'b5000001-0000-4000-8000-000000000001';
  get diagnostics v = row_count;
  if v <> 0 then raise exception 'FALLO B7: admin A edito costo de B'; end if;
  update public.producto_precios set precio_micros = 1
  where id = 'b6000001-0000-4000-8000-000000000001';
  get diagnostics v = row_count;
  if v <> 0 then raise exception 'FALLO B7: admin A edito precio de B'; end if;

  -- no puede crear filas en B ni referenciar entidades de B
  begin
    insert into public.categorias (id, empresa_id, nombre)
    values ('b4000001-0000-4000-8000-00000000000b', v_empresa_b::uuid, 'Intrusa');
    raise exception 'FALLO B7: admin A creo categoria en B';
  exception when insufficient_privilege then
    null;
  end;
  begin
    insert into public.productos (id, empresa_id, nombre, categoria_id)
    values ('a5000001-0000-4000-8000-00000000000b', v_empresa::uuid, 'Cruce',
      'b4000001-0000-4000-8000-000000000001');
    raise exception 'FALLO B7: admin A uso categoria de B en producto de A';
  exception when check_violation then
    null;
  end;
  begin
    insert into public.producto_costos (empresa_id, producto_id, costo_centavos)
    values (v_empresa::uuid, 'b5000001-0000-4000-8000-000000000001', 100);
    raise exception 'FALLO B7: admin A creo costo de A para producto de B';
  exception when unique_violation or foreign_key_violation then
    null;
  end;
end $$;

-- administrador de B solo ve B
reset role;
select set_config('request.jwt.claims', '{"sub":"0b000000-0000-4000-8000-000000000001","role":"authenticated"}', true);
set local role authenticated;
do $$
declare
  v integer;
  v_empresa_a text := 'a0000001-0000-4000-8000-000000000001';
begin
  if not privado.es_administrador('b0000001-0000-4000-8000-000000000001') then
    raise exception 'FALLO B7: helper admin B';
  end if;
  if privado.es_miembro_activo(v_empresa_a::uuid)
     or privado.categoria_visible('a4000001-0000-4000-8000-000000000001')
     or privado.producto_activo('a5000001-0000-4000-8000-000000000001') then
    raise exception 'FALLO B7: admin B alcanzo datos de A';
  end if;

  select count(*) into v from public.categorias;
  if v <> 1 then raise exception 'FALLO B7: admin B categorias esperadas 1, vio %', v; end if;
  select count(*) into v from public.proveedores;
  if v <> 1 then raise exception 'FALLO B7: admin B proveedores esperados 1, vio %', v; end if;
  select count(*) into v from public.productos;
  if v <> 1 then raise exception 'FALLO B7: admin B productos esperados 1, vio %', v; end if;
  select count(*) into v from public.producto_costos;
  if v <> 1 then raise exception 'FALLO B7: admin B costos esperados 1, vio %', v; end if;
  select count(*) into v from public.producto_precios;
  if v <> 1 then raise exception 'FALLO B7: admin B precios esperados 1, vio %', v; end if;
  select count(*) into v from public.producto_venta_rapida;
  if v <> 1 then raise exception 'FALLO B7: admin B botones esperados 1, vio %', v; end if;
  select count(*) into v from public.producto_posiciones;
  if v <> 1 then raise exception 'FALLO B7: admin B posiciones esperadas 1, vio %', v; end if;

  update public.productos set nombre = 'Hackeado'
  where id = 'a5000001-0000-4000-8000-000000000001';
  get diagnostics v = row_count;
  if v <> 0 then raise exception 'FALLO B7: admin B edito producto de A'; end if;
  select count(*) into v from public.productos where empresa_id = v_empresa_a::uuid;
  if v <> 0 then raise exception 'FALLO B7: admin B vio productos de A'; end if;
end $$;

-- usuario autenticado sin membresia
reset role;
select set_config('request.jwt.claims', '{"sub":"0f000000-0000-4000-8000-000000000001","role":"authenticated"}', true);
set local role authenticated;
do $$
declare
  v integer;
  v_empresa text := 'a0000001-0000-4000-8000-000000000001';
begin
  if privado.mi_rol(v_empresa::uuid) is not null
     or privado.es_miembro_activo(v_empresa::uuid)
     or privado.es_administrador(v_empresa::uuid)
     or privado.puede_gestionar_catalogo(v_empresa::uuid)
     or privado.tiene_permiso_ver_costos(v_empresa::uuid)
     or privado.categoria_visible('a4000001-0000-4000-8000-000000000001')
     or privado.producto_activo('a5000001-0000-4000-8000-000000000001') then
    raise exception 'FALLO B7: helpers para usuario sin empresa';
  end if;
  select count(*) into v from public.categorias;
  if v <> 0 then raise exception 'FALLO B7: sin empresa vio categorias'; end if;
  select count(*) into v from public.proveedores;
  if v <> 0 then raise exception 'FALLO B7: sin empresa vio proveedores'; end if;
  select count(*) into v from public.productos;
  if v <> 0 then raise exception 'FALLO B7: sin empresa vio productos'; end if;
  select count(*) into v from public.producto_costos;
  if v <> 0 then raise exception 'FALLO B7: sin empresa vio costos'; end if;
  select count(*) into v from public.producto_precios;
  if v <> 0 then raise exception 'FALLO B7: sin empresa vio precios'; end if;
  select count(*) into v from public.producto_venta_rapida;
  if v <> 0 then raise exception 'FALLO B7: sin empresa vio botones'; end if;
  select count(*) into v from public.producto_posiciones;
  if v <> 0 then raise exception 'FALLO B7: sin empresa vio posiciones'; end if;
  select count(*) into v from storage.objects where bucket_id = 'productos';
  if v <> 0 then raise exception 'FALLO B7: sin empresa vio fotos'; end if;
  begin
    insert into public.categorias (id, empresa_id, nombre)
    values ('a4000001-0000-4000-8000-00000000000d', v_empresa::uuid, 'Sin empresa');
    raise exception 'FALLO B7: sin empresa creo categoria';
  exception when insufficient_privilege then
    null;
  end;
  begin
    perform public.generar_codigo_barras(v_empresa::uuid);
    raise exception 'FALLO B7: sin empresa genero codigo de barras';
  exception when insufficient_privilege then
    null;
  end;
end $$;

-- ============================================================
-- B8: anonimo sin acceso
-- ============================================================
reset role;
select set_config('request.jwt.claims', '', true);
set local role anon;
do $$
begin
  begin
    perform 1 from public.categorias;
    raise exception 'FALLO B8: anon leyo categorias';
  exception when insufficient_privilege then
    null;
  end;
  begin
    perform 1 from public.proveedores;
    raise exception 'FALLO B8: anon leyo proveedores';
  exception when insufficient_privilege then
    null;
  end;
  begin
    perform 1 from public.productos;
    raise exception 'FALLO B8: anon leyo productos';
  exception when insufficient_privilege then
    null;
  end;
  begin
    perform 1 from public.producto_costos;
    raise exception 'FALLO B8: anon leyo costos';
  exception when insufficient_privilege then
    null;
  end;
  begin
    perform 1 from public.producto_precios;
    raise exception 'FALLO B8: anon leyo precios';
  exception when insufficient_privilege then
    null;
  end;
  begin
    perform 1 from public.producto_venta_rapida;
    raise exception 'FALLO B8: anon leyo botones';
  exception when insufficient_privilege then
    null;
  end;
  begin
    perform 1 from public.producto_posiciones;
    raise exception 'FALLO B8: anon leyo posiciones';
  exception when insufficient_privilege then
    null;
  end;
  begin
    perform privado.normalizar_texto('x');
    raise exception 'FALLO B8: anon ejecuto normalizar_texto';
  exception when insufficient_privilege then
    null;
  end;
  begin
    perform privado.puede_gestionar_catalogo('a0000001-0000-4000-8000-000000000001');
    raise exception 'FALLO B8: anon ejecuto puede_gestionar_catalogo';
  exception when insufficient_privilege then
    null;
  end;
  begin
    perform privado.categoria_visible('a4000001-0000-4000-8000-000000000001');
    raise exception 'FALLO B8: anon ejecuto categoria_visible';
  exception when insufficient_privilege then
    null;
  end;
  begin
    perform privado.producto_activo('a5000001-0000-4000-8000-000000000001');
    raise exception 'FALLO B8: anon ejecuto producto_activo';
  exception when insufficient_privilege then
    null;
  end;
  begin
    perform public.generar_codigo_barras('a0000001-0000-4000-8000-000000000001');
    raise exception 'FALLO B8: anon ejecuto generar_codigo_barras';
  exception when insufficient_privilege then
    null;
  end;
  begin
    insert into public.categorias (id, empresa_id, nombre)
    values ('a4000001-0000-4000-8000-00000000000e',
      'a0000001-0000-4000-8000-000000000001', 'Anonima');
    raise exception 'FALLO B8: anon creo categoria';
  exception when insufficient_privilege then
    null;
  end;
  begin
    perform 1 from storage.objects where bucket_id = 'productos';
  exception when insufficient_privilege then
    null;
  end;
  begin
    insert into storage.objects (id, bucket_id, name, metadata)
    values ('a9000001-0000-4000-8000-00000000000c', 'productos',
      'a0000001-0000-4000-8000-000000000001/a5000001-0000-4000-8000-000000000001/foto',
      '{"mimetype":"image/jpeg"}'::jsonb);
    raise exception 'FALLO B8: anon subio foto';
  exception when insufficient_privilege then
    null;
  end;
end $$;

rollback;





