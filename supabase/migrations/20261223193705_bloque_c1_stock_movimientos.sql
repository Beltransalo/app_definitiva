begin;

-- ============================================================
-- Bloque C1: motivos, stock, lotes y movimientos.
-- El costo (precio de compra, promedio, historial y avisos) llega
-- en C2; en C1 cada movimiento solo copia el costo vigente en una
-- estructura protegida y las RPC rechazan precio_compra_centavos.
-- ============================================================

-- Versión del modo de vencimiento por producto: cambia cada vez que
-- se enciende o apaga "controla vencimiento". Permite impedir la
-- anulación de movimientos anteriores a un cambio de modo.
alter table public.productos
  add column version_control_vencimiento integer not null default 0;

-- ============================================================
-- Motivos
-- ============================================================
create table public.motivos (
  id uuid primary key,
  empresa_id uuid not null references public.empresas(id),
  tipo text not null,
  codigo text,
  nombre_es text not null,
  nombre_en text,
  origen text not null default 'propio',
  es_otro boolean not null default false,
  activo boolean not null default true,
  desactivado_en timestamptz,
  desactivado_por uuid references public.usuarios(id),
  reactivado_en timestamptz,
  reactivado_por uuid references public.usuarios(id),
  creado_en timestamptz not null default now(),
  actualizado_en timestamptz not null default now(),
  constraint motivos_tipo_ck check (
    tipo in ('entrada', 'salida', 'transferencia', 'ajuste', 'anulacion')
  ),
  constraint motivos_origen_ck check (origen in ('base', 'sistema', 'propio')),
  constraint motivos_codigo_ck check (
    codigo is null or codigo ~ '^[a-z0-9_]+$'
  ),
  constraint motivos_nombre_es_ck check (char_length(btrim(nombre_es)) between 1 and 80),
  constraint motivos_nombre_en_ck check (
    nombre_en is null or char_length(btrim(nombre_en)) between 1 and 80
  ),
  constraint motivos_origen_campos_ck check (
    (origen = 'propio' and codigo is null and not es_otro and nombre_en is null)
    or (origen = 'base' and codigo is not null and nombre_en is not null)
    or (origen = 'sistema' and codigo is not null and nombre_en is not null and not es_otro)
  ),
  constraint motivos_otro_ck check (
    not es_otro or (
      origen = 'base'
      and codigo = 'otro'
      and activo
      and desactivado_en is null
      and desactivado_por is null
      and reactivado_en is null
      and reactivado_por is null
    )
  ),
  constraint motivos_sistema_activo_ck check (
    origen <> 'sistema' or (
      activo
      and desactivado_en is null
      and desactivado_por is null
      and reactivado_en is null
      and reactivado_por is null
    )
  ),
  constraint motivos_auditoria_ck check (
    (desactivado_en is null) = (desactivado_por is null)
    and (reactivado_en is null) = (reactivado_por is null)
    and (
      (activo and desactivado_en is null and desactivado_por is null)
      or (not activo and desactivado_en is not null and desactivado_por is not null)
    )
  ),
  constraint motivos_empresa_id_uk unique (empresa_id, id)
);

create unique index motivos_codigo_uidx
  on public.motivos (empresa_id, tipo, codigo)
  where codigo is not null;

create unique index motivos_otro_tipo_uidx
  on public.motivos (empresa_id, tipo)
  where es_otro;

-- Sin filtro: incluye base, sistema, propios e inactivos.
create unique index motivos_nombre_uidx
  on public.motivos (empresa_id, tipo, privado.normalizar_texto(nombre_es));

create index motivos_empresa_tipo_idx
  on public.motivos (empresa_id, tipo, activo);

create index motivos_desactivado_por_idx
  on public.motivos (desactivado_por);

create index motivos_reactivado_por_idx
  on public.motivos (reactivado_por);

-- ============================================================
-- Stock sin lote y stock por lote
-- ============================================================
create table public.stock (
  empresa_id uuid not null,
  producto_id uuid not null,
  ubicacion_id uuid not null,
  cantidad integer not null default 0,
  actualizado_en timestamptz not null default now(),
  constraint stock_pk primary key (empresa_id, producto_id, ubicacion_id),
  constraint stock_cantidad_ck check (cantidad >= 0),
  constraint stock_producto_fk foreign key (empresa_id, producto_id)
    references public.productos (empresa_id, id),
  constraint stock_ubicacion_fk foreign key (empresa_id, ubicacion_id)
    references public.ubicaciones (empresa_id, id)
);

create index stock_empresa_ubicacion_idx
  on public.stock (empresa_id, ubicacion_id, producto_id);

create table public.stock_lotes (
  empresa_id uuid not null,
  producto_id uuid not null,
  ubicacion_id uuid not null,
  fecha_vencimiento date not null,
  codigo_lote text not null default '',
  cantidad integer not null default 0,
  actualizado_en timestamptz not null default now(),
  constraint stock_lotes_pk primary key (
    empresa_id, producto_id, ubicacion_id, fecha_vencimiento, codigo_lote
  ),
  constraint stock_lotes_cantidad_ck check (cantidad >= 0),
  constraint stock_lotes_codigo_ck check (
    codigo_lote = btrim(codigo_lote) and char_length(codigo_lote) <= 80
  ),
  constraint stock_lotes_producto_fk foreign key (empresa_id, producto_id)
    references public.productos (empresa_id, id),
  constraint stock_lotes_ubicacion_fk foreign key (empresa_id, ubicacion_id)
    references public.ubicaciones (empresa_id, id)
);

create index stock_lotes_empresa_ubicacion_idx
  on public.stock_lotes (empresa_id, ubicacion_id, producto_id);

create index stock_lotes_empresa_producto_fecha_idx
  on public.stock_lotes (empresa_id, producto_id, fecha_vencimiento);

-- ============================================================
-- Movimientos: cabecera, líneas y costo copiado protegido
-- ============================================================
create table public.movimientos (
  id uuid primary key,
  empresa_id uuid not null references public.empresas(id),
  tipo text not null,
  motivo_id uuid not null,
  texto_libre text,
  ubicacion_id uuid,
  origen_ubicacion_id uuid,
  destino_ubicacion_id uuid,
  usuario_id uuid not null references public.usuarios(id),
  fecha timestamptz not null default clock_timestamp(),
  clave_idempotencia text not null,
  movimiento_anulado_id uuid,
  anulado_en timestamptz,
  anulado_por uuid references public.usuarios(id),
  creado_en timestamptz not null default now(),
  constraint movimientos_tipo_ck check (
    tipo in ('entrada', 'salida', 'ajuste', 'transferencia', 'anulacion')
  ),
  constraint movimientos_texto_ck check (
    texto_libre is null or char_length(btrim(texto_libre)) between 1 and 500
  ),
  constraint movimientos_clave_ck check (
    char_length(btrim(clave_idempotencia)) between 1 and 120
  ),
  constraint movimientos_ubicaciones_ck check (
    (tipo = 'transferencia'
      and ubicacion_id is null
      and origen_ubicacion_id is not null
      and destino_ubicacion_id is not null
      and origen_ubicacion_id <> destino_ubicacion_id)
    or (tipo in ('entrada', 'salida')
      and ubicacion_id is not null
      and origen_ubicacion_id is null
      and destino_ubicacion_id is null)
    or (tipo = 'ajuste'
      and origen_ubicacion_id is null
      and destino_ubicacion_id is null)
    or (tipo = 'anulacion'
      and ubicacion_id is null
      and origen_ubicacion_id is null
      and destino_ubicacion_id is null)
  ),
  constraint movimientos_anulacion_ck check (
    (tipo = 'anulacion' and movimiento_anulado_id is not null)
    or (tipo <> 'anulacion' and movimiento_anulado_id is null)
  ),
  constraint movimientos_anulado_auditoria_ck check (
    (anulado_en is null) = (anulado_por is null)
  ),
  constraint movimientos_empresa_id_uk unique (empresa_id, id),
  constraint movimientos_clave_idempotencia_uk unique (empresa_id, clave_idempotencia),
  constraint movimientos_motivo_fk foreign key (empresa_id, motivo_id)
    references public.motivos (empresa_id, id),
  constraint movimientos_ubicacion_fk foreign key (empresa_id, ubicacion_id)
    references public.ubicaciones (empresa_id, id),
  constraint movimientos_origen_fk foreign key (empresa_id, origen_ubicacion_id)
    references public.ubicaciones (empresa_id, id),
  constraint movimientos_destino_fk foreign key (empresa_id, destino_ubicacion_id)
    references public.ubicaciones (empresa_id, id),
  constraint movimientos_anulado_fk foreign key (empresa_id, movimiento_anulado_id)
    references public.movimientos (empresa_id, id)
);

create unique index movimientos_anulado_uidx
  on public.movimientos (empresa_id, movimiento_anulado_id)
  where movimiento_anulado_id is not null;

create index movimientos_empresa_fecha_idx
  on public.movimientos (empresa_id, fecha desc);

create index movimientos_empresa_tipo_idx
  on public.movimientos (empresa_id, tipo, fecha desc);

create index movimientos_motivo_idx
  on public.movimientos (empresa_id, motivo_id);

create index movimientos_ubicacion_idx
  on public.movimientos (empresa_id, ubicacion_id);

create index movimientos_origen_idx
  on public.movimientos (empresa_id, origen_ubicacion_id);

create index movimientos_destino_idx
  on public.movimientos (empresa_id, destino_ubicacion_id);

create index movimientos_usuario_idx
  on public.movimientos (usuario_id);

create index movimientos_anulado_por_idx
  on public.movimientos (anulado_por);

create table public.movimiento_lineas (
  id uuid primary key,
  empresa_id uuid not null,
  movimiento_id uuid not null,
  producto_id uuid not null,
  ubicacion_id uuid not null,
  ubicacion_destino_id uuid,
  cantidad integer not null,
  fecha_vencimiento date,
  codigo_lote text,
  controla_vencimiento boolean not null,
  version_control_vencimiento integer not null,
  creado_en timestamptz not null default now(),
  constraint movimiento_lineas_cantidad_ck check (cantidad <> 0),
  constraint movimiento_lineas_lote_ck check (
    (fecha_vencimiento is null and codigo_lote is null)
    or (
      fecha_vencimiento is not null
      and codigo_lote is not null
      and codigo_lote = btrim(codigo_lote)
      and char_length(codigo_lote) <= 80
    )
  ),
  constraint movimiento_lineas_version_ck check (version_control_vencimiento >= 0),
  constraint movimiento_lineas_controla_lote_ck check (
    not controla_vencimiento or fecha_vencimiento is not null
  ),
  constraint movimiento_lineas_empresa_id_uk unique (empresa_id, id),
  constraint movimiento_lineas_movimiento_fk foreign key (empresa_id, movimiento_id)
    references public.movimientos (empresa_id, id),
  constraint movimiento_lineas_producto_fk foreign key (empresa_id, producto_id)
    references public.productos (empresa_id, id),
  constraint movimiento_lineas_ubicacion_fk foreign key (empresa_id, ubicacion_id)
    references public.ubicaciones (empresa_id, id),
  constraint movimiento_lineas_ubicacion_destino_fk foreign key (empresa_id, ubicacion_destino_id)
    references public.ubicaciones (empresa_id, id),
  constraint movimiento_lineas_destino_distinto_ck check (
    ubicacion_destino_id is null or ubicacion_destino_id <> ubicacion_id
  )
);

