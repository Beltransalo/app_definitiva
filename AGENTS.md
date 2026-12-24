# AGENTS.md
## Reglas de Supabase
- El MCP de Supabase se conecta SOLO al proyecto de DESARROLLO, que tiene únicamente datos de prueba. Nunca a producción. Si el project_ref no corresponde a desarrollo, detente y pregúntame.
- Nunca ejecutes INSERT, UPDATE ni DELETE sobre datos, ni TRUNCATE, ni DROP sin mi confirmación explícita. Solo estructura (tablas, columnas, índices, políticas, funciones).
- Primero diseña en modo Plan y espera mi aprobación. Solo después aplica.
- Todo cambio de estructura se guarda como archivo en supabase/migrations/ y me lo muestras antes de aplicarlo.
- Nunca me pidas claves en el chat ni las escribas en archivos versionados.

## La app
SaaS multiempresa de punto de venta e inventario para negocios de cualquier tamaño, desde una tienda pequeña hasta una mediana empresa con varias sucursales y almacenes. Primero Bolivia, luego Sudamérica. Crece hacia ERP (compras, producción, envíos) y después CRM. Cada tarea lee solo el documento que necesita dentro de `docs/`.

## Stack
Flutter/Dart (web, Android, iOS) y Supabase (Postgres, Auth, RLS, Storage). Gestor de estado y navegación: Riverpod (estado) y go_router (navegación). Carpetas por función (auth, catálogo, inventario); de la skill de arquitectura se toman las capas, no ChangeNotifier, provider ni get_it.

## Reglas que no se rompen
- Multiempresa: toda tabla operativa lleva `empresa_id`. La seguridad real es RLS, no la interfaz.
- Dinero en enteros (centavos). Nunca decimales flotantes. Excepción: el precio unitario se guarda en micro-bolivianos (6 decimales) según docs/adr/0001-precio-unitario-sub-centavo.md; los totales se calculan y se guardan en centavos enteros.
- El stock solo cambia mediante movimientos registrados, con usuario, motivo y fecha. Nunca se edita la cantidad directamente.
- Nada se borra: el catálogo se desactiva y los movimientos se anulan con motivo, usuario y fecha.
- Los ids son UUID generados en el cliente, y las operaciones llevan clave de idempotencia para que reintentar no duplique. Excepción: pueden generarse en la base con `gen_random_uuid()` las filas que crea la propia base mediante triggers y funciones (por ejemplo, `public.historial_activacion`, los motivos sembrados automáticamente y las líneas generadas internamente al anular o consolidar vencimientos, y los movimientos y líneas de ajuste creados al confirmar un conteo).
- Textos de la interfaz en español e inglés mediante archivos de localización. Ningún texto fijo en el código.
- Colores, tipografía y estilo salen solo de `docs/diseno.md`. Si no existe o algo falta, no inventes: pregúntame.
- Nunca usar `service_role` en la app. Secretos en `.env` (no versionado), con `.env.example`.

## Cómo trabajar
- Una tarea por vez. Si es grande, propón partirla.
- `docs/futuro.md` no se lee salvo que yo lo pida.
- No cambies decisiones de los documentos. Si algo choca, pregúntame.
- Responde en español.

## Agent skills

### Issue tracker

Los issues viven como markdown local en `.scratch/<feature>/`. Ver `docs/agents/issue-tracker.md`.

### Domain docs

Layout single-context: `GLOSSARY.md` y `docs/adr/` en la raíz del repo. Ver `docs/agents/domain.md`.
