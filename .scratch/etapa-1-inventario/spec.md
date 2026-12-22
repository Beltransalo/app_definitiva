# Etapa 1: Inventario y Almacén

Status: ready-for-agent

## Problema

Un negocio necesita controlar el stock de todos sus productos por ubicación (almacenes y tiendas), saber quién movió cada unidad, por qué y cuándo, y poder contar físicamente sin perder los movimientos que ocurren durante el conteo. Al mismo tiempo, debe evitar que personas sin permiso vean costos o anulen movimientos, y el vendedor solo debe consultar productos, precios de venta y stock de su propia ubicación, sin ver el historial de movimientos ni la pantalla Almacén.

Hoy no existe código ni base de datos: el diseño de la etapa 1 se afinó en conversación y quedó documentado en el glosario y en los ADR. Esta especificación sintetiza esas decisiones para implementar la etapa sin agregar funciones no aprobadas.

## Solución

Construir la etapa 1 de un SaaS multiempresa de punto de venta e inventario: catálogo único por empresa, varias ubicaciones de stock, stock que solo cambia mediante movimientos registrados, lotes opcionales con vencimiento, precios por volumen en micro-bolivianos, conteo físico por ubicación, motivos configurables, roles y permisos aplicados en la base de datos con RLS, y pantallas de Inventario, Almacén, producto y conteo adaptadas a computadora y celular.

La etapa deja preparado el esquema para operar sin conexión más adelante (UUID generados en el cliente, claves de idempotencia y sin sobrescritura silenciosa), pero el modo offline no se implementa ahora. La venta, la impresión de etiquetas, las alertas de vencimiento, el selector de empresa y las etapas de ERP/CRM quedan fuera de alcance.

## Historias de usuario

### Organización, usuarios y permisos

1. Como dueño de un negocio nuevo, quiero registrarme y que se cree mi empresa conmigo como administrador, para empezar a usar el sistema sin configuración previa.
2. Como administrador, quiero agregar usuarios por correo y asignarles un rol (administrador, vendedor o almacenero), para que cada persona acceda a lo que le corresponde.
3. Como administrador, quiero que una asignación a un correo que aún no se registró o verificó quede como acceso pendiente y se active cuando el correo se verifique, para no depender de invitaciones por email.
4. Como usuario, quiero pertenecer a una o más empresas con un rol y permisos por empresa, para trabajar en varios negocios con aislamiento real entre ellos.
5. Como administrador, quiero desactivar usuarios sin borrarlos, registrando quién y cuándo lo hizo, para quitar el acceso conservando la trazabilidad.
6. Como empresa, quiero que no se pueda desactivar ni quitar el rol al último administrador activo, validado en la base de datos, para no quedarme sin administrador.
7. Como administrador, quiero ver siempre los costos, las ganancias y anulaciones, y poder vender siempre, para gestionar el negocio por completo.
8. Como almacenero, quiero ver todos los niveles de precio de venta sin poder editarlos, tanto en Inventario como en la ficha del producto, para poder informar precios; en Almacén no se muestran precios de venta.
9. Como almacenero, quiero ver el costo solo cuando el administrador me active el permiso "Ver costos", y que con ese permiso el costo también aparezca en Almacén, para no exponer información sensible sin autorización.
10. Como vendedor, quiero consultar el catálogo, los precios de venta, la ficha sin historial y el stock solo de mi ubicación, sin ver costos, el historial de movimientos ni la pantalla Almacén, para atender sin acceder a otras ubicaciones ni a información sensible.
11. Como vendedor, quiero tener siempre el permiso "Vender" y vender solo desde mi ubicación, para registrar ventas cuando exista la pantalla de venta.
12. Como almacenero, quiero poder vender desde la ubicación activa (tienda o almacén) solo si el administrador me activa el permiso "Vender", que por defecto está apagado, para que el almacén pueda vender cuando el negocio lo decida.
13. Como administrador, quiero que la anulación de movimientos y transferencias sea exclusiva del administrador, para mantener control sobre las reversiones.
14. Como administrador, quiero que la base de datos aplique RLS y permisos por rol y por usuario, incluidas vistas, funciones y consultas relacionadas, que el costo copiado en los movimientos quede protegido y que el vendedor no pueda leer el historial de movimientos ni stock de ubicaciones ajenas, para que una consulta directa no pueda saltarse la interfaz.
15. Como usuario, quiero tener una ubicación principal asignada; el vendedor queda fijo en la suya y el administrador y el almacenero pueden cambiar de ubicación activa, para ver el stock correcto según mi rol.
16. Como administrador, quiero configurar la empresa con moneda BOB fija, stock mínimo por defecto editable, idioma español por defecto editable y zona horaria America/La_Paz, sin autodetección ni conversión, para tener reglas claras y estables.

### Ubicaciones de stock

