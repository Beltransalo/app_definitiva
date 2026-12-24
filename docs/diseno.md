# Diseño UI/UX

Estado: provisional, para pruebas. Los valores de color se pueden cambiar más adelante, pero todos viven en un solo archivo de tema.

## Color
Todos los colores viven en un solo archivo de tema.

| Uso | Claro | Oscuro |
|---|---|---|
| Fondo | #F4F6F9 | #0B1120 |
| Tarjetas (surface) | #FFFFFF | #162032 |
| Borde de tarjetas (decorativo) | #CBD5E1 | #334155 |
| Borde de campos y controles | #64748B | #64748B |
| Texto principal | #0F172A | #F8FAFC |
| Texto secundario | #475569 | #CBD5E1 |
| Botón primario (texto #FFFFFF) | #0F4C81 | #2563EB |
| Enlaces, texto de acento y foco | #0F4C81 | #60A5FA |

- primaryDark: #0A355C (variante oscura del primario en modo claro).
- Semánticos, solo para estados. Etiquetas, en ambos modos: éxito #15803D sobre #DCFCE7, alerta #B45309 sobre #FEF3C7, error #B91C1C sobre #FEE2E2.
- Texto e iconos de estado sobre fondo o tarjeta: en claro #15803D, #B45309, #B91C1C; en oscuro #4ADE80, #FBBF24, #F87171.
- Contraste mínimo: texto 4.5:1; bordes de controles, iconos y foco 3:1. Las tarjetas llevan borde visible, que es decorativo.
- Un solo botón relleno primario por pantalla.
- El tema sigue la configuración del sistema. El selector en Ajustes se hará después.
- Estética clásica, limpia y legible para personas mayores y jóvenes, sin aspecto de plantilla genérica.

## Tipografía
Inter, incluida en la app (assets/fonts), pesos 400, 500, 600 y 700. No usar 300 (Light). Cifras tabulares (tabularFigures) en montos, cantidades, totales y SKU. Encabezados amplios y marcados, subtítulos con contraste controlado, lectura cómoda.

## Densidad y espaciado
Modo equilibrado (no compacto). Márgenes laterales 16 px. Padding de tarjetas 14 a 16 px. Esquinas de tarjetas 16 a 18 px. Áreas táctiles de 48 px o más.

## Iconos
Lineales minimalistas, estilo Lucide. Barra inferior:
- POS (venta): escáner de código de barras.
- Catálogo: cuadrícula.
- Inventario: estantería. Usa el icono de Lucide más parecido a una estantería y dime cuál elegiste; no inventes uno propio.
- Envíos: camión.
- Compras: representa proveedores (por ejemplo, apretón de manos o tienda); no un carrito. Provisional, el usuario puede cambiarlo.

## Navegación
- Barra inferior fija (no flotante), con indicador de píldora deslizante animada y etiquetas. Orden: POS, Catálogo, Inventario, Envíos, Compras.
- Menú lateral izquierdo estilo Reveal, con submenús tipo acordeón.
- Buscador superior que se expande desde la lupa, con el texto alineado al inicio.
- Por decidir: en computadora (pantalla ancha), si la barra inferior se mantiene o pasa a menú lateral.

## Patrones por pantalla
- POS: al abrir, la cámara de código de barras está encendida y ya se puede agregar al carrito. Hay buscador, productos fijados y botones rápidos de cantidad, bien separados entre sí.
- Catálogo: buscador arriba, todas las categorías, selección de varios productos a la vez. Icono de Pedidos arriba.
- Inventario: resumen arriba, buscador, doble vista (tarjetas y tipo Excel). Botón Almacén arriba a la derecha.
- Almacén: mismas dos vistas y filtros. Pulsar dos segundos un producto lo selecciona y permite seleccionar más.

## Interacción
- Diálogos para confirmaciones críticas (por ejemplo, anular movimientos).
- Bottom sheets para filtros y ajustes rápidos.
- Snackbars para avisos temporales.
- Estados minimalistas: cargando, vacío, error y deshabilitado.

## Pendiente
Nombre y logo. Diseño detallado de cada pantalla (tarjeta de producto, formularios). Animaciones de carga y cobro. Diseño de la tienda virtual (el usuario aportará datos y estilos).
