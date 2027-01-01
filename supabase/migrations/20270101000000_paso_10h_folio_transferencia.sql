-- Paso 10h: número correlativo de transferencias por empresa (TRF-0001).
-- La app solo lee movimientos.numero; lo asigna la base.

create table privado.folios_transferencia (
  empresa_id uuid primary key references public.empresas(id),
  ultimo integer not null check (ultimo > 0)
);
alter table privado.folios_transferencia enable row level security;
revoke all on table privado.folios_transferencia from public, anon, authenticated;

alter table public.movimientos add column numero integer;

-- Numerar las transferencias ya hechas (los movimientos son inmutables:
-- la protección se apaga solo para este relleno, dentro de la migración).
alter table public.movimientos disable trigger movimientos_proteger;
with ordenadas as (
  select id, row_number() over (partition by empresa_id order by fecha, id) as n
  from public.movimientos
  where tipo = 'transferencia'
)
update public.movimientos m
set numero = o.n
from ordenadas o
where m.id = o.id;
alter table public.movimientos enable trigger movimientos_proteger;

insert into privado.folios_transferencia (empresa_id, ultimo)
select empresa_id, max(numero)
from public.movimientos
where numero is not null
group by empresa_id;

create function privado.numerar_transferencia()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  new.numero := null;
  if new.tipo = 'transferencia' then
    insert into privado.folios_transferencia as f (empresa_id, ultimo)
    values (new.empresa_id, 1)
    on conflict (empresa_id) do update set ultimo = f.ultimo + 1
    returning f.ultimo into new.numero;
  end if;
  return new;
end;
$$;
revoke all on function privado.numerar_transferencia() from public, anon, authenticated;

create trigger movimientos_numerar
before insert on public.movimientos
for each row execute function privado.numerar_transferencia();

create unique index movimientos_empresa_numero_uk
  on public.movimientos (empresa_id, numero)
  where numero is not null;

alter table public.movimientos
  add constraint movimientos_numero_ck
  check ((tipo = 'transferencia') = (numero is not null));