create index movimiento_lineas_movimiento_idx
  on public.movimiento_lineas (empresa_id, movimiento_id);

create index movimiento_lineas_producto_idx
  on public.movimiento_lineas (empresa_id, producto_id);

create index movimiento_lineas_ubicacion_idx
  on public.movimiento_lineas (empresa_id, ubicacion_id);

create index movimiento_lineas_ubicacion_destino_idx
  on public.movimiento_lineas (empresa_id, ubicacion_destino_id);

create table public.movimiento_costos (
  empresa_id uuid not null,
  movimiento_id uuid not null,
  producto_id uuid not null,
  costo_vigente_centavos integer not null,
  creado_en timestamptz not null default now(),
  constraint movimiento_costos_pk primary key (empresa_id, movimiento_id, producto_id),
  constraint movimiento_costos_costo_ck check (costo_vigente_centavos >= 0),
  constraint movimiento_costos_movimiento_fk foreign key (empresa_id, movimiento_id)
    references public.movimientos (empresa_id, id),
  constraint movimiento_costos_producto_fk foreign key (empresa_id, producto_id)
    references public.productos (empresa_id, id)
);

create index movimiento_costos_producto_idx
  on public.movimiento_costos (empresa_id, producto_id);

-- ============================================================
-- Idempotencia privada: hash_payload no es legible por clientes
-- ============================================================
create table privado.operaciones_idempotencia (
  empresa_id uuid not null references public.empresas(id),
  clave_idempotencia text not null,
  hash_payload text not null,
  movimiento_id uuid,
  resultado jsonb not null default '{}'::jsonb,
  creado_en timestamptz not null default clock_timestamp(),
  constraint operaciones_idempotencia_pk primary key (empresa_id, clave_idempotencia),
  constraint operaciones_idempotencia_clave_ck check (
    char_length(btrim(clave_idempotencia)) between 1 and 120
  ),
  constraint operaciones_idempotencia_movimiento_uk unique (movimiento_id),
  constraint operaciones_idempotencia_movimiento_fk foreign key (empresa_id, movimiento_id)
    references public.movimientos (empresa_id, id)
);

create index operaciones_idempotencia_movimiento_idx
  on privado.operaciones_idempotencia (empresa_id, movimiento_id);

-- ============================================================
-- Siembra de motivos base y de sistema
-- ============================================================
create function privado.sembrar_motivos_empresa(p_empresa_id uuid)
returns void
language sql
security definer
set search_path = ''
as $$
  insert into public.motivos
    (id, empresa_id, tipo, codigo, nombre_es, nombre_en, origen, es_otro)
  values
    (gen_random_uuid(), p_empresa_id, 'entrada', 'compra', 'Compra', 'Purchase', 'base', false),
    (gen_random_uuid(), p_empresa_id, 'entrada', 'stock_inicial', 'Stock inicial', 'Initial stock', 'base', false),
    (gen_random_uuid(), p_empresa_id, 'entrada', 'devolucion_cliente', 'Devolución de cliente', 'Customer return', 'base', false),
    (gen_random_uuid(), p_empresa_id, 'entrada', 'otro', 'Otro', 'Other', 'base', true),
    (gen_random_uuid(), p_empresa_id, 'salida', 'danado', 'Dañado', 'Damaged', 'base', false),
    (gen_random_uuid(), p_empresa_id, 'salida', 'vencido', 'Vencido', 'Expired', 'base', false),
    (gen_random_uuid(), p_empresa_id, 'salida', 'consumo_interno', 'Consumo interno', 'Internal use', 'base', false),
    (gen_random_uuid(), p_empresa_id, 'salida', 'devolucion_proveedor', 'Devolución a proveedor', 'Supplier return', 'base', false),
    (gen_random_uuid(), p_empresa_id, 'salida', 'otro', 'Otro', 'Other', 'base', true),
    (gen_random_uuid(), p_empresa_id, 'transferencia', 'reposicion_tienda', 'Reposición de tienda', 'Store replenishment', 'base', false),
    (gen_random_uuid(), p_empresa_id, 'transferencia', 'devolucion_almacen', 'Devolución a almacén', 'Return to warehouse', 'base', false),
    (gen_random_uuid(), p_empresa_id, 'transferencia', 'reorganizacion', 'Reorganización', 'Reorganization', 'base', false),
    (gen_random_uuid(), p_empresa_id, 'transferencia', 'otro', 'Otro', 'Other', 'base', true),
    (gen_random_uuid(), p_empresa_id, 'ajuste', 'correccion_error', 'Corrección de error', 'Error correction', 'base', false),
    (gen_random_uuid(), p_empresa_id, 'ajuste', 'perdida_robo', 'Pérdida o robo', 'Loss or theft', 'base', false),
    (gen_random_uuid(), p_empresa_id, 'ajuste', 'otro', 'Otro', 'Other', 'base', true),
    (gen_random_uuid(), p_empresa_id, 'anulacion', 'error_registro', 'Error de registro', 'Entry error', 'base', false),
    (gen_random_uuid(), p_empresa_id, 'anulacion', 'registro_duplicado', 'Registro duplicado', 'Duplicate entry', 'base', false),
    (gen_random_uuid(), p_empresa_id, 'anulacion', 'venta_cancelada', 'Venta cancelada', 'Cancelled sale', 'base', false),
    (gen_random_uuid(), p_empresa_id, 'anulacion', 'otro', 'Otro', 'Other', 'base', true),
    (gen_random_uuid(), p_empresa_id, 'salida', 'venta', 'Venta', 'Sale', 'sistema', false),
    (gen_random_uuid(), p_empresa_id, 'ajuste', 'conteo_fisico', 'Conteo físico', 'Physical count', 'sistema', false),
    (gen_random_uuid(), p_empresa_id, 'ajuste', 'asignacion_vencimiento', 'Asignación de vencimiento', 'Expiration assignment', 'sistema', false),
    (gen_random_uuid(), p_empresa_id, 'ajuste', 'consolidacion_vencimiento', 'Consolidación de vencimiento', 'Expiration consolidation', 'sistema', false)
  on conflict (empresa_id, tipo, codigo) where codigo is not null do nothing;
$$;

create function privado.trigger_sembrar_motivos()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform privado.sembrar_motivos_empresa(new.id);
  return new;
end;
$$;

-- ============================================================
-- Triggers de motivos
-- ============================================================
create function privado.normalizar_motivo()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.nombre_es := btrim(new.nombre_es);
  new.nombre_en := nullif(btrim(coalesce(new.nombre_en, '')), '');
  return new;
end;
$$;

create function privado.gestionar_estado_motivo()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.id is distinct from old.id
     or new.empresa_id is distinct from old.empresa_id
     or new.tipo is distinct from old.tipo
     or new.codigo is distinct from old.codigo
     or new.nombre_es is distinct from old.nombre_es
     or new.nombre_en is distinct from old.nombre_en
     or new.origen is distinct from old.origen
     or new.es_otro is distinct from old.es_otro
     or new.creado_en is distinct from old.creado_en then
    raise exception using errcode = '23514', message = 'Los datos base del motivo no se editan';
  end if;

  if old.activo and not new.activo then
    if old.es_otro then
      raise exception using errcode = '23514', message = 'El motivo Otro no se puede desactivar';
    end if;
    if old.origen = 'sistema' then
      raise exception using errcode = '23514', message = 'Los motivos de sistema no se pueden desactivar';
    end if;
    new.desactivado_en := clock_timestamp();
    new.desactivado_por := auth.uid();
    new.reactivado_en := null;
    new.reactivado_por := null;
    new.actualizado_en := now();
  elsif not old.activo and new.activo then
    new.reactivado_en := clock_timestamp();
    new.reactivado_por := auth.uid();
    new.desactivado_en := null;
    new.desactivado_por := null;
    new.actualizado_en := now();
  end if;

  return new;
end;
$$;

create function privado.impedir_borrado_motivo()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  raise exception using errcode = '23514', message = 'Los motivos no se eliminan; se desactivan';
end;
$$;

-- ============================================================
-- Invariantes de estado de productos y ubicaciones
-- ============================================================
create or replace function privado.gestionar_estado_producto()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if coalesce(privado.mi_rol(new.empresa_id) = 'almacenero', false) then
    if new.activo is distinct from old.activo then
      raise exception using
        errcode = '23514',
        message = 'Solo el administrador puede desactivar o reactivar productos';
    end if;

    if old.controla_vencimiento and not new.controla_vencimiento then
      raise exception using
        errcode = '23514',
        message = 'Solo el administrador puede apagar controla vencimiento';
    end if;
  end if;

  if new.controla_vencimiento is distinct from old.controla_vencimiento then
    if new.controla_vencimiento then
      if exists (
        select 1
        from public.stock s
        where s.empresa_id = new.empresa_id
          and s.producto_id = new.id
          and s.cantidad > 0
      ) then
        raise exception using
          errcode = '23514',
          message = 'Para activar controla vencimiento con stock usa la asignación de vencimiento';
      end if;
    else
      if exists (
        select 1
        from public.stock_lotes sl
        where sl.empresa_id = new.empresa_id
          and sl.producto_id = new.id
          and sl.cantidad > 0
      ) then
        raise exception using
          errcode = '23514',
          message = 'Para apagar controla vencimiento con lotes usa la consolidación de vencimiento';
      end if;
    end if;

    new.version_control_vencimiento := old.version_control_vencimiento + 1;
  else
    new.version_control_vencimiento := old.version_control_vencimiento;
  end if;

  if new.activo is distinct from old.activo then
    if old.activo and not new.activo then
      if exists (
        select 1
        from public.stock s
        where s.empresa_id = new.empresa_id
          and s.producto_id = new.id
          and s.cantidad > 0
      ) or exists (
        select 1
        from public.stock_lotes sl
        where sl.empresa_id = new.empresa_id
          and sl.producto_id = new.id
          and sl.cantidad > 0
      ) then
        raise exception using
          errcode = '23514',
          message = 'No se puede desactivar un producto con stock en cualquier ubicación o lote';
      end if;
    end if;

    if new.activo then
      new.reactivado_en := clock_timestamp();
      new.reactivado_por := auth.uid();
      new.desactivado_en := null;
      new.desactivado_por := null;
    else
      new.desactivado_en := clock_timestamp();
      new.desactivado_por := auth.uid();
      new.reactivado_en := null;
      new.reactivado_por := null;
    end if;
  end if;

  return new;
