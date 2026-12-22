begin;

-- ============================================================
-- Bloque B: catálogo
-- Categorías, proveedores, productos, costo separado, niveles de
-- precio, botones de venta rápida, posiciones y foto en Storage.
-- ============================================================

-- Helpers de texto y permisos del catálogo
create function privado.normalizar_texto(p_texto text)
returns text language sql immutable set search_path = ''
as $$
  select lower(translate(
    btrim(coalesce(p_texto, '')),
    'ÁÀÄÂÃÉÈËÊÍÌÏÎÓÒÖÔÕÚÙÜÛÑÇáàäâãéèëêíìïîóòöôõúùüûñç',
    'AAAAAEEEEIIIIOOOOOUUUUNCaaaaaeeeeiiiiooooouuuunc'
  ));
$$;

create function privado.puede_gestionar_catalogo(p_empresa_id uuid)
returns boolean language sql stable security definer set search_path = ''
as $$
  select coalesce(
    privado.es_administrador(p_empresa_id)
      or privado.mi_rol(p_empresa_id) = 'almacenero',
    false
  );
$$;

-- Tablas
create table public.categorias (
  id uuid primary key,
  empresa_id uuid not null references public.empresas(id),
  categoria_padre_id uuid,
  nombre text not null,
  activa boolean not null default true,
  desactivado_en timestamptz,
  desactivado_por uuid references public.usuarios(id),
  reactivado_en timestamptz,
  reactivado_por uuid references public.usuarios(id),
  creado_en timestamptz not null default now(),
  actualizado_en timestamptz not null default now(),
  constraint categorias_nombre_ck check (char_length(btrim(nombre)) between 1 and 80),
  constraint categorias_padre_distinto_ck check (
    categoria_padre_id is null or categoria_padre_id <> id
  ),
  constraint categorias_auditoria_pares_ck check (
    (desactivado_en is null) = (desactivado_por is null)
    and (reactivado_en is null) = (reactivado_por is null)
  ),
  constraint categorias_estado_auditoria_ck check (
    (activa and desactivado_en is null and desactivado_por is null)
    or (not activa and desactivado_en is not null and desactivado_por is not null)
  ),
  constraint categorias_empresa_id_uk unique (empresa_id, id),
  constraint categorias_padre_fk foreign key (empresa_id, categoria_padre_id)
    references public.categorias (empresa_id, id)
);

create table public.proveedores (
  id uuid primary key,
  empresa_id uuid not null references public.empresas(id),
  nombre text not null,
  celular text not null,
  nit text,
  persona_contacto text,
  email text,
  direccion text,
  rubro text,
  notas text,
  activo boolean not null default true,
  desactivado_en timestamptz,
  desactivado_por uuid references public.usuarios(id),
  reactivado_en timestamptz,
  reactivado_por uuid references public.usuarios(id),
  creado_en timestamptz not null default now(),
  actualizado_en timestamptz not null default now(),
  constraint proveedores_nombre_ck check (char_length(btrim(nombre)) between 1 and 120),
  constraint proveedores_celular_ck check (char_length(btrim(celular)) between 1 and 40),
  constraint proveedores_nit_ck check (
    nit is null or char_length(btrim(nit)) between 1 and 40
  ),
  constraint proveedores_persona_contacto_ck check (
    persona_contacto is null or char_length(btrim(persona_contacto)) between 1 and 120
  ),
  constraint proveedores_email_ck check (
    email is null or char_length(btrim(email)) between 3 and 320
  ),
  constraint proveedores_direccion_ck check (
    direccion is null or char_length(btrim(direccion)) between 1 and 240
  ),
  constraint proveedores_rubro_ck check (
    rubro is null or char_length(btrim(rubro)) between 1 and 120
  ),
  constraint proveedores_notas_ck check (
    notas is null or char_length(btrim(notas)) between 1 and 2000
  ),
  constraint proveedores_auditoria_pares_ck check (
    (desactivado_en is null) = (desactivado_por is null)
    and (reactivado_en is null) = (reactivado_por is null)
  ),
  constraint proveedores_estado_auditoria_ck check (
    (activo and desactivado_en is null and desactivado_por is null)
    or (not activo and desactivado_en is not null and desactivado_por is not null)
  ),
  constraint proveedores_empresa_id_uk unique (empresa_id, id)
);

