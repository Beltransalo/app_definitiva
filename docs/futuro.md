# Futuro (no construir todavía)
- Barra inferior con cinco pestañas (POS de venta, Catálogo, Inventario, Envíos, Compras); al inicio solo Inventario tiene contenido y las otras cuatro muestran "próximamente".
- Importar productos desde Excel o CSV, con mapeo de columnas, vista previa y todo o nada. Exportar con Excel, CSV y Google Sheets (la hoja es solo un espejo, nunca edita la app).
- POS de venta: cámara con lector de código de barras, buscador, productos fijados configurables, un solo carrito con distintos canales (mostrador, envío, mayor-mayor, tienda virtual), precios editables solo con permiso y registro.
- Catálogo y tienda virtual propia de cada empresa, personalizable en colores, con pedidos por mayor y por menor. Los pedidos reservan stock con un adelanto y la reserva se libera si el adelanto no llega a tiempo.
- Envíos a todo el país y su lista de pedidos por alistar.
- Compras y proveedores: ventana de proveedores con pagos pendientes y fechas.
- Producción con materia prima (ejemplo: una imprenta que consume papel).
- Modo sin internet completo, con sincronización al reconectar.
- Impresora de tickets por Bluetooth (limitada en la versión web).
- Comprobantes por niveles: nota de venta o recibo sin validez fiscal primero; factura electrónica del SIN (SIAT, IVA 13 %) después.
- CRM y WhatsApp.
- Permisos finos por empleado y rol de producción.
- Onboarding corto al primer ingreso (nombre del negocio, tipo, moneda), con valores por defecto razonables.

## Detalles adicionales (pendientes de construir)
- POS: los botones rápidos de cantidad se configuran por producto. Cada producto tiene sus propios niveles de precio ("desde X unidades, el precio por unidad es Y"), definidos por el usuario; los números 12, 25, 100 y caja son solo ejemplos de la imprenta, no valores fijos del sistema. Hay productos que se venden por unidad, por docena (completa, media o cuarta), por 100 (o 50 o 25) y por caja con unidades irregulares.
- Catálogo: junto con la tienda virtual. Se pueden filtrar y seleccionar productos de golpe por categoría. El icono de Pedidos muestra los pedidos por alistar, con datos del cliente, dónde y cuándo entregar, y si es por mayor o por menor. Aquí llegan también los pedidos de la tienda virtual.
- Tienda virtual: personalizable por cada empresa (colores principales), sin aspecto de plantilla genérica. El cliente ve precios, elige productos por mayor o por menor y sus niveles de precio y cantidad. El usuario entregará datos y estilos más adelante.
- Compras: es la ventana de proveedores.Muestra la ficha completa de cada proveedor, con pagos pendientes y fechas límite.
