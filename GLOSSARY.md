# Inventario y almacén

Contexto de la etapa 1 del SaaS: controlar el stock de una empresa por ubicación, con catálogo compartido, precios por volumen y trazabilidad de cada cambio.

## Organización

**Empresa**:
El negocio que usa el sistema. Es el límite de aislamiento: catálogo, ubicaciones y usuarios no se comparten entre empresas. Se crea con un **almacén** y una **tienda** iniciales y guarda los ids iniciales de ambos y de la primera membresía para la idempotencia de su creación.
_Avoid_: negocio, cuenta, tenant

**Crear mi empresa**:
Pantalla y RPC idempotente con la que un **usuario** autenticado y con correo verificado crea su **empresa**, un **almacén** y una **tienda** iniciales y su membresía de administrador con el nombre del dueño. Reintentar con los mismos identificadores devuelve la misma empresa sin duplicar; cualquier otro uso de identificadores existentes falla.
_Avoid_: registro de empresa, onboarding

**Usuario**:
Persona autenticada que pertenece a una o más **empresas**, con un **rol** en cada una. Su membresía en cada empresa lleva un nombre de persona obligatorio (1 a 120 caracteres), indicado por el administrador y editable por él.
_Avoid_: empleado, miembro, cuenta

**Rol**:
Permiso de un **usuario** dentro de una **empresa**: administrador, vendedor o almacenero. Una empresa no puede quedarse sin administrador activo: no se puede desactivar ni quitar el rol al último administrador activo, y se valida en la base de datos.
_Avoid_: perfil, tipo de usuario

**Almacenero**:
Usuario con rol de almacenero. Entra con los permisos **Ver costos** y **Vender** apagados, incluso al cambiar su rol a almacenero; el administrador puede activarlos después. Edita todos los datos del **producto** excepto **costo** y **niveles de precio**, puede activar **controla vencimiento** (apagarlo es solo del administrador) y registra **movimientos**; no desactiva ni reactiva productos, no ve **ganancia esperada** y no anula.
_Avoid_: bodeguero, encargado de almacén

**Vendedor**:
Usuario con rol de vendedor. Consulta **productos** activos, **categorías**, **niveles de precio**, la **posición** de su ubicación y **stock** solo de su ubicación, sin ver **costo**, **proveedores**, **botones de venta rápida**, el historial de **movimientos** ni la pantalla **Almacén**; siempre tiene el permiso **Vender** desde su ubicación y no modifica nada.
_Avoid_: cajero, dependiente

**Acceso pendiente**:
Asignación de un **rol** a un correo que todavía no se registró o verificó; se activa cuando el correo se verifica.
_Avoid_: invitación (no hay invitaciones por email)

**Ver costos**:
Permiso por **usuario** y **empresa** que habilita ver el **costo** del producto y el costo copiado en los **movimientos**, también en **Almacén**; el administrador lo tiene siempre, el almacenero solo si se le activa (apagado al entrar o al cambiar su rol a almacenero) y el vendedor nunca. No habilita editarlo.
_Avoid_: acceso a costos, permiso de costo

**Vender**:
Permiso por **usuario** y **empresa** que habilita registrar **ventas** desde la **ubicación activa**, sea tienda o almacén; el administrador y el vendedor lo tienen siempre, el almacenero solo si se le activa (apagado al entrar o al cambiar su rol a almacenero).
_Avoid_: permiso de venta, cajero

## Ubicaciones

**Ubicación de stock**:
Lugar de una **empresa** donde se guarda **stock**: un **almacén** o una **tienda**. No se desactiva con stock, con un conteo abierto ni si es la ubicación principal de algún usuario; primero se retira o transfiere el stock, se cancela o confirma el conteo y se reasigna el usuario.
_Avoid_: sucursal, local, depósito, bodega, ubicación (a secas)

**Almacén**:
**Ubicación de stock** destinada a guardar mercadería; su pantalla no muestra precios de venta, solo el **costo** si el usuario tiene el permiso **Ver costos**, y el **vendedor** no accede a ella.
_Avoid_: depósito, bodega

**Tienda**:
**Ubicación de stock** destinada a la venta. Una empresa puede tener varias.
_Avoid_: sucursal, local, punto de venta

**Ubicación activa**:
La **ubicación de stock** seleccionada en pantalla; define qué **stock** y qué resumen se muestran.
_Avoid_: ubicación actual, sucursal actual