create table public.productos (
  id uuid primary key,
  empresa_id uuid not null references public.empresas(id),
  nombre text not null,
  descripcion text,
  sku text,
  codigo_barras text,
  categoria_id uuid,
  subcategoria_id uuid,
  proveedor_id uuid,
  controla_vencimiento boolean not null default false,
  stock_minimo integer,
  marca text,
  notas text,
  unidad_medida text not null default 'unidad',
  foto_ruta text,
  activo boolean not null default true,
  desactivado_en timestamptz,
  desactivado_por uuid references public.usuarios(id),
  reactivado_en timestamptz,
  reactivado_por uuid references public.usuarios(id),
  creado_en timestamptz not null default now(),
  actualizado_en timestamptz not null default now(),
  nombre_normalizado text generated always as (privado.normalizar_texto(nombre)) stored,
  busqueda text generated always as (
    privado.normalizar_texto(nombre) || ' ' ||
    coalesce(privado.normalizar_texto(sku), '') || ' ' ||
    coalesce(codigo_barras, '')
  ) stored,
  constraint productos_nombre_ck check (char_length(btrim(nombre)) between 1 and 160),
  constraint productos_descripcion_ck check (
    descripcion is null or char_length(btrim(descripcion)) between 1 and 2000
  ),
  constraint productos_sku_ck check (
    sku is null or char_length(btrim(sku)) between 1 and 80
  ),
  constraint productos_codigo_barras_ck check (
    codigo_barras is null or codigo_barras ~ '^[0-9]{8,14}$'
  ),
  constraint productos_marca_ck check (
    marca is null or char_length(btrim(marca)) between 1 and 120
  ),
  constraint productos_notas_ck check (
    notas is null or char_length(btrim(notas)) between 1 and 2000
  ),
  constraint productos_unidad_medida_ck check (
    unidad_medida in ('unidad', 'caja', 'paquete', 'kg', 'litro', 'metro')
  ),
  constraint productos_stock_minimo_ck check (
    stock_minimo is null or stock_minimo >= 0
  ),
  constraint productos_foto_ruta_ck check (
    foto_ruta is null
    or foto_ruta = empresa_id::text || '/' || id::text || '/foto'
  ),
  constraint productos_auditoria_pares_ck check (
    (desactivado_en is null) = (desactivado_por is null)
    and (reactivado_en is null) = (reactivado_por is null)
  ),
  constraint productos_estado_auditoria_ck check (
    (activo and desactivado_en is null and desactivado_por is null)
    or (not activo and desactivado_en is not null and desactivado_por is not null)
  ),
  constraint productos_empresa_id_uk unique (empresa_id, id),
  constraint productos_categoria_fk foreign key (empresa_id, categoria_id)
    references public.categorias (empresa_id, id),
  constraint productos_subcategoria_fk foreign key (empresa_id, subcategoria_id)
    references public.categorias (empresa_id, id),
  constraint productos_proveedor_fk foreign key (empresa_id, proveedor_id)
    references public.proveedores (empresa_id, id)
);

create table public.producto_costos (
  empresa_id uuid not null references public.empresas(id),
  producto_id uuid not null,
  costo_centavos integer not null default 0,
  actualizado_por uuid references public.usuarios(id),
  actualizado_en timestamptz not null default now(),
  constraint producto_costos_pk primary key (empresa_id, producto_id),
  constraint producto_costos_producto_uk unique (producto_id),
  constraint producto_costos_costo_ck check (costo_centavos >= 0),
  constraint producto_costos_producto_fk foreign key (empresa_id, producto_id)
    references public.productos (empresa_id, id)
);

create table public.producto_precios (
  id uuid primary key,
  empresa_id uuid not null references public.empresas(id),
  producto_id uuid not null,
  desde integer not null,
  precio_micros bigint not null,
  creado_en timestamptz not null default now(),
  actualizado_en timestamptz not null default now(),
  constraint producto_precios_desde_ck check (desde >= 1),
  constraint producto_precios_precio_ck check (precio_micros > 0),
  constraint producto_precios_empresa_producto_desde_uk unique (empresa_id, producto_id, desde),
  constraint producto_precios_producto_fk foreign key (empresa_id, producto_id)
    references public.productos (empresa_id, id)
);

create table public.producto_venta_rapida (
  id uuid primary key,
  empresa_id uuid not null references public.empresas(id),
  producto_id uuid not null,
  etiqueta text,
  cantidad integer not null,
  orden integer not null default 0,
  creado_en timestamptz not null default now(),
  actualizado_en timestamptz not null default now(),
  constraint producto_venta_rapida_etiqueta_ck check (
    etiqueta is null or char_length(btrim(etiqueta)) between 1 and 40
  ),
  constraint producto_venta_rapida_cantidad_ck check (cantidad > 0),
  constraint producto_venta_rapida_orden_ck check (orden >= 0),
  constraint producto_venta_rapida_empresa_producto_cantidad_uk
    unique (empresa_id, producto_id, cantidad),
  constraint producto_venta_rapida_producto_fk foreign key (empresa_id, producto_id)
    references public.productos (empresa_id, id)
);

create table public.producto_posiciones (
  id uuid primary key,
  empresa_id uuid not null references public.empresas(id),
  producto_id uuid not null,
  ubicacion_id uuid not null,
  posicion text not null,
  creado_en timestamptz not null default now(),
  actualizado_en timestamptz not null default now(),
  constraint producto_posiciones_posicion_ck check (
    char_length(btrim(posicion)) between 1 and 80
  ),
  constraint producto_posiciones_empresa_producto_ubicacion_uk
    unique (empresa_id, producto_id, ubicacion_id),
  constraint producto_posiciones_producto_fk foreign key (empresa_id, producto_id)
    references public.productos (empresa_id, id),
  constraint producto_posiciones_ubicacion_fk foreign key (empresa_id, ubicacion_id)
    references public.ubicaciones (empresa_id, id)
);

