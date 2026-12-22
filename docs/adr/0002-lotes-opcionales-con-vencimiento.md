# Lotes opcionales con vencimiento

El documento original guardaba una sola fecha de vencimiento por producto, lo que no permite separar stock por fecha ni vender primero lo que vence antes. Se decidió que el producto tenga un control de vencimiento apagado por defecto; cuando está activo, el stock se guarda por lote (producto + ubicación + fecha + código de lote opcional), las entradas piden fecha y código opcional, las salidas manuales eligen el lote sugiriendo el que vence antes, los ajustes manuales piden lote si restan stock o fecha y código opcional si suman, las transferencias eligen los lotes sugiriendo el que vence antes y respetando las reglas de vencidos, las anulaciones conservan el lote, el conteo es por lote y lo vencido no se vende: sale por "Vencido" o "Devolución a proveedor" y solo se transfiere con "Devolución a almacén" y aviso. El costo sigue siendo por producto, no por lote, y no hay alertas en esta etapa. El administrador o el almacenero pueden activar el control; apagarlo es solo del administrador y consolida los lotes con el motivo de sistema "Consolidación de vencimiento".

## Considered Options

- **Lote identificado solo por fecha**: más simple, pero no distingue dos partidas con la misma fecha.
- **Lotes obligatorios**: modelo uniforme, pero castiga a los negocios que no manejan vencimiento.

## Consequences

- El stock deja de ser un número por producto y ubicación: es la suma de sus lotes.
- Activar el control en un producto con stock existente exige repartir ese stock en fechas mediante ajustes con motivo de sistema "Asignación de vencimiento"; puede hacerlo el administrador o el almacenero.
- Apagar el control es solo del administrador; consolida los lotes en un stock sin fecha mediante un ajuste con motivo de sistema "Consolidación de vencimiento" y un aviso, conserva el historial anterior y no se permite mientras haya lotes vencidos con stock.
- Las salidas manuales, los ajustes manuales y las transferencias eligen lote sugiriendo el que vence antes, respetando las reglas de vencidos.
- Stock bajo y ganancia esperada excluyen lo vencido; total invertido lo incluye hasta que se retire.
- La columna "próximo vencimiento" muestra la fecha vigente más próxima y, si además hay vencidos, también el aviso "Vencido".
