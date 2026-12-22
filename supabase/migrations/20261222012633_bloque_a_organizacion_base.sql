begin;

create schema privado;
revoke all on schema privado from public, anon, authenticated;
grant usage on schema privado to authenticated;

-- Tablas base del bloque A
create table public.empresas (
  id uuid primary key,
  nombre text not null,
  moneda text not null default 'BOB',
  stock_minimo_por_defecto integer not null default 0,
  idioma text not null default 'es',
  zona_horaria text not null default 'America/La_Paz',
  almacen_inicial_id uuid,
  tienda_inicial_id uuid,
  miembro_inicial_id uuid,
  creado_en timestamptz not null default now(),
  actualizado_en timestamptz not null default now(),
  constraint empresas_nombre_ck check (char_length(btrim(nombre)) between 1 and 120),
  constraint empresas_moneda_ck check (moneda = 'BOB'),
  constraint empresas_stock_minimo_ck check (stock_minimo_por_defecto >= 0),
  constraint empresas_idioma_ck check (idioma in ('es', 'en')),
  constraint empresas_zona_horaria_ck check (zona_horaria = 'America/La_Paz')
);

create table public.usuarios (
  id uuid primary key references auth.users(id),
  correo text,
  correo_verificado_en timestamptz,
  creado_en timestamptz not null default now(),
  actualizado_en timestamptz not null default now(),
  constraint usuarios_correo_normalizado_ck
    check (correo is null or correo = lower(btrim(correo)))
);

create table public.ubicaciones (
  id uuid primary key,
  empresa_id uuid not null references public.empresas(id),
  nombre text not null,
  tipo text not null,
  activa boolean not null default true,
  desactivado_en timestamptz,
  desactivado_por uuid references public.usuarios(id),
  reactivado_en timestamptz,
  reactivado_por uuid references public.usuarios(id),
  creado_en timestamptz not null default now(),
  actualizado_en timestamptz not null default now(),
  constraint ubicaciones_nombre_ck check (char_length(btrim(nombre)) between 1 and 80),
  constraint ubicaciones_tipo_ck check (tipo in ('almacen', 'tienda')),
  constraint ubicaciones_auditoria_pares_ck check (
    (desactivado_en is null) = (desactivado_por is null)
    and (reactivado_en is null) = (reactivado_por is null)
  ),
  constraint ubicaciones_estado_auditoria_ck check (
    (activa and desactivado_en is null and desactivado_por is null)
    or (not activa and desactivado_en is not null and desactivado_por is not null)
  ),
  constraint ubicaciones_empresa_id_uk unique (empresa_id, id)
);

create table public.miembros_empresa (
  id uuid primary key,
  empresa_id uuid not null references public.empresas(id),
  usuario_id uuid references public.usuarios(id),
  correo text not null,
  nombre text not null,
  rol text not null,
  ver_costos boolean not null default false,
  vender boolean not null default false,
  ubicacion_principal_id uuid not null,
  activo boolean not null default true,
  acceso_activado_en timestamptz,
  desactivado_en timestamptz,
  desactivado_por uuid references public.usuarios(id),
  reactivado_en timestamptz,
  reactivado_por uuid references public.usuarios(id),
  creado_en timestamptz not null default now(),
  actualizado_en timestamptz not null default now(),
  constraint miembros_empresa_correo_ck
    check (correo = lower(btrim(correo)) and char_length(correo) between 3 and 320),
  constraint miembros_empresa_nombre_ck
    check (char_length(btrim(nombre)) between 1 and 120),
  constraint miembros_empresa_rol_ck
    check (rol in ('administrador', 'vendedor', 'almacenero')),
  constraint miembros_empresa_rol_permisos_ck check (
    (rol = 'administrador' and ver_costos and vender)
    or (rol = 'vendedor' and not ver_costos and vender)
    or (rol = 'almacenero')
  ),
  constraint miembros_empresa_acceso_ck
    check (acceso_activado_en is null or usuario_id is not null),
  constraint miembros_empresa_auditoria_pares_ck check (
    (desactivado_en is null) = (desactivado_por is null)
    and (reactivado_en is null) = (reactivado_por is null)
  ),
  constraint miembros_empresa_estado_auditoria_ck check (
    (activo and desactivado_en is null and desactivado_por is null)
    or (not activo and desactivado_en is not null and desactivado_por is not null)
  ),
  constraint miembros_empresa_ubicacion_fk
    foreign key (empresa_id, ubicacion_principal_id)
    references public.ubicaciones (empresa_id, id),
  constraint miembros_empresa_empresa_usuario_uk unique (empresa_id, usuario_id),
  constraint miembros_empresa_empresa_correo_uk unique (empresa_id, correo)
);

