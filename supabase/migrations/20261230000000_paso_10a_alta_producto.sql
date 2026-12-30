begin;

-- Datos nuevos del producto (comunes a toda la empresa)
alter table public.productos
  add column tipo_producto text not null default 'fisico'
    constraint productos_tipo_ck check (tipo_producto in ('fisico', 'materia_prima', 'consumible', 'servicio')),
  add column controla_lote boolean not null default false,
  add column controla_serie boolean not null default false,
  add column prefijo_serie text
    constraint productos_prefijo_serie_ck check (char_length(prefijo_serie) <= 40),
  add column requisitos_almacenamiento text
    constraint productos_requisitos_ck check (char_length(requisitos_almacenamiento) <= 500),
  add column reglas_distribucion text
    constraint productos_reglas_ck check (char_length(reglas_distribucion) <= 500),
  add column info_tecnica text
    constraint productos_info_ck check (char_length(info_tecnica) <= 2000),
  add column impuesto text not null default 'ninguno'
    constraint productos_impuesto_ck check (impuesto in ('ninguno', 'iva_13', 'it_3')),
  add column disponible_pos boolean not null default true,
  add column venta_habilitada boolean not null default true,
  add column permite_sin_stock boolean not null default false,
  add column disponibilidad text not null default 'disponible'
    constraint productos_disponibilidad_ck check (disponibilidad in ('disponible', 'bajo_pedido', 'solo_exhibicion', 'pausado')),
  add column grupo_variantes uuid,
  add column variante_atributo text
    constraint productos_var_atributo_ck check (char_length(variante_atributo) <= 40),
  add column variante_valor text
    constraint productos_var_valor_ck check (char_length(variante_valor) <= 80);

create index productos_grupo_variantes_idx on public.productos (empresa_id, grupo_variantes)
  where grupo_variantes is not null;

grant insert (tipo_producto, controla_lote, controla_serie, prefijo_serie, requisitos_almacenamiento,
  reglas_distribucion, info_tecnica, impuesto, disponible_pos, venta_habilitada, permite_sin_stock,
  disponibilidad, grupo_variantes, variante_atributo, variante_valor)
  on public.productos to authenticated;
grant update (tipo_producto, controla_lote, controla_serie, prefijo_serie, requisitos_almacenamiento,
  reglas_distribucion, info_tecnica, impuesto, disponible_pos, venta_habilitada, permite_sin_stock,
  disponibilidad, grupo_variantes, variante_atributo, variante_valor)
  on public.productos to authenticated;

alter table public.producto_precios
  add column etiqueta text
    constraint producto_precios_etiqueta_ck check (char_length(btrim(etiqueta)) between 1 and 40);
grant insert (etiqueta), update (etiqueta) on public.producto_precios to authenticated;

-- Niveles de stock por ubicación (tienda y almacén son distintos)
create table public.producto_ubicacion_config (
  empresa_id uuid not null references public.empresas(id),
  producto_id uuid not null,
  ubicacion_id uuid not null,
  stock_minimo integer check (stock_minimo >= 0),
  stock_maximo integer check (stock_maximo >= 0),
  stock_objetivo integer check (stock_objetivo >= 0),
  punto_reposicion integer check (punto_reposicion >= 0),
  primary key (empresa_id, producto_id, ubicacion_id),
  foreign key (empresa_id, producto_id) references public.productos (empresa_id, id),
  foreign key (empresa_id, ubicacion_id) references public.ubicaciones (empresa_id, id)
);
create index producto_ubicacion_config_ubicacion_idx
  on public.producto_ubicacion_config (empresa_id, ubicacion_id);

-- Códigos de barras adicionales (el principal sigue en productos.codigo_barras)
create table public.producto_codigos (
  empresa_id uuid not null references public.empresas(id),
  producto_id uuid not null,
  codigo text not null check (codigo ~ '^[0-9]{8,14}$'),
  primary key (empresa_id, codigo),
  foreign key (empresa_id, producto_id) references public.productos (empresa_id, id)
);
create index producto_codigos_producto_idx on public.producto_codigos (empresa_id, producto_id);

