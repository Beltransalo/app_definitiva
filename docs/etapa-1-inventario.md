# Etapa 1: Inventario y Almacén

> **Nota:** ante cualquier contradicción manda `spec.md` (`.scratch/etapa-1-inventario/spec.md`), y las "Preguntas abiertas" de este documento ya fueron resueltas.

## Objetivo
Controlar el stock de todos los productos del negocio, por ubicación, con historial completo. Es lo primero que se construye porque ya hay personas contando mercadería.

## Inventario: pantalla principal
- Resumen superior: cantidad de productos, productos con stock bajo (al tocarlo filtra la lista), total invertido y ganancia esperada. Invertido y ganancia solo los ve el administrador.
- Buscador para encontrar cualquier producto rápido.
- La lista tiene dos vistas intercambiables: tarjetas, y tipo Excel (tabla), pensada para la computadora.
- Botón para agregar producto.
- Botón Almacén arriba a la derecha.

## Producto (crear y editar)
- Foto.
- Código de barras, que se puede generar.
- Cantidad disponible.
- Ubicación: texto libre dentro de cada almacén (por ejemplo, "estante A3").
- Categoría: se elige de un selector donde también se pueden agregar y eliminar categorías, y cada categoría admite subcategorías.
- Fecha de vencimiento (opcional).
- Costo.
- Precio de venta con varios niveles. Cada nivel dice "desde X unidades, el precio por unidad es Y", configurable por producto. Ejemplo: 100 stickers a 90 Bs equivale a 0,90 por unidad, así que 50 cuestan 45 y 25 cuestan 22,50. Desde 25 unidades se aplica el precio del nivel de 100. Los niveles típicos son unidad, cuarta docena, media docena, docena, 25, 50, 100 y caja (la caja puede tener unidades irregulares, por ejemplo 32).
- Botones de venta rápida, configurables por producto. Solo fijan la cantidad (por ejemplo, "docena" = 12).
- Proveedor: uno principal por producto. Se elige de una lista y se puede crear ahí mismo (nombre, celular, rubro y otros datos), con la misma lógica que las categorías.
- Los niveles de precio y botones rápidos solo se definen y guardan en esta etapa. Ventas los usará después.

## Ficha del producto
Muestra sus datos y un historial contextual: entradas, salidas, ajustes y transferencias. Cada movimiento tiene el botón "Anular movimiento", que pide confirmación con un diálogo y un motivo.

## Almacén
Se abre desde Inventario (botón arriba a la derecha).
- Mismo filtrado que Inventario: dos vistas (tarjetas y Excel), por categorías, con buscador.
- Selección múltiple: al mantener presionado un producto se selecciona, y se pueden seleccionar más. Sirve para transferir productos del almacén a la tienda.
- Arriba muestra cuántos productos hay e información general importante del almacén.
- Botón para agregar producto o inventariar.
- Aquí no se muestran precios.

## Modelo de stock
- Almacenes y tiendas (sucursales) son "ubicaciones de stock". El stock de un producto se guarda por ubicación.
- Todo cambio de stock es un movimiento. Tipos: entrada, salida, ajuste, transferencia y anulación. Cada movimiento guarda producto, ubicación, cantidad, usuario, motivo y fecha.
- Una transferencia es un solo movimiento que resta de una ubicación y suma en otra, de forma atómica.

## Roles de esta etapa
- Administrador: todo, incluido costos, ganancias y usuarios.
- Vendedor: consultar productos y stock. No ve costos ni ajusta stock.
- Almacenero: inventariar, ajustar, transferir. No ve costos ni ganancias.
Todo ajuste de stock queda registrado con usuario y motivo.

## Preparado para offline
En esta etapa no se implementa el modo sin internet, pero la base de datos y los movimientos se diseñan para soportarlo: ids únicos generados en el dispositivo, claves de idempotencia, sincronización al reconectar y nunca sobrescribir datos en silencio.

## Preguntas abiertas (NO las resuelvas tú; las responderé yo)
- Qué significa exactamente "ganancia esperada".
- Cómo se define el stock bajo.
- Qué otros datos necesita un producto además de los listados.
- Cómo será el conteo físico del inventario.
- Quién puede anular movimientos.
- Qué stock puede ver el vendedor.
- Gestor de estado y navegación de Flutter.
- Si el equipo cuenta el inventario con o sin internet.