-- Helpers que consultan tablas del catálogo (después de crear las tablas)
create function privado.categoria_visible(p_categoria_id uuid)
returns boolean language sql stable security definer set search_path = ''
as $$
  select exists (
    select 1
    from public.categorias c
    where c.id = p_categoria_id
      and privado.es_miembro_activo(c.empresa_id)
      and c.activa
      and (
        c.categoria_padre_id is null
        or exists (
          select 1
          from public.categorias p
          where p.id = c.categoria_padre_id
            and p.empresa_id = c.empresa_id
            and p.activa
        )
      )
  );
$$;

create function privado.producto_activo(p_producto_id uuid)
returns boolean language sql stable security definer set search_path = ''
as $$
  select exists (
    select 1
    from public.productos p
    where p.id = p_producto_id
      and privado.es_miembro_activo(p.empresa_id)
      and p.activo
  );
$$;

-- Índices (incluidas todas las claves foráneas)
create unique index categorias_raiz_nombre_uidx
  on public.categorias (empresa_id, privado.normalizar_texto(nombre))
  where categoria_padre_id is null;

create unique index categorias_sub_nombre_uidx
  on public.categorias (empresa_id, categoria_padre_id, privado.normalizar_texto(nombre))
  where categoria_padre_id is not null;

create index categorias_empresa_padre_idx
  on public.categorias (empresa_id, categoria_padre_id)
  where categoria_padre_id is not null;

create index categorias_empresa_activa_idx
  on public.categorias (empresa_id, activa);

create index categorias_desactivado_por_idx
  on public.categorias (desactivado_por);

create index categorias_reactivado_por_idx
  on public.categorias (reactivado_por);

create index proveedores_empresa_activo_idx
  on public.proveedores (empresa_id, activo);

create index proveedores_empresa_nombre_norm_idx
  on public.proveedores (empresa_id, privado.normalizar_texto(nombre));

create index proveedores_desactivado_por_idx
  on public.proveedores (desactivado_por);

create index proveedores_reactivado_por_idx
  on public.proveedores (reactivado_por);

create unique index productos_sku_uidx
  on public.productos (empresa_id, lower(btrim(sku)))
  where sku is not null;

create unique index productos_codigo_barras_uidx
  on public.productos (empresa_id, codigo_barras)
  where codigo_barras is not null;

create index productos_empresa_activo_idx
  on public.productos (empresa_id, activo);

create index productos_empresa_categoria_idx
  on public.productos (empresa_id, categoria_id);

create index productos_empresa_subcategoria_idx
  on public.productos (empresa_id, subcategoria_id);

create index productos_empresa_proveedor_idx
  on public.productos (empresa_id, proveedor_id);

create index productos_empresa_nombre_norm_idx
  on public.productos (empresa_id, nombre_normalizado);

create index productos_busqueda_tsv_idx
  on public.productos using gin (to_tsvector('simple', busqueda));

create index productos_desactivado_por_idx
  on public.productos (desactivado_por);

create index productos_reactivado_por_idx
  on public.productos (reactivado_por);

create index producto_costos_actualizado_por_idx
  on public.producto_costos (actualizado_por);

create index producto_posiciones_empresa_ubicacion_idx
  on public.producto_posiciones (empresa_id, ubicacion_id);

-- Funciones de triggers: categorías
create function privado.normalizar_categoria()
returns trigger language plpgsql set search_path = ''
as $$
begin
  new.nombre := btrim(new.nombre);
  return new;
end;
$$;

create function privado.preparar_categoria()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  new.activa := true;
  new.desactivado_en := null;
  new.desactivado_por := null;
  new.reactivado_en := null;
  new.reactivado_por := null;
  return new;
end;
$$;

create function privado.validar_categoria_padre()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  if new.categoria_padre_id is null then
    return new;
  end if;

  if new.categoria_padre_id = new.id then
    raise exception using
      errcode = '23514',
      message = 'Una categoría no puede ser su propia categoría principal';
  end if;

  if not exists (
    select 1
    from public.categorias c
    where c.id = new.categoria_padre_id
      and c.empresa_id = new.empresa_id
      and c.categoria_padre_id is null
      and c.activa
  ) then
    raise exception using
      errcode = '23514',
      message = 'La categoría principal debe estar activa, ser de primer nivel y de la misma empresa';
  end if;

  if tg_op = 'UPDATE' and exists (
    select 1
    from public.categorias c
    where c.empresa_id = new.empresa_id
      and c.categoria_padre_id = new.id
  ) then
    raise exception using
      errcode = '23514',
      message = 'Una categoría con subcategorías no puede pasar a ser subcategoría';
  end if;

  return new;
end;
$$;

create function privado.gestionar_estado_categoria()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  if new.activa is distinct from old.activa then
    if new.activa then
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

