begin;

-- ============================================================
-- Bloque D2: RPC de conteo físico (iniciar, registrar, cancelar).
-- ============================================================

create or replace function public.iniciar_sesion_conteo(
  p_empresa_id uuid,
  p_sesion_id uuid,
  p_clave_idempotencia text,
  p_ubicacion_id uuid
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_clave text := btrim(coalesce(p_clave_idempotencia, ''));
  v_hash text;
  v_idem privado.conteo_operaciones_idempotencia%rowtype;
  v_ubicacion public.ubicaciones%rowtype;
  v_existente uuid;
begin
  if v_uid is null then
    raise exception using errcode = '28000', message = 'Se requiere una sesión autenticada';
  end if;

  if p_empresa_id is null or p_sesion_id is null or p_ubicacion_id is null then
    raise exception using errcode = '22004', message = 'Faltan identificadores de la sesión de conteo';
  end if;

  if not coalesce(privado.puede_gestionar_catalogo(p_empresa_id), false) then
    raise exception using errcode = '42501', message = 'No tienes permiso para gestionar conteos';
  end if;

  if p_clave_idempotencia is null or v_clave = '' or char_length(v_clave) > 120 then
    raise exception using errcode = '22023', message = 'La clave de idempotencia es obligatoria';
  end if;

  v_hash := md5(jsonb_build_object(
    'operacion', 'iniciar_sesion_conteo',
    'empresa_id', p_empresa_id,
    'sesion_id', p_sesion_id,
    'ubicacion_id', p_ubicacion_id,
    'clave_idempotencia', v_clave
  )::text);

  perform pg_advisory_xact_lock(
    hashtextextended('conteo:' || p_empresa_id::text || ':' || v_clave, 0)
  );

  select *
    into v_idem
  from privado.conteo_operaciones_idempotencia oi
  where oi.empresa_id = p_empresa_id
    and oi.clave_idempotencia = v_clave;

  if found then
    if v_idem.hash_payload <> v_hash then
      raise exception using
        errcode = '23505',
        message = 'La clave de idempotencia ya se usó con otros datos';
    end if;
    return (v_idem.resultado ->> 'resultado')::uuid;
  end if;

  select *
    into v_ubicacion
  from public.ubicaciones u
  where u.empresa_id = p_empresa_id
    and u.id = p_ubicacion_id
  for update;

  if not found then
    raise exception using errcode = '23503', message = 'La ubicación no pertenece a la empresa';
  end if;

  if not v_ubicacion.activo then
    raise exception using errcode = '23514', message = 'La ubicación está desactivada';
  end if;

  select s.id
    into v_existente
  from public.sesiones_conteo s
  where s.empresa_id = p_empresa_id
    and s.ubicacion_id = p_ubicacion_id
    and s.estado = 'abierta'
  limit 1;

  if v_existente is not null then
    raise exception using
      errcode = '23514',
      message = 'Ya existe una sesión de conteo abierta en esta ubicación';
  end if;

  insert into public.sesiones_conteo (
    id, empresa_id, ubicacion_id, estado, creado_por
  )
  values (
    p_sesion_id, p_empresa_id, p_ubicacion_id, 'abierta', v_uid
  );

  insert into privado.conteo_operaciones_idempotencia (
    empresa_id, clave_idempotencia, hash_payload, sesion_id, resultado
  )
  values (
    p_empresa_id, v_clave, v_hash, p_sesion_id,
    jsonb_build_object('resultado', p_sesion_id)
  );

  return p_sesion_id;
end;
$$;

create or replace function public.registrar_linea_conteo(
  p_empresa_id uuid,
  p_sesion_id uuid,
  p_linea_id uuid,
  p_clave_idempotencia text,
  p_producto_id uuid,
  p_cantidad integer,
  p_modo text default null,
  p_fecha_vencimiento date default null,
  p_codigo_lote text default null
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_clave text := btrim(coalesce(p_clave_idempotencia, ''));
  v_modo text := nullif(lower(btrim(coalesce(p_modo, ''))), '');
  v_hash text;
  v_idem privado.conteo_operaciones_idempotencia%rowtype;
  v_sesion public.sesiones_conteo%rowtype;
  v_producto public.productos%rowtype;
  v_linea public.conteo_lineas%rowtype;
  v_ubicacion_id uuid;
  v_controla boolean;
  v_version integer;
  v_fecha date;
  v_codigo text;
  v_stock integer;
  v_linea_resultado uuid;
begin
  if v_uid is null then
    raise exception using errcode = '28000', message = 'Se requiere una sesión autenticada';
  end if;

  if p_empresa_id is null or p_sesion_id is null or p_producto_id is null then
    raise exception using errcode = '22004', message = 'Faltan identificadores de la línea de conteo';
  end if;

  if not coalesce(privado.puede_gestionar_catalogo(p_empresa_id), false) then
    raise exception using errcode = '42501', message = 'No tienes permiso para gestionar conteos';
  end if;

  if p_cantidad is null or p_cantidad < 0 then
    raise exception using errcode = '22023', message = 'La cantidad contada debe ser mayor o igual a cero';
  end if;

  if p_clave_idempotencia is null or v_clave = '' or char_length(v_clave) > 120 then
    raise exception using errcode = '22023', message = 'La clave de idempotencia es obligatoria';
  end if;

  v_hash := md5(jsonb_build_object(
    'operacion', 'registrar_linea_conteo',
    'empresa_id', p_empresa_id,
    'sesion_id', p_sesion_id,
    'linea_id', p_linea_id,
    'producto_id', p_producto_id,
    'cantidad', p_cantidad,
    'modo', p_modo,
    'fecha_vencimiento', p_fecha_vencimiento,
    'codigo_lote', p_codigo_lote,
    'clave_idempotencia', v_clave
  )::text);

  perform pg_advisory_xact_lock(
    hashtextextended('conteo:' || p_empresa_id::text || ':' || v_clave, 0)
  );

  select *
    into v_idem
  from privado.conteo_operaciones_idempotencia oi
  where oi.empresa_id = p_empresa_id
    and oi.clave_idempotencia = v_clave;

  if found then
    if v_idem.hash_payload <> v_hash then
      raise exception using
        errcode = '23505',
        message = 'La clave de idempotencia ya se usó con otros datos';
    end if;
    return (v_idem.resultado ->> 'resultado')::uuid;
  end if;

  select s.ubicacion_id
    into v_ubicacion_id
  from public.sesiones_conteo s
  where s.empresa_id = p_empresa_id
    and s.id = p_sesion_id;

  if not found then
    raise exception using errcode = '23503', message = 'La sesión de conteo no pertenece a la empresa';
  end if;

  perform 1
  from public.ubicaciones u
  where u.empresa_id = p_empresa_id
    and u.id = v_ubicacion_id
  for update;

  if not found then
    raise exception using errcode = '23503', message = 'La ubicación no pertenece a la empresa';
  end if;

  select *
    into v_sesion
  from public.sesiones_conteo s
  where s.empresa_id = p_empresa_id
    and s.id = p_sesion_id
  for update;

  if not found then
    raise exception using errcode = '23503', message = 'La sesión de conteo no pertenece a la empresa';
  end if;

  if v_sesion.estado <> 'abierta' then
    raise exception using errcode = '23514', message = 'La sesión de conteo no está abierta';
  end if;

  select *
    into v_producto
  from public.productos p
  where p.empresa_id = p_empresa_id
    and p.id = p_producto_id
  for update;

  if not found then
    raise exception using errcode = '23503', message = 'El producto no pertenece a la empresa';
  end if;

  if not v_producto.activo then
    raise exception using errcode = '23514', message = 'El producto está desactivado';
  end if;

  v_controla := v_producto.controla_vencimiento;
  v_version := v_producto.version_control_vencimiento;

  if v_controla then
    if p_fecha_vencimiento is null then
      raise exception using errcode = '23514', message = 'La fecha de vencimiento es obligatoria';
    end if;
    v_fecha := p_fecha_vencimiento;
    v_codigo := btrim(coalesce(p_codigo_lote, ''));
    if char_length(v_codigo) > 80 then
      raise exception using errcode = '23514', message = 'El código de lote no puede superar 80 caracteres';
    end if;
  else
    if p_fecha_vencimiento is not null or p_codigo_lote is not null then
      raise exception using
        errcode = '23514',
        message = 'El producto no controla vencimiento; fecha y código deben ser nulos';
    end if;
    v_fecha := null;
    v_codigo := null;
  end if;

  if v_controla then
    select sl.cantidad
      into v_stock
    from public.stock_lotes sl
    where sl.empresa_id = p_empresa_id
      and sl.producto_id = p_producto_id
      and sl.ubicacion_id = v_sesion.ubicacion_id
      and sl.fecha_vencimiento = v_fecha
      and sl.codigo_lote = v_codigo;
  else
    select s.cantidad
      into v_stock
    from public.stock s
    where s.empresa_id = p_empresa_id
      and s.producto_id = p_producto_id
      and s.ubicacion_id = v_sesion.ubicacion_id;
  end if;

  v_stock := coalesce(v_stock, 0);

  select *
    into v_linea
  from public.conteo_lineas cl
  where cl.empresa_id = p_empresa_id
    and cl.sesion_id = p_sesion_id
    and cl.producto_id = p_producto_id
    and cl.fecha_vencimiento is not distinct from v_fecha
    and cl.codigo_lote is not distinct from v_codigo
  for update;

  if not found then
    if p_linea_id is null then
      raise exception using errcode = '22004', message = 'Falta el identificador de la línea de conteo';
    end if;

    insert into public.conteo_lineas (
      id, empresa_id, sesion_id, producto_id, fecha_vencimiento, codigo_lote,
      controla_vencimiento, version_control_vencimiento, stock_momento,
      cantidad_contada, estado, contado_por, contado_en, actualizado_en
    )
    values (
      p_linea_id, p_empresa_id, p_sesion_id, p_producto_id, v_fecha, v_codigo,
      v_controla, v_version, v_stock,
      p_cantidad, 'pendiente', v_uid, now(), now()
    );

    v_linea_resultado := p_linea_id;
  else
    v_linea_resultado := v_linea.id;

    if v_linea.estado = 'confirmada' then
      raise exception using errcode = '23514', message = 'La línea de conteo está confirmada';
    end if;

    if v_modo is null or v_modo not in ('sumar', 'reemplazar') then
      raise exception using
        errcode = '22023',
        message = 'El modo de conteo debe ser sumar o reemplazar';
    end if;

    if v_linea.estado = 'conflicto' then
      if v_modo = 'sumar' then
        raise exception using
          errcode = '23514',
          message = 'Una línea en conflicto solo admite reemplazar';
      end if;

      update public.conteo_lineas
         set cantidad_contada = p_cantidad,
             stock_momento = v_stock,
             version_control_vencimiento = v_version,
             estado = 'pendiente',
             contado_por = v_uid,
             contado_en = now(),
             actualizado_en = now()
       where id = v_linea.id
         and empresa_id = p_empresa_id
         and sesion_id = p_sesion_id;
    elsif v_modo = 'sumar' then
      update public.conteo_lineas
         set cantidad_contada = cantidad_contada + p_cantidad,
             contado_por = v_uid,
             contado_en = now(),
             actualizado_en = now()
       where id = v_linea.id
         and empresa_id = p_empresa_id
         and sesion_id = p_sesion_id;
    else
      update public.conteo_lineas
         set cantidad_contada = p_cantidad,
             stock_momento = v_stock,
             version_control_vencimiento = v_version,
             estado = 'pendiente',
             contado_por = v_uid,
             contado_en = now(),
             actualizado_en = now()
       where id = v_linea.id
         and empresa_id = p_empresa_id
         and sesion_id = p_sesion_id;
    end if;
  end if;

  insert into privado.conteo_operaciones_idempotencia (
    empresa_id, clave_idempotencia, hash_payload, sesion_id, resultado
  )
  values (
    p_empresa_id, v_clave, v_hash, p_sesion_id,
    jsonb_build_object('resultado', v_linea_resultado)
  );

  return v_linea_resultado;
end;
$$;

create or replace function public.cancelar_sesion_conteo(
  p_empresa_id uuid,
  p_sesion_id uuid,
  p_clave_idempotencia text
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_clave text := btrim(coalesce(p_clave_idempotencia, ''));
  v_hash text;
  v_idem privado.conteo_operaciones_idempotencia%rowtype;
  v_sesion public.sesiones_conteo%rowtype;
  v_ubicacion_id uuid;
begin
  if v_uid is null then
    raise exception using errcode = '28000', message = 'Se requiere una sesión autenticada';
  end if;

  if p_empresa_id is null or p_sesion_id is null then
    raise exception using errcode = '22004', message = 'Faltan identificadores de la sesión de conteo';
  end if;

  if not coalesce(privado.puede_gestionar_catalogo(p_empresa_id), false) then
    raise exception using errcode = '42501', message = 'No tienes permiso para gestionar conteos';
  end if;

  if p_clave_idempotencia is null or v_clave = '' or char_length(v_clave) > 120 then
    raise exception using errcode = '22023', message = 'La clave de idempotencia es obligatoria';
  end if;

  v_hash := md5(jsonb_build_object(
    'operacion', 'cancelar_sesion_conteo',
    'empresa_id', p_empresa_id,
    'sesion_id', p_sesion_id,
    'clave_idempotencia', v_clave
  )::text);

  perform pg_advisory_xact_lock(
    hashtextextended('conteo:' || p_empresa_id::text || ':' || v_clave, 0)
  );

  select *
    into v_idem
  from privado.conteo_operaciones_idempotencia oi
  where oi.empresa_id = p_empresa_id
    and oi.clave_idempotencia = v_clave;

  if found then
    if v_idem.hash_payload <> v_hash then
      raise exception using
        errcode = '23505',
        message = 'La clave de idempotencia ya se usó con otros datos';
    end if;
    return (v_idem.resultado ->> 'resultado')::uuid;
  end if;

  select s.ubicacion_id
    into v_ubicacion_id
  from public.sesiones_conteo s
  where s.empresa_id = p_empresa_id
    and s.id = p_sesion_id;

  if not found then
    raise exception using errcode = '23503', message = 'La sesión de conteo no pertenece a la empresa';
  end if;

  perform 1
  from public.ubicaciones u
  where u.empresa_id = p_empresa_id
    and u.id = v_ubicacion_id
  for update;

  if not found then
    raise exception using errcode = '23503', message = 'La ubicación no pertenece a la empresa';
  end if;

  select *
    into v_sesion
  from public.sesiones_conteo s
  where s.empresa_id = p_empresa_id
    and s.id = p_sesion_id
  for update;

  if not found then
    raise exception using errcode = '23503', message = 'La sesión de conteo no pertenece a la empresa';
  end if;

  if v_sesion.estado <> 'abierta' then
    raise exception using errcode = '23514', message = 'La sesión de conteo no está abierta';
  end if;

  update public.sesiones_conteo
     set estado = 'cancelada',
         cancelada_por = v_uid,
         cancelada_en = now()
   where empresa_id = p_empresa_id
     and id = p_sesion_id;

  insert into privado.conteo_operaciones_idempotencia (
    empresa_id, clave_idempotencia, hash_payload, sesion_id, resultado
  )
  values (
    p_empresa_id, v_clave, v_hash, p_sesion_id,
    jsonb_build_object('resultado', p_sesion_id)
  );

  return p_sesion_id;
end;
$$;

revoke all on function public.iniciar_sesion_conteo(uuid, uuid, text, uuid)
  from public, anon, authenticated;
revoke all on function public.registrar_linea_conteo(uuid, uuid, uuid, text, uuid, integer, text, date, text)
  from public, anon, authenticated;
revoke all on function public.cancelar_sesion_conteo(uuid, uuid, text)
  from public, anon, authenticated;

grant execute on function public.iniciar_sesion_conteo(uuid, uuid, text, uuid)
  to authenticated;
grant execute on function public.registrar_linea_conteo(uuid, uuid, uuid, text, uuid, integer, text, date, text)
  to authenticated;
grant execute on function public.cancelar_sesion_conteo(uuid, uuid, text)
  to authenticated;

commit;
