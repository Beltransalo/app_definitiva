-- Paso 7a: país de la empresa, una sola empresa por cuenta y costos en bigint.
begin;

-- 1. País: define moneda y zona horaria. No es editable por el cliente.
alter table public.empresas add column pais text not null default 'BO';
alter table public.empresas drop constraint empresas_moneda_ck;
alter table public.empresas drop constraint empresas_zona_horaria_ck;
alter table public.empresas add constraint empresas_pais_moneda_zona_ck check (
  (pais, moneda, zona_horaria) in (
    ('BO', 'BOB', 'America/La_Paz'),
    ('PE', 'PEN', 'America/Lima'),
    ('CL', 'CLP', 'America/Santiago'),
    ('AR', 'ARS', 'America/Argentina/Buenos_Aires'),
    ('CO', 'COP', 'America/Bogota'),
    ('EC', 'USD', 'America/Guayaquil'),
    ('PY', 'PYG', 'America/Asuncion'),
    ('UY', 'UYU', 'America/Montevideo')
  )
);

-- 2. Una cuenta (por correo y por usuario) tiene como máximo una membresía activa.
create unique index miembros_empresa_correo_activo_uidx
  on public.miembros_empresa (correo) where activo;
create unique index miembros_empresa_usuario_activo_uidx
  on public.miembros_empresa (usuario_id) where activo and usuario_id is not null;


CREATE OR REPLACE FUNCTION privado.activar_accesos_pendientes()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  if new.correo is not null and new.correo_verificado_en is not null then
    update public.miembros_empresa m
    set usuario_id = new.id,
        acceso_activado_en = now()
    where m.usuario_id is null
      and m.activo
      and m.correo = new.correo
      and not exists (
        select 1
        from public.miembros_empresa x
        where x.usuario_id = new.id
          and (x.empresa_id = m.empresa_id or x.activo)
      );
  end if;

  return new;
end;
$function$;

CREATE OR REPLACE FUNCTION privado.actualizar_correo_membresias()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  if new.correo is not null and old.correo is distinct from new.correo then
    update public.miembros_empresa m
    set correo = new.correo
    where m.usuario_id = new.id
      and m.correo is distinct from new.correo
      and not exists (
        select 1
        from public.miembros_empresa x
        where x.id <> m.id
          and x.correo = new.correo
          and (x.empresa_id = m.empresa_id or (m.activo and x.activo))
      );
  end if;

  return new;
end;
$function$;

drop function public.crear_empresa(uuid, text, uuid, uuid, uuid, text);

CREATE OR REPLACE FUNCTION public.crear_empresa(p_empresa_id uuid, p_nombre text, p_almacen_id uuid, p_tienda_id uuid, p_miembro_id uuid, p_nombre_dueno text, p_pais text DEFAULT 'BO'::text)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_uid uuid := auth.uid();
  v_correo text;
  v_verificado_en timestamptz;
  v_nombre text := btrim(coalesce(p_nombre, ''));
  v_nombre_dueno text := btrim(coalesce(p_nombre_dueno, ''));
  v_almacen_inicial uuid;
  v_tienda_inicial uuid;
  v_miembro_inicial uuid;
  v_pais text := upper(btrim(coalesce(p_pais, '')));
  v_moneda text;
  v_zona text;
begin
  if v_uid is null then
    raise exception using errcode = '28000', message = 'Se requiere una sesión autenticada';
  end if;

  select u.correo, u.correo_verificado_en
    into v_correo, v_verificado_en
  from public.usuarios u
  where u.id = v_uid;

  if not found then
    raise exception using errcode = '23503', message = 'No existe el perfil del usuario';
  end if;

  if v_correo is null or v_verificado_en is null then
    raise exception using errcode = '28000', message = 'Debes verificar tu correo antes de crear una empresa';
  end if;

  if p_empresa_id is null or p_almacen_id is null or p_tienda_id is null or p_miembro_id is null then
    raise exception using errcode = '22004', message = 'Faltan identificadores';
  end if;

  if v_nombre = '' then
    raise exception using errcode = '23514', message = 'El nombre de la empresa es obligatorio';
  end if;

  if v_nombre_dueno = '' then
    raise exception using errcode = '23514', message = 'El nombre del dueño es obligatorio';
  end if;

  if p_almacen_id = p_tienda_id
     or p_empresa_id in (p_almacen_id, p_tienda_id, p_miembro_id)
     or p_almacen_id = p_miembro_id
     or p_tienda_id = p_miembro_id then
    raise exception using errcode = '23514', message = 'Los identificadores deben ser distintos';
  end if;

  perform pg_advisory_xact_lock(hashtextextended('crear_empresa:' || p_empresa_id::text, 0));

  select e.almacen_inicial_id, e.tienda_inicial_id, e.miembro_inicial_id
    into v_almacen_inicial, v_tienda_inicial, v_miembro_inicial
  from public.empresas e
  where e.id = p_empresa_id;

  if found then
    if v_almacen_inicial = p_almacen_id
       and v_tienda_inicial = p_tienda_id
       and v_miembro_inicial = p_miembro_id
       and exists (
         select 1
         from public.miembros_empresa m
         where m.id = p_miembro_id
           and m.empresa_id = p_empresa_id
           and m.usuario_id = v_uid
           and m.rol = 'administrador'
           and m.activo
           and m.acceso_activado_en is not null
       ) then
      return p_empresa_id;
    end if;

    raise exception using errcode = '23505', message = 'Ya existen registros con esos identificadores';
  end if;

  if exists (select 1 from public.ubicaciones u where u.id in (p_almacen_id, p_tienda_id))
     or exists (select 1 from public.miembros_empresa m where m.id = p_miembro_id) then
    raise exception using errcode = '23505', message = 'Ya existen registros con esos identificadores';
  end if;

  if exists (
    select 1
    from public.miembros_empresa m
    where m.activo
      and (m.usuario_id = v_uid or m.correo = v_correo)
  ) then
    raise exception using
      errcode = '23505',
      message = 'Tu cuenta ya pertenece a una empresa',
      detail = 'cuenta_con_empresa';
  end if;

  select p.moneda, p.zona
    into v_moneda, v_zona
  from (values
    ('BO', 'BOB', 'America/La_Paz'),
    ('PE', 'PEN', 'America/Lima'),
    ('CL', 'CLP', 'America/Santiago'),
    ('AR', 'ARS', 'America/Argentina/Buenos_Aires'),
    ('CO', 'COP', 'America/Bogota'),
    ('EC', 'USD', 'America/Guayaquil'),
    ('PY', 'PYG', 'America/Asuncion'),
    ('UY', 'UYU', 'America/Montevideo')
  ) as p (pais, moneda, zona)
  where p.pais = v_pais;

  if not found then
    raise exception using errcode = '23514', message = 'País no disponible';
  end if;

  insert into public.empresas
    (id, nombre, pais, moneda, zona_horaria, almacen_inicial_id, tienda_inicial_id, miembro_inicial_id)
  values
    (p_empresa_id, v_nombre, v_pais, v_moneda, v_zona, p_almacen_id, p_tienda_id, p_miembro_id);

  insert into public.ubicaciones (id, empresa_id, nombre, tipo)
  values
    (p_almacen_id, p_empresa_id, 'Almacén', 'almacen'),
    (p_tienda_id, p_empresa_id, 'Tienda', 'tienda');

  insert into public.miembros_empresa
    (id, empresa_id, correo, nombre, rol, ver_costos, vender, ubicacion_principal_id)
  values
    (p_miembro_id, p_empresa_id, v_correo, v_nombre_dueno, 'administrador', true, true, p_almacen_id);

  return p_empresa_id;
