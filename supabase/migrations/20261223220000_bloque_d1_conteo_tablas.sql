begin;

-- ============================================================
-- Bloque D1: conteo físico: sesiones, líneas e idempotencia.
-- Solo estructura. RPC, ajuste de stock y guardas llegan después.
-- ============================================================

-- ============================================================
-- Sesiones de conteo
-- ============================================================
create table public.sesiones_conteo (
  id uuid primary key,
  empresa_id uuid not null references public.empresas (id),
  ubicacion_id uuid not null,
  estado text not null default 'abierta',
  creado_por uuid not null references public.usuarios (id),
  creado_en timestamptz not null default now(),
  confirmada_por uuid references public.usuarios (id),
  confirmada_en timestamptz,
  cancelada_por uuid references public.usuarios (id),
  cancelada_en timestamptz,
  constraint sesiones_conteo_estado_ck check (
    estado in ('abierta', 'confirmada', 'cancelada')
  ),
  constraint sesiones_conteo_auditoria_ck check (
    (
      estado = 'abierta'
      and confirmada_por is null
      and confirmada_en is null
      and cancelada_por is null
      and cancelada_en is null
    )
    or (
      estado = 'confirmada'
      and confirmada_por is not null
      and confirmada_en is not null
      and cancelada_por is null
      and cancelada_en is null
    )
    or (
      estado = 'cancelada'
      and cancelada_por is not null
      and cancelada_en is not null
      and confirmada_por is null
      and confirmada_en is null
    )
  ),
  constraint sesiones_conteo_empresa_id_uk unique (empresa_id, id),
  constraint sesiones_conteo_ubicacion_fk foreign key (empresa_id, ubicacion_id)
    references public.ubicaciones (empresa_id, id)
);

create unique index sesiones_conteo_abierta_uidx
  on public.sesiones_conteo (empresa_id, ubicacion_id)
  where estado = 'abierta';

create index sesiones_conteo_empresa_ubicacion_idx
  on public.sesiones_conteo (empresa_id, ubicacion_id);

create index sesiones_conteo_creado_por_idx
  on public.sesiones_conteo (creado_por);

create index sesiones_conteo_confirmada_por_idx
  on public.sesiones_conteo (confirmada_por);

create index sesiones_conteo_cancelada_por_idx
  on public.sesiones_conteo (cancelada_por);

-- ============================================================
-- Líneas de conteo
-- ============================================================
create table public.conteo_lineas (
  id uuid primary key,
  empresa_id uuid not null,
  sesion_id uuid not null,
  producto_id uuid not null,
  fecha_vencimiento date,
  codigo_lote text,
  controla_vencimiento boolean not null,
  version_control_vencimiento integer not null,
  stock_momento integer not null,
  cantidad_contada integer not null,
  estado text not null default 'pendiente',
  movimiento_id uuid,
  contado_por uuid not null references public.usuarios (id),
  contado_en timestamptz not null default now(),
  actualizado_en timestamptz not null default now(),
  constraint conteo_lineas_estado_ck check (
    estado in ('pendiente', 'confirmada', 'conflicto')
  ),
  constraint conteo_lineas_lote_ck check (
    (
      controla_vencimiento
      and fecha_vencimiento is not null
      and codigo_lote is not null
      and codigo_lote = btrim(codigo_lote)
      and char_length(codigo_lote) <= 80
    )
    or (
      not controla_vencimiento
      and fecha_vencimiento is null
      and codigo_lote is null
    )
  ),
  constraint conteo_lineas_version_ck check (
    version_control_vencimiento >= 0
  ),
  constraint conteo_lineas_stock_ck check (stock_momento >= 0),
  constraint conteo_lineas_cantidad_ck check (cantidad_contada >= 0),
  constraint conteo_lineas_movimiento_ck check (
    movimiento_id is null or estado = 'confirmada'
  ),
  constraint conteo_lineas_lote_uk unique nulls not distinct (
    empresa_id, sesion_id, producto_id, fecha_vencimiento, codigo_lote
  ),
  constraint conteo_lineas_sesion_fk foreign key (empresa_id, sesion_id)
    references public.sesiones_conteo (empresa_id, id),
  constraint conteo_lineas_producto_fk foreign key (empresa_id, producto_id)
    references public.productos (empresa_id, id),
  constraint conteo_lineas_movimiento_fk foreign key (empresa_id, movimiento_id)
    references public.movimientos (empresa_id, id)
);

create index conteo_lineas_producto_idx
  on public.conteo_lineas (empresa_id, producto_id);

create index conteo_lineas_movimiento_idx
  on public.conteo_lineas (empresa_id, movimiento_id);

create index conteo_lineas_contado_por_idx
  on public.conteo_lineas (contado_por);

-- ============================================================
-- Idempotencia de operaciones de conteo (privada)
-- ============================================================
create table privado.conteo_operaciones_idempotencia (
  empresa_id uuid not null references public.empresas (id),
  clave_idempotencia text not null,
  hash_payload text not null,
  sesion_id uuid not null,
  resultado jsonb not null default '{}'::jsonb,
  creado_en timestamptz not null default now(),
  constraint conteo_operaciones_idempotencia_pk
    primary key (empresa_id, clave_idempotencia),
  constraint conteo_operaciones_idempotencia_clave_ck check (
    char_length(btrim(clave_idempotencia)) between 1 and 120
  ),
  constraint conteo_operaciones_idempotencia_sesion_fk
    foreign key (empresa_id, sesion_id)
    references public.sesiones_conteo (empresa_id, id)
);

create index conteo_operaciones_idempotencia_sesion_idx
  on privado.conteo_operaciones_idempotencia (empresa_id, sesion_id);