create function privado.validar_codigo_unico()
returns trigger language plpgsql security definer set search_path = '' as $$
declare v_codigo text;
begin
  if tg_table_name = 'productos' then v_codigo := new.codigo_barras;
  else v_codigo := new.codigo; end if;
  if v_codigo is null then return new; end if;
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(new.empresa_id::text || v_codigo, 0));
  if (tg_table_name = 'productos' and exists (select 1 from public.producto_codigos c
        where c.empresa_id = new.empresa_id and c.codigo = v_codigo))
    or (tg_table_name = 'producto_codigos' and exists (select 1 from public.productos p
        where p.empresa_id = new.empresa_id and p.codigo_barras = v_codigo)) then
    raise exception 'El código de barras ya está en uso' using errcode = 'unique_violation';
  end if;
  return new;
end $$;
revoke all on function privado.validar_codigo_unico() from public, anon, authenticated;

create trigger productos_codigo_unico before insert or update of codigo_barras on public.productos
for each row execute function privado.validar_codigo_unico();
create trigger producto_codigos_unico before insert or update on public.producto_codigos
for each row execute function privado.validar_codigo_unico();

alter table public.producto_ubicacion_config enable row level security;
alter table public.producto_codigos enable row level security;
revoke all on public.producto_ubicacion_config, public.producto_codigos from anon, authenticated;
grant select, insert on public.producto_ubicacion_config to authenticated;
grant update (stock_minimo, stock_maximo, stock_objetivo, punto_reposicion)
  on public.producto_ubicacion_config to authenticated;
grant select, insert, delete on public.producto_codigos to authenticated;

create policy producto_ubicacion_config_select on public.producto_ubicacion_config
for select to authenticated using (
  privado.es_administrador(empresa_id)
  or privado.mi_rol(empresa_id) = 'almacenero'
  or (privado.mi_rol(empresa_id) = 'vendedor'
      and ubicacion_id = privado.mi_ubicacion_principal(empresa_id)
      and privado.producto_activo(producto_id))
);
create policy producto_ubicacion_config_insert on public.producto_ubicacion_config
for insert to authenticated with check (privado.puede_gestionar_catalogo(empresa_id));
create policy producto_ubicacion_config_update on public.producto_ubicacion_config
for update to authenticated using (privado.puede_gestionar_catalogo(empresa_id))
with check (privado.puede_gestionar_catalogo(empresa_id));

create policy producto_codigos_select on public.producto_codigos
for select to authenticated using (
  privado.es_administrador(empresa_id)
  or privado.mi_rol(empresa_id) = 'almacenero'
  or (privado.mi_rol(empresa_id) = 'vendedor' and privado.producto_activo(producto_id))
);
create policy producto_codigos_insert on public.producto_codigos
for insert to authenticated with check (privado.puede_gestionar_catalogo(empresa_id));
create policy producto_codigos_delete on public.producto_codigos
for delete to authenticated using (privado.puede_gestionar_catalogo(empresa_id));

-- Alta completa en una sola transacción. SECURITY INVOKER: manda la RLS del usuario.
-- p_productos: un elemento por producto (cada variante es un producto).
create function public.guardar_productos_nuevos(
  p_empresa_id uuid, p_ubicacion_id uuid, p_operacion_id uuid, p_productos jsonb
)
returns uuid[] language plpgsql security invoker set search_path = '' as $$
declare
  p jsonb;
  v_id uuid;
  v_ids uuid[];
  v_lineas jsonb := '[]';
  v_motivo uuid;
  v_cantidad integer;