end;
$function$;

revoke all on function public.crear_empresa(uuid, text, uuid, uuid, uuid, text, text) from public, anon, authenticated;
grant execute on function public.crear_empresa(uuid, text, uuid, uuid, uuid, text, text) to authenticated;

drop trigger producto_costos_cambio_manual_update on public.producto_costos;

-- 3. Importes en centavos como bigint.
alter table privado.cambios_costo alter column costo_anterior_centavos type bigint;
alter table privado.cambios_costo alter column costo_nuevo_centavos type bigint;
alter table public.avisos_costo alter column costo_anterior_centavos type bigint;
alter table public.avisos_costo alter column costo_nuevo_centavos type bigint;
alter table public.avisos_costo alter column costo_sugerido_centavos type bigint;
alter table public.movimiento_costos alter column costo_vigente_centavos type bigint;
alter table public.movimiento_precios_compra alter column precio_compra_centavos type bigint;
alter table public.producto_costos alter column costo_centavos type bigint;

CREATE TRIGGER producto_costos_cambio_manual_update AFTER UPDATE OF costo_centavos ON public.producto_costos FOR EACH ROW EXECUTE FUNCTION privado.registrar_cambio_costo_manual();

drop function privado.entero_positivo_jsonb(jsonb);

CREATE OR REPLACE FUNCTION privado.entero_positivo_jsonb(p_val jsonb)
 RETURNS bigint
 LANGUAGE plpgsql
 IMMUTABLE
 SET search_path TO ''
AS $function$
declare
  v_num numeric;
begin
  if p_val is null or jsonb_typeof(p_val) <> 'number' then
    raise exception using
      errcode = '22023',
      message = 'El precio de compra debe ser un entero positivo en centavos';
  end if;

  v_num := (p_val #>> '{}')::numeric;

  if v_num <= 0 or v_num <> trunc(v_num) or v_num > 999999999999 then
    raise exception using
      errcode = '22023',
      message = 'El precio de compra debe ser un entero positivo en centavos';
  end if;

  return v_num::bigint;
end;
$function$;

revoke all on function privado.entero_positivo_jsonb(jsonb) from public, anon, authenticated;

drop function privado.costo_previo_activo(uuid, uuid, bigint);

CREATE OR REPLACE FUNCTION privado.costo_previo_activo(p_empresa_id uuid, p_producto_id uuid, p_cambio_id bigint)
 RETURNS bigint
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
$function$;

revoke all on function privado.costo_previo_activo(uuid, uuid, bigint) from public, anon, authenticated;

CREATE OR REPLACE FUNCTION privado.ejecutar_movimiento(p_empresa_id uuid, p_movimiento_id uuid, p_clave_idempotencia text, p_tipo text, p_motivo_id uuid, p_ubicacion_id uuid, p_origen_ubicacion_id uuid, p_destino_ubicacion_id uuid, p_lineas jsonb, p_texto_libre text DEFAULT NULL::text, p_precio_compra_centavos jsonb DEFAULT NULL::jsonb)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
  v_costo_actual bigint;
  v_costo_antes bigint;
  v_costo_nuevo bigint;
  v_precio_linea bigint;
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

      v_costo_nuevo := floor(v_numerador / v_denominador + 0.5)::bigint;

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
$function$;

CREATE OR REPLACE FUNCTION public.anular_movimiento(p_empresa_id uuid, p_anulacion_id uuid, p_clave_idempotencia text, p_movimiento_anulado_id uuid, p_motivo_id uuid, p_texto_libre text DEFAULT NULL::text)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
  v_costo_actual bigint;
  v_costo_objetivo bigint;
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
$function$;

commit;