create table public.historial_activacion (
  id uuid primary key default gen_random_uuid(),
  empresa_id uuid not null references public.empresas(id),
  tipo text not null,
  registro_id uuid not null,
  accion text not null,
  realizado_por uuid not null references public.usuarios(id),
  realizado_en timestamptz not null default now(),
  constraint historial_activacion_tipo_ck check (tipo in ('miembro', 'ubicacion')),
  constraint historial_activacion_accion_ck check (accion in ('desactivar', 'reactivar'))
);

-- Índices
create unique index ubicaciones_empresa_nombre_uidx
  on public.ubicaciones (empresa_id, lower(btrim(nombre)));

create unique index usuarios_correo_uidx
  on public.usuarios (lower(correo))
  where correo is not null;

create index miembros_empresa_usuario_idx
  on public.miembros_empresa (usuario_id)
  where usuario_id is not null;

create index miembros_empresa_ubicacion_idx
  on public.miembros_empresa (empresa_id, ubicacion_principal_id);

create index miembros_empresa_correo_pendiente_idx
  on public.miembros_empresa (correo)
  where usuario_id is null;

create index miembros_empresa_admins_idx
  on public.miembros_empresa (empresa_id)
  where rol = 'administrador' and activo and acceso_activado_en is not null;

create index historial_activacion_empresa_idx
  on public.historial_activacion (empresa_id, realizado_en desc);

create index historial_activacion_registro_idx
  on public.historial_activacion (tipo, registro_id, realizado_en desc);

-- Helpers de permisos (security definer, search_path vacío)
create function privado.mi_rol(p_empresa_id uuid)
returns text language sql stable security definer set search_path = ''
as $$
  select m.rol
  from public.miembros_empresa m
  where m.empresa_id = p_empresa_id
    and m.usuario_id = auth.uid()
    and m.activo
    and m.acceso_activado_en is not null
  limit 1;
$$;

create function privado.es_miembro_activo(p_empresa_id uuid)
returns boolean language sql stable security definer set search_path = ''
as $$
  select exists (
    select 1
    from public.miembros_empresa m
    where m.empresa_id = p_empresa_id
      and m.usuario_id = auth.uid()
      and m.activo
      and m.acceso_activado_en is not null
  );
$$;

create function privado.es_administrador(p_empresa_id uuid)
returns boolean language sql stable security definer set search_path = ''
as $$
  select exists (
    select 1
    from public.miembros_empresa m
    where m.empresa_id = p_empresa_id
      and m.usuario_id = auth.uid()
      and m.rol = 'administrador'
      and m.activo
      and m.acceso_activado_en is not null
  );
$$;

create function privado.mi_ubicacion_principal(p_empresa_id uuid)
returns uuid language sql stable security definer set search_path = ''
as $$
  select m.ubicacion_principal_id
  from public.miembros_empresa m
  where m.empresa_id = p_empresa_id
    and m.usuario_id = auth.uid()
    and m.activo
    and m.acceso_activado_en is not null
  limit 1;
$$;

create function privado.tiene_permiso_ver_costos(p_empresa_id uuid)
returns boolean language sql stable security definer set search_path = ''
as $$
  select exists (
    select 1
    from public.miembros_empresa m
    where m.empresa_id = p_empresa_id
      and m.usuario_id = auth.uid()
      and m.activo
      and m.acceso_activado_en is not null
      and (
        m.rol = 'administrador'
        or (m.rol = 'almacenero' and m.ver_costos)
      )
  );