17. Como administrador, quiero crear N ubicaciones de stock por empresa, de tipo almacén o tienda, y que la empresa arranque con un almacén y una tienda, para adaptarme a negocios de distinto tamaño.
18. Como usuario, quiero que el catálogo sea único para toda la empresa, que el stock se guarde por ubicación y que la posición (por ejemplo, "estante A3") sea por producto y por ubicación, para encontrar cada producto donde está.
19. Como usuario, quiero que la ubicación activa defina qué stock y qué resumen veo en Inventario y Almacén, sin un consolidado de toda la empresa, para trabajar con una vista clara.
20. Como administrador, quiero que no se pueda desactivar una ubicación que tenga stock, un conteo abierto o que sea la ubicación principal de algún usuario, validado en la base de datos; primero se retira o transfiere el stock, se cancela o confirma el conteo y se reasigna el usuario.
21. Como administrador, quiero desactivar ubicaciones sin borrarlas, para dejar de usarlas conservando su historial.
22. Como administrador o almacenero, quiero transferir stock entre cualquier par de ubicaciones, con la pantalla Almacén optimizada para almacén a tienda, para mover mercadería entre locales.

### Catálogo

23. Como administrador o almacenero, quiero crear productos con nombre obligatorio y campos opcionales (una foto, descripción, SKU, código de barras, categoría y subcategoría, proveedor principal, posición, controla vencimiento, costo, niveles de precio, botones de venta rápida, stock mínimo, marca, notas y unidad de medida), para tener un catálogo completo; el costo y los niveles de precio solo los define o edita el administrador.
24. Como administrador o almacenero, quiero que el SKU sea opcional y único por empresa, y que el código de barras sea opcional, único por empresa, de 8 a 14 dígitos, con generación de EAN-13 usando prefijo interno, para identificar productos sin duplicados.
25. Como usuario, quiero que "Generar" código de barras solo cree y muestre el código; la impresión de etiquetas queda para después.
26. Como administrador o almacenero, quiero manejar categorías con subcategorías de dos niveles, pudiendo crearlas y desactivarlas sin borrarlas; "Eliminar" en la interfaz significa desactivar en todo el catálogo.
27. Como administrador o almacenero, quiero crear y editar proveedores con nombre y celular obligatorios, NIT opcional sin validación ni unicidad, y persona de contacto, email, dirección, rubro y notas opcionales; los proveedores se desactivan, no se borran.
28. Como administrador, quiero que una categoría o un proveedor desactivado se oculte para registros nuevos, pero que los productos existentes lo conserven, para no romper el historial.
29. Como almacenero, quiero crear y editar todos los datos de un producto excepto el costo y los niveles de precio (incluidos proveedor, SKU, descripción, marca, unidad de medida, notas, stock mínimo, botones de venta rápida, posición, foto, código, categoría y controla vencimiento), y registrar la cantidad inicial como entrada con motivo "Stock inicial"; después la cantidad solo cambia por movimientos y desactivar productos sigue siendo solo del administrador.
30. Como administrador, quiero editar todos los campos del producto, incluidos costo y niveles de precio, stock mínimo, controla vencimiento y proveedor, para mantener el catálogo completo.
31. Como administrador, quiero desactivar productos sin borrarlos, y que no se pueda desactivar un producto que tenga stock en cualquier ubicación o lote, validado en la base de datos.
32. Como usuario, quiero buscar productos por nombre, código de barras y SKU ignorando tildes y mayúsculas, con la categoría como filtro aparte, para encontrar rápido lo que busco.
33. Como usuario, quiero ver tarjetas en el celular y una tabla de solo lectura ordenable en pantallas anchas, con columnas de nombre, código de barras, categoría, stock, posición, próximo vencimiento, precio de venta por unidad y costo; tocar una fila abre la ficha del producto y no hay exportación.
34. Como usuario, quiero que los niveles de precio sigan la regla "desde X unidades, el precio unitario es Y", se apliquen a todas las unidades de la línea, usen el nivel más alto alcanzado, tengan siempre un nivel base desde 1 unidad y estén ordenados sin "desde" duplicados.
35. Como administrador, quiero que el precio unitario se guarde como entero en micro-bolivianos (seis decimales) y que todos los totales se calculen y redondeen half-up a centavos enteros; en los resúmenes, el cálculo se hace en micro-bolivianos por producto, se suma y se redondea al centavo una sola vez al final.
36. Como administrador, quiero que un producto sin precio se marque "sin precio" y no sume al total invertido ni a la ganancia esperada hasta que cargue el precio.
37. Como administrador, quiero configurar botones de venta rápida por producto con sugerencias al crearlo; la cantidad siempre se puede escribir a mano y por ahora solo se definen y guardan.
38. Como administrador, quiero que el costo actual se guarde en centavos y solo yo pueda editarlo; cada movimiento guarda una copia del costo vigente en una estructura protegida.
39. Como usuario, quiero que el stock bajo se determine comparando el stock vigente (sin vencidos) con el stock mínimo del producto, y que el stock mínimo por defecto de la empresa sea editable.
40. Como usuario, quiero que "próximo vencimiento" muestre la fecha de vencimiento vigente más próxima y que, si además hay stock vencido, se muestre también el aviso "Vencido", usando los colores y estilos definidos en el documento de diseño.
41. Como administrador o almacenero, quiero ver en la ficha del producto sus datos y un historial contextual más reciente primero, con filtros por tipo y rango de fechas y paginación; el administrador ve la acción "Anular movimiento" con confirmación y motivo. El vendedor no ve el historial de movimientos.
42. Como administrador, quiero ver la ganancia esperada (stock vigente por precio base menos costo actual, sin contar vencidos) y el total invertido (stock valuado al costo actual, incluidos los vencidos hasta retirarlos), y que nadie más los vea.
43. Como usuario, quiero que "cantidad de productos" se muestre como "X de Y" (X con stock de Y productos activos del catálogo) y que el indicador de stock bajo, al tocarlo, filtre la lista.
44. Como usuario, quiero que el resumen de Inventario muestre cantidad de productos, stock bajo, total invertido y ganancia esperada, con invertido y ganancia visibles solo para el administrador.
45. Como almacenero, quiero que Almacén tenga los botones separados "Agregar producto" y "Conteo", que no muestre precios de venta, que su resumen muestre cantidad de productos y stock bajo sin dinero, y que el costo aparezca solo si tengo "Ver costos".
46. Como usuario, quiero en Almacén las mismas vistas y filtros que en Inventario (tarjetas y tabla, búsqueda y categorías) y selección múltiple manteniendo presionado un producto, para transferir productos del almacén a la tienda.
47. Como usuario, quiero que todos los textos de la interfaz estén en español e inglés mediante archivos de localización, sin texto fijo en el código, y que colores, tipografía y estilo salgan solo del documento de diseño.

