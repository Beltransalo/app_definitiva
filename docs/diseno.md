# Diseño UI/UX

Estado: provisional, para pruebas. Los valores de color se pueden cambiar más adelante, pero todos viven en un solo archivo de tema.

## Color
Paleta aprobada: Warm Ivory #EEE3CC, Piano Black #151515, Surf Turquoise #00C2B5.
- Modo claro: fondo #EEE3CC, tarjetas #FAF5EA, texto #151515, acento #00C2B5 con texto #151515 encima.
- Modo oscuro: fondo #151515, tarjetas #222222, texto #EEE3CC, acento #00C2B5 con texto #151515 encima.
- Estados en claro: error #B3261E, éxito #1E6B3A, aviso #8A5300.
- Estados en oscuro: error #FFB4AB, éxito #7FD99A, aviso #FFC56B.
- No usar el turquesa como color de texto sobre fondo claro.
- El tema sigue la configuración del sistema (claro u oscuro).
- Estética clásica, limpia y legible para personas mayores y jóvenes, sin aspecto de plantilla genérica.

## Tipografía
Poppins. Encabezados amplios y marcados, subtítulos con contraste controlado, lectura cómoda.

## Densidad y espaciado
Modo equilibrado (no compacto). Márgenes laterales 16 px. Padding de tarjetas 14 a 16 px. Esquinas de tarjetas 16 a 18 px. Áreas táctiles de 46 a 48 px o más.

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