create function privado.impedir_borrado_categoria()
returns trigger language plpgsql set search_path = ''
as $$
begin
  raise exception using
    errcode = '23514',
    message = 'Las categorías no se eliminan; se desactivan';
end;
$$;

-- Funciones de triggers: proveedores
create function privado.normalizar_proveedor()
returns trigger language plpgsql set search_path = ''
as $$
begin
  new.nombre := btrim(new.nombre);
  new.celular := btrim(new.celular);
  new.nit := nullif(btrim(new.nit), '');
  new.persona_contacto := nullif(btrim(new.persona_contacto), '');
  new.email := nullif(lower(btrim(new.email)), '');
  new.direccion := nullif(btrim(new.direccion), '');
  new.rubro := nullif(btrim(new.rubro), '');
  new.notas := nullif(btrim(new.notas), '');
  return new;
end;
$$;

create function privado.preparar_proveedor()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  new.activo := true;
  new.desactivado_en := null;
  new.desactivado_por := null;
  new.reactivado_en := null;
  new.reactivado_por := null;
  return new;
end;
$$;

create function privado.gestionar_estado_proveedor()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  if new.activo is distinct from old.activo then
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

create function privado.impedir_borrado_proveedor()
returns trigger language plpgsql set search_path = ''
as $$
begin
  raise exception using
    errcode = '23514',
    message = 'Los proveedores no se eliminan; se desactivan';
end;
$$;

-- Funciones de triggers: productos
create function privado.normalizar_producto()
returns trigger language plpgsql set search_path = ''
as $$
begin
  new.nombre := btrim(new.nombre);
  new.descripcion := nullif(btrim(new.descripcion), '');
  new.sku := nullif(btrim(new.sku), '');
  new.codigo_barras := nullif(btrim(new.codigo_barras), '');
  new.marca := nullif(btrim(new.marca), '');
  new.notas := nullif(btrim(new.notas), '');
  new.unidad_medida := coalesce(nullif(btrim(new.unidad_medida), ''), 'unidad');
  new.foto_ruta := nullif(btrim(new.foto_ruta), '');
  return new;
end;
$$;

create function privado.preparar_producto()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  new.activo := true;
  new.desactivado_en := null;
  new.desactivado_por := null;
  new.reactivado_en := null;
  new.reactivado_por := null;
  return new;
end;
$$;

create function privado.validar_referencias_producto()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    if new.categoria_id is not null and not exists (
      select 1
      from public.categorias c
      where c.id = new.categoria_id
        and c.empresa_id = new.empresa_id
        and c.activa
        and c.categoria_padre_id is null
    ) then
      raise exception using
        errcode = '23514',
        message = 'La categoría debe estar activa, ser de primer nivel y de la misma empresa';
    end if;

    if new.subcategoria_id is not null then
      if new.categoria_id is null then
        raise exception using
          errcode = '23514',
          message = 'La subcategoría requiere una categoría';
      end if;

      if not exists (
        select 1
        from public.categorias c
        where c.id = new.subcategoria_id
          and c.empresa_id = new.empresa_id
          and c.activa
          and c.categoria_padre_id = new.categoria_id
          and exists (
            select 1
            from public.categorias p
            where p.id = new.categoria_id
              and p.empresa_id = new.empresa_id
              and p.activa
              and p.categoria_padre_id is null
          )
      ) then
        raise exception using
          errcode = '23514',
          message = 'La subcategoría debe estar activa y pertenecer a la categoría elegida';
      end if;
    end if;

    if new.proveedor_id is not null and not exists (
      select 1
      from public.proveedores p
      where p.id = new.proveedor_id
        and p.empresa_id = new.empresa_id
        and p.activo
    ) then
      raise exception using
        errcode = '23514',
        message = 'El proveedor debe estar activo y ser de la misma empresa';
    end if;
  else
    if new.categoria_id is distinct from old.categoria_id then
      if new.categoria_id is not null and not exists (
        select 1
        from public.categorias c
        where c.id = new.categoria_id
          and c.empresa_id = new.empresa_id
          and c.activa
          and c.categoria_padre_id is null
      ) then
        raise exception using
          errcode = '23514',
          message = 'La categoría debe estar activa, ser de primer nivel y de la misma empresa';
      end if;
    end if;

    if new.subcategoria_id is not null then
      if new.categoria_id is null then
        raise exception using
          errcode = '23514',
          message = 'La subcategoría requiere una categoría';
      end if;

      if new.subcategoria_id is distinct from old.subcategoria_id
         or new.categoria_id is distinct from old.categoria_id then
        if not exists (
          select 1
          from public.categorias c
          where c.id = new.subcategoria_id
            and c.empresa_id = new.empresa_id
            and c.activa
            and c.categoria_padre_id = new.categoria_id
            and exists (
              select 1
              from public.categorias p
              where p.id = new.categoria_id
                and p.empresa_id = new.empresa_id
                and p.activa
                and p.categoria_padre_id is null
            )
        ) then
          raise exception using
            errcode = '23514',
            message = 'La subcategoría debe estar activa y pertenecer a la categoría elegida';
        end if;
      end if;
    end if;

    if new.proveedor_id is distinct from old.proveedor_id then
      if new.proveedor_id is not null and not exists (
        select 1
        from public.proveedores p
        where p.id = new.proveedor_id
          and p.empresa_id = new.empresa_id
          and p.activo
      ) then
        raise exception using
          errcode = '23514',
          message = 'El proveedor debe estar activo y ser de la misma empresa';
      end if;
    end if;
  end if;

  return new;