begin
  if not coalesce(privado.puede_gestionar_catalogo(p_empresa_id), false) then
    raise exception 'No tiene permiso para crear productos' using errcode = '42501';
  end if;
  if pg_catalog.jsonb_typeof(p_productos) is distinct from 'array'
    or pg_catalog.jsonb_array_length(p_productos) not between 1 and 50
    or p_operacion_id is null then
    raise exception 'Datos de productos inválidos' using errcode = '22023';
  end if;
  select pg_catalog.array_agg((e->>'id')::uuid order by n) into v_ids
  from pg_catalog.jsonb_array_elements(p_productos) with ordinality as t(e, n);

  -- Reintento: si ya se guardaron todos, no se repite nada.
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(p_operacion_id::text, 0));
  if (select pg_catalog.count(*) from public.productos
      where empresa_id = p_empresa_id and id = any(v_ids)) = pg_catalog.cardinality(v_ids) then
    return v_ids;
  end if;

  for p in select e from pg_catalog.jsonb_array_elements(p_productos) as t(e) loop
    v_id := (p->>'id')::uuid;
    v_cantidad := coalesce((p->>'cantidad')::integer, 0);
    if nullif(pg_catalog.btrim(p->>'sku'), '') is null then
      raise exception 'El SKU es obligatorio' using errcode = '23514';
    end if;
    if v_cantidad < 0 or (v_cantidad > 0 and p->>'tipo_producto' = 'servicio') then
      raise exception 'Cantidad inicial inválida' using errcode = '23514';
    end if;

    insert into public.productos (id, empresa_id, nombre, descripcion, sku, codigo_barras,
      categoria_id, subcategoria_id, proveedor_id, controla_vencimiento, marca, notas, unidad_medida,
      tipo_producto, controla_lote, controla_serie, prefijo_serie, requisitos_almacenamiento,
      reglas_distribucion, info_tecnica, impuesto, disponible_pos, venta_habilitada,
      permite_sin_stock, disponibilidad, grupo_variantes, variante_atributo, variante_valor)
    values (v_id, p_empresa_id, pg_catalog.btrim(p->>'nombre'),
      nullif(pg_catalog.btrim(p->>'descripcion'), ''), pg_catalog.btrim(p->>'sku'),
      nullif(p->'codigos'->>0, ''), (p->>'categoria_id')::uuid, (p->>'subcategoria_id')::uuid,
      (p->>'proveedor_id')::uuid, coalesce((p->>'controla_vencimiento')::boolean, false),
      nullif(pg_catalog.btrim(p->>'marca'), ''), nullif(pg_catalog.btrim(p->>'notas'), ''),
      coalesce(p->>'unidad_medida', 'unidad'), coalesce(p->>'tipo_producto', 'fisico'),
      coalesce((p->>'controla_lote')::boolean, false), coalesce((p->>'controla_serie')::boolean, false),
      nullif(pg_catalog.btrim(p->>'prefijo_serie'), ''),
      nullif(pg_catalog.btrim(p->>'requisitos_almacenamiento'), ''),
      nullif(pg_catalog.btrim(p->>'reglas_distribucion'), ''),
      nullif(pg_catalog.btrim(p->>'info_tecnica'), ''), coalesce(p->>'impuesto', 'ninguno'),
      coalesce((p->>'disponible_pos')::boolean, true), coalesce((p->>'venta_habilitada')::boolean, true),
      coalesce((p->>'permite_sin_stock')::boolean, false), coalesce(p->>'disponibilidad', 'disponible'),
      (p->>'grupo_variantes')::uuid, nullif(pg_catalog.btrim(p->>'variante_atributo'), ''),
      nullif(pg_catalog.btrim(p->>'variante_valor'), ''));

    insert into public.producto_codigos (empresa_id, producto_id, codigo)
    select p_empresa_id, v_id, c
    from pg_catalog.jsonb_array_elements_text(coalesce(p->'codigos', '[]')) with ordinality as t(c, n)
    where n > 1;

    -- El costo va antes de la entrada para que el movimiento lo copie.
    if p->>'costo_centavos' is not null then
      insert into public.producto_costos (empresa_id, producto_id, costo_centavos)
      values (p_empresa_id, v_id, (p->>'costo_centavos')::bigint);
    end if;

    insert into public.producto_precios (id, empresa_id, producto_id, desde, precio_micros, etiqueta)
    select gen_random_uuid(), p_empresa_id, v_id, (e->>'desde')::integer,
      (e->>'precio_micros')::bigint, nullif(pg_catalog.btrim(e->>'etiqueta'), '')
    from pg_catalog.jsonb_array_elements(coalesce(p->'precios', '[]')) as t(e);

    insert into public.producto_venta_rapida (id, empresa_id, producto_id, etiqueta, cantidad, orden)
    select gen_random_uuid(), p_empresa_id, v_id, nullif(pg_catalog.btrim(e->>'etiqueta'), ''),
      (e->>'cantidad')::integer, (n - 1)::integer
    from pg_catalog.jsonb_array_elements(coalesce(p->'botones', '[]')) with ordinality as t(e, n);

    if nullif(pg_catalog.btrim(p->>'posicion'), '') is not null then
      insert into public.producto_posiciones (id, empresa_id, producto_id, ubicacion_id, posicion)
      values (gen_random_uuid(), p_empresa_id, v_id, p_ubicacion_id, p->>'posicion');
    end if;

    insert into public.producto_ubicacion_config (empresa_id, producto_id, ubicacion_id,
      stock_minimo, stock_maximo, stock_objetivo, punto_reposicion)
    values (p_empresa_id, v_id, p_ubicacion_id, (p->>'stock_minimo')::integer,
      (p->>'stock_maximo')::integer, (p->>'stock_objetivo')::integer, (p->>'punto_reposicion')::integer);

    if v_cantidad > 0 then
      v_lineas := v_lineas || pg_catalog.jsonb_build_array(pg_catalog.jsonb_strip_nulls(
        pg_catalog.jsonb_build_object('id', v_id, 'producto_id', v_id, 'cantidad', v_cantidad,
          'fecha_vencimiento', p->>'fecha_vencimiento', 'codigo_lote', p->>'codigo_lote')));
    end if;
  end loop;

  if pg_catalog.jsonb_array_length(v_lineas) > 0 then
    select id into v_motivo from public.motivos
    where empresa_id = p_empresa_id and tipo = 'entrada' and codigo = 'stock_inicial';
    perform public.registrar_entrada(p_empresa_id, p_operacion_id, 'alta:' || p_operacion_id::text,
      v_motivo, p_ubicacion_id, v_lineas);
  end if;

  -- "Inactivo": solo el administrador y sin stock (lo validan los triggers).
  update public.productos set activo = false
  where empresa_id = p_empresa_id and id in (
    select (e->>'id')::uuid from pg_catalog.jsonb_array_elements(p_productos) as t(e)
    where (e->>'activo')::boolean is false);

  return v_ids;