**Ubicación principal**:
La **ubicación de stock** asignada a un **usuario** como vista por defecto.
_Avoid_: sede, sucursal del usuario

**Posición**:
Texto libre que indica dónde está un **producto** dentro de una **ubicación de stock** (por ejemplo, "estante A3"). Es por producto y por ubicación.
_Avoid_: ubicación (a secas), lugar, casillero

## Catálogo

**Catálogo**:
Conjunto de **productos** de una **empresa**, compartido por todas sus **ubicaciones**.
_Avoid_: inventario (para el catálogo)

**Producto**:
Artículo del **catálogo** con nombre, **foto**, **código de barras**, **SKU**, **categoría** y **subcategoría** opcional, **proveedor**, **costo**, **niveles de precio**, **stock mínimo**, **unidad de medida**, **botones de venta rápida**, **posición** y **controla vencimiento**. Su **stock** se guarda por **ubicación de stock**. No se desactiva mientras tenga **stock** en cualquier ubicación o **lote**, y desactivarlo o reactivarlo es solo del administrador. Su **SKU** y **código de barras** quedan reservados aunque esté desactivado. Si no tiene **stock mínimo** propio, usa el de la **empresa** y cambia con él.
_Avoid_: artículo, ítem, mercadería

**Foto del producto**:
Imagen única del **producto** guardada en Storage privado, de máximo 2 MB, en formato jpg, png o webp.
_Avoid_: imagen, thumbnail

**SKU**:
Código interno opcional del **producto**, único por **empresa** sin distinguir mayúsculas. El de un producto desactivado queda reservado.
_Avoid_: código interno, referencia

**Código de barras**:
Código opcional de 8 a 14 dígitos único por **empresa**. El generado es un EAN-13 válido que empieza en 20. El de un producto desactivado queda reservado.
_Avoid_: código, barras

**Unidad de medida**:
Lista fija de unidades del **producto**: unidad, caja, paquete, kg, litro o metro. No hay conversiones entre unidades y las cantidades son enteras.
_Avoid_: unidad, medida, presentación

**Controla vencimiento**:
Atributo del **producto**, apagado por defecto, que hace que su **stock** se maneje por **lote** y que las **entradas** pidan fecha. El administrador o el **almacenero** pueden activarlo; apagarlo es solo del administrador.
_Avoid_: perecedero, maneja lotes

**Categoría**:
Clasificación de **productos** que puede tener **subcategorías**. Un producto pertenece a una sola y puede quedar en una **categoría** sin **subcategoría**. Los nombres no se repiten en el mismo nivel y categoría principal, ignorando mayúsculas y tildes. Al desactivar una **categoría** se ocultan también sus **subcategorías**, pero los productos las conservan.
_Avoid_: rubro, familia, tipo

**Categoría principal**:
**Categoría** de primer nivel a la que pertenece una **subcategoría**.
_Avoid_: categoría padre, categoría raíz

**Subcategoría**:
Segundo nivel de clasificación dentro de una **categoría**; es opcional para el **producto** y debe pertenecer a la **categoría** elegida.
_Avoid_: categoría hija

**Proveedor**:
Persona o empresa que abastece **productos**. Cada producto tiene uno principal. Lo crean, editan y desactivan administrador y **almacenero**; el **vendedor** no lo ve.
_Avoid_: distribuidor, vendedor

**Nivel de precio**:
Regla "desde X unidades, el precio por unidad es Y", configurada por producto y editable solo por el administrador. Rige para todas las unidades de la línea y se aplica el nivel más alto alcanzado; el **almacenero** solo la consulta.
_Avoid_: descuento, tarifa, escala, precio mayorista

**Precio unitario**:
Precio de una unidad de un **producto** según el **nivel de precio** aplicable. Se registra con precisión menor al centavo; los totales se redondean al centavo.
_Avoid_: precio de lista

**Precio base**:
**Precio unitario** del nivel que empieza en 1 unidad.
_Avoid_: precio normal, precio de lista

**Botón de venta rápida**:
Atajo configurable por **producto** que fija una cantidad (por ejemplo, "docena" = 12).
_Avoid_: acceso rápido, preset