end;
$$;

create function privado.gestionar_estado_producto()
returns trigger language plpgsql security definer set search_path = ''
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

  if new.activo is distinct from old.activo then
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

create function privado.impedir_borrado_producto()
returns trigger language plpgsql set search_path = ''
as $$
begin
  raise exception using
    errcode = '23514',
    message = 'Los productos no se eliminan; se desactivan';
end;
$$;

-- Funciones de triggers: costo, precios, botones y posiciones
create function privado.auditar_costo()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  new.actualizado_en := now();
  new.actualizado_por := auth.uid();
  return new;
end;
$$;

create function privado.impedir_borrado_costo()
returns trigger language plpgsql set search_path = ''
as $$
begin
  raise exception using
    errcode = '23514',
    message = 'El costo del producto no se elimina; se actualiza';
end;
$$;

create function privado.validar_nivel_precio()
returns trigger language plpgsql security definer set search_path = ''
as $$
declare
  v_empresa_id uuid;
  v_producto_id uuid;
begin
  if tg_op = 'DELETE' then
    v_empresa_id := old.empresa_id;
    v_producto_id := old.producto_id;
  else
    v_empresa_id := new.empresa_id;
    v_producto_id := new.producto_id;
  end if;

  -- Serializa cambios de precios del mismo producto para que dos
  -- transacciones no dejen el producto con precios pero sin nivel desde 1.
  perform 1
  from public.productos p
  where p.empresa_id = v_empresa_id
    and p.id = v_producto_id
  for update;

  if exists (
    select 1
    from public.producto_precios p
    where p.empresa_id = v_empresa_id
      and p.producto_id = v_producto_id
  ) and not exists (
    select 1
    from public.producto_precios p
    where p.empresa_id = v_empresa_id
      and p.producto_id = v_producto_id
      and p.desde = 1
  ) then
    raise exception using
      errcode = '23514',
      message = 'Si el producto tiene precios, debe existir el nivel desde 1';
  end if;

  return null;
end;
$$;

create function privado.normalizar_boton_venta_rapida()
returns trigger language plpgsql set search_path = ''
as $$
begin
  new.etiqueta := nullif(btrim(new.etiqueta), '');
  return new;
end;
$$;

create function privado.normalizar_posicion()
returns trigger language plpgsql set search_path = ''
as $$
begin
  new.posicion := btrim(new.posicion);
  return new;
end;
$$;

-- Triggers: categorías
create trigger categorias_actualizado_en
before update on public.categorias
for each row execute function privado.actualizar_actualizado_en();

create trigger categorias_normalizar_nombre
before insert or update of nombre on public.categorias
for each row execute function privado.normalizar_categoria();

create trigger categorias_preparar
before insert on public.categorias
for each row execute function privado.preparar_categoria();

create trigger categorias_validar_padre
before insert or update of categoria_padre_id on public.categorias
for each row execute function privado.validar_categoria_padre();

create trigger categorias_gestionar_estado
before update of activa on public.categorias
for each row execute function privado.gestionar_estado_categoria();

create trigger categorias_impedir_borrado
before delete on public.categorias
for each row execute function privado.impedir_borrado_categoria();

-- Triggers: proveedores
create trigger proveedores_actualizado_en
before update on public.proveedores
for each row execute function privado.actualizar_actualizado_en();

create trigger proveedores_normalizar
before insert or update on public.proveedores
for each row execute function privado.normalizar_proveedor();

create trigger proveedores_preparar
before insert on public.proveedores
for each row execute function privado.preparar_proveedor();

create trigger proveedores_gestionar_estado
before update of activo on public.proveedores
for each row execute function privado.gestionar_estado_proveedor();

create trigger proveedores_impedir_borrado
before delete on public.proveedores
for each row execute function privado.impedir_borrado_proveedor();

-- Triggers: productos
create trigger productos_actualizado_en
before update on public.productos
for each row execute function privado.actualizar_actualizado_en();

create trigger productos_normalizar
before insert or update on public.productos
for each row execute function privado.normalizar_producto();

create trigger productos_preparar
before insert on public.productos
for each row execute function privado.preparar_producto();

create trigger productos_validar_referencias
before insert or update of categoria_id, subcategoria_id, proveedor_id on public.productos
for each row execute function privado.validar_referencias_producto();

create trigger productos_gestionar_estado
before update of activo, controla_vencimiento on public.productos
for each row execute function privado.gestionar_estado_producto();

create trigger productos_impedir_borrado
before delete on public.productos
for each row execute function privado.impedir_borrado_producto();

