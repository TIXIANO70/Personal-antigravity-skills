# Esquema de YAML Frontmatter

Este documento define el esquema exacto del frontmatter YAML para cada tipo de archivo generado por el curso.

---

## 1. Módulo de Lección (archivos `NN_Nombre_Modulo.md`)

### Campos Requeridos

| Campo | Tipo | Descripción | Ejemplo |
|---|---|---|---|
| `title` | string | Título completo del módulo con número | `"Módulo 3: El Sistema de Middleware"` |
| `tags` | list[string] | Tags para búsqueda en Obsidian | `[curso, middleware, arquitectura]` |
| `nivel` | enum | Nivel de dificultad del módulo | `basico` \| `intermedio` \| `avanzado` |
| `modulo_numero` | integer | Número secuencial del módulo | `3` |
| `modulo_anterior` | string \| null | Wikilink al módulo previo | `"[[02_Sistema_de_Rutas]]"` |
| `modulo_siguiente` | string \| null | Wikilink al módulo siguiente | `"[[04_Manejo_de_Errores]]"` |
| `proyecto` | string | Nombre del repositorio analizado | `"express-framework"` |
| `fecha_creacion` | date | Fecha de generación (YYYY-MM-DD) | `2025-01-15` |
| `estado` | enum | Estado del módulo | `completo` |

### Campos Opcionales

| Campo | Tipo | Descripción | Ejemplo |
|---|---|---|---|
| `archivos_clave` | list[string] | Archivos del repo que cubre este módulo | `["lib/router/index.js", "lib/router/layer.js"]` |
| `conceptos` | list[string] | Conceptos principales cubiertos | `["middleware", "next()", "error handling"]` |
| `tiempo_estimado` | string | Tiempo estimado para completar | `"45 minutos"` |
| `prerequisitos` | list[string] | Conocimientos previos necesarios | `["JavaScript básico", "HTTP"]` |

### Ejemplo Completo

```yaml
---
title: "Módulo 3: El Sistema de Middleware"
tags:
  - curso
  - middleware
  - arquitectura
  - nivel-intermedio
nivel: intermedio
modulo_numero: 3
modulo_anterior: "[[02_Sistema_de_Rutas]]"
modulo_siguiente: "[[04_Manejo_de_Errores]]"
proyecto: "express-framework"
fecha_creacion: 2025-01-15
estado: completo
archivos_clave:
  - "lib/router/index.js"
  - "lib/router/layer.js"
conceptos:
  - "middleware pattern"
  - "función next()"
  - "order of execution"
tiempo_estimado: "45 minutos"
---
```

---

## 2. INDEX.md (Índice del Curso)

```yaml
---
title: "Curso: Nombre del Proyecto"
tags:
  - curso
  - indice
  - nombre-proyecto
tipo: indice
proyecto: "nombre-del-repositorio"
total_modulos: 8
nivel_general: "basico a avanzado"
fecha_creacion: 2025-01-15
---
```

---

## 3. README.md (Introducción del Curso)

```yaml
---
title: "README - Curso: Nombre del Proyecto"
tags:
  - curso
  - readme
  - nombre-proyecto
tipo: readme
proyecto: "nombre-del-repositorio"
descripcion: "Breve descripción del curso y su objetivo"
fecha_creacion: 2025-01-15
---
```

---

## Convenciones de Nomenclatura de Archivos

| Tipo | Patrón | Ejemplo |
|---|---|---|
| Módulo | `NN_Nombre_Del_Modulo.md` | `03_Sistema_de_Middleware.md` |
| Índice | `INDEX.md` | `INDEX.md` |
| README | `README.md` | `README.md` |

> **Reglas de nombrado:**
> - `NN` = número de módulo con cero a la izquierda (01, 02, ..., 15).
> - Usar `_` (guión bajo) para separar palabras en el nombre del archivo.
> - Primera letra de cada palabra en mayúscula (Title_Case).
> - Sin acentos ni caracteres especiales en nombres de archivo.
> - El nombre del archivo debe derivarse del título del módulo.