**Costo**:
Precio de compra vigente de un **producto**, en centavos. Solo el administrador lo edita de forma directa; en compras con precio de compra mayor que 0 se actualiza por promedio ponderado sobre el stock total de la empresa (incluidos los vencidos), con un solo cálculo por producto y operación y redondeo half-up al centavo. Si el costo vigente es 0 o no hay fila, solo promedian las líneas con precio de la operación; si es mayor que 0, las líneas sin precio entran a ese costo. Verlo —incluido el costo copiado en cada **movimiento** y el precio pagado por cada línea con precio, guardado en una tabla inmutable— depende del permiso **Ver costos**.
_Avoid_: precio de compra

**Aviso de costo**:
Registro que genera una compra cuando cambia el **costo** de un **producto** (tipo `compra`, con costo anterior y nuevo), o una anulación de compra cuando existe un cambio posterior activo y el costo se mantiene (tipo `anulacion_sin_retroceso`, con el costo sugerido que se habría restaurado). Solo el administrador los ve y puede marcarlos como revisados registrando quién y cuándo; no se borran.
_Avoid_: alerta de costo

## Stock

**Stock**:
Cantidad de un **producto** en una **ubicación de stock**, separada por **lote** cuando el producto **controla vencimiento**. Solo cambia mediante **movimientos**.
_Avoid_: existencia, cantidad disponible

**Lote**:
Unidades de un **producto** en una **ubicación de stock** que comparten fecha de vencimiento y, opcionalmente, código de lote. Solo existe en productos que **controlan vencimiento**.
_Avoid_: partida, batch

**Vencido**:
**Lote** cuya fecha de vencimiento ya pasó. No se vende; sale con **salida** motivo "Vencido" o "Devolución a proveedor", y se transfiere solo con motivo "Devolución a almacén" y aviso.
_Avoid_: caducado, expirado

**Próximo vencimiento**:
Fecha de vencimiento vigente más próxima de un **producto** en una **ubicación de stock**. Si además hay **vencidos**, se muestra también el aviso "Vencido".
_Avoid_: fecha de caducidad

**Movimiento**:
Registro de un cambio de **stock** con producto, **lote** cuando corresponda, ubicación, cantidad, usuario, **motivo** y fecha. Tipos: **entrada**, **salida**, **ajuste**, **transferencia** y **anulación**; la **transferencia** agrupa varias líneas por producto-lote.
_Avoid_: transacción, operación, cambio

**Motivo**:
Razón registrada en un **movimiento**, obligatoria y elegida de una lista por tipo; "Otro" exige texto libre. Desactivar un motivo registra usuario y fecha, y los movimientos antiguos lo siguen mostrando.
_Avoid_: razón, causa, nota

**Motivo base**:
Motivo de la lista que toda **empresa** tiene por tipo: entrada (compra, stock inicial, devolución de cliente, Otro); salida (dañado, vencido, consumo interno, devolución a proveedor, Otro); transferencia (reposición de tienda, devolución a almacén, reorganización, Otro); ajuste (corrección de error, pérdida o robo, Otro); anulación (error de registro, registro duplicado, venta cancelada, Otro). Se muestra en español e inglés y el administrador puede desactivarlo salvo "Otro", que siempre está disponible.
_Avoid_: motivo fijo

**Motivo de sistema**:
Motivo no elegible que usa el sistema: **Venta**, **Conteo físico**, **Asignación de vencimiento** y **Consolidación de vencimiento**.
_Avoid_: motivo automático, motivo interno

**Asignación de vencimiento**:
Motivo de sistema no anulable del **ajuste** que reparte el **stock** existente entre fechas cuando se activa **controla vencimiento**.
_Avoid_: asignación de lotes

**Consolidación de vencimiento**:
Motivo de sistema no anulable del **ajuste** que une los **lotes** en un **stock** sin fecha cuando se apaga **controla vencimiento**.
_Avoid_: unificación de lotes, merge

**Entrada**:
**Movimiento** que aumenta el **stock** de una ubicación por compra o ingreso; en productos que **controlan vencimiento** pide fecha y código de **lote** opcional. La cantidad inicial al crear un **producto** se registra como **entrada** con **motivo** "Stock inicial"; el precio de compra solo se acepta en el motivo base Compra y, si es mayor que 0, actualiza el **costo** del producto y guarda el precio pagado de cada línea con precio en una tabla protegida e inmutable.
_Avoid_: ingreso, compra (como tipo)