end $$;

-- "Agregar existente": stock, posición y niveles en otra ubicación.
create function public.incorporar_producto(
  p_empresa_id uuid, p_ubicacion_id uuid, p_operacion_id uuid, p_producto_id uuid, p_datos jsonb
)
returns uuid language plpgsql security invoker set search_path = '' as $$
declare
  v_cantidad integer := coalesce((p_datos->>'cantidad')::integer, 0);
  v_motivo uuid;
begin
  if not coalesce(privado.puede_gestionar_catalogo(p_empresa_id), false) then
    raise exception 'No tiene permiso para crear productos' using errcode = '42501';
  end if;
  if v_cantidad < 0 or p_operacion_id is null then
    raise exception 'Cantidad inválida' using errcode = '23514';
  end if;

  if nullif(pg_catalog.btrim(p_datos->>'posicion'), '') is not null then
    insert into public.producto_posiciones (id, empresa_id, producto_id, ubicacion_id, posicion)
    values (gen_random_uuid(), p_empresa_id, p_producto_id, p_ubicacion_id, p_datos->>'posicion')
    on conflict (empresa_id, producto_id, ubicacion_id) do update set posicion = excluded.posicion;
  end if;

  insert into public.producto_ubicacion_config as c (empresa_id, producto_id, ubicacion_id,
    stock_minimo, stock_maximo, stock_objetivo, punto_reposicion)
  values (p_empresa_id, p_producto_id, p_ubicacion_id, (p_datos->>'stock_minimo')::integer,
    (p_datos->>'stock_maximo')::integer, (p_datos->>'stock_objetivo')::integer,
    (p_datos->>'punto_reposicion')::integer)
  on conflict (empresa_id, producto_id, ubicacion_id) do update set
    stock_minimo = coalesce(excluded.stock_minimo, c.stock_minimo),
    stock_maximo = coalesce(excluded.stock_maximo, c.stock_maximo),
    stock_objetivo = coalesce(excluded.stock_objetivo, c.stock_objetivo),
    punto_reposicion = coalesce(excluded.punto_reposicion, c.punto_reposicion);

  if v_cantidad > 0 then
    select id into v_motivo from public.motivos
    where empresa_id = p_empresa_id and tipo = 'entrada' and codigo = 'stock_inicial';
    perform public.registrar_entrada(p_empresa_id, p_operacion_id, 'alta:' || p_operacion_id::text,
      v_motivo, p_ubicacion_id, pg_catalog.jsonb_build_array(pg_catalog.jsonb_strip_nulls(
        pg_catalog.jsonb_build_object('id', p_operacion_id, 'producto_id', p_producto_id,
          'cantidad', v_cantidad, 'fecha_vencimiento', p_datos->>'fecha_vencimiento',
          'codigo_lote', p_datos->>'codigo_lote'))));
  end if;
  return p_producto_id;
end $$;

revoke all on function public.guardar_productos_nuevos(uuid, uuid, uuid, jsonb) from public, anon, authenticated;
revoke all on function public.incorporar_producto(uuid, uuid, uuid, uuid, jsonb) from public, anon, authenticated;
grant execute on function public.guardar_productos_nuevos(uuid, uuid, uuid, jsonb) to authenticated;
grant execute on function public.incorporar_producto(uuid, uuid, uuid, uuid, jsonb) to authenticated;

commit;