end;
$$;

create or replace function privado.gestionar_estado_ubicacion()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if old.activa and not new.activa then
    if exists (
      select 1
      from public.miembros_empresa m
      where m.empresa_id = old.empresa_id
        and m.ubicacion_principal_id = old.id
        and m.activo
    ) then
      raise exception using
        errcode = '23514',
        message = 'No se puede desactivar una ubicación que es principal de algún usuario activo';
    end if;

    if exists (
      select 1
      from public.stock s
      where s.empresa_id = old.empresa_id
        and s.ubicacion_id = old.id
        and s.cantidad > 0
    ) or exists (
      select 1
      from public.stock_lotes sl
      where sl.empresa_id = old.empresa_id
        and sl.ubicacion_id = old.id
        and sl.cantidad > 0
    ) then
      raise exception using
        errcode = '23514',
        message = 'No se puede desactivar una ubicación con stock';
    end if;

    new.desactivado_en := clock_timestamp();
    new.desactivado_por := auth.uid();
    new.reactivado_en := null;
    new.reactivado_por := null;
  elsif not old.activa and new.activa then
    new.reactivado_en := clock_timestamp();
    new.reactivado_por := auth.uid();
    new.desactivado_en := null;
    new.desactivado_por := null;
  end if;

  return new;
end;
$$;

