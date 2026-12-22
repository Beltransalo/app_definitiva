# Invariantes de desactivación validadas en la base

El catálogo se desactiva en vez de borrarse, pero algunas desactivaciones dejarían el sistema inconsistente: un producto con stock en cualquier ubicación o lote, una ubicación con stock, con un conteo abierto o que sea ubicación principal de algún usuario, y el último administrador activo de una empresa, que tampoco puede perder el rol. Esas reglas se validan en la base de datos, no solo en la interfaz; desactivar o reactivar un producto es solo del administrador, y desactivar o reactivar un usuario o una ubicación registra quién y cuándo en el historial de activaciones.

## Considered Options

- **Validar solo en la interfaz**: se puede saltar con una consulta directa.
- **Permitir y limpiar en cascada**: pierde trazabilidad y puede dejar stock huérfano.

## Consequences

- Triggers, restricciones y políticas en la base, con mensajes claros al usuario.
- Pruebas por caso: producto con stock en otra ubicación o lote, ubicación con stock, con conteo abierto o principal, último administrador activo.
- Desactivar o reactivar un producto es solo del administrador; el almacenero puede editar sus datos pero no desactivarlo ni reactivarlo.
- Cada desactivación y reactivación de un usuario o una ubicación queda auditada con quién y cuándo en `public.historial_activacion`, de solo agregar, con UUID generado en la base y lectura restringida al administrador de la empresa.
