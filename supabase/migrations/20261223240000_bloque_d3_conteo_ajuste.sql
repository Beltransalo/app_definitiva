begin;

-- ============================================================
-- Bloque D3: función interna de ajuste de stock por conteo físico.
-- ============================================================

create or replace function privado.ajustar_stock_por_conteo(
  p_empresa_id uuid,
  p_sesion_id uuid,
  p_producto_id uuid
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_sesion public.sesiones_conteo%rowtype;
  v_producto public.productos%rowtype;
  v_motivo_id uuid;
  v_movimiento_id uuid;
  v_clave text;
  v_total integer := 0;
  v_conflicto boolean := false;
  v_hay_diferencia boolean := false;
  v_diferencia integer;
  v_stock_actual integer;
  v_linea record;
  v_movimiento_linea_id uuid;
begin
  if v_uid is null then
    raise exception using errcode = '28000', message = 'Se requiere una sesión autenticada';
  end if;

  if p_empresa_id is null or p_sesion_id is null or p_producto_id is null then
    raise exception using errcode = '22004', message = 'Faltan identificadores para el ajuste por conteo';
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

  for v_linea in
    select *
    from public.conteo_lineas cl
    where cl.empresa_id = p_empresa_id
      and cl.sesion_id = p_sesion_id
      and cl.producto_id = p_producto_id
      and cl.estado <> 'confirmada'
    order by cl.fecha_vencimiento nulls first, cl.codigo_lote nulls first, cl.id
  loop
    v_total := v_total + 1;

    if v_linea.controla_vencimiento <> v_producto.controla_vencimiento
       or v_linea.version_control_vencimiento <> v_producto.version_control_vencimiento then
      raise exception using
        errcode = '23514',
        message = 'La línea de conteo no coincide con el control o la versión de vencimiento del producto';
    end if;

    v_diferencia := v_linea.cantidad_contada - v_linea.stock_momento;

    if v_linea.estado = 'conflicto' then
      v_conflicto := true;
    end if;

    if v_diferencia <> 0 then
      v_hay_diferencia := true;
    end if;

    if v_linea.controla_vencimiento then
      select sl.cantidad
        into v_stock_actual
      from public.stock_lotes sl
      where sl.empresa_id = p_empresa_id
        and sl.producto_id = p_producto_id
        and sl.ubicacion_id = v_sesion.ubicacion_id
        and sl.fecha_vencimiento = v_linea.fecha_vencimiento
        and sl.codigo_lote = v_linea.codigo_lote;
    else
      select s.cantidad
        into v_stock_actual
      from public.stock s
      where s.empresa_id = p_empresa_id
        and s.producto_id = p_producto_id
        and s.ubicacion_id = v_sesion.ubicacion_id;
    end if;

    v_stock_actual := coalesce(v_stock_actual, 0);

    if v_stock_actual + v_diferencia < 0 then
      v_conflicto := true;
    end if;
  end loop;

  if v_total = 0 then
    raise exception using
      errcode = '23514',
      message = 'No hay líneas de conteo pendientes para el producto en la sesión';
  end if;

  if v_conflicto then
    return jsonb_build_object(
      'resultado', 'conflicto',
      'movimiento_id', null
    );
  end if;

  if not v_hay_diferencia then
    update public.conteo_lineas cl
       set estado = 'confirmada',
           movimiento_id = null,
           actualizado_en = now()
     where cl.empresa_id = p_empresa_id
       and cl.sesion_id = p_sesion_id
       and cl.producto_id = p_producto_id
       and cl.estado <> 'confirmada';

    return jsonb_build_object(
      'resultado', 'sin_diferencia',
      'movimiento_id', null
    );
  end if;

  select m.id
    into v_motivo_id
  from public.motivos m
  where m.empresa_id = p_empresa_id
    and m.codigo = 'conteo_fisico';

  if not found then
    raise exception using
      errcode = '23503',
      message = 'No se encontró el motivo de sistema conteo_fisico';
  end if;

  v_movimiento_id := gen_random_uuid();
  v_clave := 'conteo:' || p_sesion_id::text || ':' || gen_random_uuid()::text;

  insert into public.movimientos (
    id, empresa_id, tipo, motivo_id, ubicacion_id, usuario_id, clave_idempotencia
  )
  values (
    v_movimiento_id, p_empresa_id, 'ajuste', v_motivo_id,
    v_sesion.ubicacion_id, v_uid, v_clave
  );

  insert into public.movimiento_costos (
    empresa_id, movimiento_id, producto_id, costo_vigente_centavos
  )
  values (
    p_empresa_id,
    v_movimiento_id,
    p_producto_id,
    coalesce((
      select pc.costo_centavos
      from public.producto_costos pc
      where pc.empresa_id = p_empresa_id
        and pc.producto_id = p_producto_id
    ), 0)
  );

  for v_linea in
    select *
    from public.conteo_lineas cl
    where cl.empresa_id = p_empresa_id
      and cl.sesion_id = p_sesion_id
      and cl.producto_id = p_producto_id
      and cl.estado <> 'confirmada'
    order by cl.fecha_vencimiento nulls first, cl.codigo_lote nulls first, cl.id
  loop
    v_diferencia := v_linea.cantidad_contada - v_linea.stock_momento;

    if v_diferencia <> 0 then
      insert into public.movimiento_lineas (
        id, empresa_id, movimiento_id, producto_id, ubicacion_id,
        cantidad, fecha_vencimiento, codigo_lote,
        controla_vencimiento, version_control_vencimiento
      )
      values (
        gen_random_uuid(), p_empresa_id, v_movimiento_id, p_producto_id,
        v_sesion.ubicacion_id, v_diferencia,
        v_linea.fecha_vencimiento, v_linea.codigo_lote,
        v_linea.controla_vencimiento, v_linea.version_control_vencimiento
      );

      if v_diferencia > 0 then
        perform privado.sumar_stock(
          p_empresa_id,
          p_producto_id,
          v_sesion.ubicacion_id,
          v_linea.controla_vencimiento,
          v_linea.fecha_vencimiento,
          v_linea.codigo_lote,
          v_diferencia
        );
      else
        perform privado.restar_stock(
          p_empresa_id,
          p_producto_id,
          v_sesion.ubicacion_id,
          v_linea.controla_vencimiento,
          v_linea.fecha_vencimiento,
          v_linea.codigo_lote,
          -v_diferencia
        );
      end if;

      v_movimiento_linea_id := v_movimiento_id;
    else
      v_movimiento_linea_id := null;
    end if;

    update public.conteo_lineas cl
       set estado = 'confirmada',
           movimiento_id = v_movimiento_linea_id,
           actualizado_en = now()
     where cl.empresa_id = p_empresa_id
       and cl.sesion_id = p_sesion_id
       and cl.id = v_linea.id;
  end loop;

  return jsonb_build_object(
    'resultado', 'ajustado',
    'movimiento_id', v_movimiento_id
  );
end;
$$;

revoke all on function privado.ajustar_stock_por_conteo(uuid, uuid, uuid)
  from public, anon, authenticated;

commit;
