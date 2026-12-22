# Acceso del vendedor limitado a su ubicación

El vendedor no debe ver el historial de movimientos ni la pantalla Almacén: solo consulta productos, precios de venta y stock de su ubicación. Se decidió aplicar esta restricción también en la base de datos con RLS, además de ocultarla en la interfaz, para que una consulta directa no exponga movimientos ni stock de otras ubicaciones.

## Considered Options

- **Ocultarlo solo en la interfaz**: frágil; una consulta directa expone movimientos y stock ajeno.
- **Permitirle leer todo el catálogo y los movimientos**: le da acceso a información de otras ubicaciones sin necesidad.

## Consequences

- RLS impide que el vendedor lea el historial de movimientos y stock de ubicaciones distintas a la suya; la interfaz le oculta la pantalla Almacén.
- La ficha del producto se muestra sin historial de movimientos.
- El vendedor conserva acceso a productos, precios de venta y stock de su ubicación, y al permiso Vender.
- Las pruebas de RLS y de pantallas críticas cubren al vendedor.