### Stock, motivos, lotes y transferencias

48. Como usuario, quiero que el stock solo cambie mediante movimientos registrados (entrada, salida, ajuste, transferencia y anulación), que nunca quede negativo y que nunca se edite la cantidad directamente.
49. Como usuario, quiero que cada movimiento registre producto, lote cuando corresponda, ubicación, cantidad, usuario, motivo y fecha, y que las operaciones lleven UUID generados en el cliente y clave de idempotencia para que reintentar no duplique.
50. Como administrador, quiero que los motivos sean por empresa y tipo, con listas base completas en español e inglés más motivos propios: entrada (compra, stock inicial, devolución de cliente, Otro); salida (dañado, vencido, consumo interno, devolución a proveedor, Otro); transferencia (reposición de tienda, devolución a almacén, reorganización, Otro); ajuste (corrección de error, pérdida o robo, Otro); anulación (error de registro, registro duplicado, venta cancelada, Otro). Quiero agregar y desactivar motivos (también los base), con "Otro" siempre disponible y exigiendo texto libre cuando se elige.
51. Como administrador, quiero que el motivo sea obligatorio en todo movimiento y que desactivar un motivo registre usuario y fecha, y que los movimientos antiguos sigan mostrando el motivo desactivado.
52. Como usuario, quiero que los motivos de sistema no se puedan elegir: "Venta" para salidas, "Conteo físico" para ajustes, "Asignación de vencimiento" para ajustes al activar el control de vencimiento y "Consolidación de vencimiento" para ajustes al apagarlo.
53. Como usuario, quiero que la entrada aumente el stock por compra, stock inicial, devolución de cliente u Otro; si el producto controla vencimiento, la entrada pide fecha y código de lote opcional.
54. Como usuario, quiero que la salida reduzca el stock con un motivo (dañado, vencido, consumo interno, devolución a proveedor u Otro) y que, si el producto controla vencimiento, se elija el lote sugiriendo el que vence antes.
55. Como usuario, quiero que el ajuste corrija el stock por conteo físico o corrección manual con un motivo (corrección de error, pérdida o robo u Otro); en productos que controlan vencimiento, el ajuste manual pide lote si resta stock o fecha y código de lote opcional si suma.
56. Como administrador, quiero anular un movimiento o una transferencia completa de forma atómica, con confirmación y motivo, registrando usuario y fecha; el original queda marcado como anulado, no se puede anular dos veces y una anulación no se anula.
57. Como usuario, quiero que la transferencia tenga una cabecera y una línea por producto-lote, reste stock de la ubicación origen y lo sume en la destino, conserve el lote, se aplique completa o no se aplique y use motivos de transferencia (reposición de tienda, devolución a almacén, reorganización u Otro); su anulación revierte todas las líneas o ninguna. Si el producto controla vencimiento, se eligen los lotes sugiriendo el que vence antes y respetando las reglas de vencidos.
58. Como administrador, quiero que "controla vencimiento" esté apagado por defecto; cuando esté activo, el stock se maneje por lote (producto + ubicación + fecha + código de lote opcional), las entradas pidan fecha, las transferencias y anulaciones conserven el lote, el conteo sea por lote, el costo siga siendo por producto y no haya alertas.
59. Como administrador o almacenero, quiero que activar "controla vencimiento" en un producto con stock existente obligue a repartir ese stock entre fechas mediante ajustes con motivo de sistema "Asignación de vencimiento".
60. Como administrador, quiero que apagar "controla vencimiento" consolide los lotes en un stock sin fecha mediante un ajuste con motivo de sistema "Consolidación de vencimiento" y un aviso, conservando el historial de lotes; no se permite mientras haya lotes vencidos con stock.
61. Como usuario, quiero que un lote vencido no se venda y que salga con motivo "Vencido" o "Devolución a proveedor"; solo se transfiere con motivo "Devolución a almacén" y aviso de confirmación.
62. Como usuario, quiero que la venta use FEFO (primero lo que vence antes) y que las transferencias y anulaciones conserven el lote, para no perder trazabilidad.
63. Como usuario, quiero que el stock bajo y la ganancia esperada excluyan lo vencido, que el total invertido incluya lo vencido hasta retirarlo, y que "próximo vencimiento" muestre la fecha vigente más próxima con el aviso "Vencido" si además hay vencidos.
64. Como usuario, quiero que el código de lote opcional sea texto libre sin unicidad global y que el lote se identifique por producto, ubicación, fecha y código.
65. Como usuario, quiero que no haya alertas de vencimiento en esta etapa.

