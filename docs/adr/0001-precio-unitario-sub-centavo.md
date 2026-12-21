# Precio unitario con precisión sub-centavo

Los niveles de precio se definen por unidad, pero el negocio razona con totales de paquete (por ejemplo, 100 stickers por 89,99 Bs). Para no usar flotantes y no perder precisión al multiplicar por cantidades grandes, el precio unitario se guarda como entero en micro-bolivianos (1 Bs = 1.000.000, seis decimales) y todos los totales —línea, movimientos, invertido y ganancia— se calculan en centavos enteros con redondeo half-up. Es una excepción deliberada y limitada a la regla "dinero en centavos"; el resto del dinero sigue en centavos.

## Considered Options

- **Precio unitario en centavos**: simple, pero 89,99 Bs por 100 unidades se guardaría como 0,90 Bs/u y 50 unidades costarían 45,00 Bs en vez de 44,995.
- **`numeric` de Postgres**: exacto, pero rompe la regla de enteros y abre la puerta a decimales en todo el modelo.

## Consequences

- El total de una línea puede diferir en un centavo del total de paquete ingresado; es aceptable.
- La interfaz debe poder mostrar el precio unitario con hasta seis decimales o el total de paquete del que se deriva.