-- Triggers: costo
create trigger producto_costos_auditar
before insert or update on public.producto_costos
for each row execute function privado.auditar_costo();

create trigger producto_costos_impedir_borrado
before delete on public.producto_costos
for each row execute function privado.impedir_borrado_costo();

-- Triggers: precios
create trigger producto_precios_actualizado_en
before update on public.producto_precios
for each row execute function privado.actualizar_actualizado_en();

create constraint trigger producto_precios_nivel_base
after insert or update or delete on public.producto_precios
deferrable initially immediate
for each row execute function privado.validar_nivel_precio();

-- Triggers: botones de venta rápida
create trigger producto_venta_rapida_actualizado_en
before update on public.producto_venta_rapida
for each row execute function privado.actualizar_actualizado_en();

create trigger producto_venta_rapida_normalizar
before insert or update on public.producto_venta_rapida
for each row execute function privado.normalizar_boton_venta_rapida();

-- Triggers: posiciones
create trigger producto_posiciones_actualizado_en
before update on public.producto_posiciones
for each row execute function privado.actualizar_actualizado_en();

create trigger producto_posiciones_normalizar
before insert or update on public.producto_posiciones
for each row execute function privado.normalizar_posicion();

-- Generación de código de barras EAN-13 con prefijo interno 20
create function public.generar_codigo_barras(p_empresa_id uuid)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_intento integer := 0;
  v_base text;
  v_suma integer;
  v_digito integer;
  v_codigo text;
  i integer;
begin
  if p_empresa_id is null then
    raise exception using errcode = '22004', message = 'Falta la empresa';
  end if;

  if not coalesce(
    privado.es_administrador(p_empresa_id)
      or privado.mi_rol(p_empresa_id) = 'almacenero',
    false
  ) then
    raise exception using
      errcode = '42501',
      message = 'No tienes permiso para generar códigos de barras';
  end if;

  loop
    v_intento := v_intento + 1;
    v_base := '20' || lpad((floor(random() * 10000000000))::bigint::text, 10, '0');
    v_suma := 0;

    for i in 1..12 loop
      if i % 2 = 1 then
        v_suma := v_suma + substr(v_base, i, 1)::integer;
      else
        v_suma := v_suma + 3 * substr(v_base, i, 1)::integer;
      end if;
    end loop;

    v_digito := (10 - (v_suma % 10)) % 10;
    v_codigo := v_base || v_digito::text;

    if not exists (
      select 1
      from public.productos p
      where p.empresa_id = p_empresa_id
        and p.codigo_barras = v_codigo
    ) then
      return v_codigo;
    end if;

    if v_intento >= 100 then
      raise exception using
        errcode = '23505',
        message = 'No se pudo generar un código de barras único';
    end if;
  end loop;
end;
$$;

-- RLS
alter table public.categorias enable row level security;
alter table public.proveedores enable row level security;
alter table public.productos enable row level security;
alter table public.producto_costos enable row level security;
alter table public.producto_precios enable row level security;
alter table public.producto_venta_rapida enable row level security;
alter table public.producto_posiciones enable row level security;

-- RLS: categorías
create policy categorias_select
on public.categorias for select to authenticated
using (
  privado.es_administrador(empresa_id)
  or privado.mi_rol(empresa_id) = 'almacenero'
  or (
    privado.mi_rol(empresa_id) = 'vendedor'
    and privado.categoria_visible(id)
  )
);

create policy categorias_insert
on public.categorias for insert to authenticated
with check (privado.puede_gestionar_catalogo(empresa_id));

create policy categorias_update
on public.categorias for update to authenticated
using (privado.puede_gestionar_catalogo(empresa_id))
with check (privado.puede_gestionar_catalogo(empresa_id));

-- RLS: proveedores (el vendedor no los ve)
create policy proveedores_select
on public.proveedores for select to authenticated
using (
  privado.es_administrador(empresa_id)
  or privado.mi_rol(empresa_id) = 'almacenero'
);

create policy proveedores_insert
on public.proveedores for insert to authenticated
with check (privado.puede_gestionar_catalogo(empresa_id));

create policy proveedores_update
on public.proveedores for update to authenticated
using (privado.puede_gestionar_catalogo(empresa_id))
with check (privado.puede_gestionar_catalogo(empresa_id));

-- RLS: productos (el vendedor solo ve activos)
create policy productos_select
on public.productos for select to authenticated
using (
  privado.es_administrador(empresa_id)
  or privado.mi_rol(empresa_id) = 'almacenero'
  or (
    privado.mi_rol(empresa_id) = 'vendedor'
    and activo
  )
);

create policy productos_insert
on public.productos for insert to authenticated
with check (privado.puede_gestionar_catalogo(empresa_id));

create policy productos_update
on public.productos for update to authenticated
using (privado.puede_gestionar_catalogo(empresa_id))
with check (privado.puede_gestionar_catalogo(empresa_id));

-- RLS: costo (solo quien tiene "Ver costos"; solo administrador edita)
create policy producto_costos_select
on public.producto_costos for select to authenticated
using (privado.tiene_permiso_ver_costos(empresa_id));

