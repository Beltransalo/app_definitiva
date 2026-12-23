begin;

-- ============================================================
-- Bloque C2: costo promedio ponderado en compras, retroceso al
-- anular compras, precios de compra por línea y avisos de costo.
-- No modifica las firmas de las RPC de C1.
-- Migración preparada sin aplicar.
-- ============================================================

-- ============================================================
-- Historial interno de cambios de costo (solo agregar)
-- ============================================================
create table privado.cambios_costo (
  id bigint generated always as identity primary key,
  empresa_id uuid not null references public.empresas(id),
  producto_id uuid not null,
  origen text not null,
  movimiento_id uuid,
  cambio_anulado_id bigint,
  costo_anterior_centavos integer not null,
  costo_nuevo_centavos integer not null,
  creado_en timestamptz not null default clock_timestamp(),
  constraint cambios_costo_origen_ck check (
    origen in ('compra', 'manual', 'anulacion')
  ),
  constraint cambios_costo_costos_ck check (
    costo_anterior_centavos >= 0 and costo_nuevo_centavos >= 0
  ),
  constraint cambios_costo_campos_ck check (
    (origen = 'compra' and movimiento_id is not null and cambio_anulado_id is null)
    or (origen = 'manual' and movimiento_id is null and cambio_anulado_id is null)
    or (origen = 'anulacion' and movimiento_id is not null and cambio_anulado_id is not null)
  ),
  constraint cambios_costo_producto_fk foreign key (empresa_id, producto_id)
    references public.productos (empresa_id, id),
  constraint cambios_costo_movimiento_fk foreign key (empresa_id, movimiento_id)
    references public.movimientos (empresa_id, id),
  constraint cambios_costo_anulado_fk foreign key (cambio_anulado_id)
    references privado.cambios_costo (id)
);

create unique index cambios_costo_compra_uidx
  on privado.cambios_costo (empresa_id, movimiento_id, producto_id)
  where origen = 'compra';

create unique index cambios_costo_anulacion_uidx
  on privado.cambios_costo (cambio_anulado_id)
  where origen = 'anulacion';

create index cambios_costo_producto_orden_idx
  on privado.cambios_costo (empresa_id, producto_id, id);

create index cambios_costo_movimiento_idx
  on privado.cambios_costo (empresa_id, movimiento_id);

-- ============================================================
-- Precio de compra pagado por cada línea (solo agregar)
-- ============================================================
create table public.movimiento_precios_compra (
  empresa_id uuid not null references public.empresas(id),
  movimiento_id uuid not null,
  linea_id uuid not null,
  producto_id uuid not null,
  precio_compra_centavos integer not null,
  creado_en timestamptz not null default clock_timestamp(),
  constraint movimiento_precios_compra_pk primary key (empresa_id, linea_id),
  constraint movimiento_precios_compra_precio_ck check (precio_compra_centavos > 0),
  constraint movimiento_precios_compra_linea_fk foreign key (empresa_id, linea_id)
    references public.movimiento_lineas (empresa_id, id),
  constraint movimiento_precios_compra_movimiento_fk foreign key (empresa_id, movimiento_id)
    references public.movimientos (empresa_id, id),
  constraint movimiento_precios_compra_producto_fk foreign key (empresa_id, producto_id)
    references public.productos (empresa_id, id)
);

create index movimiento_precios_compra_movimiento_idx
  on public.movimiento_precios_compra (empresa_id, movimiento_id);

create index movimiento_precios_compra_producto_idx
  on public.movimiento_precios_compra (empresa_id, producto_id);

