begin;
-- Datos inventados; todo se revierte con rollback al final.
insert into auth.users (id, email, email_confirmed_at, aud, role) values
  ('71111111-1111-4111-8111-111111111111', 'p7.pe@example.test', now(), 'authenticated', 'authenticated'),
  ('72222222-2222-4222-8222-222222222222', 'p7.bo@example.test', now(), 'authenticated', 'authenticated');

select set_config('request.jwt.claims', '{"sub":"71111111-1111-4111-8111-111111111111","role":"authenticated"}', true);
set local role authenticated;
do $$
begin
  begin
    perform public.crear_empresa('7a000000-0000-4000-8000-000000000009', 'Mala',
      '7a100000-0000-4000-8000-000000000091', '7a100000-0000-4000-8000-000000000092',
      '7c000000-0000-4000-8000-000000000009', 'Dueño', 'BR');
    raise exception 'FALLO P1: aceptó país no disponible';
  exception when check_violation then null;
  end;

  perform public.crear_empresa('7a000000-0000-4000-8000-000000000001', 'Perú SA',
    '7a100000-0000-4000-8000-000000000011', '7a100000-0000-4000-8000-000000000012',
    '7c000000-0000-4000-8000-000000000001', 'Pia', 'pe');
  if not exists (select 1 from public.empresas where pais = 'PE' and moneda = 'PEN' and zona_horaria = 'America/Lima') then
    raise exception 'FALLO P2: país, moneda o zona';
  end if;

  begin
    update public.empresas set pais = 'CL' where id = '7a000000-0000-4000-8000-000000000001';
    raise exception 'FALLO P3: el cliente cambió el país';
  exception when insufficient_privilege then null;
  end;

  begin
    perform public.crear_empresa('7a000000-0000-4000-8000-000000000002', 'Otra',
      '7a100000-0000-4000-8000-000000000021', '7a100000-0000-4000-8000-000000000022',
      '7c000000-0000-4000-8000-000000000002', 'Pia');
    raise exception 'FALLO P4: creó una segunda empresa';
  exception when unique_violation then null;
  end;
end $$;

reset role;
select set_config('request.jwt.claims', '{"sub":"72222222-2222-4222-8222-222222222222","role":"authenticated"}', true);
set local role authenticated;
do $$
begin
  perform public.crear_empresa('7a000000-0000-4000-8000-000000000003', 'Bolivia SRL',
    '7a100000-0000-4000-8000-000000000031', '7a100000-0000-4000-8000-000000000032',
    '7c000000-0000-4000-8000-000000000003', 'Beto');
  if not exists (select 1 from public.empresas where pais = 'BO' and moneda = 'BOB') then
    raise exception 'FALLO P5: valor por defecto';
  end if;

  begin
    insert into public.miembros_empresa (id, empresa_id, correo, nombre, rol, ubicacion_principal_id)
    values ('7c000000-0000-4000-8000-000000000004', '7a000000-0000-4000-8000-000000000003',
      'p7.pe@example.test', 'Pia', 'vendedor', '7a100000-0000-4000-8000-000000000032');
    raise exception 'FALLO P6: agregó un correo de otra empresa';
  exception when unique_violation then null;
  end;

  insert into public.miembros_empresa (id, empresa_id, correo, nombre, rol, ubicacion_principal_id)
  values ('7c000000-0000-4000-8000-000000000005', '7a000000-0000-4000-8000-000000000003',
    'p7.pendiente@example.test', 'Pendiente', 'vendedor', '7a100000-0000-4000-8000-000000000032');
end $$;

reset role;
do $$
begin
  -- Cambiar a un correo que otra empresa tiene activo no debe romper Auth
  update auth.users set email = 'p7.pendiente@example.test'
  where id = '71111111-1111-4111-8111-111111111111';
  if not exists (
    select 1 from public.miembros_empresa
    where id = '7c000000-0000-4000-8000-000000000001' and correo = 'p7.pe@example.test'
  ) or not exists (
    select 1 from public.miembros_empresa
    where id = '7c000000-0000-4000-8000-000000000005' and usuario_id is null
  ) then
    raise exception 'FALLO P7: cambio de correo';
  end if;

  if (select data_type from information_schema.columns
      where table_schema = 'public' and table_name = 'producto_costos'
        and column_name = 'costo_centavos') <> 'bigint' then
    raise exception 'FALLO P8: costo no es bigint';
  end if;
end $$;
rollback;