### Conteo físico

66. Como administrador o almacenero, quiero iniciar una sesión de conteo por ubicación, con una sola sesión abierta a la vez, y poder reanudarla o cancelarla sin generar ajustes.
67. Como usuario, quiero que el conteo sea por lote cuando el producto controla vencimiento y que cada línea guarde el stock que había al momento de contar, para calcular la diferencia como "contado − stock del momento del conteo" y aplicarla sobre el stock actual.
68. Como usuario, quiero que, si al confirmar un producto entra en conflicto porque el ajuste dejaría stock negativo por movimientos posteriores, se bloquee solo ese producto, se muestre el conflicto y se permita recontarlo mientras el resto de la sesión se confirma.
69. Como usuario, quiero que una sesión de conteo requiera al menos un producto contado para poder confirmarse.
70. Como usuario, quiero que el conteo ofrezca un acceso directo para crear un producto nuevo; el producto se crea con stock 0 y la cantidad contada se registra como ajuste. El conteo no crea productos de forma implícita.
71. Como usuario, quiero que los ajustes generados por el conteo usen el motivo de sistema "Conteo físico", que no se puede elegir manualmente.

### Interfaz y operación

72. Como usuario, quiero que Inventario tenga resumen superior, buscador, dos vistas intercambiables (tarjetas y tabla), botón para agregar producto y botón Almacén arriba a la derecha.
73. Como usuario, quiero que las pantallas críticas funcionen en computadora y celular, con tabla de solo lectura en pantallas anchas y tarjetas en el celular, tocando una fila para abrir la ficha.
74. Como usuario, quiero ver estados claros de carga, vacío, error y deshabilitado, y confirmaciones críticas mediante diálogos, siguiendo el documento de diseño.
75. Como administrador, quiero gestionar usuarios, roles, permisos "Ver costos" y "Vender", ubicaciones y ajustes de empresa sin exponer secretos ni usar `service_role` en la app; los secretos viven en `.env` no versionado con `.env.example`.
76. Como usuario, quiero que la base y los movimientos queden preparados para offline (UUID de cliente, idempotencia y sin sobrescritura silenciosa), aunque el modo sin conexión no se implemente en esta etapa.

## Decisiones de implementación

### Stack y reglas transversales

- Aplicación Flutter/Dart para web, Android e iOS; backend Supabase (Postgres, Auth, RLS, Storage).
- Gestión de estado con Riverpod y navegación con go_router.
- Multiempresa real: toda tabla operativa lleva `empresa_id` y la seguridad se aplica con RLS, no solo en la interfaz.
- Dinero en centavos enteros, salvo el precio unitario en micro-bolivianos (1 Bs = 1.000.000; seis decimales) según el ADR 0001. Los totales se calculan en centavos enteros con redondeo half-up.
- El stock solo cambia mediante movimientos registrados con usuario, motivo y fecha; nunca se edita la cantidad directamente y nunca queda negativo.
- Nada se borra: el catálogo, ubicaciones, categorías, proveedores, motivos y usuarios se desactivan; los movimientos se anulan con motivo, usuario y fecha.
- Los ids son UUID generados en el cliente y las operaciones llevan clave de idempotencia para que reintentar no duplique.
- Textos de interfaz en español e inglés mediante archivos de localización; ningún texto fijo en el código.
- Colores, tipografía y estilo salen solo de `docs/diseno.md`; si falta algo, se pregunta antes de inventar.
- Nunca se usa `service_role` en la app. Los secretos viven en `.env` no versionado, con `.env.example`.
- Todo cambio de estructura se guarda como migración versionada y se muestra antes de aplicarlo. No se ejecutan INSERT, UPDATE, DELETE, TRUNCATE ni DROP sobre datos sin confirmación explícita.

### Modelo de datos (conceptual)

