# Issue tracker: Markdown local

Issues y specs de este repo viven como archivos markdown en `.scratch/`.

## Convenciones

- Una feature por carpeta: `.scratch/<slug-de-feature>/`
- La spec es `.scratch/<slug-de-feature>/spec.md`
- Los issues de implementación son un archivo por ticket en `.scratch/<slug-de-feature>/issues/<NN>-<slug>.md`, numerados desde `01`, nunca un archivo combinado de tickets
- El estado de triage se anota en una línea `Status:` cerca del inicio de cada issue
- Los comentarios y el historial se agregan al final del archivo bajo un encabezado `## Comments`

## Cuando una skill dice "publish to the issue tracker"

Crea un archivo nuevo en `.scratch/<slug-de-feature>/` (creando la carpeta si hace falta).

## Cuando una skill dice "fetch the relevant ticket"

Lee el archivo en la ruta indicada. Normalmente el usuario pasa la ruta o el número del issue directamente.

## Operaciones de wayfinding

Usadas por `/wayfinder`. El **mapa** es un archivo con un archivo **hijo** por ticket.

- **Mapa**: `.scratch/<esfuerzo>/map.md` (el cuerpo con Notas / Decisiones hasta ahora / Niebla).
- **Ticket hijo**: `.scratch/<esfuerzo>/issues/NN-<slug>.md`, numerado desde `01`, con la pregunta en el cuerpo. Una línea `Type:` registra el tipo (`research`/`prototype`/`grilling`/`task`); una línea `Status:` registra `claimed`/`resolved`.
- **Bloqueos**: una línea `Blocked by: NN, NN` cerca del inicio. Un ticket está desbloqueado cuando todos los archivos que lista están `resolved`.
- **Frontera**: revisa `.scratch/<esfuerzo>/issues/` buscando archivos abiertos, desbloqueados y sin reclamar; gana el de número más bajo.
- **Reclamar**: pon `Status: claimed` y guarda antes de trabajar.
- **Resolver**: agrega la respuesta bajo un encabezado `## Answer`, pon `Status: resolved`, y luego agrega un puntero de contexto (resumen + enlace) bajo el encabezado `## Decisions so far` en `map.md`.
