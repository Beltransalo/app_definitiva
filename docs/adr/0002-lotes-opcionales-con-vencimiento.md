# Lotes opcionales con vencimiento

El documento original guardaba una sola fecha de vencimiento por producto, lo que no permite separar stock por fecha ni vender primero lo que vence antes. Se decidió que el producto tenga un control de vencimiento apagado por defecto; cuando está activo, el stock se guarda por lote (producto + ubicación + fecha + código de lote opcional), las entradas piden fecha, las transferencias y anulaciones conservan el lote, el conteo es por lote y lo vencido no se vende: sale por "Vencido" o "Devolución a proveedor" y solo se transfiere con "Devolución a almacén" y aviso. El costo sigue siendo por producto, no por lote, y no hay alertas en esta etapa.

## Considered Options

- **Lote identificado solo por fecha**: más simple, pero no distingue dos partidas con la misma fecha.
- **Lotes obligatorios**: modelo uniforme, pero castiga a los negocios que no manejan vencimiento.

## Consequences

- El stock deja de ser un número por producto y ubicación: es la suma de sus lotes.
- Activar el control en un producto con stock existente exige repartir ese stock en fechas mediante ajustes con motivo de sistema.
- Apagar el control consolida los lotes en un stock sin fecha mediante un ajuste y conserva el historial anterior; no se permite mientras haya lotes vencidos con stock.
- Stock bajo y ganancia esperada excluyen lo vencido; total invertido lo incluye hasta que se retire.
- La columna "próximo vencimiento" muestra la fecha vigente más próxima y, si además hay vencidos, también el aviso "Vencido".
