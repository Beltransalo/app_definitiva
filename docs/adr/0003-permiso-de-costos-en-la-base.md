# Permiso de costos aplicado en la base

El costo es información sensible y esconderlo solo en la interfaz deja la puerta abierta a consultas directas. Se decidió que el administrador siempre vea el costo, el almacenero solo si el administrador le activa el permiso (apagado al darlo de alta o al cambiar su rol a almacenero) y el vendedor nunca; ver no habilita editar y la edición manual directa del costo es exclusiva del administrador. La base de datos debe ocultarlo por usuario, incluido el costo copiado en cada movimiento, y las vistas, funciones y consultas relacionadas no pueden filtrarlo. El cumplimiento se verifica con pruebas por rol.

> **Nota (ADR 0009):** el [ADR 0009](0009-costo-promedio-y-copia-en-movimientos.md) reemplaza la restricción de que el costo solo cambie por edición del administrador: en C2 las entradas por compra con precio de compra válido actualizarán el costo vigente por promedio ponderado, manteniendo exclusiva del administrador la edición manual directa y sin cambiar las reglas de lectura por rol.

## Considered Options

- **Ocultarlo en la interfaz**: frágil; cualquier consulta directa lo expone.
- **Una sola tabla con permisos de columna**: Postgres no tiene RLS por columna y el costo quedaría en la fila del producto.

## Consequences

- El costo no puede vivir en la fila principal del producto: hace falta una tabla o vista separada.
- Cada movimiento necesita su copia de costo en una estructura protegida.
- Toda consulta que necesite costo pasa por esa estructura, no por la tabla de productos.
- Las pruebas de RLS cubren administrador, almacenero con y sin permiso, y vendedor.
- El alta de almacenero y el cambio de rol a almacenero dejan "Ver costos" apagado; el administrador puede activarlo después.