create policy producto_costos_insert
on public.producto_costos for insert to authenticated
with check (privado.es_administrador(empresa_id));

create policy producto_costos_update
on public.producto_costos for update to authenticated
using (privado.es_administrador(empresa_id))
with check (privado.es_administrador(empresa_id));

-- RLS: niveles de precio
create policy producto_precios_select
on public.producto_precios for select to authenticated
using (
  privado.es_administrador(empresa_id)
  or privado.mi_rol(empresa_id) = 'almacenero'
  or (
    privado.mi_rol(empresa_id) = 'vendedor'
    and privado.producto_activo(producto_id)
  )
);

create policy producto_precios_insert
on public.producto_precios for insert to authenticated
with check (privado.es_administrador(empresa_id));

create policy producto_precios_update
on public.producto_precios for update to authenticated
using (privado.es_administrador(empresa_id))
with check (privado.es_administrador(empresa_id));

create policy producto_precios_delete
on public.producto_precios for delete to authenticated
using (privado.es_administrador(empresa_id));

-- RLS: botones de venta rápida (el vendedor no los lee en esta etapa)
create policy producto_venta_rapida_select
on public.producto_venta_rapida for select to authenticated
using (
  privado.es_administrador(empresa_id)
  or privado.mi_rol(empresa_id) = 'almacenero'
);

create policy producto_venta_rapida_insert
on public.producto_venta_rapida for insert to authenticated
with check (privado.puede_gestionar_catalogo(empresa_id));

create policy producto_venta_rapida_update
on public.producto_venta_rapida for update to authenticated
using (privado.puede_gestionar_catalogo(empresa_id))
with check (privado.puede_gestionar_catalogo(empresa_id));

create policy producto_venta_rapida_delete
on public.producto_venta_rapida for delete to authenticated
using (privado.puede_gestionar_catalogo(empresa_id));

-- RLS: posiciones (el vendedor solo lee las de su ubicación)
create policy producto_posiciones_select
on public.producto_posiciones for select to authenticated
using (
  privado.es_administrador(empresa_id)
  or privado.mi_rol(empresa_id) = 'almacenero'
  or (
    privado.mi_rol(empresa_id) = 'vendedor'
    and ubicacion_id = privado.mi_ubicacion_principal(empresa_id)
    and privado.producto_activo(producto_id)
  )
);

create policy producto_posiciones_insert
on public.producto_posiciones for insert to authenticated
with check (privado.puede_gestionar_catalogo(empresa_id));

create policy producto_posiciones_update
on public.producto_posiciones for update to authenticated
using (privado.puede_gestionar_catalogo(empresa_id))
with check (privado.puede_gestionar_catalogo(empresa_id));

create policy producto_posiciones_delete
on public.producto_posiciones for delete to authenticated
using (privado.puede_gestionar_catalogo(empresa_id));

-- Privilegios de tablas
revoke all on table public.categorias, public.proveedores, public.productos,
  public.producto_costos, public.producto_precios, public.producto_venta_rapida,
  public.producto_posiciones
  from public, anon, authenticated;

grant select on public.categorias to authenticated;
grant insert (id, empresa_id, categoria_padre_id, nombre)
  on public.categorias to authenticated;
grant update (nombre, activa)
  on public.categorias to authenticated;

grant select on public.proveedores to authenticated;
grant insert (id, empresa_id, nombre, celular, nit, persona_contacto, email, direccion, rubro, notas)
  on public.proveedores to authenticated;
grant update (nombre, celular, nit, persona_contacto, email, direccion, rubro, notas, activo)
  on public.proveedores to authenticated;

grant select on public.productos to authenticated;
grant insert (id, empresa_id, nombre, descripcion, sku, codigo_barras, categoria_id,
  subcategoria_id, proveedor_id, controla_vencimiento, stock_minimo, marca, notas,
  unidad_medida, foto_ruta)
  on public.productos to authenticated;
grant update (nombre, descripcion, sku, codigo_barras, categoria_id, subcategoria_id,
  proveedor_id, controla_vencimiento, stock_minimo, marca, notas, unidad_medida,
  foto_ruta, activo)
  on public.productos to authenticated;

grant select on public.producto_costos to authenticated;
grant insert (empresa_id, producto_id, costo_centavos)
  on public.producto_costos to authenticated;
grant update (costo_centavos)
  on public.producto_costos to authenticated;

grant select on public.producto_precios to authenticated;
grant insert (id, empresa_id, producto_id, desde, precio_micros)
  on public.producto_precios to authenticated;
grant update (desde, precio_micros)
  on public.producto_precios to authenticated;
grant delete on public.producto_precios to authenticated;

grant select on public.producto_venta_rapida to authenticated;
grant insert (id, empresa_id, producto_id, etiqueta, cantidad, orden)
  on public.producto_venta_rapida to authenticated;
grant update (etiqueta, cantidad, orden)
  on public.producto_venta_rapida to authenticated;
grant delete on public.producto_venta_rapida to authenticated;