- **Empresa**: moneda BOB fija, stock mínimo por defecto editable, idioma español por defecto editable y zona horaria America/La_Paz. Sin autodetección ni conversión.
- **Usuario y membresía por empresa**: un usuario puede pertenecer a varias empresas; en cada empresa tiene un rol (administrador, vendedor o almacenero), los permisos independientes "Ver costos" y "Vender", una ubicación principal y estado activo. La desactivación de un usuario registra quién y cuándo. Una asignación a un correo no registrado o no verificado queda como acceso pendiente y se activa al verificarse; no hay invitaciones por email.
- **Ubicación de stock**: tipo almacén o tienda, activa, perteneciente a una empresa. La empresa arranca con un almacén y una tienda. La **posición** es texto libre por producto y por ubicación.
- **Producto**: nombre obligatorio; campos opcionales: una foto, descripción, SKU (único por empresa), código de barras (único por empresa, 8 a 14 dígitos; EAN-13 generado con prefijo interno), categoría y subcategoría (dos niveles), proveedor principal, posición, controla vencimiento (apagado por defecto), costo, niveles de precio, botones de venta rápida, stock mínimo, marca, notas y unidad de medida. Se desactiva, nunca se borra. El administrador y el almacenero pueden editarlo, salvo el costo y los niveles de precio, que son solo del administrador; desactivarlo es solo del administrador y el almacenero puede activar controla vencimiento (apagarlo es solo del administrador).
- **Categoría y subcategoría**: dos niveles; se desactivan, no se borran. Una categoría o proveedor desactivado se oculta para registros nuevos, pero los productos existentes lo conservan.
- **Proveedor**: nombre y celular obligatorios; NIT opcional sin validación ni unicidad; persona de contacto, email, dirección, rubro y notas opcionales. Lo crean y editan administrador y almacenero; se desactiva, no se borra.
- **Nivel de precio**: regla "desde X unidades, precio unitario Y" por producto, con precio unitario entero en micro-bolivianos; nivel base obligatorio desde 1 unidad, niveles ordenados y sin "desde" duplicados. Se aplica el nivel más alto alcanzado a todas las unidades de la línea. Solo el administrador los define y edita; el almacenero solo los consulta.
- **Botón de venta rápida**: cantidad configurable por producto, con sugerencias al crearlo; la cantidad siempre se puede escribir a mano. Solo se define y guarda en esta etapa.
- **Costo**: el costo actual se guarda en centavos en una estructura separada de la fila principal del producto (tabla o vista) y protegida por RLS; solo el administrador lo edita. Cada movimiento guarda una copia del costo vigente en una estructura protegida. El costo es por producto, no por lote.
- **Stock**: por producto y ubicación, y por lote cuando el producto controla vencimiento. El lote se identifica por producto, ubicación, fecha de vencimiento y código de lote opcional (texto libre sin unicidad global).
- **Movimientos con lote**: en productos que controlan vencimiento, la entrada pide fecha y código de lote opcional; la salida manual elige el lote sugiriendo el que vence antes; el ajuste manual pide lote si resta stock o fecha y código de lote opcional si suma; la transferencia elige los lotes sugiriendo el que vence antes y respeta las reglas de vencidos.
- **Movimiento**: tipo (entrada, salida, ajuste, transferencia o anulación), producto, lote cuando corresponda, ubicación, cantidad, usuario, motivo, fecha, UUID de cliente y clave de idempotencia. El costo copiado en el movimiento queda protegido. La anulación marca el original como anulado y no puede aplicarse dos veces; una anulación no se anula.
- **Transferencia**: cabecera atómica con una línea por producto-lote; conserva el lote; se aplica completa o no se aplica; su anulación revierte todas las líneas o ninguna; en productos que controlan vencimiento se eligen los lotes sugiriendo el que vence antes y respetando las reglas de vencidos.
- **Motivo**: por empresa y tipo; motivo obligatorio en todo movimiento; "Otro" siempre disponible y exige texto libre; desactivar un motivo registra usuario y fecha y el historial lo sigue mostrando; los motivos base se muestran en español e inglés y los propios en el idioma en que se escribieron. Listas base: entrada (compra, stock inicial, devolución de cliente, Otro); salida (dañado, vencido, consumo interno, devolución a proveedor, Otro); transferencia (reposición de tienda, devolución a almacén, reorganización, Otro); ajuste (corrección de error, pérdida o robo, Otro); anulación (error de registro, registro duplicado, venta cancelada, Otro). Los motivos de sistema no son elegibles: Venta, Conteo físico, Asignación de vencimiento y Consolidación de vencimiento.
- **Conteo físico**: sesión por ubicación, una abierta a la vez, reanudable y cancelable sin ajustes; líneas por producto y lote cuando corresponda, con el stock que había al momento de contar y la cantidad contada; el ajuste es "contado − stock del momento del conteo" aplicado al stock actual; conflicto que dejaría stock negativo bloquea solo ese producto, muestra el conflicto, permite recontarlo y confirma el resto; requiere al menos un producto contado para confirmar; ofrece acceso directo a crear producto con stock 0 y la cantidad contada como ajuste; no crea productos implícitamente.
- **Preparación offline**: UUID de cliente, claves de idempotencia y ausencia de sobrescritura silenciosa; el modo offline no se implementa.

### Reglas de negocio

