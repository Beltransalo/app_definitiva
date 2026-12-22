# Acceso del vendedor limitado a su ubicación

El vendedor no debe ver el historial de movimientos ni la pantalla Almacén: solo consulta productos activos, categorías, precios de venta y la posición de su ubicación. Tampoco ve proveedores, costos ni botones de venta rápida. Se decidió aplicar esta restricción también en la base de datos con RLS, además de ocultarla en la interfaz, para que una consulta directa no exponga movimientos, proveedores ni stock de otras ubicaciones.

## Considered Options

- **Ocultarlo solo en la interfaz**: frágil; una consulta directa expone movimientos y stock ajeno.
- **Permitirle leer todo el catálogo y los movimientos**: le da acceso a información de otras ubicaciones sin necesidad.

## Consequences

- RLS impide que el vendedor lea el historial de movimientos, los proveedores, los costos, los botones de venta rápida y stock de ubicaciones distintas a la suya; la interfaz le oculta la pantalla Almacén.
- La ficha del producto se muestra sin historial de movimientos.
- El vendedor conserva acceso a productos activos, categorías, precios de venta, la posición de su ubicación y stock de su ubicación, y al permiso Vender.
- Las pruebas de RLS y de pantallas críticas cubren al vendedor.
