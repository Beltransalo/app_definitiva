begin;

-- ============================================================
-- Bloque D5: guardas de producto y ubicación con conteos abiertos.
-- Datos inventados; todo se revierte con rollback al final.
-- Sin TRUNCATE ni DROP.
-- ============================================================

insert into auth.users (id, email, email_confirmed_at, aud, role) values
  ('ea000001-0000-4000-8000-000000000001', 'admin.d5@example.test', now(), 'authenticated', 'authenticated');

reset role;
select set_config(
  'request.jwt.claims',
  '{"sub":"ea000001-0000-4000-8000-000000000001","role":"authenticated"}',
  true
);
set local role authenticated;

select public.crear_empresa(
  'e5000001-0000-4000-8000-000000000001',
  'Empresa D5',
  'e5100001-0000-4000-8000-000000000001',
  'e5100001-0000-4000-8000-000000000002',
  'e5200001-0000-4000-8000-000000000001',
  'Ana Admin D5'
);

reset role;
insert into public.productos (id, empresa_id, nombre, controla_vencimiento) values
  ('e5500001-0000-4000-8000-000000000001', 'e5000001-0000-4000-8000-000000000001', 'Pendiente sin control D5', false),
  ('e5500001-0000-4000-8000-000000000002', 'e5000001-0000-4000-8000-000000000001', 'Pendiente con control D5', true),
  ('e5500001-0000-4000-8000-000000000003', 'e5000001-0000-4000-8000-000000000001', 'Conflicto sin control D5', false),
  ('e5500001-0000-4000-8000-000000000004', 'e5000001-0000-4000-8000-000000000001', 'Conflicto con control D5', true),
  ('e5500001-0000-4000-8000-000000000005', 'e5000001-0000-4000-8000-000000000001', 'Permitido línea confirmada D5', false),
  ('e5500001-0000-4000-8000-000000000006', 'e5000001-0000-4000-8000-000000000001', 'Permitido sesión cancelada D5', false),
  ('e5500001-0000-4000-8000-000000000007', 'e5000001-0000-4000-8000-000000000001', 'Permitido sesión confirmada D5', false),
  ('e5500001-0000-4000-8000-000000000008', 'e5000001-0000-4000-8000-000000000001', 'Ubicación confirma D5', false),
  ('e5500001-0000-4000-8000-000000000009', 'e5000001-0000-4000-8000-000000000001', 'Bloqueador sesión abierta D5', false),
  ('e5500001-0000-4000-8000-000000000010', 'e5000001-0000-4000-8000-000000000001', 'Nombre permitido D5', false);

set local role authenticated;

-- Sesión abierta con líneas pendientes y en conflicto.
do $$
begin
  perform public.iniciar_sesion_conteo(
    'e5000001-0000-4000-8000-000000000001',
    'e5400001-0000-4000-8000-000000000001',
    'd5-block-ini',
    'e5100001-0000-4000-8000-000000000001'
  );
  perform public.registrar_linea_conteo(
    'e5000001-0000-4000-8000-000000000001',
    'e5400001-0000-4000-8000-000000000001',
    'e5600001-0000-4000-8000-000000000001',
    'd5-block-l1',
    'e5500001-0000-4000-8000-000000000001',
    0
  );
  perform public.registrar_linea_conteo(
    'e5000001-0000-4000-8000-000000000001',
    'e5400001-0000-4000-8000-000000000001',
    'e5600001-0000-4000-8000-000000000003',
    'd5-block-l3',
    'e5500001-0000-4000-8000-000000000003',
    0
  );
  perform public.registrar_linea_conteo(
    'e5000001-0000-4000-8000-000000000001',
    'e5400001-0000-4000-8000-000000000001',
    'e5600001-0000-4000-8000-000000000005',
    'd5-block-l5',
    'e5500001-0000-4000-8000-000000000010',
    0
  );
end;
$$;

reset role;
insert into public.conteo_lineas (
  id, empresa_id, sesion_id, producto_id,
  fecha_vencimiento, codigo_lote, controla_vencimiento,
  version_control_vencimiento, stock_momento, cantidad_contada,
  estado, movimiento_id, contado_por, contado_en, actualizado_en
)
select
  'e5600001-0000-4000-8000-000000000002',
  'e5000001-0000-4000-8000-000000000001',
  'e5400001-0000-4000-8000-000000000001',
  'e5500001-0000-4000-8000-000000000002',
  '2027-01-01', 'LPEND', p.controla_vencimiento,
  p.version_control_vencimiento, 0, 0,
  'pendiente', null, s.creado_por, now(), now()
