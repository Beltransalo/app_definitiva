# Costo promedio ponderado en compras y copia protegida en movimientos

El costo actual del **producto** se mantiene en una tabla separada y protegida por RLS (`public.producto_costos`), y cada **movimiento** copia el costo vigente al momento de registrarse en una estructura separada (`public.movimiento_costos`) legible únicamente con el permiso **Ver costos**. La edición manual directa del costo sigue siendo exclusiva del administrador, pero en el bloque C2 las entradas por compra con precio de compra mayor que 0 actualizarán el costo vigente del producto mediante promedio ponderado (reemplazando la regla del ADR 0003 de que solo el administrador puede modificarlo).

## Reglas acordadas para la actualización de costo (C2)

- **Costo inicial o cero**: si el producto tiene costo 0 o no tiene fila en `public.producto_costos`, la compra fija el precio nuevo directamente sin promediar, sin depender del historial.
- **Precio de compra opcional en centavos**: es un entero mayor que 0; si llega vacío, la compra no modifica el costo vigente.
- **Múltiples líneas del mismo producto en una operación**: si un mismo producto aparece en varias líneas con precios distintos dentro de la misma entrada, se calcula un solo promedio ponderado por operación.
- **Anulación de compras**: al anular una compra, los cambios de costo que ya fueron anulados no cuentan como cambio posterior, por lo que anular de la última compra hacia la primera retrocede el costo en cada una.
- **Avisos de costo**: el administrador puede marcar los avisos de costo como revisados, registrando quién y cuándo.

## Separación entre C1 y C2

- **Bloque C1**: crea `public.movimiento_costos` para guardar el costo vigente desde el inicio en todo movimiento y mantiene la firma de `public.registrar_entrada` con `p_precio_compra_centavos`, pero rechaza cualquier precio de compra hasta C2.
- **Bloque C2 (pendiente)**: implementa el cálculo de promedio ponderado, el retroceso al anular compras y los avisos de costo revisables sin cambiar las firmas de las RPC de C1.

## Considered Options

- **Mantener edición manual exclusiva del administrador**: obliga a editar el costo aparte después de cada compra y genera olvidos o desincronizaciones.
- **Costo por lote**: aumenta la complejidad operativa del punto de venta cuando el negocio trabaja con costo único por producto.

## Consequences

- Reemplaza en el ADR 0003 la exclusividad absoluta del administrador sobre cualquier cambio de costo: la edición manual sigue siendo solo del administrador, mientras las compras con precio de compra válido recalculan el costo en C2.
- La lectura del costo del producto y de `public.movimiento_costos` continúa restringida en la base mediante RLS al permiso **Ver costos**.
