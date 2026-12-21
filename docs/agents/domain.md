# Domain Docs

Cómo deben consumir las skills de ingeniería la documentación de dominio de este repo al explorar el código.

## Antes de explorar, lee esto

- **`GLOSSARY.md`** en la raíz del repo.
- **`docs/adr/`**: lee los ADRs que toquen el área en la que vas a trabajar.

Si alguno de estos archivos no existe, **continúa en silencio**. No marques su ausencia ni sugieras crearlos de entrada. La skill `/domain-modeling` (a la que se llega vía `/grill-with-docs` e `/improve-codebase-architecture`) los crea de forma perezosa cuando de verdad se resuelven términos o decisiones.

## Estructura de archivos

Repo de un solo contexto:

```
/
├── GLOSSARY.md
├── docs/adr/
│   ├── 0001-ejemplo-decision.md
│   └── 0002-otra-decision.md
└── lib/
```

## Usa el vocabulario del glosario

Cuando tu salida nombre un concepto de dominio (en el título de un issue, una propuesta de refactor, una hipótesis, el nombre de un test), usa el término tal como lo define `GLOSSARY.md`. No derives a sinónimos que el glosario evita explícitamente.

Si el concepto que necesitas aún no está en el glosario, eso es una señal: o estás inventando lenguaje que el proyecto no usa (reconsidéralo) o hay un hueco real (anótalo para `/domain-modeling`).

## Señala conflictos con ADRs

Si tu salida contradice un ADR existente, hazlo explícito en vez de sobrescribirlo en silencio:

> _Contradice el ADR-0007 (pedidos event-sourced), pero vale la pena reabrirlo porque…_