from public.productos p
join public.sesiones_conteo s
  on s.empresa_id = p.empresa_id
 and s.id = 'e5400001-0000-4000-8000-000000000001'
where p.empresa_id = 'e5000001-0000-4000-8000-000000000001'
  and p.id = 'e5500001-0000-4000-8000-000000000002';

insert into public.conteo_lineas (
  id, empresa_id, sesion_id, producto_id,
  fecha_vencimiento, codigo_lote, controla_vencimiento,
  version_control_vencimiento, stock_momento, cantidad_contada,
  estado, movimiento_id, contado_por, contado_en, actualizado_en
)
select
  'e5600001-0000-4000-8000-000000000004',
  'e5000001-0000-4000-8000-000000000001',
  'e5400001-0000-4000-8000-000000000001',
  'e5500001-0000-4000-8000-000000000004',
  '2027-01-02', 'LCONF', p.controla_vencimiento,
  p.version_control_vencimiento, 0, 0,
  'conflicto', null, s.creado_por, now(), now()
from public.productos p
join public.sesiones_conteo s
  on s.empresa_id = p.empresa_id
 and s.id = 'e5400001-0000-4000-8000-000000000001'
where p.empresa_id = 'e5000001-0000-4000-8000-000000000001'
  and p.id = 'e5500001-0000-4000-8000-000000000004';

update public.conteo_lineas
   set estado = 'conflicto',
       actualizado_en = now()
 where empresa_id = 'e5000001-0000-4000-8000-000000000001'
   and sesion_id = 'e5400001-0000-4000-8000-000000000001'
   and producto_id = 'e5500001-0000-4000-8000-000000000003';

create temporary table d5_productos_antes on commit preserve rows as
select * from public.productos
where empresa_id = 'e5000001-0000-4000-8000-000000000001';

create temporary table d5_lineas_antes on commit preserve rows as
select * from public.conteo_lineas
where empresa_id = 'e5000001-0000-4000-8000-000000000001'
  and sesion_id = 'e5400001-0000-4000-8000-000000000001';

-- Bloqueos por guarda nueva: producto pendiente y en conflicto,
-- con controla_vencimiento falso y verdadero.
do $$
declare
  v_msg text := 'No se puede desactivar el producto ni cambiar controla vencimiento con líneas de conteo sin confirmar en una sesión abierta';
  v_antes public.productos%rowtype;
  v_despues public.productos%rowtype;
  v_id uuid;
  v_ids_sin_control uuid[] := array[
    'e5500001-0000-4000-8000-000000000001',
    'e5500001-0000-4000-8000-000000000003'
  ];
  v_ids_con_control uuid[] := array[
    'e5500001-0000-4000-8000-000000000002',
    'e5500001-0000-4000-8000-000000000004'
  ];
begin
  foreach v_id in array array[
    'e5500001-0000-4000-8000-000000000001',
    'e5500001-0000-4000-8000-000000000002',
    'e5500001-0000-4000-8000-000000000003',
    'e5500001-0000-4000-8000-000000000004'
  ] loop
    select * into v_antes
    from public.productos
    where empresa_id = 'e5000001-0000-4000-8000-000000000001'
      and id = v_id;

    begin
      update public.productos
         set activo = false
       where empresa_id = 'e5000001-0000-4000-8000-000000000001'
         and id = v_id;
      raise exception 'Producto %: desactivar debió fallar', v_id;
    exception
      when sqlstate '23514' then
        if sqlerrm <> v_msg then
          raise exception 'Producto %: mensaje inesperado al desactivar: %', v_id, sqlerrm;
        end if;
    end;

    select * into v_despues
    from public.productos
    where empresa_id = 'e5000001-0000-4000-8000-000000000001'
      and id = v_id;
    if v_despues is distinct from v_antes then
      raise exception 'Producto %: quedó modificado tras desactivar bloqueado', v_id;
    end if;
  end loop;

  foreach v_id in array v_ids_sin_control loop
    select * into v_antes
    from public.productos
    where empresa_id = 'e5000001-0000-4000-8000-000000000001'
      and id = v_id;

    begin
      update public.productos
         set controla_vencimiento = true
       where empresa_id = 'e5000001-0000-4000-8000-000000000001'
         and id = v_id;
      raise exception 'Producto %: activar control debió fallar', v_id;
    exception
      when sqlstate '23514' then
        if sqlerrm <> v_msg then
          raise exception 'Producto %: mensaje inesperado al activar control: %', v_id, sqlerrm;
        end if;
    end;

    select * into v_despues
    from public.productos
    where empresa_id = 'e5000001-0000-4000-8000-000000000001'
      and id = v_id;
    if v_despues is distinct from v_antes then
      raise exception 'Producto %: quedó modificado tras activar control bloqueado', v_id;
    end if;
  end loop;

  foreach v_id in array v_ids_con_control loop
    select * into v_antes
    from public.productos
    where empresa_id = 'e5000001-0000-4000-8000-000000000001'
      and id = v_id;

    begin
      update public.productos
         set controla_vencimiento = false
       where empresa_id = 'e5000001-0000-4000-8000-000000000001'
         and id = v_id;
      raise exception 'Producto %: apagar control debió fallar', v_id;
    exception
      when sqlstate '23514' then
        if sqlerrm <> v_msg then
          raise exception 'Producto %: mensaje inesperado al apagar control: %', v_id, sqlerrm;
        end if;
    end;

    select * into v_despues
    from public.productos
    where empresa_id = 'e5000001-0000-4000-8000-000000000001'
      and id = v_id;
    if v_despues is distinct from v_antes then
      raise exception 'Producto %: quedó modificado tras apagar control bloqueado', v_id;
    end if;
  end loop;