-- ============================================================
-- Helpers de aplicación de stock (solo desde funciones internas)
-- ============================================================
create function privado.sumar_stock(
  p_empresa_id uuid,
  p_producto_id uuid,
  p_ubicacion_id uuid,
  p_controla_vencimiento boolean,
  p_fecha_vencimiento date,
  p_codigo_lote text,
  p_cantidad integer
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if p_cantidad is null or p_cantidad <= 0 then
    raise exception using errcode = '23514', message = 'La cantidad a sumar debe ser mayor que cero';
  end if;

  if p_controla_vencimiento then
    if p_fecha_vencimiento is null then
      raise exception using errcode = '23514', message = 'La fecha de vencimiento es obligatoria';
    end if;

    insert into public.stock_lotes as sl
      (empresa_id, producto_id, ubicacion_id, fecha_vencimiento, codigo_lote, cantidad, actualizado_en)
    values (
      p_empresa_id, p_producto_id, p_ubicacion_id, p_fecha_vencimiento,
      coalesce(p_codigo_lote, ''), p_cantidad, clock_timestamp()
    )
    on conflict (empresa_id, producto_id, ubicacion_id, fecha_vencimiento, codigo_lote)
    do update
      set cantidad = sl.cantidad + excluded.cantidad,
          actualizado_en = clock_timestamp();
  else
    insert into public.stock as s
      (empresa_id, producto_id, ubicacion_id, cantidad, actualizado_en)
    values (p_empresa_id, p_producto_id, p_ubicacion_id, p_cantidad, clock_timestamp())
    on conflict (empresa_id, producto_id, ubicacion_id)
    do update
      set cantidad = s.cantidad + excluded.cantidad,
          actualizado_en = clock_timestamp();
  end if;
end;
$$;

create function privado.restar_stock(
  p_empresa_id uuid,
  p_producto_id uuid,
  p_ubicacion_id uuid,
  p_controla_vencimiento boolean,
  p_fecha_vencimiento date,
  p_codigo_lote text,
  p_cantidad integer
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_filas integer;
begin
  if p_cantidad is null or p_cantidad <= 0 then
    raise exception using errcode = '23514', message = 'La cantidad a restar debe ser mayor que cero';
  end if;

  if p_controla_vencimiento then
    if p_fecha_vencimiento is null then
      raise exception using errcode = '23514', message = 'La fecha de vencimiento es obligatoria';
    end if;

    update public.stock_lotes sl
    set cantidad = sl.cantidad - p_cantidad,
        actualizado_en = clock_timestamp()
    where sl.empresa_id = p_empresa_id
      and sl.producto_id = p_producto_id
      and sl.ubicacion_id = p_ubicacion_id
      and sl.fecha_vencimiento = p_fecha_vencimiento
      and sl.codigo_lote = coalesce(p_codigo_lote, '')
      and sl.cantidad >= p_cantidad;
  else
    update public.stock s
    set cantidad = s.cantidad - p_cantidad,
        actualizado_en = clock_timestamp()
    where s.empresa_id = p_empresa_id
      and s.producto_id = p_producto_id
      and s.ubicacion_id = p_ubicacion_id
      and s.cantidad >= p_cantidad;
  end if;

  get diagnostics v_filas = row_count;
  if v_filas <> 1 then
    raise exception using
      errcode = '23514',
      message = 'Stock insuficiente para el producto en la ubicación o lote indicado';
  end if;
end;
$$;

-- ============================================================
-- Validación e inmutabilidad de movimientos
-- ============================================================
create function privado.validar_movimiento()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_motivo public.motivos%rowtype;
begin
  new.fecha := clock_timestamp();
  if auth.uid() is not null then
    new.usuario_id := auth.uid();
  end if;
  if new.texto_libre is not null then
    new.texto_libre := nullif(btrim(new.texto_libre), '');
  end if;

  select *
    into v_motivo
  from public.motivos m
  where m.empresa_id = new.empresa_id
    and m.id = new.motivo_id;

  if not found then
    raise exception using errcode = '23503', message = 'El motivo no pertenece a la empresa';
  end if;

  if not v_motivo.activo then
    raise exception using errcode = '23514', message = 'El motivo está desactivado';
  end if;

  if v_motivo.tipo <> new.tipo then
    raise exception using errcode = '23514', message = 'El motivo no corresponde al tipo de movimiento';
  end if;

  if v_motivo.es_otro and (new.texto_libre is null or new.texto_libre = '') then
    raise exception using errcode = '23514', message = 'El motivo Otro exige texto libre';
  end if;

  if new.tipo = 'ajuste' and new.ubicacion_id is null then
    if v_motivo.codigo is null
       or v_motivo.codigo not in ('asignacion_vencimiento', 'consolidacion_vencimiento') then
      raise exception using
        errcode = '23514',
        message = 'Solo los ajustes de sistema de vencimiento pueden abarcar varias ubicaciones';
    end if;
  end if;

  return new;
end;
$$;

create function privado.proteger_movimiento()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if tg_op = 'DELETE' then
    raise exception using errcode = '23514', message = 'Los movimientos no se eliminan; se anulan';
  end if;

  if tg_op = 'UPDATE' then
    if old.anulado_en is not null or old.anulado_por is not null then
      raise exception using errcode = '23514', message = 'El movimiento ya fue anulado';
    end if;
    if new.anulado_en is null or new.anulado_por is null then
      raise exception using errcode = '23514', message = 'Solo se permite marcar un movimiento como anulado';
    end if;
    if (to_jsonb(new) - 'anulado_en' - 'anulado_por')
       is distinct from (to_jsonb(old) - 'anulado_en' - 'anulado_por') then
      raise exception using errcode = '23514', message = 'Los movimientos son inmutables';
    end if;
    return new;
  end if;

  raise exception using errcode = '23514', message = 'Los movimientos no se eliminan ni se truncan';
end;
$$;

create function privado.proteger_linea_movimiento()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  raise exception using errcode = '23514', message = 'Las líneas de movimiento son de solo agregar';
end;
$$;

create function privado.proteger_costo_movimiento()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  raise exception using errcode = '23514', message = 'El costo copiado en movimientos es de solo agregar';
end;
$$;

create function privado.impedir_borrado_stock()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  raise exception using errcode = '23514', message = 'El stock no se elimina; solo cambia mediante movimientos';
end;
$$;

create function privado.proteger_idempotencia()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  raise exception using errcode = '23514', message = 'El registro de idempotencia es de solo agregar';
end;
$$;

-- ============================================================
-- Motor común de movimientos manuales (entrada, salida, ajuste,
-- transferencia). Bloquea ubicaciones ordenadas y luego productos
-- ordenados; valida reglas y aplica todo en una sola transacción.
-- ============================================================
create function privado.ejecutar_movimiento(
  p_empresa_id uuid,
  p_movimiento_id uuid,
  p_clave_idempotencia text,
  p_tipo text,
  p_motivo_id uuid,
  p_ubicacion_id uuid,
  p_origen_ubicacion_id uuid,
  p_destino_ubicacion_id uuid,
  p_lineas jsonb,
  p_texto_libre text default null,
  p_precio_compra_centavos jsonb default null
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_motivo public.motivos%rowtype;
  v_texto text := nullif(btrim(coalesce(p_texto_libre, '')), '');
  v_hash text;
  v_idem privado.operaciones_idempotencia%rowtype;
  v_prod_id uuid;
  v_loc uuid;
  v_line jsonb;
  v_line_id uuid;
  v_cantidad integer;
  v_fecha date;
  v_codigo text;
  v_controla boolean;
  v_version integer;
  v_activo boolean;
  v_codigo_motivo text;
  v_hoy date := (clock_timestamp() at time zone 'America/La_Paz')::date;
begin
  if v_uid is null then
    raise exception using errcode = '28000', message = 'Se requiere una sesión autenticada';
  end if;

  if not coalesce(privado.puede_gestionar_catalogo(p_empresa_id), false) then
    raise exception using errcode = '42501', message = 'No tienes permiso para registrar movimientos';
  end if;

  if p_movimiento_id is null or p_motivo_id is null then
    raise exception using errcode = '22004', message = 'Faltan identificadores del movimiento';
  end if;

  if p_clave_idempotencia is null or btrim(p_clave_idempotencia) = ''
     or char_length(btrim(p_clave_idempotencia)) > 120 then
    raise exception using errcode = '22023', message = 'La clave de idempotencia es obligatoria';
  end if;

  if p_tipo not in ('entrada', 'salida', 'ajuste', 'transferencia') then
    raise exception using errcode = '22023', message = 'Tipo de movimiento inválido';
  end if;

  if p_lineas is null or jsonb_typeof(p_lineas) <> 'array' or jsonb_array_length(p_lineas) = 0 then
    raise exception using errcode = '22023', message = 'El movimiento requiere al menos una línea';
  end if;

  if p_texto_libre is not null and char_length(v_texto) > 500 then
    raise exception using errcode = '23514', message = 'El texto libre no puede superar 500 caracteres';
  end if;

  if p_tipo = 'entrada' and (
    p_precio_compra_centavos is not null
    or exists (
      select 1
      from jsonb_array_elements(p_lineas) e
      where e->'precio_compra_centavos' is not null
    )
  ) then
    raise exception using
      errcode = '0A000',
      message = 'El precio de compra se habilitará en el bloque C2';
  end if;

  select *
    into v_motivo
  from public.motivos m
  where m.empresa_id = p_empresa_id
    and m.id = p_motivo_id;

  if not found then
    raise exception using errcode = '23503', message = 'El motivo no pertenece a la empresa';
  end if;

  if not v_motivo.activo then
    raise exception using errcode = '23514', message = 'El motivo está desactivado';
  end if;

  if v_motivo.tipo <> p_tipo then
    raise exception using errcode = '23514', message = 'El motivo no corresponde al tipo de movimiento';
  end if;

  if v_motivo.origen = 'sistema' then
    raise exception using errcode = '23514', message = 'Los motivos de sistema no se pueden elegir';
  end if;

  if v_motivo.es_otro and (v_texto is null or v_texto = '') then
    raise exception using errcode = '23514', message = 'El motivo Otro exige texto libre';
  end if;

  v_codigo_motivo := v_motivo.codigo;

  if p_tipo = 'transferencia' then
    if p_ubicacion_id is not null
       or p_origen_ubicacion_id is null
       or p_destino_ubicacion_id is null
       or p_origen_ubicacion_id = p_destino_ubicacion_id then
      raise exception using errcode = '23514', message = 'La transferencia requiere origen y destino distintos';
    end if;
  else
    if p_ubicacion_id is null
       or p_origen_ubicacion_id is not null
       or p_destino_ubicacion_id is not null then
      raise exception using errcode = '23514', message = 'El movimiento requiere una ubicación';
    end if;
  end if;

  if exists (
    select 1
    from jsonb_array_elements(p_lineas) e
    where e->>'id' is null or e->>'producto_id' is null or e->>'cantidad' is null
  ) then
    raise exception using errcode = '22023', message = 'Cada línea requiere id, producto y cantidad';
  end if;

  if (
    select count(distinct e->>'id')
    from jsonb_array_elements(p_lineas) e
  ) <> jsonb_array_length(p_lineas) then
    raise exception using errcode = '23514', message = 'Los identificadores de línea no se repiten';
  end if;

  if exists (
    select 1
    from jsonb_array_elements(p_lineas) e
    group by
      e->>'producto_id',
      coalesce(e->>'fecha_vencimiento', ''),
      coalesce(nullif(btrim(e->>'codigo_lote'), ''), '')
    having count(*) > 1
  ) then
    raise exception using
      errcode = '23514',
      message = 'No se permite repetir producto y lote en la misma operación';
  end if;

  v_hash := md5(jsonb_build_object(
    'movimiento_id', p_movimiento_id,
    'tipo', p_tipo,
    'motivo_id', p_motivo_id,
    'ubicacion_id', p_ubicacion_id,
    'origen_ubicacion_id', p_origen_ubicacion_id,
    'destino_ubicacion_id', p_destino_ubicacion_id,
    'texto_libre', v_texto,
    'lineas', p_lineas
  )::text);

  perform pg_advisory_xact_lock(
    hashtextextended('movimiento:' || p_empresa_id::text || ':' || btrim(p_clave_idempotencia), 0)
  );

  select *
    into v_idem
  from privado.operaciones_idempotencia oi
  where oi.empresa_id = p_empresa_id
    and oi.clave_idempotencia = btrim(p_clave_idempotencia);

  if found then
    if v_idem.hash_payload <> v_hash
       or (v_idem.movimiento_id is not null
           and v_idem.movimiento_id is distinct from p_movimiento_id) then
      raise exception using
        errcode = '23505',
        message = 'La clave de idempotencia ya se usó con otros datos';
    end if;
    return v_idem.movimiento_id;
  end if;

  -- Bloqueo de ubicaciones ordenadas por id
  if p_tipo = 'transferencia' then
    for v_loc in
      select distinct x
      from unnest(array[p_origen_ubicacion_id, p_destino_ubicacion_id]) x
      order by 1
    loop
      perform 1
      from public.ubicaciones u
      where u.empresa_id = p_empresa_id
        and u.id = v_loc
      for update;
      if not found then
        raise exception using errcode = '23503', message = 'La ubicación no pertenece a la empresa';
      end if;
    end loop;
  else
    perform 1
    from public.ubicaciones u
    where u.empresa_id = p_empresa_id
      and u.id = p_ubicacion_id
    for update;
    if not found then
      raise exception using errcode = '23503', message = 'La ubicación no pertenece a la empresa';
    end if;
  end if;

  -- Bloqueo de productos ordenados por id
  for v_prod_id in
    select distinct (e->>'producto_id')::uuid
    from jsonb_array_elements(p_lineas) e
    order by 1
  loop
    perform 1
    from public.productos p
    where p.empresa_id = p_empresa_id
      and p.id = v_prod_id
    for update;
    if not found then
      raise exception using errcode = '23503', message = 'El producto no pertenece a la empresa';
    end if;
  end loop;

  if exists (
    select 1
    from public.ubicaciones u
    where u.empresa_id = p_empresa_id
      and u.id in (p_ubicacion_id, p_origen_ubicacion_id, p_destino_ubicacion_id)
      and not u.activa
  ) then
    raise exception using errcode = '23514', message = 'La ubicación debe estar activa';
  end if;

  insert into public.movimientos
    (id, empresa_id, tipo, motivo_id, texto_libre, ubicacion_id,
     origen_ubicacion_id, destino_ubicacion_id, usuario_id, fecha, clave_idempotencia)
  values
    (p_movimiento_id, p_empresa_id, p_tipo, p_motivo_id, v_texto, p_ubicacion_id,
     p_origen_ubicacion_id, p_destino_ubicacion_id, v_uid, clock_timestamp(),
     btrim(p_clave_idempotencia));

  for v_line in
    select e from jsonb_array_elements(p_lineas) e
  loop
    v_line_id := (v_line->>'id')::uuid;
    v_prod_id := (v_line->>'producto_id')::uuid;
    v_cantidad := (v_line->>'cantidad')::integer;

    if v_cantidad is null or v_cantidad = 0 then
      raise exception using errcode = '23514', message = 'La cantidad debe ser distinta de cero';
    end if;

    if p_tipo in ('entrada', 'salida', 'transferencia') and v_cantidad <= 0 then
      raise exception using errcode = '23514', message = 'La cantidad debe ser mayor que cero';
    end if;

    select p.controla_vencimiento, p.version_control_vencimiento, p.activo
      into v_controla, v_version, v_activo
    from public.productos p
    where p.empresa_id = p_empresa_id
      and p.id = v_prod_id;

    if not found then
      raise exception using errcode = '23503', message = 'El producto no pertenece a la empresa';
    end if;

    if not v_activo then
      raise exception using errcode = '23514', message = 'El producto debe estar activo';
    end if;

    v_fecha := null;
    v_codigo := null;

    if v_controla then
      if nullif(v_line->>'fecha_vencimiento', '') is null then
        raise exception using
          errcode = '23514',
          message = 'La fecha de vencimiento es obligatoria para este producto';
      end if;
      v_fecha := (v_line->>'fecha_vencimiento')::date;
      v_codigo := btrim(coalesce(v_line->>'codigo_lote', ''));
      if char_length(v_codigo) > 80 then
        raise exception using errcode = '23514', message = 'El código de lote no puede superar 80 caracteres';
      end if;

      if v_fecha < v_hoy then
        if p_tipo = 'entrada' then
          raise exception using errcode = '23514', message = 'No se puede ingresar un lote vencido';
        elsif p_tipo = 'salida' and coalesce(v_codigo_motivo, '') not in ('vencido', 'devolucion_proveedor') then
          raise exception using
            errcode = '23514',
            message = 'Un lote vencido solo sale con motivo Vencido o Devolución a proveedor';
        elsif p_tipo = 'transferencia' and coalesce(v_codigo_motivo, '') <> 'devolucion_almacen' then
          raise exception using
            errcode = '23514',
            message = 'Un lote vencido solo se transfiere con motivo Devolución a almacén';
        elsif p_tipo = 'ajuste' and v_cantidad > 0 then
          raise exception using errcode = '23514', message = 'No se puede ingresar stock vencido con un ajuste';
        end if;
      end if;
    else
      if nullif(v_line->>'fecha_vencimiento', '') is not null
         or nullif(btrim(coalesce(v_line->>'codigo_lote', '')), '') is not null then
        raise exception using errcode = '23514', message = 'El producto no controla vencimiento';
      end if;
    end if;

    if p_tipo = 'transferencia' then
      insert into public.movimiento_lineas
        (id, empresa_id, movimiento_id, producto_id, ubicacion_id, ubicacion_destino_id,
         cantidad, fecha_vencimiento, codigo_lote, controla_vencimiento, version_control_vencimiento)
      values
        (v_line_id, p_empresa_id, p_movimiento_id, v_prod_id, p_origen_ubicacion_id, p_destino_ubicacion_id,
         v_cantidad, v_fecha, v_codigo, v_controla, v_version);
      perform privado.restar_stock(
        p_empresa_id, v_prod_id, p_origen_ubicacion_id, v_controla, v_fecha, v_codigo, v_cantidad
      );
      perform privado.sumar_stock(
        p_empresa_id, v_prod_id, p_destino_ubicacion_id, v_controla, v_fecha, v_codigo, v_cantidad
      );
    elsif p_tipo = 'entrada' then
      insert into public.movimiento_lineas
        (id, empresa_id, movimiento_id, producto_id, ubicacion_id, ubicacion_destino_id,
         cantidad, fecha_vencimiento, codigo_lote, controla_vencimiento, version_control_vencimiento)
      values
        (v_line_id, p_empresa_id, p_movimiento_id, v_prod_id, p_ubicacion_id, null,
         v_cantidad, v_fecha, v_codigo, v_controla, v_version);
      perform privado.sumar_stock(
        p_empresa_id, v_prod_id, p_ubicacion_id, v_controla, v_fecha, v_codigo, v_cantidad
      );
    elsif p_tipo = 'salida' then
      insert into public.movimiento_lineas
        (id, empresa_id, movimiento_id, producto_id, ubicacion_id, ubicacion_destino_id,
         cantidad, fecha_vencimiento, codigo_lote, controla_vencimiento, version_control_vencimiento)
      values
        (v_line_id, p_empresa_id, p_movimiento_id, v_prod_id, p_ubicacion_id, null,
         -v_cantidad, v_fecha, v_codigo, v_controla, v_version);
      perform privado.restar_stock(
        p_empresa_id, v_prod_id, p_ubicacion_id, v_controla, v_fecha, v_codigo, v_cantidad
      );
    else
      insert into public.movimiento_lineas
        (id, empresa_id, movimiento_id, producto_id, ubicacion_id, ubicacion_destino_id,
         cantidad, fecha_vencimiento, codigo_lote, controla_vencimiento, version_control_vencimiento)
      values
        (v_line_id, p_empresa_id, p_movimiento_id, v_prod_id, p_ubicacion_id, null,
         v_cantidad, v_fecha, v_codigo, v_controla, v_version);
      if v_cantidad > 0 then
        perform privado.sumar_stock(
          p_empresa_id, v_prod_id, p_ubicacion_id, v_controla, v_fecha, v_codigo, v_cantidad
        );
      else
        perform privado.restar_stock(
          p_empresa_id, v_prod_id, p_ubicacion_id, v_controla, v_fecha, v_codigo, -v_cantidad
        );
      end if;
    end if;
  end loop;

  insert into public.movimiento_costos
    (empresa_id, movimiento_id, producto_id, costo_vigente_centavos)
  select
    p_empresa_id,
    p_movimiento_id,
    x.producto_id,
    coalesce(pc.costo_centavos, 0)
  from (
    select distinct (e->>'producto_id')::uuid as producto_id
    from jsonb_array_elements(p_lineas) e
  ) x
  left join public.producto_costos pc
    on pc.empresa_id = p_empresa_id
   and pc.producto_id = x.producto_id;

  insert into privado.operaciones_idempotencia
    (empresa_id, clave_idempotencia, hash_payload, movimiento_id, resultado)
  values (
    p_empresa_id,
    btrim(p_clave_idempotencia),
    v_hash,
    p_movimiento_id,
    jsonb_build_object('movimiento_id', p_movimiento_id)
  );

  return p_movimiento_id;
end;
$$;

create function public.registrar_entrada(
  p_empresa_id uuid,
  p_movimiento_id uuid,
  p_clave_idempotencia text,
  p_motivo_id uuid,
  p_ubicacion_id uuid,
  p_lineas jsonb,
  p_texto_libre text default null,
  p_precio_compra_centavos jsonb default null
)
returns uuid
language sql
security definer
set search_path = ''
as $$
  select privado.ejecutar_movimiento(
    p_empresa_id, p_movimiento_id, p_clave_idempotencia, 'entrada', p_motivo_id,
    p_ubicacion_id, null::uuid, null::uuid, p_lineas, p_texto_libre, p_precio_compra_centavos
  );
$$;

create function public.registrar_salida(
  p_empresa_id uuid,
  p_movimiento_id uuid,
  p_clave_idempotencia text,
  p_motivo_id uuid,
  p_ubicacion_id uuid,
  p_lineas jsonb,
  p_texto_libre text default null
)
returns uuid
language sql
security definer
set search_path = ''
as $$
  select privado.ejecutar_movimiento(
    p_empresa_id, p_movimiento_id, p_clave_idempotencia, 'salida', p_motivo_id,
    p_ubicacion_id, null::uuid, null::uuid, p_lineas, p_texto_libre, null::jsonb
  );
$$;

create function public.registrar_ajuste(
  p_empresa_id uuid,
  p_movimiento_id uuid,
  p_clave_idempotencia text,
  p_motivo_id uuid,
  p_ubicacion_id uuid,
  p_lineas jsonb,
  p_texto_libre text default null
)
returns uuid
language sql
security definer
set search_path = ''
as $$
  select privado.ejecutar_movimiento(
    p_empresa_id, p_movimiento_id, p_clave_idempotencia, 'ajuste', p_motivo_id,
    p_ubicacion_id, null::uuid, null::uuid, p_lineas, p_texto_libre, null::jsonb
  );
$$;

create function public.registrar_transferencia(
  p_empresa_id uuid,
  p_movimiento_id uuid,
  p_clave_idempotencia text,
  p_motivo_id uuid,
  p_origen_ubicacion_id uuid,
  p_destino_ubicacion_id uuid,
  p_lineas jsonb,
  p_texto_libre text default null
)
returns uuid
language sql
security definer
set search_path = ''
as $$
  select privado.ejecutar_movimiento(
    p_empresa_id, p_movimiento_id, p_clave_idempotencia, 'transferencia', p_motivo_id,
    null::uuid, p_origen_ubicacion_id, p_destino_ubicacion_id, p_lineas, p_texto_libre, null::jsonb
  );
$$;

-- ============================================================
-- Anulación completa y atómica de un movimiento o transferencia
-- ============================================================
create function public.anular_movimiento(
  p_empresa_id uuid,
  p_anulacion_id uuid,
  p_clave_idempotencia text,
  p_movimiento_anulado_id uuid,
  p_motivo_id uuid,
  p_texto_libre text default null
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_motivo public.motivos%rowtype;
  v_motivo_original public.motivos%rowtype;
  v_texto text := nullif(btrim(coalesce(p_texto_libre, '')), '');
  v_hash text;
  v_idem privado.operaciones_idempotencia%rowtype;
  v_original public.movimientos%rowtype;
  v_loc uuid;
  v_prod uuid;
  v_activa boolean;
  v_controla boolean;
  v_version integer;
  v_activo boolean;
  v_linea public.movimiento_lineas%rowtype;
  v_qty integer;
  v_src uuid;
  v_dest uuid;
begin
  if v_uid is null then
    raise exception using errcode = '28000', message = 'Se requiere una sesión autenticada';
  end if;

  if not coalesce(privado.es_administrador(p_empresa_id), false) then
    raise exception using errcode = '42501', message = 'Solo el administrador puede anular movimientos';
  end if;

  if p_empresa_id is null or p_anulacion_id is null or p_movimiento_anulado_id is null
     or p_motivo_id is null then
    raise exception using errcode = '22004', message = 'Faltan identificadores de la anulación';
  end if;

  if p_clave_idempotencia is null or btrim(p_clave_idempotencia) = ''
     or char_length(btrim(p_clave_idempotencia)) > 120 then
    raise exception using errcode = '22023', message = 'La clave de idempotencia es obligatoria';
  end if;

  if p_texto_libre is not null and char_length(v_texto) > 500 then
    raise exception using errcode = '23514', message = 'El texto libre no puede superar 500 caracteres';
  end if;

  select *
    into v_motivo
  from public.motivos m
  where m.empresa_id = p_empresa_id
    and m.id = p_motivo_id;

  if not found then
    raise exception using errcode = '23503', message = 'El motivo no pertenece a la empresa';
  end if;

  if not v_motivo.activo then
    raise exception using errcode = '23514', message = 'El motivo está desactivado';
  end if;

  if v_motivo.tipo <> 'anulacion' then
    raise exception using errcode = '23514', message = 'El motivo no corresponde a una anulación';
  end if;

  if v_motivo.origen = 'sistema' then
    raise exception using errcode = '23514', message = 'Los motivos de sistema no se pueden elegir';
  end if;

  if v_motivo.es_otro and (v_texto is null or v_texto = '') then
    raise exception using errcode = '23514', message = 'El motivo Otro exige texto libre';
  end if;

  select *
    into v_original
  from public.movimientos m
  where m.empresa_id = p_empresa_id
    and m.id = p_movimiento_anulado_id;

  if not found then
    raise exception using errcode = '23503', message = 'El movimiento a anular no existe en la empresa';
  end if;

  if v_original.tipo = 'anulacion' then
    raise exception using errcode = '23514', message = 'Una anulación no se anula';
  end if;

  select *
    into v_motivo_original
  from public.motivos m
  where m.empresa_id = p_empresa_id
    and m.id = v_original.motivo_id;

  if v_motivo_original.codigo in ('asignacion_vencimiento', 'consolidacion_vencimiento') then
    raise exception using
      errcode = '23514',
      message = 'Los ajustes de sistema de vencimiento no se anulan';
  end if;

  v_hash := md5(jsonb_build_object(
    'anulacion_id', p_anulacion_id,
    'movimiento_anulado_id', p_movimiento_anulado_id,
    'motivo_id', p_motivo_id,
    'texto_libre', v_texto
  )::text);

  perform pg_advisory_xact_lock(
    hashtextextended('movimiento:' || p_empresa_id::text || ':' || btrim(p_clave_idempotencia), 0)
  );

  select *
    into v_idem
  from privado.operaciones_idempotencia oi
  where oi.empresa_id = p_empresa_id
    and oi.clave_idempotencia = btrim(p_clave_idempotencia);

  if found then
    if v_idem.hash_payload <> v_hash or v_idem.movimiento_id is distinct from p_anulacion_id then
      raise exception using
        errcode = '23505',
        message = 'La clave de idempotencia ya se usó con otros datos';
    end if;
    return v_idem.movimiento_id;
  end if;

  -- Bloquear primero ubicaciones afectadas, ordenadas por id
  for v_loc in
    select distinct x
    from (
      select l.ubicacion_id as x
      from public.movimiento_lineas l
      where l.empresa_id = p_empresa_id
        and l.movimiento_id = p_movimiento_anulado_id
      union
      select l.ubicacion_destino_id
      from public.movimiento_lineas l
      where l.empresa_id = p_empresa_id
        and l.movimiento_id = p_movimiento_anulado_id
        and l.ubicacion_destino_id is not null
      union
      select v_original.ubicacion_id
      where v_original.ubicacion_id is not null
      union
      select v_original.origen_ubicacion_id
      where v_original.origen_ubicacion_id is not null
      union
      select v_original.destino_ubicacion_id
      where v_original.destino_ubicacion_id is not null
    ) q
    order by 1
  loop
    select u.activa
      into v_activa
    from public.ubicaciones u
    where u.empresa_id = p_empresa_id
      and u.id = v_loc
    for update;

    if not found then
      raise exception using errcode = '23503', message = 'La ubicación del movimiento no pertenece a la empresa';
    end if;

    if not v_activa then
      raise exception using
        errcode = '23514',
        message = 'Para anular un movimiento de una ubicación desactivada, primero reactívala';
    end if;
  end loop;

  -- Bloquear productos afectados, ordenados por id, y validar modo de vencimiento
  for v_prod in
    select distinct l.producto_id
    from public.movimiento_lineas l
    where l.empresa_id = p_empresa_id
      and l.movimiento_id = p_movimiento_anulado_id
    order by 1
  loop
    select p.controla_vencimiento, p.version_control_vencimiento, p.activo
      into v_controla, v_version, v_activo
    from public.productos p
    where p.empresa_id = p_empresa_id
      and p.id = v_prod
    for update;

    if not found then
      raise exception using errcode = '23503', message = 'El producto del movimiento no pertenece a la empresa';
    end if;

    if not v_activo then
      raise exception using
        errcode = '23514',
        message = 'Para anular un movimiento de un producto desactivado, primero reactívalo';
    end if;

    if exists (
      select 1
      from public.movimiento_lineas l
      where l.empresa_id = p_empresa_id
        and l.movimiento_id = p_movimiento_anulado_id
        and l.producto_id = v_prod
        and (
          l.version_control_vencimiento <> v_version
          or l.controla_vencimiento <> v_controla
        )
    ) then
      raise exception using
        errcode = '23514',
        message = 'No se puede anular: controla vencimiento del producto cambió después del movimiento';
    end if;
  end loop;

  select *
    into v_original
  from public.movimientos m
  where m.empresa_id = p_empresa_id
    and m.id = p_movimiento_anulado_id
  for update;

  if not found then
    raise exception using errcode = '23503', message = 'El movimiento a anular no existe en la empresa';
  end if;

  if v_original.tipo = 'anulacion' then
    raise exception using errcode = '23514', message = 'Una anulación no se anula';
  end if;

  if v_original.anulado_en is not null or v_original.anulado_por is not null then
    raise exception using errcode = '23505', message = 'El movimiento ya fue anulado';
  end if;

  if exists (
    select 1
    from public.movimientos m
    where m.empresa_id = p_empresa_id
      and m.movimiento_anulado_id = p_movimiento_anulado_id
  ) then
    raise exception using errcode = '23505', message = 'El movimiento ya fue anulado';
  end if;

  if not exists (
    select 1
    from public.movimiento_lineas l
    where l.empresa_id = p_empresa_id
      and l.movimiento_id = p_movimiento_anulado_id
  ) then
    raise exception using errcode = '23514', message = 'El movimiento a anular no tiene líneas';
  end if;

  insert into public.movimientos
    (id, empresa_id, tipo, motivo_id, texto_libre, usuario_id, fecha,
     clave_idempotencia, movimiento_anulado_id)
  values
    (p_anulacion_id, p_empresa_id, 'anulacion', p_motivo_id, v_texto, v_uid,
     clock_timestamp(), btrim(p_clave_idempotencia), p_movimiento_anulado_id);

  for v_linea in
    select l.*
    from public.movimiento_lineas l
    where l.empresa_id = p_empresa_id
      and l.movimiento_id = p_movimiento_anulado_id
    order by l.id
  loop
    if v_original.tipo = 'transferencia' then
      if v_linea.ubicacion_destino_id is null then
        raise exception using errcode = '23514', message = 'La transferencia original no tiene ubicación destino';
      end if;
      v_qty := v_linea.cantidad;
      v_src := v_linea.ubicacion_destino_id;
      v_dest := v_linea.ubicacion_id;
    else
      v_qty := -v_linea.cantidad;
      v_src := v_linea.ubicacion_id;
      v_dest := null;
    end if;

    if v_qty = 0 then
      raise exception using errcode = '23514', message = 'La reversión no puede tener cantidad cero';
    end if;

    insert into public.movimiento_lineas
      (id, empresa_id, movimiento_id, producto_id, ubicacion_id, ubicacion_destino_id,
       cantidad, fecha_vencimiento, codigo_lote, controla_vencimiento, version_control_vencimiento)
    values
      (gen_random_uuid(), p_empresa_id, p_anulacion_id, v_linea.producto_id, v_src, v_dest,
       v_qty, v_linea.fecha_vencimiento, v_linea.codigo_lote,
       v_linea.controla_vencimiento, v_linea.version_control_vencimiento);

    if v_dest is null then
      if v_qty > 0 then
        perform privado.sumar_stock(
          p_empresa_id, v_linea.producto_id, v_src, v_linea.controla_vencimiento,
          v_linea.fecha_vencimiento, v_linea.codigo_lote, v_qty
        );
      else
        perform privado.restar_stock(
          p_empresa_id, v_linea.producto_id, v_src, v_linea.controla_vencimiento,
          v_linea.fecha_vencimiento, v_linea.codigo_lote, -v_qty
        );
      end if;
    else
      perform privado.restar_stock(
        p_empresa_id, v_linea.producto_id, v_src, v_linea.controla_vencimiento,
        v_linea.fecha_vencimiento, v_linea.codigo_lote, v_qty
      );
      perform privado.sumar_stock(
        p_empresa_id, v_linea.producto_id, v_dest, v_linea.controla_vencimiento,
        v_linea.fecha_vencimiento, v_linea.codigo_lote, v_qty
      );
    end if;
  end loop;

  insert into public.movimiento_costos
    (empresa_id, movimiento_id, producto_id, costo_vigente_centavos)
  select
    p_empresa_id,
    p_anulacion_id,
    x.producto_id,
    coalesce(pc.costo_centavos, 0)
  from (
    select distinct l.producto_id
    from public.movimiento_lineas l
    where l.empresa_id = p_empresa_id
      and l.movimiento_id = p_movimiento_anulado_id
  ) x
  left join public.producto_costos pc
    on pc.empresa_id = p_empresa_id
   and pc.producto_id = x.producto_id;

  update public.movimientos m
  set anulado_en = clock_timestamp(),
      anulado_por = v_uid
  where m.empresa_id = p_empresa_id
    and m.id = p_movimiento_anulado_id;

  insert into privado.operaciones_idempotencia
    (empresa_id, clave_idempotencia, hash_payload, movimiento_id, resultado)
  values (
    p_empresa_id,
    btrim(p_clave_idempotencia),
    v_hash,
    p_anulacion_id,
    jsonb_build_object('movimiento_id', p_anulacion_id)
  );

  return p_anulacion_id;
end;
$$;

-- ============================================================
-- Activar controla vencimiento con stock: reparte el stock actual
-- entre fechas/códigos mediante un ajuste de sistema no anulable.
-- ============================================================
create function public.activar_control_vencimiento(
  p_empresa_id uuid,
  p_producto_id uuid,
  p_movimiento_id uuid,
  p_clave_idempotencia text,
  p_lineas jsonb
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_hash text;
  v_idem privado.operaciones_idempotencia%rowtype;
  v_loc uuid;
  v_controla boolean;
  v_version integer;
  v_activo boolean;
  v_stock_total bigint;
  v_motivo_id uuid;
  v_version_nueva integer;
  v_line jsonb;
  v_line_id uuid;
  v_line_loc uuid;
  v_cantidad integer;
  v_fecha date;
  v_codigo text;
begin
  if v_uid is null then
    raise exception using errcode = '28000', message = 'Se requiere una sesión autenticada';
  end if;

  if not coalesce(privado.puede_gestionar_catalogo(p_empresa_id), false) then
    raise exception using errcode = '42501', message = 'No tienes permiso para activar controla vencimiento';
  end if;

  if p_empresa_id is null or p_producto_id is null or p_movimiento_id is null then
    raise exception using errcode = '22004', message = 'Faltan identificadores';
  end if;

  if p_clave_idempotencia is null or btrim(p_clave_idempotencia) = ''
     or char_length(btrim(p_clave_idempotencia)) > 120 then
    raise exception using errcode = '22023', message = 'La clave de idempotencia es obligatoria';
  end if;

  if p_lineas is null or jsonb_typeof(p_lineas) <> 'array' then
    raise exception using errcode = '22023', message = 'Las líneas de asignación deben ser un arreglo';
  end if;

  if exists (
    select 1
    from jsonb_array_elements(p_lineas) e
    where e->>'id' is null
       or e->>'ubicacion_id' is null
       or e->>'cantidad' is null
       or nullif(btrim(e->>'fecha_vencimiento'), '') is null
  ) then
    raise exception using errcode = '22023', message = 'Cada línea requiere id, ubicación, cantidad y fecha';
  end if;

  v_hash := md5(jsonb_build_object(
    'operacion', 'activar_control_vencimiento',
    'producto_id', p_producto_id,
    'movimiento_id', p_movimiento_id,
    'lineas', p_lineas
  )::text);

  perform pg_advisory_xact_lock(
    hashtextextended('movimiento:' || p_empresa_id::text || ':' || btrim(p_clave_idempotencia), 0)
  );

  select *
    into v_idem
  from privado.operaciones_idempotencia oi
  where oi.empresa_id = p_empresa_id
    and oi.clave_idempotencia = btrim(p_clave_idempotencia);

  if found then
    if v_idem.hash_payload <> v_hash
       or (v_idem.movimiento_id is not null
           and v_idem.movimiento_id is distinct from p_movimiento_id) then
      raise exception using
        errcode = '23505',
        message = 'La clave de idempotencia ya se usó con otros datos';
    end if;
    return v_idem.movimiento_id;
  end if;

  for v_loc in
    select u.id
    from public.ubicaciones u
    where u.empresa_id = p_empresa_id
    order by u.id
  loop
    perform 1
    from public.ubicaciones u
    where u.empresa_id = p_empresa_id
      and u.id = v_loc
    for update;
  end loop;

  select p.controla_vencimiento, p.version_control_vencimiento, p.activo
    into v_controla, v_version, v_activo
  from public.productos p
  where p.empresa_id = p_empresa_id
    and p.id = p_producto_id
  for update;

  if not found then
    raise exception using errcode = '23503', message = 'El producto no pertenece a la empresa';
  end if;

  if not v_activo then
    raise exception using errcode = '23514', message = 'El producto debe estar activo';
  end if;

  if v_controla then
    raise exception using errcode = '23514', message = 'El producto ya controla vencimiento';
  end if;

  select coalesce(sum(s.cantidad), 0)
    into v_stock_total
  from public.stock s
  where s.empresa_id = p_empresa_id
    and s.producto_id = p_producto_id;

  if v_stock_total = 0 then
    if jsonb_array_length(p_lineas) > 0 then
      raise exception using errcode = '23514', message = 'No hay stock para asignar fechas de vencimiento';
    end if;

    update public.productos p
    set controla_vencimiento = true
    where p.empresa_id = p_empresa_id
      and p.id = p_producto_id;

    insert into privado.operaciones_idempotencia
      (empresa_id, clave_idempotencia, hash_payload, movimiento_id, resultado)
    values (
      p_empresa_id, btrim(p_clave_idempotencia), v_hash, null,
      jsonb_build_object('activado', true)
    );

    return null;
  end if;

  if jsonb_array_length(p_lineas) = 0 then
    raise exception using
      errcode = '23514',
      message = 'Debes repartir el stock existente entre fechas de vencimiento';
  end if;

  if exists (
    select 1
    from jsonb_array_elements(p_lineas) e
    where (e->>'cantidad')::integer <= 0
       or char_length(btrim(coalesce(e->>'codigo_lote', ''))) > 80
  ) then
    raise exception using errcode = '23514', message = 'Cantidad o código de lote inválidos en la asignación';
  end if;

  if (
    select count(distinct e->>'id')
    from jsonb_array_elements(p_lineas) e
  ) <> jsonb_array_length(p_lineas) then
    raise exception using errcode = '23514', message = 'Los identificadores de línea no se repiten';
  end if;

  if exists (
    select 1
    from jsonb_array_elements(p_lineas) e
    group by
      (e->>'ubicacion_id'),
      (e->>'fecha_vencimiento'),
      coalesce(nullif(btrim(e->>'codigo_lote'), ''), '')
    having count(*) > 1
  ) then
    raise exception using
      errcode = '23514',
      message = 'No se permite repetir ubicación y lote en la asignación';
  end if;

  if exists (
    select 1
    from jsonb_array_elements(p_lineas) e
    left join public.ubicaciones u
      on u.empresa_id = p_empresa_id
     and u.id = (e->>'ubicacion_id')::uuid
    where u.id is null or not u.activa
  ) then
    raise exception using
      errcode = '23514',
      message = 'La ubicación de la asignación debe estar activa y pertenecer a la empresa';
  end if;

  if exists (
    with lineas as (
      select
        (e->>'ubicacion_id')::uuid as ubicacion_id,
        sum((e->>'cantidad')::integer) as cantidad
      from jsonb_array_elements(p_lineas) e
      group by 1
    ),
    actual as (
      select s.ubicacion_id, s.cantidad
      from public.stock s
      where s.empresa_id = p_empresa_id
        and s.producto_id = p_producto_id
        and s.cantidad > 0
    )
    select 1
    from lineas l
    full join actual a on a.ubicacion_id = l.ubicacion_id
    where coalesce(l.cantidad, 0) <> coalesce(a.cantidad, 0)
  ) then
    raise exception using
      errcode = '23514',
      message = 'Las fechas asignadas deben sumar exactamente el stock por ubicación';
  end if;

  select m.id
    into v_motivo_id
  from public.motivos m
  where m.empresa_id = p_empresa_id
    and m.tipo = 'ajuste'
    and m.codigo = 'asignacion_vencimiento';

  if not found then
    raise exception using errcode = '23514', message = 'Falta el motivo de sistema de asignación de vencimiento';
  end if;

  v_version_nueva := v_version + 1;

  insert into public.movimientos
    (id, empresa_id, tipo, motivo_id, usuario_id, fecha, clave_idempotencia)
  values
    (p_movimiento_id, p_empresa_id, 'ajuste', v_motivo_id, v_uid,
     clock_timestamp(), btrim(p_clave_idempotencia));

  update public.stock s
  set cantidad = 0,
      actualizado_en = clock_timestamp()
  where s.empresa_id = p_empresa_id
    and s.producto_id = p_producto_id
    and s.cantidad > 0;

  for v_line in
    select e from jsonb_array_elements(p_lineas) e
  loop
    v_line_id := (v_line->>'id')::uuid;
    v_line_loc := (v_line->>'ubicacion_id')::uuid;
    v_cantidad := (v_line->>'cantidad')::integer;
    v_fecha := (v_line->>'fecha_vencimiento')::date;
    v_codigo := btrim(coalesce(v_line->>'codigo_lote', ''));

    insert into public.movimiento_lineas
      (id, empresa_id, movimiento_id, producto_id, ubicacion_id, ubicacion_destino_id,
       cantidad, fecha_vencimiento, codigo_lote, controla_vencimiento, version_control_vencimiento)
    values
      (v_line_id, p_empresa_id, p_movimiento_id, p_producto_id, v_line_loc, null,
       v_cantidad, v_fecha, v_codigo, true, v_version_nueva);

    perform privado.sumar_stock(
      p_empresa_id, p_producto_id, v_line_loc, true, v_fecha, v_codigo, v_cantidad
    );
  end loop;

  update public.productos p
  set controla_vencimiento = true
  where p.empresa_id = p_empresa_id
    and p.id = p_producto_id;

  insert into public.movimiento_costos
    (empresa_id, movimiento_id, producto_id, costo_vigente_centavos)
  select p_empresa_id, p_movimiento_id, p_producto_id, coalesce(pc.costo_centavos, 0)
  from (select 1) x
  left join public.producto_costos pc
    on pc.empresa_id = p_empresa_id
   and pc.producto_id = p_producto_id;

  insert into privado.operaciones_idempotencia
    (empresa_id, clave_idempotencia, hash_payload, movimiento_id, resultado)
  values (
    p_empresa_id, btrim(p_clave_idempotencia), v_hash, p_movimiento_id,
    jsonb_build_object('movimiento_id', p_movimiento_id)
  );

  return p_movimiento_id;
end;
$$;

-- ============================================================
-- Apagar controla vencimiento: solo administrador; exige que no
-- haya lotes vencidos con stock y consolida los lotes en stock.
-- ============================================================
create function public.apagar_control_vencimiento(
  p_empresa_id uuid,
  p_producto_id uuid,
  p_movimiento_id uuid,
  p_clave_idempotencia text
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_hash text;
  v_idem privado.operaciones_idempotencia%rowtype;
  v_loc uuid;
  v_controla boolean;
  v_version integer;
  v_stock_lotes_total bigint;
  v_motivo_id uuid;
  v_version_nueva integer;
  v_lote public.stock_lotes%rowtype;
  v_hoy date := (clock_timestamp() at time zone 'America/La_Paz')::date;
begin
  if v_uid is null then
    raise exception using errcode = '28000', message = 'Se requiere una sesión autenticada';
  end if;

  if not coalesce(privado.es_administrador(p_empresa_id), false) then
    raise exception using errcode = '42501', message = 'Solo el administrador puede apagar controla vencimiento';
  end if;

  if p_empresa_id is null or p_producto_id is null or p_movimiento_id is null then
    raise exception using errcode = '22004', message = 'Faltan identificadores';
  end if;

  if p_clave_idempotencia is null or btrim(p_clave_idempotencia) = ''
     or char_length(btrim(p_clave_idempotencia)) > 120 then
    raise exception using errcode = '22023', message = 'La clave de idempotencia es obligatoria';
  end if;

  v_hash := md5(jsonb_build_object(
    'operacion', 'apagar_control_vencimiento',
    'producto_id', p_producto_id,
    'movimiento_id', p_movimiento_id
  )::text);

  perform pg_advisory_xact_lock(
    hashtextextended('movimiento:' || p_empresa_id::text || ':' || btrim(p_clave_idempotencia), 0)
  );

  select *
    into v_idem
  from privado.operaciones_idempotencia oi
  where oi.empresa_id = p_empresa_id
    and oi.clave_idempotencia = btrim(p_clave_idempotencia);

  if found then
    if v_idem.hash_payload <> v_hash
       or (v_idem.movimiento_id is not null
           and v_idem.movimiento_id is distinct from p_movimiento_id) then
      raise exception using
        errcode = '23505',
        message = 'La clave de idempotencia ya se usó con otros datos';
    end if;
    return v_idem.movimiento_id;
  end if;

  for v_loc in
    select u.id
    from public.ubicaciones u
    where u.empresa_id = p_empresa_id
    order by u.id
  loop
    perform 1
    from public.ubicaciones u
    where u.empresa_id = p_empresa_id
      and u.id = v_loc
    for update;
  end loop;

  select p.controla_vencimiento, p.version_control_vencimiento
    into v_controla, v_version
  from public.productos p
  where p.empresa_id = p_empresa_id
    and p.id = p_producto_id
  for update;

  if not found then
    raise exception using errcode = '23503', message = 'El producto no pertenece a la empresa';
  end if;

  if not v_controla then
    raise exception using errcode = '23514', message = 'El producto no controla vencimiento';
  end if;

  if exists (
    select 1
    from public.stock_lotes sl
    where sl.empresa_id = p_empresa_id
      and sl.producto_id = p_producto_id
      and sl.cantidad > 0
      and sl.fecha_vencimiento < v_hoy
  ) then
    raise exception using
      errcode = '23514',
      message = 'No se puede apagar controla vencimiento mientras haya lotes vencidos con stock';
  end if;

  select coalesce(sum(sl.cantidad), 0)
    into v_stock_lotes_total
  from public.stock_lotes sl
  where sl.empresa_id = p_empresa_id
    and sl.producto_id = p_producto_id;

  if v_stock_lotes_total = 0 then
    update public.productos p
    set controla_vencimiento = false
    where p.empresa_id = p_empresa_id
      and p.id = p_producto_id;

    insert into privado.operaciones_idempotencia
      (empresa_id, clave_idempotencia, hash_payload, movimiento_id, resultado)
    values (
      p_empresa_id, btrim(p_clave_idempotencia), v_hash, null,
      jsonb_build_object('apagado', true)
    );

    return null;
  end if;

  select m.id
    into v_motivo_id
  from public.motivos m
  where m.empresa_id = p_empresa_id
    and m.tipo = 'ajuste'
    and m.codigo = 'consolidacion_vencimiento';

  if not found then
    raise exception using errcode = '23514', message = 'Falta el motivo de sistema de consolidación de vencimiento';
  end if;

  v_version_nueva := v_version + 1;

  insert into public.movimientos
    (id, empresa_id, tipo, motivo_id, usuario_id, fecha, clave_idempotencia)
  values
    (p_movimiento_id, p_empresa_id, 'ajuste', v_motivo_id, v_uid,
     clock_timestamp(), btrim(p_clave_idempotencia));

  for v_lote in
    select sl.*
    from public.stock_lotes sl
    where sl.empresa_id = p_empresa_id
      and sl.producto_id = p_producto_id
      and sl.cantidad > 0
    order by sl.ubicacion_id, sl.fecha_vencimiento, sl.codigo_lote
  loop
    insert into public.movimiento_lineas
      (id, empresa_id, movimiento_id, producto_id, ubicacion_id, ubicacion_destino_id,
       cantidad, fecha_vencimiento, codigo_lote, controla_vencimiento, version_control_vencimiento)
    values
      (gen_random_uuid(), p_empresa_id, p_movimiento_id, p_producto_id, v_lote.ubicacion_id, null,
       v_lote.cantidad, v_lote.fecha_vencimiento, v_lote.codigo_lote, false, v_version_nueva);

    update public.stock_lotes sl
    set cantidad = 0,
        actualizado_en = clock_timestamp()
    where sl.empresa_id = p_empresa_id
      and sl.producto_id = p_producto_id
      and sl.ubicacion_id = v_lote.ubicacion_id
      and sl.fecha_vencimiento = v_lote.fecha_vencimiento
      and sl.codigo_lote = v_lote.codigo_lote;

    perform privado.sumar_stock(
      p_empresa_id, p_producto_id, v_lote.ubicacion_id, false, null::date, null::text, v_lote.cantidad
    );
  end loop;

  update public.productos p
  set controla_vencimiento = false
  where p.empresa_id = p_empresa_id
    and p.id = p_producto_id;

  insert into public.movimiento_costos
    (empresa_id, movimiento_id, producto_id, costo_vigente_centavos)
  select p_empresa_id, p_movimiento_id, p_producto_id, coalesce(pc.costo_centavos, 0)
  from (select 1) x
  left join public.producto_costos pc
    on pc.empresa_id = p_empresa_id
   and pc.producto_id = p_producto_id;

  insert into privado.operaciones_idempotencia
    (empresa_id, clave_idempotencia, hash_payload, movimiento_id, resultado)
  values (
    p_empresa_id, btrim(p_clave_idempotencia), v_hash, p_movimiento_id,
    jsonb_build_object('movimiento_id', p_movimiento_id)
  );

  return p_movimiento_id;
end;
$$;

-- ============================================================
-- Triggers de siembra, integridad e inmutabilidad
-- ============================================================
create trigger empresas_sembrar_motivos
after insert on public.empresas
for each row execute function privado.trigger_sembrar_motivos();

create trigger motivos_normalizar
before insert or update on public.motivos
for each row execute function privado.normalizar_motivo();

create trigger motivos_gestionar_estado
before update on public.motivos
for each row execute function privado.gestionar_estado_motivo();

create trigger motivos_impedir_borrado
before delete on public.motivos
for each row execute function privado.impedir_borrado_motivo();

create trigger motivos_impedir_truncate
before truncate on public.motivos
for each statement execute function privado.impedir_borrado_motivo();

create trigger stock_impedir_borrado
before delete on public.stock
for each row execute function privado.impedir_borrado_stock();

create trigger stock_impedir_truncate
before truncate on public.stock
for each statement execute function privado.impedir_borrado_stock();

create trigger stock_lotes_impedir_borrado
before delete on public.stock_lotes
for each row execute function privado.impedir_borrado_stock();

create trigger stock_lotes_impedir_truncate
before truncate on public.stock_lotes
for each statement execute function privado.impedir_borrado_stock();

create trigger movimientos_validar
before insert on public.movimientos
for each row execute function privado.validar_movimiento();

create trigger movimientos_proteger
before update or delete on public.movimientos
for each row execute function privado.proteger_movimiento();

create trigger movimientos_proteger_truncate
before truncate on public.movimientos
for each statement execute function privado.proteger_movimiento();

create trigger movimiento_lineas_proteger
before update or delete on public.movimiento_lineas
for each row execute function privado.proteger_linea_movimiento();

create trigger movimiento_lineas_proteger_truncate
before truncate on public.movimiento_lineas
for each statement execute function privado.proteger_linea_movimiento();

create trigger movimiento_costos_proteger
before update or delete on public.movimiento_costos
for each row execute function privado.proteger_costo_movimiento();

create trigger movimiento_costos_proteger_truncate
before truncate on public.movimiento_costos
for each statement execute function privado.proteger_costo_movimiento();

create trigger operaciones_idempotencia_proteger
before update or delete on privado.operaciones_idempotencia
for each row execute function privado.proteger_idempotencia();

create trigger operaciones_idempotencia_proteger_truncate
before truncate on privado.operaciones_idempotencia
for each statement execute function privado.proteger_idempotencia();

-- ============================================================
-- RLS
-- ============================================================
alter table public.motivos enable row level security;
alter table public.stock enable row level security;
alter table public.stock_lotes enable row level security;
alter table public.movimientos enable row level security;
alter table public.movimiento_lineas enable row level security;
alter table public.movimiento_costos enable row level security;
alter table privado.operaciones_idempotencia enable row level security;

create policy motivos_select
on public.motivos for select to authenticated
using (
  privado.es_administrador(empresa_id)
  or privado.mi_rol(empresa_id) = 'almacenero'
);

create policy motivos_insert
on public.motivos for insert to authenticated
with check (privado.es_administrador(empresa_id));

create policy motivos_update
on public.motivos for update to authenticated
using (privado.es_administrador(empresa_id))
with check (privado.es_administrador(empresa_id));

create policy stock_select
on public.stock for select to authenticated
using (
  privado.es_administrador(empresa_id)
  or privado.mi_rol(empresa_id) = 'almacenero'
  or (
    privado.mi_rol(empresa_id) = 'vendedor'
    and ubicacion_id = privado.mi_ubicacion_principal(empresa_id)
    and privado.producto_activo(producto_id)
  )
);

create policy stock_lotes_select
on public.stock_lotes for select to authenticated
using (
  privado.es_administrador(empresa_id)
  or privado.mi_rol(empresa_id) = 'almacenero'
  or (
    privado.mi_rol(empresa_id) = 'vendedor'
    and ubicacion_id = privado.mi_ubicacion_principal(empresa_id)
    and privado.producto_activo(producto_id)
  )
);

-- Movimientos, líneas y costo copiado: el vendedor no lee historial.
create policy movimientos_select
on public.movimientos for select to authenticated
using (
  privado.es_administrador(empresa_id)
  or privado.mi_rol(empresa_id) = 'almacenero'
);

create policy movimiento_lineas_select
on public.movimiento_lineas for select to authenticated
using (
  privado.es_administrador(empresa_id)
  or privado.mi_rol(empresa_id) = 'almacenero'
);

-- Costo copiado: solo quien tiene "Ver costos" en la empresa.
create policy movimiento_costos_select
on public.movimiento_costos for select to authenticated
using (privado.tiene_permiso_ver_costos(empresa_id));

-- ============================================================
-- Privilegios de tablas
-- ============================================================
revoke all on table public.motivos, public.stock, public.stock_lotes,
  public.movimientos, public.movimiento_lineas, public.movimiento_costos
  from public, anon, authenticated;

revoke all on table privado.operaciones_idempotencia
  from public, anon, authenticated;

grant select on public.motivos to authenticated;
grant insert (id, empresa_id, tipo, nombre_es)
  on public.motivos to authenticated;
grant update (activo)
  on public.motivos to authenticated;

grant select on public.stock to authenticated;
grant select on public.stock_lotes to authenticated;
grant select on public.movimientos to authenticated;
grant select on public.movimiento_lineas to authenticated;
grant select on public.movimiento_costos to authenticated;

-- ============================================================
-- Privilegios de funciones
-- ============================================================
revoke all on function privado.sembrar_motivos_empresa(uuid) from public, anon, authenticated;
revoke all on function privado.trigger_sembrar_motivos() from public, anon, authenticated;
revoke all on function privado.normalizar_motivo() from public, anon, authenticated;
revoke all on function privado.gestionar_estado_motivo() from public, anon, authenticated;
revoke all on function privado.impedir_borrado_motivo() from public, anon, authenticated;
revoke all on function privado.gestionar_estado_producto() from public, anon, authenticated;
revoke all on function privado.gestionar_estado_ubicacion() from public, anon, authenticated;
revoke all on function privado.sumar_stock(uuid, uuid, uuid, boolean, date, text, integer) from public, anon, authenticated;
revoke all on function privado.restar_stock(uuid, uuid, uuid, boolean, date, text, integer) from public, anon, authenticated;
revoke all on function privado.validar_movimiento() from public, anon, authenticated;
revoke all on function privado.proteger_movimiento() from public, anon, authenticated;
revoke all on function privado.proteger_linea_movimiento() from public, anon, authenticated;
revoke all on function privado.proteger_costo_movimiento() from public, anon, authenticated;
revoke all on function privado.impedir_borrado_stock() from public, anon, authenticated;
revoke all on function privado.proteger_idempotencia() from public, anon, authenticated;
revoke all on function privado.ejecutar_movimiento(uuid, uuid, text, text, uuid, uuid, uuid, uuid, jsonb, text, jsonb)
  from public, anon, authenticated;

revoke all on function public.registrar_entrada(uuid, uuid, text, uuid, uuid, jsonb, text, jsonb)
  from public, anon, authenticated;
revoke all on function public.registrar_salida(uuid, uuid, text, uuid, uuid, jsonb, text)
  from public, anon, authenticated;
revoke all on function public.registrar_ajuste(uuid, uuid, text, uuid, uuid, jsonb, text)
  from public, anon, authenticated;
revoke all on function public.registrar_transferencia(uuid, uuid, text, uuid, uuid, uuid, jsonb, text)
  from public, anon, authenticated;
revoke all on function public.anular_movimiento(uuid, uuid, text, uuid, uuid, text)
  from public, anon, authenticated;
revoke all on function public.activar_control_vencimiento(uuid, uuid, uuid, text, jsonb)
  from public, anon, authenticated;
revoke all on function public.apagar_control_vencimiento(uuid, uuid, uuid, text)
  from public, anon, authenticated;

grant execute on function public.registrar_entrada(uuid, uuid, text, uuid, uuid, jsonb, text, jsonb)
  to authenticated;
grant execute on function public.registrar_salida(uuid, uuid, text, uuid, uuid, jsonb, text)
  to authenticated;
grant execute on function public.registrar_ajuste(uuid, uuid, text, uuid, uuid, jsonb, text)
  to authenticated;
grant execute on function public.registrar_transferencia(uuid, uuid, text, uuid, uuid, uuid, jsonb, text)
  to authenticated;
grant execute on function public.anular_movimiento(uuid, uuid, text, uuid, uuid, text)
  to authenticated;
grant execute on function public.activar_control_vencimiento(uuid, uuid, uuid, text, jsonb)
  to authenticated;
grant execute on function public.apagar_control_vencimiento(uuid, uuid, uuid, text)
  to authenticated;

commit;