$$;

create function privado.puede_vender(p_empresa_id uuid)
returns boolean language sql stable security definer set search_path = ''
as $$
  select exists (
    select 1
    from public.miembros_empresa m
    where m.empresa_id = p_empresa_id
      and m.usuario_id = auth.uid()
      and m.activo
      and m.acceso_activado_en is not null
      and (
        m.rol in ('administrador', 'vendedor')
        or (m.rol = 'almacenero' and m.vender)
      )
  );
$$;

-- Funciones de triggers
create function privado.actualizar_actualizado_en()
returns trigger language plpgsql set search_path = ''
as $$
begin
  new.actualizado_en := now();
  return new;
end;
$$;

create function privado.sincronizar_usuario_auth()
returns trigger language plpgsql security definer set search_path = ''
as $$
declare
  v_correo text;
begin
  v_correo := nullif(lower(btrim(new.email)), '');

  insert into public.usuarios (id, correo, correo_verificado_en)
  values (new.id, v_correo, new.email_confirmed_at)
  on conflict (id) do update
    set correo = excluded.correo,
        correo_verificado_en = excluded.correo_verificado_en,
        actualizado_en = now();

  return new;
end;
$$;

create function privado.activar_accesos_pendientes()
returns trigger language plpgsql security definer set search_path = ''
as $$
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
        where x.empresa_id = m.empresa_id
          and x.usuario_id = new.id
      );
  end if;

  return new;
end;
$$;

create function privado.actualizar_correo_membresias()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  if new.correo is not null and old.correo is distinct from new.correo then
    update public.miembros_empresa m
    set correo = new.correo
    where m.usuario_id = new.id
      and m.correo is distinct from new.correo
      and not exists (
        select 1
        from public.miembros_empresa x
        where x.empresa_id = m.empresa_id
          and x.id <> m.id
          and x.correo = new.correo
      );
  end if;

  return new;
end;
$$;

create function privado.preparar_membresia()
returns trigger language plpgsql security definer set search_path = ''
as $$
declare
  v_usuario_id uuid;
begin
  new.correo := lower(btrim(new.correo));
  new.nombre := btrim(new.nombre);

  select u.id
    into v_usuario_id
  from public.usuarios u
  where u.correo = new.correo
    and u.correo_verificado_en is not null
  limit 1;

  if v_usuario_id is not null then
    if exists (
      select 1
      from public.miembros_empresa x
      where x.empresa_id = new.empresa_id
        and x.usuario_id = v_usuario_id
    ) then
      raise exception using
        errcode = '23505',
        message = 'El usuario ya pertenece a esta empresa';
    end if;

    new.usuario_id := v_usuario_id;
    new.acceso_activado_en := now();
  else
    new.usuario_id := null;
    new.acceso_activado_en := null;
  end if;

  new.activo := true;
  new.desactivado_en := null;
  new.desactivado_por := null;
  new.reactivado_en := null;
  new.reactivado_por := null;

  return new;
end;
$$;

create function privado.normalizar_permisos_por_rol()
returns trigger language plpgsql set search_path = ''
as $$
begin
  if new.rol = 'administrador' then
    new.ver_costos := true;
    new.vender := true;
  elsif new.rol = 'vendedor' then
    new.ver_costos := false;
    new.vender := true;
  else
    if tg_op = 'INSERT' then
      new.ver_costos := false;
      new.vender := false;
    elsif old.rol is distinct from 'almacenero' then
      new.ver_costos := false;
      new.vender := false;
    end if;
  end if;

  return new;
end;
$$;

create function privado.normalizar_nombre_membresia()
returns trigger language plpgsql set search_path = ''
as $$
begin
  new.nombre := btrim(new.nombre);
  return new;
end;
$$;