-- ============================================================
-- Avisos de costo revisables solo por el administrador
-- ============================================================
create table public.avisos_costo (
  id uuid primary key default gen_random_uuid(),
  empresa_id uuid not null references public.empresas(id),
  producto_id uuid not null,
  tipo text not null,
  movimiento_compra_id uuid not null,
  movimiento_anulacion_id uuid,
  costo_anterior_centavos integer not null,
  costo_nuevo_centavos integer not null,
  costo_sugerido_centavos integer,
  creado_en timestamptz not null default clock_timestamp(),
  revisado_en timestamptz,
  revisado_por uuid references public.usuarios(id),
  constraint avisos_costo_tipo_ck check (
    tipo in ('compra', 'anulacion_sin_retroceso')
  ),
  constraint avisos_costo_costos_ck check (
    costo_anterior_centavos >= 0
    and costo_nuevo_centavos >= 0
    and (costo_sugerido_centavos is null or costo_sugerido_centavos >= 0)
  ),
  constraint avisos_costo_tipo_campos_ck check (
    (
      tipo = 'compra'
      and movimiento_anulacion_id is null
      and costo_sugerido_centavos is null
      and costo_anterior_centavos <> costo_nuevo_centavos
    )
    or (
      tipo = 'anulacion_sin_retroceso'
      and movimiento_anulacion_id is not null
      and costo_sugerido_centavos is not null
      and costo_anterior_centavos = costo_nuevo_centavos
    )
  ),
  constraint avisos_costo_revision_ck check (
    (revisado_en is null) = (revisado_por is null)
  ),
  constraint avisos_costo_producto_fk foreign key (empresa_id, producto_id)
    references public.productos (empresa_id, id),
  constraint avisos_costo_movimiento_compra_fk foreign key (empresa_id, movimiento_compra_id)
    references public.movimientos (empresa_id, id),
  constraint avisos_costo_movimiento_anulacion_fk foreign key (empresa_id, movimiento_anulacion_id)
    references public.movimientos (empresa_id, id)
);

create unique index avisos_costo_compra_uidx
  on public.avisos_costo (empresa_id, movimiento_compra_id, producto_id)
  where tipo = 'compra';

create unique index avisos_costo_anulacion_uidx
  on public.avisos_costo (empresa_id, movimiento_anulacion_id, producto_id)
  where tipo = 'anulacion_sin_retroceso';

create index avisos_costo_empresa_creado_idx
  on public.avisos_costo (empresa_id, creado_en desc);

create index avisos_costo_producto_idx
  on public.avisos_costo (empresa_id, producto_id);

create index avisos_costo_revisado_por_idx
  on public.avisos_costo (revisado_por);

-- ============================================================
-- Helpers internos de C2
-- ============================================================
create function privado.entero_positivo_jsonb(p_val jsonb)
returns integer
language plpgsql
immutable
set search_path = ''
as $$
declare
  v_num numeric;
begin
  if p_val is null or jsonb_typeof(p_val) <> 'number' then
    raise exception using
      errcode = '22023',
      message = 'El precio de compra debe ser un entero positivo en centavos';
  end if;

  v_num := (p_val #>> '{}')::numeric;

  if v_num <= 0 or v_num <> trunc(v_num) or v_num > 2147483647 then
    raise exception using
      errcode = '22023',
      message = 'El precio de compra debe ser un entero positivo en centavos';
  end if;

  return v_num::integer;
end;
$$;

create function privado.costo_previo_activo(
  p_empresa_id uuid,
  p_producto_id uuid,
  p_cambio_id bigint
)
returns integer
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce((
    select c.costo_nuevo_centavos
    from privado.cambios_costo c
    where c.empresa_id = p_empresa_id
      and c.producto_id = p_producto_id
      and c.id < p_cambio_id
      and c.origen in ('compra', 'manual')
      and not exists (
        select 1
        from privado.cambios_costo a
        where a.empresa_id = c.empresa_id
          and a.origen = 'anulacion'
          and a.cambio_anulado_id = c.id
      )
    order by c.id desc
    limit 1
  ), 0);
$$;

create function privado.existe_cambio_costo_posterior(
  p_empresa_id uuid,
  p_producto_id uuid,
  p_cambio_id bigint
)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from privado.cambios_costo c
    where c.empresa_id = p_empresa_id
      and c.producto_id = p_producto_id
      and c.id > p_cambio_id
      and c.origen in ('compra', 'manual')
      and not exists (
        select 1
        from privado.cambios_costo a
        where a.empresa_id = c.empresa_id
          and a.origen = 'anulacion'
          and a.cambio_anulado_id = c.id
      )
  );
