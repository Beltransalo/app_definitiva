# Diseño UI/UX

Todos los colores y la tipografía viven en un solo archivo de tema.

## Tema
- Modos claro y oscuro. Por defecto: claro. El oscuro se elige en Ajustes (se hará después).
- El color de marca se define en un solo lugar. Más adelante cada empresa podrá personalizarlo; el modo claro u oscuro lo elige cada usuario.
- Color de marca inicial: azul #2563EB.
- El texto sobre la marca (claro u oscuro) se decide por contraste; un color de empresa ilegible se ajusta.
- Éxito, alerta y error no se personalizan.

## Color
| Uso | Claro | Oscuro |
|---|---|---|
| Fondo (surface.base) | #F8FAFC | #0A0D12 |
| Tarjetas y paneles (surface.elevated) | #FFFFFF | #121821 |
| Modales, paneles laterales, filas activas (surface.overlay) | #FFFFFF | #192230 |
| Divisores (border.subtle) | #E2E8F0 | #243044 |
| Borde de campos y controles | #64748B | #64748B |
| Texto principal | #0F172A | #F1F5F9 |
| Texto secundario | #475569 | #94A3B8 |
| Botón principal (relleno, texto #FFFFFF) | #2563EB | #2563EB |
| Enlaces, texto de acento y foco | #2563EB | #60A5FA |
| Éxito: pagado, confirmado, en stock | #15803D | #10B981 |
| Alerta: pendiente, stock bajo, en tránsito | #B45309 | #F59E0B |
| Error: cancelado, agotado, vencido | #B91C1C | #F87171 |

- Texto sobre rellenos de éxito, alerta o error: #FFFFFF en claro, #0A0D12 en oscuro.
- En oscuro, relleno de error #EF4444; texto e iconos de error #F87171.
- No usar negro puro (#000000) en superficies largas.
- Contraste mínimo: texto 4.5:1; bordes de campos, iconos y foco 3:1. El botón relleno se identifica por su texto.
- Un solo botón relleno principal por pantalla.

## Tipografía
- Familia única: Montserrat, incluida en la app (assets/fonts). Archivos estáticos de github.com/JulietaUla/Montserrat, carpeta fonts/ttf.
- Pesos: 400, 500, 600 y 700 (700 solo en portadas y títulos de alto impacto). Sin 300 o menor, sin cursivas, sin mezclar fuentes del sistema.
- Cifras tabulares (FontFeature.tabularFigures) en precios, stock, SKU, descuentos, fechas y totales.
- Mínimo 12 px (solo metadatos o etiquetas cortas). Las medidas son píxeles lógicos de Flutter; el espaciado en em se multiplica por el tamaño de letra.

### Móvil
| Uso | Peso | Tamaño | Interlineado |
|---|---|---|---|
| Encabezado de pantalla (espaciado -0.02em) | 600 | 22-26 | 1.2 |
| Título de tarjeta o sección | 600 | 18 | 1.25 |
| Listas, cuerpo y formularios (campos: mínimo 16) | 400 | 15-16 | 1.45-1.5 |
| Etiquetas y SKU (mayúsculas: +0.04em) | 500 | 12-13 | |
| Precios, stock y cobro | 600 | 15-18; totales 22-24 | |
| Botón principal | 600 | 16 | |
| Etiquetas de estado | 600 | 12 | |

### Web (ERP y POS)
| Uso | Peso | Tamaño | Interlineado |
|---|---|---|---|
| Título de módulo (espaciado -0.02em) | 600 | 24-28 | 1.2 |
| Título de modal o panel | 600 | 18-20 | 1.25 |
| Navegación y formularios | 400 | 14-15 | 1.45 |
| Encabezados de tabla (mayúsculas: +0.04em) | 600 | 12-13 | |
| Celdas (montos y stock: 500-600) | 400 | 13-14 | |
| Atajos como F2 o Ctrl+K | 500 | 12 | |

- Tablas: texto a la izquierda, números a la derecha, estados centrados o a la izquierda.
- Párrafos de 60 a 75 caracteres (560 a 680 px).

### Tienda online
| Uso | Peso | Tamaño |
|---|---|---|
| Portada (interlineado 1.15) | 700 | 32-44 escritorio; 26-32 móvil |
| Secciones y categorías | 600 | 20-26 |
| Nombre de producto (máximo 2 líneas) | 500-600 | 16-18 |
| Precio (cifras tabulares) | 600 | 18-22 ficha; 16-18 tarjeta |
| Precio tachado (atenuado, menor que el vigente) | 400 | |
| Descripción | 400 | 15-16 |
| Botones de compra | 600 | 15-16 |
| Etiquetas | 600 | 12 |
| Envío y garantía | 400 | 13-14 |

### Combinaciones
- Portada y cuerpo: 700 + 400. Encabezados y operación: 600 + 400.
- Etiquetas y montos: 500 + 600. Atajos (500, 12 px) y montos: 500 + 600.
- Menos de 600 px de ancho usa la escala móvil; desde 600, la web.

## Densidad y espaciado
Modo equilibrado. Márgenes laterales 16 px. Padding de tarjetas 14 a 16 px. Esquinas de tarjetas 16 a 18 px. Áreas táctiles de 48 px o más.

## Iconos
Lineales minimalistas, estilo Lucide. Barra inferior:
- POS: escáner de código de barras.
- Catálogo: cuadrícula.
- Inventario: estantería. Usa el icono de Lucide más parecido y dime cuál elegiste; no inventes uno propio.
- Envíos: camión.
- Compras: proveedores (apretón de manos o tienda), no un carrito. Provisional.

## Navegación
- Barra inferior fija (no flotante), con indicador de píldora deslizante animada y etiquetas. Orden: POS, Catálogo, Inventario, Envíos, Compras.
- Menú lateral izquierdo estilo Reveal, con submenús tipo acordeón.
- Buscador superior que se expande desde la lupa, con el texto alineado al inicio.
- Por decidir: en computadora, si la barra inferior se mantiene o pasa a menú lateral.

## Patrones por pantalla
- POS: al abrir, la cámara de código de barras está encendida y ya se puede agregar al carrito. Hay buscador, productos fijados y botones rápidos de cantidad, bien separados.
- Catálogo: buscador arriba, todas las categorías, selección múltiple. Icono de Pedidos arriba.
- Inventario: resumen arriba, buscador, doble vista (tarjetas y tipo Excel). Botón Almacén arriba a la derecha.
- Almacén: mismas dos vistas y filtros. Pulsar dos segundos un producto lo selecciona y permite seleccionar más.

## Interacción
- Diálogos para confirmaciones críticas (por ejemplo, anular movimientos).
- Bottom sheets para filtros y ajustes rápidos.
- Snackbars para avisos temporales.
- Estados minimalistas: cargando, vacío, error y deshabilitado.

## Pendiente
Nombre y logo. Diseño detallado de cada pantalla. Animaciones de carga y cobro. Tienda online (documento aparte, totalmente personalizable por empresa).