-- ============================================================
-- Triggers de protección e invariantes
-- ============================================================
create function privado.proteger_conteo_sin_borrado()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  raise exception using
    errcode = '23514',
    message = 'Los registros de conteo no se eliminan ni se truncan';
end;
$$;

create function privado.proteger_idempotencia_conteo()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  raise exception using
    errcode = '23514',
    message = 'El registro de idempotencia de conteo es de solo agregar';
end;
$$;

create function privado.validar_sesion_conteo()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    if new.estado <> 'abierta' then
      raise exception using
        errcode = '23514',
        message = 'Una sesión de conteo nace abierta';
    end if;
    return new;
  end if;

  if old.estado <> 'abierta' then
    raise exception using
      errcode = '23514',
      message = 'Una sesión de conteo cerrada no se modifica';
  end if;

  if new.id is distinct from old.id
     or new.empresa_id is distinct from old.empresa_id
     or new.ubicacion_id is distinct from old.ubicacion_id
     or new.creado_por is distinct from old.creado_por
     or new.creado_en is distinct from old.creado_en then
    raise exception using
      errcode = '23514',
      message = 'Los datos base de la sesión de conteo son inmutables';
  end if;

  if new.estado = 'confirmada' then
    if not exists (
      select 1
      from public.conteo_lineas l
      where l.empresa_id = new.empresa_id
        and l.sesion_id = new.id
    ) then
      raise exception using
        errcode = '23514',
        message = 'La sesión de conteo requiere al menos una línea para confirmarse';
    end if;

    if exists (
      select 1
      from public.conteo_lineas l
      where l.empresa_id = new.empresa_id
        and l.sesion_id = new.id
        and l.estado in ('pendiente', 'conflicto')
    ) then
      raise exception using
        errcode = '23514',
        message = 'La sesión de conteo no puede confirmarse con líneas pendientes o en conflicto';
    end if;
  end if;

  return new;
end;
$$;

create function privado.validar_linea_conteo()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_estado text;
begin
  if tg_op = 'UPDATE' then
    if old.estado = 'confirmada' then
      raise exception using
        errcode = '23514',
        message = 'Una línea de conteo confirmada es inmutable';
    end if;

    if new.id is distinct from old.id
       or new.empresa_id is distinct from old.empresa_id
       or new.sesion_id is distinct from old.sesion_id
       or new.producto_id is distinct from old.producto_id
       or new.fecha_vencimiento is distinct from old.fecha_vencimiento
       or new.codigo_lote is distinct from old.codigo_lote then
      raise exception using
        errcode = '23514',
        message = 'Los datos base de la línea de conteo son inmutables';
    end if;
  end if;

  select s.estado
    into v_estado
  from public.sesiones_conteo s
  where s.empresa_id = new.empresa_id
    and s.id = new.sesion_id;

  if not found then
    return new;
  end if;

  if v_estado <> 'abierta' then
    raise exception using
      errcode = '23514',
      message = 'La sesión de conteo no está abierta';
  end if;

  return new;
end;
$$;

create trigger sesiones_conteo_sin_borrado
before delete on public.sesiones_conteo
for each row execute function privado.proteger_conteo_sin_borrado();

create trigger sesiones_conteo_sin_truncate
before truncate on public.sesiones_conteo
for each statement execute function privado.proteger_conteo_sin_borrado();

create trigger conteo_lineas_sin_borrado
before delete on public.conteo_lineas
for each row execute function privado.proteger_conteo_sin_borrado();

create trigger conteo_lineas_sin_truncate
before truncate on public.conteo_lineas
for each statement execute function privado.proteger_conteo_sin_borrado();

create trigger conteo_operaciones_idempotencia_proteger
before update or delete on privado.conteo_operaciones_idempotencia
for each row execute function privado.proteger_idempotencia_conteo();

create trigger conteo_operaciones_idempotencia_sin_truncate
before truncate on privado.conteo_operaciones_idempotencia
for each statement execute function privado.proteger_idempotencia_conteo();

create trigger sesiones_conteo_validar
before insert or update on public.sesiones_conteo
for each row execute function privado.validar_sesion_conteo();

create trigger conteo_lineas_validar
before insert or update on public.conteo_lineas
for each row execute function privado.validar_linea_conteo();

-- ============================================================
-- Privilegios, RLS y políticas (solo lectura autorizada)
-- ============================================================
revoke all on function privado.proteger_conteo_sin_borrado()
  from public, anon, authenticated;
revoke all on function privado.proteger_idempotencia_conteo()
  from public, anon, authenticated;
revoke all on function privado.validar_sesion_conteo()
  from public, anon, authenticated;
revoke all on function privado.validar_linea_conteo()
  from public, anon, authenticated;

revoke all on table
  public.sesiones_conteo,
  public.conteo_lineas,
  privado.conteo_operaciones_idempotencia
  from public, anon, authenticated;

grant select on table
  public.sesiones_conteo,
  public.conteo_lineas
  to authenticated;

alter table public.sesiones_conteo enable row level security;
alter table public.conteo_lineas enable row level security;
alter table privado.conteo_operaciones_idempotencia enable row level security;

create policy sesiones_conteo_select
on public.sesiones_conteo
for select
to authenticated
using (
  (select privado.es_administrador(empresa_id))
  or (select privado.mi_rol(empresa_id)) = 'almacenero'
);

create policy conteo_lineas_select
on public.conteo_lineas
for select
to authenticated
using (
  (select privado.es_administrador(empresa_id))
  or (select privado.mi_rol(empresa_id)) = 'almacenero'
);

commit;