create function privado.normalizar_nombre_ubicacion()
returns trigger language plpgsql set search_path = ''
as $$
begin
  new.nombre := btrim(new.nombre);
  return new;
end;
$$;

create function privado.validar_ubicacion_principal_membresia()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  if new.activo then
    perform 1
    from public.ubicaciones u
    where u.id = new.ubicacion_principal_id
      and u.empresa_id = new.empresa_id
    for update;

    if not exists (
      select 1
      from public.ubicaciones u
      where u.id = new.ubicacion_principal_id
        and u.empresa_id = new.empresa_id
        and u.activa
    ) then
      raise exception using
        errcode = '23514',
        message = 'La ubicación principal debe estar activa y pertenecer a la empresa';
    end if;
  end if;

  return new;
end;
$$;

create function privado.auditar_estado_membresia()
returns trigger language plpgsql security definer set search_path = ''
as $$
declare
  v_usuario_id uuid;
begin
  if new.activo is not distinct from old.activo then
    return new;
  end if;

  if not new.activo then
    new.desactivado_en := clock_timestamp();
    new.desactivado_por := auth.uid();
    new.reactivado_en := null;
    new.reactivado_por := null;
  else
    new.reactivado_en := clock_timestamp();
    new.reactivado_por := auth.uid();
    new.desactivado_en := null;
    new.desactivado_por := null;

    if new.acceso_activado_en is null then
      if new.usuario_id is null then
        select u.id
          into v_usuario_id
        from public.usuarios u
        where u.correo = new.correo
          and u.correo_verificado_en is not null
        limit 1;

        if v_usuario_id is not null and not exists (
          select 1
          from public.miembros_empresa x
          where x.empresa_id = new.empresa_id
            and x.usuario_id = v_usuario_id
        ) then
          new.usuario_id := v_usuario_id;
          new.acceso_activado_en := now();
        end if;
      else
        if exists (
          select 1
          from public.usuarios u
          where u.id = new.usuario_id
            and u.correo = new.correo
            and u.correo_verificado_en is not null
        ) then
          new.acceso_activado_en := now();
        end if;
      end if;
    end if;
  end if;

  return new;
end;
$$;

create function privado.proteger_ultimo_administrador()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  if old.rol = 'administrador'
     and old.activo
     and old.acceso_activado_en is not null
     and not (
       new.rol = 'administrador'
       and new.activo
       and new.acceso_activado_en is not null
     ) then
    perform 1
    from public.empresas e
    where e.id = old.empresa_id
    for update;

    if not exists (
      select 1
      from public.miembros_empresa m
      where m.empresa_id = old.empresa_id
        and m.id <> old.id
        and m.rol = 'administrador'
        and m.activo
        and m.acceso_activado_en is not null
    ) then
      raise exception using
        errcode = '23514',
        message = 'La empresa debe conservar al menos un administrador activo';
    end if;
  end if;

  return new;
end;
$$;

create function privado.impedir_borrado_miembro()
returns trigger language plpgsql set search_path = ''
as $$
begin
  raise exception using
    errcode = '23514',
    message = 'Los usuarios de la empresa no se eliminan; se desactivan';
end;
$$;

create function privado.impedir_borrado_ubicacion()
returns trigger language plpgsql set search_path = ''
as $$
begin
  raise exception using
    errcode = '23514',
    message = 'Las ubicaciones no se eliminan; se desactivan';
end;
$$;

create function privado.impedir_borrado_empresa()
returns trigger language plpgsql set search_path = ''
as $$
begin
  raise exception using
    errcode = '23514',
    message = 'Las empresas no se eliminan';
end;
$$;

create function privado.gestionar_estado_ubicacion()
returns trigger language plpgsql security definer set search_path = ''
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

create function privado.registrar_historial_miembro()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  if old.activo is distinct from new.activo then
    insert into public.historial_activacion
      (empresa_id, tipo, registro_id, accion, realizado_por, realizado_en)
    values (
      new.empresa_id,
      'miembro',
      new.id,
      case when new.activo then 'reactivar' else 'desactivar' end,
      case when new.activo then new.reactivado_por else new.desactivado_por end,
      case when new.activo then new.reactivado_en else new.desactivado_en end
    );
  end if;

  return null;
