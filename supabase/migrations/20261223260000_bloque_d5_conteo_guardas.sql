begin;

-- ============================================================
-- Bloque D5: guardas de producto y ubicación con sesiones de
-- conteo físico abiertas sin líneas confirmadas pendientes.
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

  if (old.activo and not new.activo)
     or (new.controla_vencimiento is distinct from old.controla_vencimiento) then
    if exists (
      select 1
      from public.conteo_lineas cl
      join public.sesiones_conteo sc
        on sc.empresa_id = cl.empresa_id
       and sc.id = cl.sesion_id
      where cl.empresa_id = new.empresa_id
        and cl.producto_id = new.id
        and cl.estado <> 'confirmada'
        and sc.estado = 'abierta'
    ) then
      raise exception using
        errcode = '23514',
        message = 'No se puede desactivar el producto ni cambiar controla vencimiento con líneas de conteo sin confirmar en una sesión abierta';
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

    if exists (
      select 1
      from public.sesiones_conteo sc
      where sc.empresa_id = old.empresa_id
        and sc.ubicacion_id = old.id
        and sc.estado = 'abierta'
    ) then
      raise exception using
        errcode = '23514',
        message = 'No se puede desactivar una ubicación con una sesión de conteo abierta';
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

commit;