- **Precios y redondeo**: niveles según el ADR 0001; totales de línea, movimientos, invertido y ganancia en centavos enteros con redondeo half-up. En resúmenes, el cálculo se hace en micro-bolivianos por producto, se suma y se redondea al centavo una sola vez al final.
- **Indicadores**: stock bajo = stock vigente (sin vencidos) menor o igual al stock mínimo; ganancia esperada = stock vigente por (precio base − costo actual), sin vencidos, visible solo para el administrador; total invertido = stock (incluidos vencidos hasta retirarlos) por costo actual, visible solo para el administrador. Un producto sin precio se marca "sin precio" y no suma a invertido ni a ganancia hasta que el administrador cargue el precio.
- **Vencimientos**: "controla vencimiento" apagado por defecto. El administrador o el almacenero pueden activarlo; activar con stock existente exige repartir el stock entre fechas mediante ajustes con motivo de sistema "Asignación de vencimiento". Apagarlo es solo del administrador y consolida los lotes en un stock sin fecha mediante ajuste con motivo de sistema "Consolidación de vencimiento" y aviso, conserva el historial de lotes y no se permite mientras haya lotes vencidos con stock. Los vencidos no se venden; salen con motivo "Vencido" o "Devolución a proveedor"; se transfieren solo con motivo "Devolución a almacén" y confirmación con aviso. La venta usa FEFO. No hay alertas de vencimiento.
- **Cantidad inicial y ajustes**: la cantidad inicial indicada al crear un producto se registra como entrada con motivo "Stock inicial"; después el stock solo cambia por movimientos. El almacenero no edita cantidades directamente. El conteo genera ajustes con motivo de sistema "Conteo físico".
- **Movimientos manuales con lote**: en productos que controlan vencimiento, la salida manual y la transferencia eligen el lote sugiriendo el que vence antes; el ajuste manual pide lote si resta stock o fecha y código de lote opcional si suma. Las transferencias de vencidos respetan la regla de solo usar el motivo "Devolución a almacén" con confirmación y aviso.
- **Anulaciones**: solo el administrador; confirma con motivo y registra usuario y fecha; revierte un movimiento o una transferencia completa de forma atómica; el original queda anulado y no se anula dos veces; una anulación no se anula.
- **Invariantes de desactivación** (validadas en la base de datos, no solo en la interfaz):
  - Desactivar un producto es solo del administrador.
  - No se desactiva un producto con stock en cualquier ubicación o lote.
  - No se desactiva una ubicación con stock, con un conteo abierto o que sea la ubicación principal de algún usuario; primero se retira o transfiere el stock, se cancela o confirma el conteo y se reasigna el usuario.
  - No se desactiva ni se quita el rol al último administrador activo de una empresa.
  - Desactivar un usuario registra quién y cuándo.
- **Motivos**: "Otro" siempre disponible y exige texto libre; los motivos base se pueden desactivar (salvo "Otro"); los movimientos históricos conservan el motivo; los motivos de sistema no son elegibles.

### Roles, permisos y RLS

- **Administrador**: todo, incluidos costos, ganancias, usuarios y anulaciones; siempre ve costos y siempre puede vender; puede cambiar de ubicación activa.
- **Almacenero**: crea y edita todos los datos del producto excepto el costo y los niveles de precio (incluidos proveedor, SKU, descripción, marca, unidad de medida, notas, stock mínimo, botones de venta rápida, posición, foto, código, categoría y controla vencimiento); puede activar controla vencimiento repartiendo el stock existente, pero apagarlo es solo del administrador; registra entradas, salidas, ajustes, transferencias y conteos; la cantidad solo cambia por movimientos; no desactiva productos; ve todos los niveles de precio de venta sin poder editarlos en Inventario y en la ficha; Almacén no muestra precios de venta; ve el costo solo con "Ver costos" (y con ese permiso también aparece en Almacén); no ve ganancias; no anula; puede cambiar de ubicación activa; puede vender solo si tiene "Vender".
- **Vendedor**: consulta catálogo, precios de venta, ficha sin historial y stock solo de su ubicación; no ve costos, ni el historial de movimientos, ni la pantalla Almacén; siempre puede vender, solo desde su ubicación; no modifica nada; no cambia de ubicación.
- **Permiso "Ver costos"**: por usuario y empresa, separado de "Vender"; administrador siempre, almacenero solo si se le activa, vendedor nunca; ver no habilita editar. La base de datos debe ocultar el costo por usuario, incluido el copiado en movimientos, y las vistas, funciones y consultas relacionadas no pueden filtrarlo. Se prueba por rol (administrador, almacenero con y sin permiso, vendedor).
- **Permiso "Vender"**: por usuario y empresa, separado de "Ver costos"; administrador y vendedor siempre, almacenero solo si se le activa (apagado por defecto); habilita vender desde la ubicación activa (tienda o almacén), salvo el vendedor que solo vende desde su ubicación; se valida en la base de datos. La pantalla de venta se construye en su etapa; en esta etapa solo se define y almacena el permiso.
- **Aislamiento y acceso**: RLS por empresa en todas las tablas operativas; el vendedor solo accede a productos, precios de venta y stock de su ubicación, y no puede leer el historial de movimientos ni stock de otras ubicaciones; la interfaz además le oculta la pantalla Almacén; el administrador y el almacenero acceden a las ubicaciones de la empresa según su rol y pueden cambiar de ubicación activa; las políticas y funciones de base de datos aplican las mismas reglas que la interfaz.

### Interfaz