end;
$$;

create function privado.registrar_historial_ubicacion()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  if old.activa is distinct from new.activa then
    insert into public.historial_activacion
      (empresa_id, tipo, registro_id, accion, realizado_por, realizado_en)
    values (
      new.empresa_id,
      'ubicacion',
      new.id,
      case when new.activa then 'reactivar' else 'desactivar' end,
      case when new.activa then new.reactivado_por else new.desactivado_por end,
      case when new.activa then new.reactivado_en else new.desactivado_en end
    );
  end if;

  return null;
end;
$$;

create function privado.verificar_administradores_por_empresa()
returns trigger language plpgsql security definer set search_path = ''
as $$
declare
  v_empresa_id uuid;
begin
  for v_empresa_id in
    select distinct n.empresa_id from new_rows n
  loop
    if not exists (
      select 1
      from public.miembros_empresa m
      where m.empresa_id = v_empresa_id
        and m.rol = 'administrador'
        and m.activo
        and m.acceso_activado_en is not null
    ) then
      raise exception using
        errcode = '23514',
        message = 'La empresa debe conservar al menos un administrador activo';
    end if;
  end loop;

  return null;
end;
$$;

create function privado.impedir_modificacion_historial()
returns trigger language plpgsql set search_path = ''
as $$
begin
  raise exception using
    errcode = '23514',
    message = 'El historial de activaciones es de solo agregar';
end;
$$;

-- Triggers
create trigger sincronizar_usuario_auth
after insert or update of email, email_confirmed_at on auth.users
for each row execute function privado.sincronizar_usuario_auth();

create trigger usuarios_activar_pendientes
after insert or update of correo, correo_verificado_en on public.usuarios
for each row execute function privado.activar_accesos_pendientes();

create trigger usuarios_actualizar_correo
after update of correo on public.usuarios
for each row execute function privado.actualizar_correo_membresias();

create trigger empresas_actualizado_en
before update on public.empresas
for each row execute function privado.actualizar_actualizado_en();

create trigger empresas_impedir_borrado
before delete on public.empresas
for each row execute function privado.impedir_borrado_empresa();

create trigger ubicaciones_actualizado_en
before update on public.ubicaciones
for each row execute function privado.actualizar_actualizado_en();

create trigger ubicaciones_gestionar_estado
before update of activa on public.ubicaciones
for each row execute function privado.gestionar_estado_ubicacion();

create trigger ubicaciones_normalizar_nombre
before insert or update of nombre on public.ubicaciones
for each row execute function privado.normalizar_nombre_ubicacion();

create trigger ubicaciones_impedir_borrado
before delete on public.ubicaciones
for each row execute function privado.impedir_borrado_ubicacion();

create trigger ubicaciones_historial_activacion
after update of activa on public.ubicaciones
for each row execute function privado.registrar_historial_ubicacion();

create trigger miembros_empresa_actualizado_en
before update on public.miembros_empresa
for each row execute function privado.actualizar_actualizado_en();

create trigger miembros_empresa_auditar_estado
before update of activo on public.miembros_empresa
for each row execute function privado.auditar_estado_membresia();

create trigger miembros_empresa_normalizar_nombre
before insert or update of nombre on public.miembros_empresa
for each row execute function privado.normalizar_nombre_membresia();

create trigger miembros_empresa_normalizar_permisos
before insert or update of rol, ver_costos, vender on public.miembros_empresa
for each row execute function privado.normalizar_permisos_por_rol();

create trigger miembros_empresa_preparar
before insert on public.miembros_empresa
for each row execute function privado.preparar_membresia();

create trigger miembros_empresa_proteger_ultimo_admin
before update of rol, activo, acceso_activado_en on public.miembros_empresa
for each row execute function privado.proteger_ultimo_administrador();

