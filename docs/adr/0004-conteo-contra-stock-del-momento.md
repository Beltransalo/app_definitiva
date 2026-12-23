# El conteo físico se ajusta contra el stock del momento del conteo

Durante un conteo abierto pueden ocurrir ventas o transferencias. Comparar lo contado contra el stock actual al confirmar borraría esos movimientos, así que cada línea de conteo guarda el stock que había al momento de contar y el ajuste es "contado − ese stock", aplicado sobre el stock actual.

## Considered Options

- **Comparar contra el stock actual**: simple, pero un movimiento concurrente se pierde o se duplica en el ajuste.

## Consequences

- El ajuste puede no coincidir con "contado − stock actual"; es intencional.
- Si el ajuste dejaría stock negativo por movimientos posteriores, se bloquea solo ese producto, se muestra el conflicto y se permite recontarlo; el resto de la sesión se confirma. En conflicto el recuento solo reemplaza.
- Cancelar tras una confirmación parcial conserva los ajustes ya aplicados (el administrador puede anularlos).