**Salida**:
**Movimiento** que reduce el **stock** de una ubicación con un **motivo** (dañado, vencido, consumo interno, devolución a proveedor). En productos que **controlan vencimiento** se elige el **lote**, sugiriendo el que vence antes.
_Avoid_: baja, descargo

**Venta**:
**Salida** generada por el punto de venta, con **motivo** de sistema "Venta". Se implementa en la etapa de ventas.
_Avoid_: pedido, factura

**Ajuste**:
**Movimiento** que corrige el **stock** de una ubicación por un **conteo físico** o una corrección manual. En productos que **controlan vencimiento**, si resta **stock** pide **lote** y si suma pide fecha y código de **lote** opcional.
_Avoid_: regularización, corrección

**Transferencia**:
Operación atómica con una cabecera y una línea por producto-**lote** que resta **stock** de una ubicación y lo suma en otra. En productos que **controlan vencimiento** se eligen los **lotes**, sugiriendo el que vence antes, respetando las reglas de **vencidos**; su **anulación** revierte toda la operación o nada y también se permite si incluye **vencidos**.
_Avoid_: traspaso, traslado, envío

**Anulación**:
**Movimiento** que revierte otro **movimiento**, o una **transferencia** completa (incluso de **vencidos**), de forma atómica. El original queda marcado como anulado y no puede anularse dos veces; tampoco se anulan **Asignación de vencimiento**, **Consolidación de vencimiento**, otra **anulación** ni movimientos previos a un cambio de **controla vencimiento** del **producto**. Al anular una compra con precio, el **costo** retrocede al último cambio activo anterior (compra o edición manual) o a 0 si no hay; los cambios ya anulados y los registros de anulación no cuentan como posterior, mientras las ediciones manuales sí. Si hay un cambio posterior activo, el costo se mantiene y se genera un **aviso de costo** de tipo anulación sin retroceso; en todos los casos la anulación copia el costo resultante en `movimiento_costos`.
_Avoid_: cancelación, reverso, borrado

**Conteo físico**:
Sesión en una **ubicación de stock** donde se registran cantidades contadas y se generan **ajustes** por las diferencias. La diferencia de cada producto se calcula contra el **stock** que había al momento de contarlo. Si un producto entra en conflicto al confirmar, se bloquea solo ese producto, se permite recontarlo y el resto se confirma.
_Avoid_: inventario físico, toma de inventario, auditoría

**Stock mínimo**:
Umbral por **producto** con el que se decide si el **stock** vigente de una ubicación está bajo. El stock mínimo por defecto de una **empresa** es 0 y el administrador puede editarlo; si el **producto** no tiene uno propio, usa el de la **empresa** y cambia cuando este cambia.
_Avoid_: punto de reorden, mínimo

**Stock bajo**:
Condición de una **ubicación de stock** cuyo **stock** vigente de un producto (sin **vencidos**) es menor o igual a su **stock mínimo**.
_Avoid_: falta, escasez

**Inventario**:
Pantalla principal que muestra los **productos** y su **stock** en la **ubicación activa**.
_Avoid_: inventario físico, conteo (para la pantalla)

**Ganancia esperada**:
Dinero que se obtendría si se vendiera todo el **stock** vigente de una ubicación al **precio base**, menos el **costo** actual; no cuenta lo **vencido**. La ve solo el administrador.
_Avoid_: utilidad, margen

**Total invertido**:
Dinero que representa el **stock** de una ubicación valuado al **costo** actual, incluidos los **vencidos** hasta que se retiren.
_Avoid_: valor de inventario, capital

**Historial de activaciones**:
Registro de solo agregar de cada desactivación y reactivación de membresías de **usuario** y **ubicaciones de stock**, con empresa, tipo de registro, id, acción, usuario y fecha. Lo llenan solo triggers; cada fila genera su UUID en la base, nadie puede editarlo ni borrarlo y solo lo lee el administrador de la empresa.
_Avoid_: auditoría de bajas, log de cambios

**Desactivar**:
Sacar un registro del uso diario sin borrarlo; conserva su historial. La interfaz puede mostrarlo como "Eliminar". Desactivar o reactivar un **usuario** o una **ubicación de stock** registra quién y cuándo en el **historial de activaciones**. Desactivar o reactivar un **producto** es solo del administrador.
_Avoid_: eliminar, borrar, dar de baja