- **Inventario**: resumen superior con cantidad de productos ("X de Y"), stock bajo (al tocarlo filtra la lista), total invertido y ganancia esperada (solo administrador); buscador; dos vistas intercambiables (tarjetas y tabla); botón "Agregar producto"; botón Almacén arriba a la derecha.
- **Almacén**: mismas vistas y filtros que Inventario; sin precios de venta; resumen con cantidad de productos y stock bajo, sin dinero; costo solo con "Ver costos"; botones separados "Agregar producto" y "Conteo"; selección múltiple manteniendo presionado un producto para transferir del almacén a la tienda. El vendedor no accede a esta pantalla.
- **Lista de productos**: búsqueda por nombre, código de barras y SKU ignorando tildes y mayúsculas; categoría como filtro aparte; tabla de solo lectura ordenable en pantallas anchas con columnas nombre, código de barras, categoría, stock, posición, próximo vencimiento, precio de venta por unidad y costo; tarjetas en celular; tocar una fila abre la ficha; sin exportación.
- **Ficha del producto**: datos e historial contextual más reciente primero, con filtros por tipo y rango de fechas y paginación; el administrador ve "Anular movimiento" con confirmación y motivo; el vendedor ve la ficha sin historial de movimientos.
- **Próximo vencimiento**: fecha vigente más próxima y, si además hay vencidos, aviso "Vencido", con los colores de estado del documento de diseño.
- **Localización y diseño**: textos en español e inglés mediante archivos de localización, sin texto fijo en el código; colores, tipografía y estilo solo desde `docs/diseno.md`; estados de carga, vacío, error y deshabilitado; diálogos para confirmaciones críticas.
- **Generación de código de barras**: "Generar" solo crea y muestra el código; la impresión de etiquetas queda para después.

## Decisiones de pruebas

- **Puntos de prueba elegidos**: dos puntos, según lo confirmado por el usuario:
  1. **Base de datos**: pruebas de RLS, permisos y reglas de stock directamente en Postgres, sin simular la base.
  2. **Pantallas críticas**: pruebas de widget de Inventario, Almacén, producto (alta, edición y ficha) y conteo.
- **Qué hace una buena prueba**: verifica comportamiento externo observable (resultados de operaciones, respuestas de RLS, estados y acciones visibles en pantalla), no detalles de implementación ni funciones privadas. Usa el vocabulario del glosario y los nombres de dominio. Las pruebas de base de datos comprueban las reglas donde realmente viven; las de widget comprueban lo que el usuario ve y puede hacer.
- **Prior art**: no existe código ni pruebas previas en el repositorio; estas serían las primeras pruebas del proyecto.
- **Cobertura de base de datos**:
  - Aislamiento multiempresa por RLS en tablas operativas.
  - Matriz de roles y permisos: administrador, vendedor, almacenero con y sin "Ver costos", almacenero con y sin "Vender"; el costo no se filtra desde la tabla de productos, movimientos, vistas, funciones ni consultas relacionadas; la anulación es solo del administrador; el vendedor solo accede a productos, precios de venta y stock de su ubicación, y no puede leer el historial de movimientos ni stock de otras ubicaciones; el almacenero puede cambiar de ubicación.
  - Permisos de edición de producto: el administrador edita todos los campos y desactiva productos; el almacenero edita todos los datos excepto costo y niveles de precio, puede activar controla vencimiento (repartiendo stock existente) y no puede apagarlo ni desactivar productos; la cantidad solo cambia por movimientos.
  - Stock: solo cambia por movimientos; nunca queda negativo; cantidad inicial como entrada "Stock inicial"; idempotencia; anulación atómica y sin doble anulación; transferencia atómica con cabecera y líneas por producto-lote y anulación todo-o-nada; motivos obligatorios; listas base completas por tipo y motivos de sistema no elegibles (Venta, Conteo físico, Asignación de vencimiento y Consolidación de vencimiento); desactivación de motivo con auditoría y conservación en el historial.
  - Lotes: control apagado por defecto; activación con stock mediante ajustes de sistema "Asignación de vencimiento" por administrador o almacenero; apagado solo por administrador con consolidación, aviso, historial y motivo de sistema "Consolidación de vencimiento"; prohibición de apagar con vencidos con stock; salida manual elige lote sugiriendo el que vence antes; ajuste manual pide lote si resta stock o fecha y código opcional si suma; transferencia elige lotes sugiriendo el que vence antes; salidas de vencidos con "Vencido" o "Devolución a proveedor"; transferencia de vencidos solo con "Devolución a almacén"; FEFO.
  - Conteo: una sesión abierta por ubicación; reanudar y cancelar sin ajustes; diferencia contra el stock del momento del conteo; conflicto que bloquea solo ese producto, permite recontar y confirma el resto; requiere al menos un producto contado; acceso directo a alta de producto con stock 0 y cantidad contada como ajuste.
  - Invariantes de desactivación: producto con stock en cualquier ubicación o lote; ubicación con stock, conteo abierto o ubicación principal de un usuario; último administrador activo; desactivación de producto solo por administrador; auditoría de desactivación de usuario.
  - Precios y cálculo: niveles con base obligatoria y sin "desde" duplicados; nivel más alto alcanzado; edición de niveles de precio solo por administrador; micro-bolivianos y redondeo half-up; resumen calculado en micros por producto, sumado y redondeado una vez al final; producto sin precio no suma a invertido ni ganancia; stock bajo y ganancia excluyen vencidos; invertido incluye vencidos hasta retirarlos.
