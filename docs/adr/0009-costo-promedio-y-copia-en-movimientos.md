# Costo promedio ponderado en compras y copia protegida en movimientos

El costo actual del **producto** se mantiene en una tabla separada y protegida por RLS (`public.producto_costos`), y cada **movimiento** copia el costo vigente al momento de registrarse en una estructura separada (`public.movimiento_costos`) legible únicamente con el permiso **Ver costos**. La edición manual directa del costo sigue siendo exclusiva del administrador, pero las entradas por compra con precio de compra mayor que 0 actualizan el costo vigente del producto mediante promedio ponderado (reemplazando en el ADR 0003 la regla de que solo el administrador puede modificarlo).

## Reglas acordadas para la actualización de costo (C2)

- **Costo inicial o cero**: si el producto tiene costo 0 o no tiene fila en `public.producto_costos`, la compra calcula el costo solo con las líneas con precio de la operación, sin incluir el stock previo ni las líneas sin precio. Si el costo vigente es mayor que 0, las líneas sin precio entran a ese costo y el promedio incluye el stock total de la empresa en todas las ubicaciones y lotes (también los vencidos) antes de la entrada.
- **Precio de compra opcional en centavos**: es un entero mayor que 0 y hasta 2147483647; si llega vacío, la compra no modifica el costo vigente. Se puede enviar por producto (objeto JSON `producto_id` → precio) o por línea (`precio_compra_centavos`), no ambos para el mismo producto, y solo en el motivo base Compra. Cada línea con precio guarda su precio pagado en `public.movimiento_precios_compra`, protegida e inmutable, legible solo con **Ver costos**.
- **Múltiples líneas del mismo producto en una operación**: se calcula un solo promedio ponderado por producto y operación, redondeado half-up al centavo. Toda compra con precio registra su cambio de costo en el historial interno aunque el promedio no cambie el valor, y cuenta como cambio posterior.
- **Anulación de compras**: al anular una compra con precio se retrocede al último cambio activo anterior (`compra` o edición manual) o a 0 si no hay. Los cambios ya anulados y los registros de anulación no cuentan como cambio posterior; las ediciones manuales sí cuentan. Si hay un cambio posterior activo, el costo se mantiene y se genera un aviso `anulacion_sin_retroceso` con el costo sugerido que se habría restaurado. En todos los casos la anulación copia el costo resultante en `public.movimiento_costos` y registra el cambio en el historial interno.
- **Avisos de costo**: una compra que cambia el costo genera un aviso `compra` con costo anterior y nuevo; una anulación sin retroceso genera un aviso `anulacion_sin_retroceso` con el costo mantenido y el sugerido. Solo el administrador puede leerlos y marcarlos como revisados mediante `public.marcar_aviso_costo_revisado`, registrando quién y cuándo; no se borran ni se editan sus datos.

## Separación entre C1 y C2

- **Bloque C1**: crea `public.movimiento_costos` para guardar el costo vigente desde el inicio en todo movimiento y mantiene la firma de `public.registrar_entrada` con `p_precio_compra_centavos`, pero rechaza cualquier precio de compra hasta C2.
- **Bloque C2**: implementa el cálculo de promedio ponderado, el retroceso al anular compras, los precios pagados por línea y los avisos de costo revisables sin cambiar las firmas de las RPC de C1. Su migración está preparada sin aplicar en desarrollo.

## Considered Options

- **Mantener edición manual exclusiva del administrador**: obliga a editar el costo aparte después de cada compra y genera olvidos o desincronizaciones.
- **Costo por lote**: aumenta la complejidad operativa del punto de venta cuando el negocio trabaja con costo único por producto.

## Consequences

- Reemplaza en el ADR 0003 la exclusividad absoluta del administrador sobre cualquier cambio de costo: la edición manual sigue siendo solo del administrador, mientras las compras con precio de compra válido recalculan el costo y las anulaciones pueden retrocederlo o dejar un aviso revisable.
- La lectura del costo del producto, de `public.movimiento_costos` y de `public.movimiento_precios_compra` continúa restringida en la base mediante RLS al permiso **Ver costos**; los avisos de costo quedan restringidos al administrador.
