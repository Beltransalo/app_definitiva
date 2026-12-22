# Permiso de venta por usuario y empresa

El administrador y el vendedor pueden vender siempre; el almacenero solo si el administrador le activa el permiso, apagado por defecto al darlo de alta o al cambiar su rol a almacenero. El permiso es independiente de "ver costos", se valida en la base de datos y habilita vender desde la ubicación activa (tienda o almacén); el vendedor solo vende desde su ubicación. La pantalla de venta se construye en su etapa; por ahora solo se define el permiso.

## Considered Options

- **Atar la venta al rol**: más simple, pero impide que un almacén venda sin convertirlo en tienda.
- **Permitir vender a cualquiera que consulte**: sin control sobre quién registra salidas.

## Consequences

- Cada membresía de usuario en una empresa tiene dos permisos independientes: ver costos y vender.
- Las políticas de la base validan el permiso de venta, no solo la interfaz.
- Las pruebas de permisos cubren administrador, vendedor y almacenero con y sin el permiso.
- El alta de almacenero y el cambio de rol a almacenero dejan "Vender" apagado; el administrador puede activarlo después.