- **Cobertura de pantallas críticas**:
  - Inventario: resumen y visibilidad de dinero según rol; "X de Y"; stock bajo filtra la lista; búsqueda ignorando tildes y mayúsculas; filtro por categoría; vista de tarjetas y tabla; tabla de solo lectura; tocar fila abre ficha; botón Almacén (no visible para el vendedor).
  - Almacén: mismas vistas y filtros; sin precios de venta; resumen sin dinero; costo solo con "Ver costos"; botones "Agregar producto" y "Conteo"; selección múltiple para transferir; selección de lotes sugiriendo el que vence antes y reglas de vencidos; el vendedor no accede a la pantalla.
  - Producto: alta y edición según rol; el almacenero edita todos los datos excepto costo y niveles de precio y puede activar controla vencimiento; apagado de controla vencimiento y desactivación de producto solo para administrador; cantidad inicial como entrada "Stock inicial"; foto única; generación de código de barras; categorías y proveedores; ficha con historial, filtros, paginación y acción de anulación solo para administrador, y sin historial para el vendedor; "próximo vencimiento" y aviso "Vencido"; "sin precio"; salida y ajuste manual con selección de lote sugerido.
  - Conteo: inicio, reanudación y cancelación; conteo por lote; confirmación con al menos un producto; conflicto, bloqueo del producto y recontado; alta directa de producto con stock 0 y ajuste; motivo de sistema "Conteo físico".
- **Pruebas de permisos por rol**: obligatorias para RLS y costo, para la restricción del vendedor sobre historial de movimientos y pantalla Almacén, y para la visibilidad de precios, costos, ganancias, edición de producto y anulaciones en las pantallas críticas.

## Fuera de alcance

- Modo sin conexión y sincronización offline; solo se prepara el esquema con UUID de cliente, idempotencia y sin sobrescritura silenciosa.
- Pantalla de venta/POS, cobro y uso real de los niveles de precio y botones de venta rápida en ventas; solo se definen y guardan, y se define el permiso "Vender".
- Impresión de etiquetas; solo se genera y muestra el código de barras.
- Alertas de vencimiento (no existen en esta etapa).
- Consolidado de stock o resumen de toda la empresa entre ubicaciones.
- Selector de empresa en la interfaz; la multiempresa existe en el esquema y en RLS.
- Invitaciones por email; el alta es por correo con acceso pendiente hasta verificación.
- Exportación de datos.
- Edición de precios de venta por el almacenero.
- Edición de costo por quien no sea administrador.
- Apagar "controla vencimiento" por el almacenero; es solo del administrador.
- Acceso del vendedor al historial de movimientos o a la pantalla Almacén.
- Edición directa de cantidades después de creado el producto; el stock solo cambia por movimientos.
- Borrado físico de productos, ubicaciones, categorías, proveedores, motivos, usuarios o movimientos.
- Costo por lote; el costo es por producto.
- Validación o unicidad del NIT de proveedores.
- Multimoneda, conversión de moneda, autodetección de idioma o de zona horaria.
- Creación implícita de productos desde el conteo; solo existe el acceso directo al alta con stock 0 y ajuste posterior.
- Anulación por usuarios distintos del administrador.
- Etapas futuras de ERP (compras, producción, envíos), CRM, tienda virtual y cualquier función no aprobada en esta especificación.

## Notas adicionales

- El repositorio es greenfield: no hay código, migraciones ni pruebas todavía. Esta especificación no incluye código ni cambios de base de datos; la implementación se hará en tareas posteriores.
- El vocabulario de dominio es el de `GLOSSARY.md` y las decisiones arquitectónicas son las de los ADR 0001 a 0008; esta especificación las respeta y no las contradice.
- Se confirman e incorporan las propuestas P1 a P10 y los ajustes posteriores: stock de todas las ubicaciones y lotes para bloquear desactivación de producto; último administrador activo protegido en base; "próximo vencimiento" con aviso "Vencido"; ubicación no desactivable con stock, conteo abierto o ubicación principal; cantidad inicial como entrada "Stock inicial"; "posición" en lugar de "ubicación" en los datos del producto; el almacenero no edita cantidades directamente; el almacenero edita todos los datos del producto excepto costo y niveles de precio y puede activar controla vencimiento; apagar controla vencimiento, desactivar productos y editar costo o precios de venta son solo del administrador; el vendedor no ve el historial de movimientos ni la pantalla Almacén, validado en la base; listas base completas de motivos y motivo de sistema "Consolidación de vencimiento"; y reglas de selección de lote en salida, ajuste y transferencia.
- La seguridad real es RLS y validaciones en base de datos; la interfaz refleja esas reglas, pero no es la única barrera.
- Cualquier cambio de estructura futuro se guarda como migración versionada y se muestra antes de aplicarlo. No se modifican datos con INSERT, UPDATE, DELETE, TRUNCATE ni DROP sin confirmación explícita.