$$;

-- ============================================================
-- Triggers de costo, inmutabilidad y auditoría
-- ============================================================
create function privado.registrar_cambio_costo_manual()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_contexto text := coalesce(current_setting('privado.cambio_costo_contexto', true), '');
begin
  if v_contexto in ('compra', 'anulacion') then
    return new;
  end if;

  if tg_op = 'INSERT' then
    if new.costo_centavos > 0 then
      insert into privado.cambios_costo
        (empresa_id, producto_id, origen, costo_anterior_centavos, costo_nuevo_centavos)
      values
        (new.empresa_id, new.producto_id, 'manual', 0, new.costo_centavos);
    end if;
  elsif tg_op = 'UPDATE' then
    if new.costo_centavos is distinct from old.costo_centavos then
      insert into privado.cambios_costo
        (empresa_id, producto_id, origen, costo_anterior_centavos, costo_nuevo_centavos)
      values
        (new.empresa_id, new.producto_id, 'manual', old.costo_centavos, new.costo_centavos);
    end if;
  end if;

  return new;
end;
$$;

create function privado.proteger_cambio_costo()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  raise exception using
    errcode = '23514',
    message = 'El historial de cambios de costo es de solo agregar';
end;
$$;

create function privado.proteger_precio_compra()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  raise exception using
    errcode = '23514',
    message = 'El precio de compra de las líneas es de solo agregar';
end;
$$;

create function privado.proteger_aviso_costo()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if tg_op = 'UPDATE' then
    if old.revisado_en is not null or old.revisado_por is not null then
      raise exception using
        errcode = '23514',
        message = 'El aviso de costo ya fue revisado';
    end if;

    if new.revisado_en is null or new.revisado_por is null then
      raise exception using
        errcode = '23514',
        message = 'Solo se permite marcar el aviso de costo como revisado';
    end if;

    if new.revisado_por is distinct from auth.uid() then
      raise exception using
        errcode = '23514',
        message = 'La revisión debe registrar al usuario actual';
    end if;

    if (to_jsonb(new) - 'revisado_en' - 'revisado_por')
       is distinct from (to_jsonb(old) - 'revisado_en' - 'revisado_por') then
      raise exception using
        errcode = '23514',
        message = 'Los datos del aviso de costo son inmutables';
    end if;

    new.revisado_en := clock_timestamp();
    return new;
  end if;

  raise exception using
    errcode = '23514',
    message = 'Los avisos de costo no se eliminan; solo se marcan como revisados';
end;
$$;

