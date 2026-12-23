begin;

-- ============================================================
-- Bloque D4: confirmación de sesión de conteo físico con
-- conflictos y cierre parcial.
-- ============================================================

create or replace function public.confirmar_sesion_conteo(
  p_empresa_id uuid,
  p_sesion_id uuid,
  p_clave_idempotencia text
)
returns jsonb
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
  v_producto_id uuid;
  v_resultado jsonb;
  v_resultado_ajuste jsonb;
  v_estado_sesion text;
  v_ajustados integer := 0;
  v_sin_diferencia integer := 0;
  v_conflictos uuid[] := array[]::uuid[];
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
    'operacion', 'confirmar_sesion_conteo',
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
    return v_idem.resultado -> 'resultado';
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

  perform 1
  from public.productos p
  where p.empresa_id = p_empresa_id
    and exists (
      select 1
      from public.conteo_lineas cl
      where cl.empresa_id = p_empresa_id
        and cl.sesion_id = p_sesion_id
        and cl.producto_id = p.id
    )
  order by p.id
  for update;

  if v_sesion.estado <> 'abierta' then
    raise exception using errcode = '23514', message = 'La sesión de conteo no está abierta';
  end if;

  if not exists (
    select 1
    from public.conteo_lineas cl
    where cl.empresa_id = p_empresa_id
      and cl.sesion_id = p_sesion_id
  ) then
    raise exception using errcode = '23514', message = 'La sesión de conteo no tiene líneas';
  end if;

  for v_producto_id in
    select distinct cl.producto_id
    from public.conteo_lineas cl
    where cl.empresa_id = p_empresa_id
      and cl.sesion_id = p_sesion_id
      and cl.estado <> 'confirmada'
    order by cl.producto_id
  loop
    v_resultado_ajuste := privado.ajustar_stock_por_conteo(
      p_empresa_id,
      p_sesion_id,
      v_producto_id
    );

    if v_resultado_ajuste ->> 'resultado' = 'conflicto' then
      if not exists (
        select 1
        from public.conteo_lineas cl
        where cl.empresa_id = p_empresa_id
          and cl.sesion_id = p_sesion_id
          and cl.producto_id = v_producto_id
          and cl.estado = 'conflicto'
      ) then
        update public.conteo_lineas cl
           set estado = 'conflicto',
               actualizado_en = now()
         where cl.empresa_id = p_empresa_id
           and cl.sesion_id = p_sesion_id
           and cl.producto_id = v_producto_id
           and cl.estado <> 'confirmada';
      end if;

      v_conflictos := array_append(v_conflictos, v_producto_id);
    elsif v_resultado_ajuste ->> 'resultado' = 'ajustado' then
      v_ajustados := v_ajustados + 1;
    elsif v_resultado_ajuste ->> 'resultado' = 'sin_diferencia' then
      v_sin_diferencia := v_sin_diferencia + 1;
    end if;
  end loop;

  if exists (
    select 1
    from public.conteo_lineas cl
    where cl.empresa_id = p_empresa_id
      and cl.sesion_id = p_sesion_id
      and cl.estado <> 'confirmada'
  ) then
    v_estado_sesion := 'abierta';
  else
    update public.sesiones_conteo s
       set estado = 'confirmada',
           confirmada_por = v_uid,
           confirmada_en = now()
     where s.empresa_id = p_empresa_id
       and s.id = p_sesion_id;
    v_estado_sesion := 'confirmada';
  end if;

  v_resultado := jsonb_build_object(
    'estado_sesion', v_estado_sesion,
    'ajustados', v_ajustados,
    'sin_diferencia', v_sin_diferencia,
    'conflictos', to_jsonb(v_conflictos)
  );

  insert into privado.conteo_operaciones_idempotencia (
    empresa_id, clave_idempotencia, hash_payload, sesion_id, resultado
  )
  values (
    p_empresa_id,
    v_clave,
    v_hash,
    p_sesion_id,
    jsonb_build_object('resultado', v_resultado)
  );

  return v_resultado;
end;
$$;

revoke all on function public.confirmar_sesion_conteo(uuid, uuid, text)
  from public, anon, authenticated;

grant execute on function public.confirmar_sesion_conteo(uuid, uuid, text)
  to authenticated;

commit;