grant select on public.producto_posiciones to authenticated;
grant insert (id, empresa_id, producto_id, ubicacion_id, posicion)
  on public.producto_posiciones to authenticated;
grant update (posicion)
  on public.producto_posiciones to authenticated;
grant delete on public.producto_posiciones to authenticated;

-- Privilegios de funciones
revoke all on function privado.normalizar_texto(text) from public, anon, authenticated;
grant execute on function privado.normalizar_texto(text) to authenticated;

revoke all on function privado.puede_gestionar_catalogo(uuid) from public, anon, authenticated;
grant execute on function privado.puede_gestionar_catalogo(uuid) to authenticated;

revoke all on function privado.categoria_visible(uuid) from public, anon, authenticated;
grant execute on function privado.categoria_visible(uuid) to authenticated;

revoke all on function privado.producto_activo(uuid) from public, anon, authenticated;
grant execute on function privado.producto_activo(uuid) to authenticated;

revoke all on function privado.normalizar_categoria() from public, anon, authenticated;
revoke all on function privado.preparar_categoria() from public, anon, authenticated;
revoke all on function privado.validar_categoria_padre() from public, anon, authenticated;
revoke all on function privado.gestionar_estado_categoria() from public, anon, authenticated;
revoke all on function privado.impedir_borrado_categoria() from public, anon, authenticated;

revoke all on function privado.normalizar_proveedor() from public, anon, authenticated;
revoke all on function privado.preparar_proveedor() from public, anon, authenticated;
revoke all on function privado.gestionar_estado_proveedor() from public, anon, authenticated;
revoke all on function privado.impedir_borrado_proveedor() from public, anon, authenticated;

revoke all on function privado.normalizar_producto() from public, anon, authenticated;
revoke all on function privado.preparar_producto() from public, anon, authenticated;
revoke all on function privado.validar_referencias_producto() from public, anon, authenticated;
revoke all on function privado.gestionar_estado_producto() from public, anon, authenticated;
revoke all on function privado.impedir_borrado_producto() from public, anon, authenticated;

revoke all on function privado.auditar_costo() from public, anon, authenticated;
revoke all on function privado.impedir_borrado_costo() from public, anon, authenticated;
revoke all on function privado.validar_nivel_precio() from public, anon, authenticated;
revoke all on function privado.normalizar_boton_venta_rapida() from public, anon, authenticated;
revoke all on function privado.normalizar_posicion() from public, anon, authenticated;

revoke all on function public.generar_codigo_barras(uuid) from public, anon, authenticated;
grant execute on function public.generar_codigo_barras(uuid) to authenticated;

-- Foto del producto en Storage: bucket privado, una ruta canónica por producto
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'productos',
  'productos',
  false,
  2097152,
  array['image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do update
  set public = false,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

create policy productos_foto_select
on storage.objects for select to authenticated
using (
  bucket_id = 'productos'
  and exists (
    select 1
    from public.productos p
    where p.id::text = (storage.foldername(name))[2]
      and p.empresa_id::text = (storage.foldername(name))[1]
      and name = p.empresa_id::text || '/' || p.id::text || '/foto'
      and privado.es_miembro_activo(p.empresa_id)
      and (
        p.activo
        or privado.es_administrador(p.empresa_id)
        or privado.mi_rol(p.empresa_id) = 'almacenero'
      )
  )
);

create policy productos_foto_insert
on storage.objects for insert to authenticated
with check (
  bucket_id = 'productos'
  and exists (
    select 1
    from public.productos p
    where p.id::text = (storage.foldername(name))[2]
      and p.empresa_id::text = (storage.foldername(name))[1]
      and name = p.empresa_id::text || '/' || p.id::text || '/foto'
      and privado.puede_gestionar_catalogo(p.empresa_id)
  )
);

create policy productos_foto_update
on storage.objects for update to authenticated
using (
  bucket_id = 'productos'
  and exists (
    select 1
    from public.productos p
    where p.id::text = (storage.foldername(name))[2]
      and p.empresa_id::text = (storage.foldername(name))[1]
      and name = p.empresa_id::text || '/' || p.id::text || '/foto'
      and privado.puede_gestionar_catalogo(p.empresa_id)
  )
)
with check (
  bucket_id = 'productos'
  and exists (
    select 1
    from public.productos p
    where p.id::text = (storage.foldername(name))[2]
      and p.empresa_id::text = (storage.foldername(name))[1]
      and name = p.empresa_id::text || '/' || p.id::text || '/foto'
      and privado.puede_gestionar_catalogo(p.empresa_id)
  )
);

create policy productos_foto_delete
on storage.objects for delete to authenticated
using (
  bucket_id = 'productos'
  and exists (
    select 1
    from public.productos p
    where p.id::text = (storage.foldername(name))[2]
      and p.empresa_id::text = (storage.foldername(name))[1]
      and name = p.empresa_id::text || '/' || p.id::text || '/foto'
      and privado.puede_gestionar_catalogo(p.empresa_id)
  )
);

commit;