-- ============================================================
-- Motor común de movimientos manuales con costo promedio en compras.
-- Misma firma que C1: no se cambian las RPC públicas.
-- ============================================================
create or replace function privado.ejecutar_movimiento(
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
  v_tiene_precio boolean := false;
  v_precio_item record;
  v_precio_clave uuid;
  v_precio_param jsonb := '{}'::jsonb;
  v_stock_antes jsonb := '{}'::jsonb;
  v_stock_producto bigint;
  v_costo_actual integer;
  v_costo_antes integer;
  v_costo_nuevo integer;
  v_precio_linea integer;
  v_cantidad_linea integer;
  v_numerador numeric;
  v_denominador numeric;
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

  if p_precio_compra_centavos is not null
     and jsonb_typeof(p_precio_compra_centavos) <> 'object' then
    raise exception using
      errcode = '22023',
      message = 'El precio de compra por producto debe ser un objeto JSON';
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

  -- Precio de compra: solo motivo base Compra; por producto o por línea.
  v_tiene_precio := p_precio_compra_centavos is not null
    and p_precio_compra_centavos <> '{}'::jsonb;

  if p_precio_compra_centavos is not null then
    for v_precio_item in
      select key, value
      from jsonb_each(p_precio_compra_centavos)
    loop
      begin
        v_precio_clave := v_precio_item.key::uuid;
      exception when invalid_text_representation then
        raise exception using
          errcode = '22023',
          message = 'El producto del precio de compra no es un identificador válido';
      end;

      perform privado.entero_positivo_jsonb(v_precio_item.value);

      if not exists (
        select 1
        from jsonb_array_elements(p_lineas) e
        where (e->>'producto_id')::uuid = v_precio_clave
      ) then
        raise exception using
          errcode = '22023',
          message = 'El precio de compra por producto debe corresponder a una línea de la operación';
      end if;

      v_precio_param := v_precio_param
        || jsonb_build_object(v_precio_clave::text, privado.entero_positivo_jsonb(v_precio_item.value));
    end loop;
  end if;

  for v_line in
    select e from jsonb_array_elements(p_lineas) e
  loop
    if (v_line ? 'precio_compra_centavos')
       and jsonb_typeof(v_line->'precio_compra_centavos') <> 'null' then
      perform privado.entero_positivo_jsonb(v_line->'precio_compra_centavos');
      v_tiene_precio := true;
      if (v_precio_param ? (((v_line->>'producto_id')::uuid)::text)) then
        raise exception using
          errcode = '23514',
          message = 'No se puede enviar precio de compra por producto y por línea para el mismo producto';
      end if;
    end if;
  end loop;

  if v_tiene_precio
     and not (
       p_tipo = 'entrada'
       and v_motivo.origen = 'base'
       and v_motivo.codigo = 'compra'
     ) then
    raise exception using
      errcode = '23514',
      message = 'Solo el motivo base Compra acepta precio de compra';
  end if;

  v_hash := md5(jsonb_build_object(
    'movimiento_id', p_movimiento_id,
    'tipo', p_tipo,
    'motivo_id', p_motivo_id,
    'ubicacion_id', p_ubicacion_id,
    'origen_ubicacion_id', p_origen_ubicacion_id,
    'destino_ubicacion_id', p_destino_ubicacion_id,
    'texto_libre', v_texto,
    'lineas', p_lineas,
    'precio_compra_centavos', p_precio_compra_centavos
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

  -- Stock total de la empresa antes de la entrada, por producto con precio.
  if v_tiene_precio then
    select coalesce(jsonb_object_agg(x.producto_id::text, x.cantidad), '{}'::jsonb)
      into v_stock_antes
    from (
      select
        q.producto_id,
        coalesce((
          select sum(s.cantidad)
          from public.stock s
          where s.empresa_id = p_empresa_id
            and s.producto_id = q.producto_id
        ), 0)::bigint
        + coalesce((
          select sum(sl.cantidad)
          from public.stock_lotes sl
          where sl.empresa_id = p_empresa_id
            and sl.producto_id = q.producto_id
        ), 0)::bigint as cantidad
      from (
        select distinct (e->>'producto_id')::uuid as producto_id
        from jsonb_array_elements(p_lineas) e
      ) q
    ) x;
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

  -- Precio pagado por cada línea con precio (protegido e inmutable).
  if v_tiene_precio then
    for v_line in
      select e from jsonb_array_elements(p_lineas) e
    loop
      v_prod_id := (v_line->>'producto_id')::uuid;

      if (v_line ? 'precio_compra_centavos')
         and jsonb_typeof(v_line->'precio_compra_centavos') <> 'null' then
        v_precio_linea := privado.entero_positivo_jsonb(v_line->'precio_compra_centavos');
      elsif (v_precio_param ? (v_prod_id::text)) then
        v_precio_linea := privado.entero_positivo_jsonb(v_precio_param -> v_prod_id::text);
      else
        v_precio_linea := null;
      end if;

      if v_precio_linea is not null then
        insert into public.movimiento_precios_compra
          (empresa_id, movimiento_id, linea_id, producto_id, precio_compra_centavos)
        values
          (p_empresa_id, p_movimiento_id, (v_line->>'id')::uuid, v_prod_id, v_precio_linea);
      end if;
    end loop;
  end if;

  -- Un solo promedio ponderado por producto y operación.
  if v_tiene_precio then
    for v_prod_id in
      select distinct (e->>'producto_id')::uuid
      from jsonb_array_elements(p_lineas) e
      where (
        (e ? 'precio_compra_centavos')
        and jsonb_typeof(e->'precio_compra_centavos') <> 'null'
      )
      or (v_precio_param ? (((e->>'producto_id')::uuid)::text))
      order by 1
    loop
      select pc.costo_centavos
        into v_costo_actual
      from public.producto_costos pc
      where pc.empresa_id = p_empresa_id
        and pc.producto_id = v_prod_id
      for update;

      if not found then
        perform set_config('privado.cambio_costo_contexto', 'compra', true);
        insert into public.producto_costos (empresa_id, producto_id, costo_centavos)
        values (p_empresa_id, v_prod_id, 0)
        on conflict (empresa_id, producto_id) do nothing;
        perform set_config('privado.cambio_costo_contexto', '', true);

        select pc.costo_centavos
          into v_costo_actual
        from public.producto_costos pc
        where pc.empresa_id = p_empresa_id
          and pc.producto_id = v_prod_id
        for update;
      end if;

      v_costo_antes := coalesce(v_costo_actual, 0);
      v_stock_producto := coalesce((v_stock_antes ->> v_prod_id::text)::bigint, 0);
      v_numerador := 0;
      v_denominador := 0;

      for v_line in
        select e
        from jsonb_array_elements(p_lineas) e
        where (e->>'producto_id')::uuid = v_prod_id
      loop
        v_cantidad_linea := (v_line->>'cantidad')::integer;

        if (v_line ? 'precio_compra_centavos')
           and jsonb_typeof(v_line->'precio_compra_centavos') <> 'null' then
          v_precio_linea := privado.entero_positivo_jsonb(v_line->'precio_compra_centavos');
        elsif (v_precio_param ? (v_prod_id::text)) then
          v_precio_linea := privado.entero_positivo_jsonb(v_precio_param -> v_prod_id::text);
        else
          v_precio_linea := null;
        end if;

        if v_precio_linea is not null then
          v_numerador := v_numerador + (v_cantidad_linea::numeric * v_precio_linea::numeric);
          v_denominador := v_denominador + v_cantidad_linea::numeric;
        elsif v_costo_antes > 0 then
          v_numerador := v_numerador + (v_cantidad_linea::numeric * v_costo_antes::numeric);
          v_denominador := v_denominador + v_cantidad_linea::numeric;
        end if;
      end loop;

      if v_costo_antes > 0 then
        v_numerador := v_numerador + (v_stock_producto::numeric * v_costo_antes::numeric);
        v_denominador := v_denominador + v_stock_producto::numeric;
      end if;

      if v_denominador <= 0 then
        raise exception using
          errcode = '23514',
          message = 'No hay cantidad para calcular el costo promedio';
      end if;

      v_costo_nuevo := floor(v_numerador / v_denominador + 0.5)::bigint::integer;

      if v_costo_nuevo <> v_costo_antes then
        perform set_config('privado.cambio_costo_contexto', 'compra', true);
        update public.producto_costos pc
        set costo_centavos = v_costo_nuevo
        where pc.empresa_id = p_empresa_id
          and pc.producto_id = v_prod_id;
        perform set_config('privado.cambio_costo_contexto', '', true);
      end if;

      insert into privado.cambios_costo
        (empresa_id, producto_id, origen, movimiento_id,
         costo_anterior_centavos, costo_nuevo_centavos)
      values
        (p_empresa_id, v_prod_id, 'compra', p_movimiento_id,
         v_costo_antes, v_costo_nuevo);

      if v_costo_antes <> v_costo_nuevo then
        insert into public.avisos_costo
          (empresa_id, producto_id, tipo, movimiento_compra_id,
           costo_anterior_centavos, costo_nuevo_centavos)
        values
          (p_empresa_id, v_prod_id, 'compra', p_movimiento_id,
           v_costo_antes, v_costo_nuevo);
      end if;
    end loop;
  end if;

  -- Copia del costo resultante al terminar la operación.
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

-- ============================================================
-- Anulación completa y atómica, con retroceso o aviso de costo.
-- Misma firma que C1.
-- ============================================================
create or replace function public.anular_movimiento(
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
  v_cambio privado.cambios_costo%rowtype;
  v_costo_actual integer;
  v_costo_objetivo integer;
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

  -- Retroceso de costo al anular compras con precio.
  for v_cambio in
    select c.*
    from privado.cambios_costo c
    where c.empresa_id = p_empresa_id
      and c.movimiento_id = p_movimiento_anulado_id
      and c.origen = 'compra'
    order by c.id
  loop
    select pc.costo_centavos
      into v_costo_actual
    from public.producto_costos pc
    where pc.empresa_id = p_empresa_id
      and pc.producto_id = v_cambio.producto_id
    for update;

    if not found then
      v_costo_actual := 0;
      perform set_config('privado.cambio_costo_contexto', 'anulacion', true);
      insert into public.producto_costos (empresa_id, producto_id, costo_centavos)
      values (p_empresa_id, v_cambio.producto_id, 0)
      on conflict (empresa_id, producto_id) do nothing;
      perform set_config('privado.cambio_costo_contexto', '', true);

      select pc.costo_centavos
        into v_costo_actual
      from public.producto_costos pc
      where pc.empresa_id = p_empresa_id
        and pc.producto_id = v_cambio.producto_id
      for update;
    end if;

    v_costo_objetivo := privado.costo_previo_activo(
      p_empresa_id, v_cambio.producto_id, v_cambio.id
    );

    if privado.existe_cambio_costo_posterior(
      p_empresa_id, v_cambio.producto_id, v_cambio.id
    ) then
      insert into privado.cambios_costo
        (empresa_id, producto_id, origen, movimiento_id, cambio_anulado_id,
         costo_anterior_centavos, costo_nuevo_centavos)
      values
        (p_empresa_id, v_cambio.producto_id, 'anulacion', p_anulacion_id,
         v_cambio.id, v_costo_actual, v_costo_actual);

      insert into public.avisos_costo
        (empresa_id, producto_id, tipo, movimiento_compra_id, movimiento_anulacion_id,
         costo_anterior_centavos, costo_nuevo_centavos, costo_sugerido_centavos)
      values
        (p_empresa_id, v_cambio.producto_id, 'anulacion_sin_retroceso',
         p_movimiento_anulado_id, p_anulacion_id,
         v_costo_actual, v_costo_actual, v_costo_objetivo);
    else
      if v_costo_objetivo <> v_costo_actual then
        perform set_config('privado.cambio_costo_contexto', 'anulacion', true);
        update public.producto_costos pc
        set costo_centavos = v_costo_objetivo
        where pc.empresa_id = p_empresa_id
          and pc.producto_id = v_cambio.producto_id;
        perform set_config('privado.cambio_costo_contexto', '', true);
      end if;

      insert into privado.cambios_costo
        (empresa_id, producto_id, origen, movimiento_id, cambio_anulado_id,
         costo_anterior_centavos, costo_nuevo_centavos)
      values
        (p_empresa_id, v_cambio.producto_id, 'anulacion', p_anulacion_id,
         v_cambio.id, v_costo_actual, v_costo_objetivo);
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
-- RPC de revisión de avisos de costo (solo administrador)
-- ============================================================
create function public.marcar_aviso_costo_revisado(
  p_empresa_id uuid,
  p_aviso_id uuid
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_filas integer;
begin
  if v_uid is null then
    raise exception using errcode = '28000', message = 'Se requiere una sesión autenticada';
  end if;

  if not coalesce(privado.es_administrador(p_empresa_id), false) then
    raise exception using
      errcode = '42501',
      message = 'Solo el administrador puede revisar avisos de costo';
  end if;

  if p_empresa_id is null or p_aviso_id is null then
    raise exception using errcode = '22004', message = 'Faltan identificadores del aviso de costo';
  end if;

  update public.avisos_costo
  set revisado_en = clock_timestamp(),
      revisado_por = v_uid
  where empresa_id = p_empresa_id
    and id = p_aviso_id
    and revisado_en is null;

  get diagnostics v_filas = row_count;

  if v_filas = 0 then
    if not exists (
      select 1
      from public.avisos_costo a
      where a.empresa_id = p_empresa_id
        and a.id = p_aviso_id
    ) then
      raise exception using
        errcode = '23503',
        message = 'El aviso de costo no existe en la empresa';
    end if;
  end if;
end;
$$;

-- ============================================================
-- Triggers de C2
-- ============================================================
create trigger producto_costos_cambio_manual_insert
after insert on public.producto_costos
for each row execute function privado.registrar_cambio_costo_manual();

create trigger producto_costos_cambio_manual_update
after update of costo_centavos on public.producto_costos
for each row execute function privado.registrar_cambio_costo_manual();

create trigger cambios_costo_proteger
before update or delete on privado.cambios_costo
for each row execute function privado.proteger_cambio_costo();

create trigger cambios_costo_proteger_truncate
before truncate on privado.cambios_costo
for each statement execute function privado.proteger_cambio_costo();

create trigger movimiento_precios_compra_proteger
before update or delete on public.movimiento_precios_compra
for each row execute function privado.proteger_precio_compra();

create trigger movimiento_precios_compra_proteger_truncate
before truncate on public.movimiento_precios_compra
for each statement execute function privado.proteger_precio_compra();

create trigger avisos_costo_proteger
before update or delete on public.avisos_costo
for each row execute function privado.proteger_aviso_costo();

create trigger avisos_costo_proteger_truncate
before truncate on public.avisos_costo
for each statement execute function privado.proteger_aviso_costo();

-- ============================================================
-- RLS de C2
-- ============================================================
alter table public.movimiento_precios_compra enable row level security;
alter table public.avisos_costo enable row level security;
alter table privado.cambios_costo enable row level security;

create policy movimiento_precios_compra_select
on public.movimiento_precios_compra for select to authenticated
using (privado.tiene_permiso_ver_costos(empresa_id));

create policy avisos_costo_select
on public.avisos_costo for select to authenticated
using (privado.es_administrador(empresa_id));

-- ============================================================
-- Privilegios de tablas de C2
-- ============================================================
revoke all on table public.movimiento_precios_compra, public.avisos_costo
  from public, anon, authenticated;

revoke all on table privado.cambios_costo
  from public, anon, authenticated;

grant select on public.movimiento_precios_compra to authenticated;
grant select on public.avisos_costo to authenticated;

-- ============================================================
-- Privilegios de funciones de C2
-- ============================================================
revoke all on function privado.entero_positivo_jsonb(jsonb)
  from public, anon, authenticated;
revoke all on function privado.costo_previo_activo(uuid, uuid, bigint)
  from public, anon, authenticated;
revoke all on function privado.existe_cambio_costo_posterior(uuid, uuid, bigint)
  from public, anon, authenticated;
revoke all on function privado.registrar_cambio_costo_manual()
  from public, anon, authenticated;
revoke all on function privado.proteger_cambio_costo()
  from public, anon, authenticated;
revoke all on function privado.proteger_precio_compra()
  from public, anon, authenticated;
revoke all on function privado.proteger_aviso_costo()
  from public, anon, authenticated;
revoke all on function public.marcar_aviso_costo_revisado(uuid, uuid)
  from public, anon, authenticated;

grant execute on function public.marcar_aviso_costo_revisado(uuid, uuid)
  to authenticated;

commit;