end;
$$;

set local role authenticated;

do $$
declare
  v_msg text := 'No se puede desactivar el producto ni cambiar controla vencimiento con líneas de conteo sin confirmar en una sesión abierta';
  v_id uuid;
begin
  foreach v_id in array array[
    'e5500001-0000-4000-8000-000000000001',
    'e5500001-0000-4000-8000-000000000003'
  ] loop
    begin
      perform public.activar_control_vencimiento(
        'e5000001-0000-4000-8000-000000000001',
        v_id, gen_random_uuid(), gen_random_uuid()::text, '[]'::jsonb
      );
      raise exception 'RPC activar control debió fallar para %', v_id;
    exception
      when sqlstate '23514' then
        if sqlerrm <> v_msg then
          raise exception 'RPC activar control: mensaje inesperado %', sqlerrm;
        end if;
    end;
  end loop;

  foreach v_id in array array[
    'e5500001-0000-4000-8000-000000000002',
    'e5500001-0000-4000-8000-000000000004'
  ] loop
    begin
      perform public.apagar_control_vencimiento(
        'e5000001-0000-4000-8000-000000000001',
        v_id, gen_random_uuid(), gen_random_uuid()::text
      );
      raise exception 'RPC apagar control debió fallar para %', v_id;
    exception
      when sqlstate '23514' then
        if sqlerrm <> v_msg then
          raise exception 'RPC apagar control: mensaje inesperado %', sqlerrm;
        end if;
    end;
  end loop;
end;
$$;

reset role;
do $$
begin
  if exists (
    select * from d5_productos_antes
    except
    select * from public.productos
    where empresa_id = 'e5000001-0000-4000-8000-000000000001'
  ) or exists (
    select * from public.productos
    where empresa_id = 'e5000001-0000-4000-8000-000000000001'
    except
    select * from d5_productos_antes
  ) then
    raise exception 'Los bloqueos dejaron productos modificados a medias';
  end if;

  if exists (
    select * from d5_lineas_antes
    except
    select * from public.conteo_lineas
    where empresa_id = 'e5000001-0000-4000-8000-000000000001'
      and sesion_id = 'e5400001-0000-4000-8000-000000000001'
  ) or exists (
    select * from public.conteo_lineas
    where empresa_id = 'e5000001-0000-4000-8000-000000000001'
      and sesion_id = 'e5400001-0000-4000-8000-000000000001'
    except
    select * from d5_lineas_antes
  ) then
    raise exception 'Los bloqueos dejaron líneas modificadas a medias';
  end if;
end;
$$;

-- Otro cambio del producto (nombre) sigue permitido con línea pendiente.
update public.productos
   set nombre = 'Nombre cambiado D5'
 where empresa_id = 'e5000001-0000-4000-8000-000000000001'
   and id = 'e5500001-0000-4000-8000-000000000010';

