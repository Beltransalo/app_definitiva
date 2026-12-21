# Transferencia como cabecera atómica con líneas

Una transferencia puede incluir varios productos y varios lotes, y debe conservar el lote de cada unidad. Se decidió modelarla como una cabecera con una línea por producto-lote, de modo que la operación se aplique completa o no se aplique; la anulación revierte toda la transferencia o nada.

## Considered Options

- **Un movimiento suelto por producto**: simple, pero no hay forma de revertir el conjunto ni de mostrarlo como una sola operación.
- **Un movimiento con un payload opaco**: atómico, pero difícil de consultar y auditar.

## Consequences

- El historial muestra la transferencia como una operación con líneas.
- La anulación apunta a la cabecera y revierte todas sus líneas.
- El stock se mueve por lote, no por producto agregado.
