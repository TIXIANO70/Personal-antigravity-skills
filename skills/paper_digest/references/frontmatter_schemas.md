# Schemas de Frontmatter — Wiki de Memoria Compilada (Wiki v2)

> Referencia de schemas YAML para los diferentes tipos de notas en `wiki/`.
> Los agentes DEBEN consultar este archivo antes de crear o modificar notas.

---

## Project (`wiki/projects/`)

```yaml
---
title: "Nombre del Proyecto"              # OBLIGATORIO
type: project                             # OBLIGATORIO — siempre "project"
repo: "usuario/repositorio"               # Opcional — repo de GitHub
local_path: "~/Projects/nombre"           # Opcional — ruta local
version: "1.0.0"                          # Opcional — versión actual
status: active | maintenance | archived   # OBLIGATORIO
stack:                                    # OBLIGATORIO — tecnologías y librerías clave
  - "[[python]]"
  - "[[pillow]]"
tags:                                     # OBLIGATORIO — tags jerárquicos multilínea
  - "#project/cli"
  - "#graphics/ascii"
key_entities:                             # Opcional — entidades de soporte
  - "[[python]]"
key_concepts:                             # Opcional — conceptos arquitectónicos
  - "[[ascii_art_rendering]]"
cross_refs:                               # Opcional — auditorías, specs, cursos externos
  - "[[Auditorias/proyecto_audit/INDEX|Auditoría 360°]]"
  - "[[wiki/logs/proyecto|Log del Proyecto]]"
---
```

---

## Entity (`wiki/entities/`)

```yaml
---
title: "Nombre de la Entidad"             # OBLIGATORIO
type: entity                              # OBLIGATORIO — siempre "entity"
subtype: person | tool | organization | framework | library | language | hardware  # OBLIGATORIO
created: YYYY-MM-DD                       # OBLIGATORIO
updated: YYYY-MM-DD                       # OBLIGATORIO — actualizar en cada edición
status: draft | compiled | archived       # OBLIGATORIO
aliases:                                  # Opcional — nombres alternativos
  - "Alias 1"
tags:                                     # Opcional — formato multilínea
  - "#dominio/subdominio"
sources:                                  # Opcional — sources en wiki/sources/ que la mencionan
  - "[[source_name]]"
cross_refs:                               # Opcional — enlaces a Cursos/, Auditorias/, Specs/
  - "[[Cursos/NombreCurso/INDEX|NombreCurso]]"
related:                                  # Opcional — entidades/conceptos relacionados en wiki/
  - "[[related_page]]"
---
```

---

## Concept (`wiki/concepts/`)

```yaml
---
title: "Nombre del Concepto"              # OBLIGATORIO
type: concept                             # OBLIGATORIO — siempre "concept"
created: YYYY-MM-DD                       # OBLIGATORIO
updated: YYYY-MM-DD                       # OBLIGATORIO
status: draft | compiled | archived       # OBLIGATORIO
aliases:                                  # Opcional
  - "Nombre alternativo"
tags:                                     # Opcional — formato multilínea
  - "#dominio/subdominio"
sources:                                  # Opcional — sources en wiki/sources/
  - "[[source_name]]"
cross_refs:                               # Opcional — enlaces a Cursos/, Auditorias/, Specs/
  - "[[Cursos/NombreCurso/INDEX|NombreCurso]]"
related:                                  # Opcional — conceptos/entidades relacionados
  - "[[related_page]]"
---
```

---

## Source (`wiki/sources/`)

```yaml
---
title: "Título de la Fuente"              # OBLIGATORIO
type: source                              # OBLIGATORIO — siempre "source"
source_type: paper | article | transcript | repo | research | clipping | doc  # OBLIGATORIO
original_path: "raw/papers/file.pdf"      # OBLIGATORIO — ruta relativa al archivo en raw/
created: YYYY-MM-DD                       # OBLIGATORIO
updated: YYYY-MM-DD                       # OBLIGATORIO
status: draft | compiled | archived       # OBLIGATORIO
tags:                                     # Opcional — formato multilínea
  - "#dominio/subdominio"
key_entities:                             # OBLIGATORIO — entidades extraídas como wikilinks
  - "[[entity_name]]"
key_concepts:                             # OBLIGATORIO — conceptos extraídos como wikilinks
  - "[[concept_name]]"
cross_refs:                               # Opcional — enlaces a capas externas
  - "[[Cursos/NombreCurso/INDEX|NombreCurso]]"
---
```

---

## Synthesis (`wiki/syntheses/`)

```yaml
---
title: "Título de la Síntesis"            # OBLIGATORIO
type: synthesis                           # OBLIGATORIO — siempre "synthesis"
created: YYYY-MM-DD                       # OBLIGATORIO
updated: YYYY-MM-DD                       # OBLIGATORIO
status: draft | compiled | archived       # OBLIGATORIO
tags:                                     # Opcional — formato multilínea
  - "#synthesis/dominio"
sources:                                  # OBLIGATORIO — fuentes que se cruzaron
  - "[[source_or_concept_1]]"
  - "[[source_or_concept_2]]"
cross_refs:                               # Opcional
  - "[[Cursos/NombreCurso/INDEX|NombreCurso]]"
related:                                  # Opcional
  - "[[related_page]]"
---
```

---

## Reglas Generales

1. **Delimitadores:** El frontmatter DEBE estar entre `---` al inicio del archivo.
2. **Tipos válidos:** `project`, `entity`, `concept`, `source`, `synthesis` (también `index` y `log` para archivos de control).
3. **Status válidos:** `draft` (en progreso), `compiled` (completo), `archived` (obsoleto).
4. **Fechas:** Formato ISO 8601: `YYYY-MM-DD`.
5. **Arrays vacíos:** Usar `[]` para arrays sin elementos, no omitir el campo si es requerido.
6. **Tags:** Siempre como lista YAML multilínea con `#` y jerarquía `/` (ej. `- "#ai/speech"`).
7. **Wikilinks en frontmatter:** Usar formato `"[[nombre]]"` (con comillas).
8. **Separación de capas:** Enlaces a `Cursos/`, `Auditorias/`, `Specs/`, `Docs/` van en `cross_refs:`, NUNCA en `sources:`.