do $$
begin
  if (select nombre from public.productos
      where empresa_id = 'e5000001-0000-4000-8000-000000000001'
        and id = 'e5500001-0000-4000-8000-000000000010') <> 'Nombre cambiado D5' then
    raise exception 'D5: no se permitió cambiar el nombre del producto';
  end if;
end;
$$;

set local role authenticated;

do $$
begin
  perform public.cancelar_sesion_conteo(
    'e5000001-0000-4000-8000-000000000001',
    'e5400001-0000-4000-8000-000000000001',
    'd5-block-cancel'
  );
end;
$$;

-- ------------------------------------------------------------
-- Permitido: línea confirmada dentro de sesión aún abierta.
-- ------------------------------------------------------------
do $$
begin
  perform public.iniciar_sesion_conteo(
    'e5000001-0000-4000-8000-000000000001',
    'e5400001-0000-4000-8000-000000000002',
    'd5-allow-open-ini',
    'e5100001-0000-4000-8000-000000000001'
  );
  perform public.registrar_linea_conteo(
    'e5000001-0000-4000-8000-000000000001',
    'e5400001-0000-4000-8000-000000000002',
    'e5600001-0000-4000-8000-000000000006',
    'd5-allow-open-l1',
    'e5500001-0000-4000-8000-000000000005',
    0
  );
  perform public.registrar_linea_conteo(
    'e5000001-0000-4000-8000-000000000001',
    'e5400001-0000-4000-8000-000000000002',
    'e5600001-0000-4000-8000-000000000007',
    'd5-allow-open-l2',
    'e5500001-0000-4000-8000-000000000009',
    0
  );
end;
$$;

reset role;
update public.conteo_lineas
   set estado = 'conflicto',
       actualizado_en = now()
 where empresa_id = 'e5000001-0000-4000-8000-000000000001'
   and sesion_id = 'e5400001-0000-4000-8000-000000000002'
   and producto_id = 'e5500001-0000-4000-8000-000000000009';
set local role authenticated;

do $$
declare
  v_res jsonb;
begin
  v_res := public.confirmar_sesion_conteo(
    'e5000001-0000-4000-8000-000000000001',
    'e5400001-0000-4000-8000-000000000002',
    'd5-allow-open-conf'
  );
  if v_res is distinct from jsonb_build_object(
    'estado_sesion', 'abierta',
    'ajustados', 0,
    'sin_diferencia', 1,
    'conflictos', jsonb_build_array('e5500001-0000-4000-8000-000000000009')
  ) then
    raise exception 'D5 allow-open: resultado inesperado %', v_res;
  end if;
end;
$$;

reset role;
update public.productos
   set activo = false,
       controla_vencimiento = true
 where empresa_id = 'e5000001-0000-4000-8000-000000000001'
   and id = 'e5500001-0000-4000-8000-000000000005';

do $$
begin
  if not exists (
    select 1 from public.productos
    where empresa_id = 'e5000001-0000-4000-8000-000000000001'
      and id = 'e5500001-0000-4000-8000-000000000005'
      and activo = false
      and controla_vencimiento = true
  ) then
    raise exception 'D5 allow-open: no se permitió cambiar producto con línea confirmada';
  end if;
end;
$$;
set local role authenticated;

do $$
begin
  perform public.cancelar_sesion_conteo(
    'e5000001-0000-4000-8000-000000000001',
    'e5400001-0000-4000-8000-000000000002',
    'd5-allow-open-cancel'
  );
end;
$$;

-- ------------------------------------------------------------
-- Permitido: sesión cancelada.
-- ------------------------------------------------------------
do $$
begin
  perform public.iniciar_sesion_conteo(
    'e5000001-0000-4000-8000-000000000001',
    'e5400001-0000-4000-8000-000000000003',
    'd5-allow-cancel-ini',
    'e5100001-0000-4000-8000-000000000001'
  );
  perform public.registrar_linea_conteo(
    'e5000001-0000-4000-8000-000000000001',
    'e5400001-0000-4000-8000-000000000003',
    'e5600001-0000-4000-8000-000000000008',
    'd5-allow-cancel-l1',
    'e5500001-0000-4000-8000-000000000006',
    0
  );
  perform public.cancelar_sesion_conteo(
    'e5000001-0000-4000-8000-000000000001',
    'e5400001-0000-4000-8000-000000000003',
    'd5-allow-cancel-cancel'
  );
end;
$$;

reset role;
update public.productos
   set activo = false,
       controla_vencimiento = true
 where empresa_id = 'e5000001-0000-4000-8000-000000000001'
   and id = 'e5500001-0000-4000-8000-000000000006';