create trigger miembros_empresa_validar_ubicacion
before insert or update of ubicacion_principal_id, activo on public.miembros_empresa
for each row execute function privado.validar_ubicacion_principal_membresia();

create trigger miembros_empresa_impedir_borrado
before delete on public.miembros_empresa
for each row execute function privado.impedir_borrado_miembro();

create trigger miembros_empresa_historial_activacion
after update of activo on public.miembros_empresa
for each row execute function privado.registrar_historial_miembro();

create trigger miembros_empresa_al_menos_un_admin
after update on public.miembros_empresa
referencing new table as new_rows
for each statement execute function privado.verificar_administradores_por_empresa();

create trigger historial_activacion_inmutable
before update or delete on public.historial_activacion
for each row execute function privado.impedir_modificacion_historial();

create trigger historial_activacion_inmutable_truncate
before truncate on public.historial_activacion
for each statement execute function privado.impedir_modificacion_historial();

-- RPC idempotente de creación de empresa
create function public.crear_empresa(
  p_empresa_id uuid,
  p_nombre text,
  p_almacen_id uuid,
  p_tienda_id uuid,
  p_miembro_id uuid,
  p_nombre_dueno text
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_correo text;
  v_verificado_en timestamptz;
  v_nombre text := btrim(coalesce(p_nombre, ''));
  v_nombre_dueno text := btrim(coalesce(p_nombre_dueno, ''));
  v_almacen_inicial uuid;
  v_tienda_inicial uuid;
  v_miembro_inicial uuid;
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

  insert into public.empresas
    (id, nombre, almacen_inicial_id, tienda_inicial_id, miembro_inicial_id)
  values
    (p_empresa_id, v_nombre, p_almacen_id, p_tienda_id, p_miembro_id);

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
$$;

-- Nombres de miembros para historial: solo usuario_id y nombre (incluye desactivados)
create function public.nombres_miembros(p_empresa_id uuid)
returns table (usuario_id uuid, nombre text)
language sql
stable
security definer
set search_path = ''
as $$
  select m.usuario_id, m.nombre
  from public.miembros_empresa m
  where m.empresa_id = p_empresa_id
    and m.usuario_id is not null
    and (
      privado.es_administrador(p_empresa_id)
      or privado.mi_rol(p_empresa_id) = 'almacenero'
    );
$$;

-- RLS
alter table public.empresas enable row level security;
alter table public.usuarios enable row level security;
alter table public.ubicaciones enable row level security;
alter table public.miembros_empresa enable row level security;
alter table public.historial_activacion enable row level security;

create policy empresas_select
on public.empresas for select to authenticated
using (privado.es_miembro_activo(id));

create policy empresas_update
on public.empresas for update to authenticated
using (privado.es_administrador(id))
with check (privado.es_administrador(id));

create policy usuarios_select_propio
on public.usuarios for select to authenticated
using (id = auth.uid());

create policy ubicaciones_select
on public.ubicaciones for select to authenticated
using (
  privado.es_administrador(empresa_id)
  or privado.mi_rol(empresa_id) = 'almacenero'
  or (
    activa
    and privado.mi_rol(empresa_id) = 'vendedor'
    and id = privado.mi_ubicacion_principal(empresa_id)
  )
);

create policy ubicaciones_insert
on public.ubicaciones for insert to authenticated
with check (privado.es_administrador(empresa_id));

create policy ubicaciones_update
on public.ubicaciones for update to authenticated
using (privado.es_administrador(empresa_id))
with check (privado.es_administrador(empresa_id));

create policy miembros_empresa_select
on public.miembros_empresa for select to authenticated
using (usuario_id = auth.uid() or privado.es_administrador(empresa_id));

create policy miembros_empresa_insert
on public.miembros_empresa for insert to authenticated
with check (privado.es_administrador(empresa_id));

create policy miembros_empresa_update
on public.miembros_empresa for update to authenticated
using (privado.es_administrador(empresa_id))
with check (privado.es_administrador(empresa_id));

create policy historial_activacion_select_admin
on public.historial_activacion for select to authenticated
using (privado.es_administrador(empresa_id));

-- Privilegios de tablas
revoke all on table public.empresas, public.usuarios, public.ubicaciones, public.miembros_empresa, public.historial_activacion
  from public, anon, authenticated;

grant select on public.empresas to authenticated;
grant update (nombre, stock_minimo_por_defecto, idioma) on public.empresas to authenticated;

grant select on public.usuarios to authenticated;

grant select on public.ubicaciones to authenticated;
grant insert (id, empresa_id, nombre, tipo) on public.ubicaciones to authenticated;
grant update (nombre, tipo, activa) on public.ubicaciones to authenticated;

grant select on public.miembros_empresa to authenticated;
grant insert (id, empresa_id, correo, nombre, rol, ver_costos, vender, ubicacion_principal_id)
  on public.miembros_empresa to authenticated;
grant update (nombre, rol, ver_costos, vender, ubicacion_principal_id, activo)
  on public.miembros_empresa to authenticated;

grant select on public.historial_activacion to authenticated;

-- Privilegios de funciones
revoke all on function privado.mi_rol(uuid) from public, anon, authenticated;
revoke all on function privado.es_miembro_activo(uuid) from public, anon, authenticated;
revoke all on function privado.es_administrador(uuid) from public, anon, authenticated;
revoke all on function privado.mi_ubicacion_principal(uuid) from public, anon, authenticated;
revoke all on function privado.tiene_permiso_ver_costos(uuid) from public, anon, authenticated;
revoke all on function privado.puede_vender(uuid) from public, anon, authenticated;
grant execute on function privado.mi_rol(uuid) to authenticated;
grant execute on function privado.es_miembro_activo(uuid) to authenticated;
grant execute on function privado.es_administrador(uuid) to authenticated;
grant execute on function privado.mi_ubicacion_principal(uuid) to authenticated;
grant execute on function privado.tiene_permiso_ver_costos(uuid) to authenticated;
grant execute on function privado.puede_vender(uuid) to authenticated;

revoke all on function privado.actualizar_actualizado_en() from public, anon, authenticated;
revoke all on function privado.sincronizar_usuario_auth() from public, anon, authenticated;
revoke all on function privado.activar_accesos_pendientes() from public, anon, authenticated;
revoke all on function privado.actualizar_correo_membresias() from public, anon, authenticated;
revoke all on function privado.preparar_membresia() from public, anon, authenticated;
revoke all on function privado.normalizar_permisos_por_rol() from public, anon, authenticated;
revoke all on function privado.normalizar_nombre_membresia() from public, anon, authenticated;
revoke all on function privado.normalizar_nombre_ubicacion() from public, anon, authenticated;
revoke all on function privado.validar_ubicacion_principal_membresia() from public, anon, authenticated;
revoke all on function privado.auditar_estado_membresia() from public, anon, authenticated;
revoke all on function privado.proteger_ultimo_administrador() from public, anon, authenticated;
revoke all on function privado.impedir_borrado_miembro() from public, anon, authenticated;
revoke all on function privado.impedir_borrado_ubicacion() from public, anon, authenticated;
revoke all on function privado.impedir_borrado_empresa() from public, anon, authenticated;
revoke all on function privado.gestionar_estado_ubicacion() from public, anon, authenticated;
revoke all on function privado.registrar_historial_miembro() from public, anon, authenticated;
revoke all on function privado.registrar_historial_ubicacion() from public, anon, authenticated;
revoke all on function privado.verificar_administradores_por_empresa() from public, anon, authenticated;
revoke all on function privado.impedir_modificacion_historial() from public, anon, authenticated;

revoke all on function public.crear_empresa(uuid, text, uuid, uuid, uuid, text) from public, anon, authenticated;
revoke all on function public.nombres_miembros(uuid) from public, anon, authenticated;
grant execute on function public.crear_empresa(uuid, text, uuid, uuid, uuid, text) to authenticated;
grant execute on function public.nombres_miembros(uuid) to authenticated;

commit;
