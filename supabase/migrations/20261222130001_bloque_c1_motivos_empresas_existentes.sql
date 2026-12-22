begin;

-- ============================================================
-- Bloque C1: siembra de motivos para empresas existentes.
-- Migración de datos separada de la migración de estructura.
-- Usa la misma función de siembra y solo inserta los motivos que
-- falten; no modifica ni elimina filas existentes.
-- No aplicar sin confirmación explícita.
-- ============================================================

select privado.sembrar_motivos_empresa(e.id)
from public.empresas e
order by e.id;

commit;