do $$
begin
  if not exists (
    select 1 from public.productos
    where empresa_id = 'e5000001-0000-4000-8000-000000000001'
      and id = 'e5500001-0000-4000-8000-000000000006'
      and activo = false
      and controla_vencimiento = true
  ) then
    raise exception 'D5 allow-cancel: no se permitió cambiar producto con sesión cancelada';
  end if;
end;
$$;
set local role authenticated;

-- ------------------------------------------------------------
-- Permitido: sesión confirmada.
-- ------------------------------------------------------------
do $$
declare
  v_res jsonb;
begin
  perform public.iniciar_sesion_conteo(
    'e5000001-0000-4000-8000-000000000001',
    'e5400001-0000-4000-8000-000000000004',
    'd5-allow-conf-ini',
    'e5100001-0000-4000-8000-000000000001'
  );
  perform public.registrar_linea_conteo(
    'e5000001-0000-4000-8000-000000000001',
    'e5400001-0000-4000-8000-000000000004',
    'e5600001-0000-4000-8000-000000000009',
    'd5-allow-conf-l1',
    'e5500001-0000-4000-8000-000000000007',
    0
  );
  v_res := public.confirmar_sesion_conteo(
    'e5000001-0000-4000-8000-000000000001',
    'e5400001-0000-4000-8000-000000000004',
    'd5-allow-conf-conf'
  );
  if v_res is distinct from jsonb_build_object(
    'estado_sesion', 'confirmada',
    'ajustados', 0,
    'sin_diferencia', 1,
    'conflictos', '[]'::jsonb
  ) then
    raise exception 'D5 allow-conf: resultado inesperado %', v_res;
  end if;
end;
$$;

reset role;
update public.productos
   set activo = false,
       controla_vencimiento = true
 where empresa_id = 'e5000001-0000-4000-8000-000000000001'
   and id = 'e5500001-0000-4000-8000-000000000007';

do $$
begin
  if not exists (
    select 1 from public.productos
    where empresa_id = 'e5000001-0000-4000-8000-000000000001'
      and id = 'e5500001-0000-4000-8000-000000000007'
      and activo = false
      and controla_vencimiento = true
  ) then
    raise exception 'D5 allow-conf: no se permitió cambiar producto con sesión confirmada';
  end if;
end;
$$;

-- ------------------------------------------------------------
-- Ubicación: bloqueo con sesión abierta sin y con líneas;
-- permitido con sesión cancelada y confirmada.
-- ------------------------------------------------------------
update public.miembros_empresa
   set ubicacion_principal_id = 'e5100001-0000-4000-8000-000000000001'
 where empresa_id = 'e5000001-0000-4000-8000-000000000001'
   and ubicacion_principal_id = 'e5100001-0000-4000-8000-000000000002';

create temporary table d5_ubicacion_antes on commit preserve rows as
select * from public.ubicaciones
where empresa_id = 'e5000001-0000-4000-8000-000000000001'
  and id = 'e5100001-0000-4000-8000-000000000002';

set local role authenticated;

do $$
begin
  perform public.iniciar_sesion_conteo(
    'e5000001-0000-4000-8000-000000000001',
    'e5400001-0000-4000-8000-000000000005',
    'd5-loc-ini',
    'e5100001-0000-4000-8000-000000000002'
  );
end;
$$;

reset role;
do $$
declare
  v_msg text := 'No se puede desactivar una ubicación con una sesión de conteo abierta';
begin
  begin
    update public.ubicaciones
       set activa = false
     where empresa_id = 'e5000001-0000-4000-8000-000000000001'
       and id = 'e5100001-0000-4000-8000-000000000002';
    raise exception 'Ubicación sin líneas: desactivar debió fallar';
  exception
    when sqlstate '23514' then
      if sqlerrm <> v_msg then
        raise exception 'Ubicación sin líneas: mensaje inesperado %', sqlerrm;
      end if;
  end;

  if exists (
    select * from d5_ubicacion_antes
    except
    select * from public.ubicaciones
    where empresa_id = 'e5000001-0000-4000-8000-000000000001'
      and id = 'e5100001-0000-4000-8000-000000000002'
  ) or exists (
    select * from public.ubicaciones
    where empresa_id = 'e5000001-0000-4000-8000-000000000001'
      and id = 'e5100001-0000-4000-8000-000000000002'
    except
    select * from d5_ubicacion_antes
  ) then
    raise exception 'Ubicación sin líneas: quedó modificada tras el bloqueo';
  end if;
end;
$$;
set local role authenticated;

do $$
begin
  perform public.registrar_linea_conteo(
    'e5000001-0000-4000-8000-000000000001',
    'e5400001-0000-4000-8000-000000000005',
    'e5600001-0000-4000-8000-000000000010',
    'd5-loc-l1',
    'e5500001-0000-4000-8000-000000000008',
    0
  );
end;
$$;

reset role;
do $$
declare
  v_msg text := 'No se puede desactivar una ubicación con una sesión de conteo abierta';
begin
  begin
    update public.ubicaciones
       set activa = false
     where empresa_id = 'e5000001-0000-4000-8000-000000000001'
       and id = 'e5100001-0000-4000-8000-000000000002';
    raise exception 'Ubicación con líneas: desactivar debió fallar';
  exception
    when sqlstate '23514' then
      if sqlerrm <> v_msg then
        raise exception 'Ubicación con líneas: mensaje inesperado %', sqlerrm;
      end if;
  end;

  if exists (
    select * from d5_ubicacion_antes
    except
    select * from public.ubicaciones
    where empresa_id = 'e5000001-0000-4000-8000-000000000001'
      and id = 'e5100001-0000-4000-8000-000000000002'
  ) or exists (
    select * from public.ubicaciones
    where empresa_id = 'e5000001-0000-4000-8000-000000000001'
      and id = 'e5100001-0000-4000-8000-000000000002'
    except
    select * from d5_ubicacion_antes
  ) then
    raise exception 'Ubicación con líneas: quedó modificada tras el bloqueo';
  end if;
end;
$$;
set local role authenticated;

do $$
begin
  perform public.cancelar_sesion_conteo(
    'e5000001-0000-4000-8000-000000000001',
    'e5400001-0000-4000-8000-000000000005',
    'd5-loc-cancel'
  );
end;
$$;

reset role;
update public.ubicaciones
   set activa = false
 where empresa_id = 'e5000001-0000-4000-8000-000000000001'
   and id = 'e5100001-0000-4000-8000-000000000002';

do $$
begin
  if not exists (
    select 1 from public.ubicaciones
    where empresa_id = 'e5000001-0000-4000-8000-000000000001'
      and id = 'e5100001-0000-4000-8000-000000000002'
      and activa = false
  ) then
    raise exception 'Ubicación: no se permitió desactivar tras cancelar la sesión';
  end if;
end;
$$;

update public.ubicaciones
   set activa = true
 where empresa_id = 'e5000001-0000-4000-8000-000000000001'
   and id = 'e5100001-0000-4000-8000-000000000002';

set local role authenticated;

do $$
declare
  v_res jsonb;
begin
  perform public.iniciar_sesion_conteo(
    'e5000001-0000-4000-8000-000000000001',
    'e5400001-0000-4000-8000-000000000006',
    'd5-loc-conf-ini',
    'e5100001-0000-4000-8000-000000000002'
  );
  perform public.registrar_linea_conteo(
    'e5000001-0000-4000-8000-000000000001',
    'e5400001-0000-4000-8000-000000000006',
    'e5600001-0000-4000-8000-000000000011',
    'd5-loc-conf-l1',
    'e5500001-0000-4000-8000-000000000008',
    0
  );
  v_res := public.confirmar_sesion_conteo(
    'e5000001-0000-4000-8000-000000000001',
    'e5400001-0000-4000-8000-000000000006',
    'd5-loc-conf-conf'
  );
  if v_res is distinct from jsonb_build_object(
    'estado_sesion', 'confirmada',
    'ajustados', 0,
    'sin_diferencia', 1,
    'conflictos', '[]'::jsonb
  ) then
    raise exception 'D5 loc-conf: resultado inesperado %', v_res;
  end if;
end;
$$;

reset role;
update public.ubicaciones
   set activa = false
 where empresa_id = 'e5000001-0000-4000-8000-000000000001'
   and id = 'e5100001-0000-4000-8000-000000000002';

do $$
begin
  if not exists (
    select 1 from public.ubicaciones
    where empresa_id = 'e5000001-0000-4000-8000-000000000001'
      and id = 'e5100001-0000-4000-8000-000000000002'
      and activa = false
  ) then
    raise exception 'Ubicación: no se permitió desactivar con sesión confirmada';
  end if;
end;
$$;

rollback;
