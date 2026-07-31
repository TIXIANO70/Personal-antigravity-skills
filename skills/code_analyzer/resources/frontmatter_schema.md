# Esquema de YAML Frontmatter para Auditorías

Esquema del frontmatter YAML para archivos generados por el Code Analyzer en modo Obsidian.

---

## 1. INDEX.md — Dashboard de Auditoría

El archivo `INDEX.md` actúa como punto de entrada y dashboard central de la auditoría. Agrega métricas globales y enlaza a los módulos por eje.

### Esquema

| Campo | Tipo | Requerido | Descripción |
|-------|------|-----------|-------------|
| `title` | string | ✅ | Título descriptivo de la auditoría |
| `tags` | list[string] | ✅ | Tags para búsqueda en Obsidian |
| `tipo` | string | ✅ | Siempre `"auditoria-dashboard"` |
| `proyecto` | string | ✅ | Nombre del proyecto auditado |
| `fecha_auditoria` | string (ISO 8601) | ✅ | Fecha de ejecución de la auditoría |
| `score_global` | float | ✅ | Score ponderado global (1.0 – 10.0) |
| `total_hallazgos` | integer | ✅ | Número total de hallazgos encontrados |
| `severidades` | object | ✅ | Conteo por nivel de severidad |
| `severidades.critico` | integer | ✅ | Cantidad de hallazgos críticos |
| `severidades.alto` | integer | ✅ | Cantidad de hallazgos altos |
| `severidades.medio` | integer | ✅ | Cantidad de hallazgos medios |
| `severidades.bajo` | integer | ✅ | Cantidad de hallazgos bajos |
| `ejes_analizados` | list[string] | ✅ | Lista de ejes incluidos en el análisis |
| `archivos_analizados` | integer | ✅ | Cantidad de archivos de código analizados |
| `estado` | string | ✅ | Estado de la auditoría: `"completo"`, `"parcial"` o `"en-progreso"` |

### Ejemplo Completo

```yaml
---
title: "Auditoría de Código — Mi Proyecto API"
tags:
  - auditoria
  - code-review
  - mi-proyecto-api
tipo: auditoria-dashboard
proyecto: mi-proyecto-api
fecha_auditoria: "2026-06-30"
score_global: 6.45
total_hallazgos: 23
severidades:
  critico: 2
  alto: 5
  medio: 11
  bajo: 5
ejes_analizados:
  - Seguridad
  - Rendimiento
  - Arquitectura
  - Calidad
  - Testing
  - Dependencias
archivos_analizados: 47
estado: completo
---
```

---

## 2. Módulo por Eje (e.g. `01_Seguridad.md`)

Cada eje de análisis genera un módulo independiente con su propio score, hallazgos y navegación secuencial.

### Esquema

| Campo | Tipo | Requerido | Descripción |
|-------|------|-----------|-------------|
| `title` | string | ✅ | Título del eje analizado |
| `tags` | list[string] | ✅ | Tags para búsqueda en Obsidian |
| `tipo` | string | ✅ | Siempre `"auditoria-eje"` |
| `eje` | string | ✅ | Nombre del eje: `"Seguridad"`, `"Rendimiento"`, `"Arquitectura"`, `"Calidad"`, `"Testing"`, `"Dependencias"` |
| `proyecto` | string | ✅ | Nombre del proyecto auditado |
| `score_eje` | float | ✅ | Score del eje (1.0 – 10.0) |
| `hallazgos_count` | integer | ✅ | Cantidad de hallazgos en este eje |
| `severidades` | object | ✅ | Conteo por nivel de severidad dentro del eje |
| `severidades.critico` | integer | ✅ | Cantidad de hallazgos críticos |
| `severidades.alto` | integer | ✅ | Cantidad de hallazgos altos |
| `severidades.medio` | integer | ✅ | Cantidad de hallazgos medios |
| `severidades.bajo` | integer | ✅ | Cantidad de hallazgos bajos |
| `modulo_anterior` | string \| null | ✅ | Nombre del archivo del módulo anterior (null si es el primero) |
| `modulo_siguiente` | string \| null | ✅ | Nombre del archivo del módulo siguiente (null si es el último) |
| `estado` | string | ✅ | Estado del análisis del eje: `"completo"` o `"parcial"` |

### Ejemplo Completo

```yaml
---
title: "Seguridad — Mi Proyecto API"
tags:
  - auditoria
  - seguridad
  - mi-proyecto-api
tipo: auditoria-eje
eje: Seguridad
proyecto: mi-proyecto-api
score_eje: 2.50
hallazgos_count: 6
severidades:
  critico: 1
  alto: 2
  medio: 3
  bajo: 0
modulo_anterior: null
modulo_siguiente: "02_Rendimiento.md"
estado: completo
---
```

### Ejemplo — Módulo Intermedio

```yaml
---
title: "Arquitectura — Mi Proyecto API"
tags:
  - auditoria
  - arquitectura
  - mi-proyecto-api
tipo: auditoria-eje
eje: Arquitectura
proyecto: mi-proyecto-api
score_eje: 7.00
hallazgos_count: 4
severidades:
  critico: 0
  alto: 1
  medio: 3
  bajo: 0
modulo_anterior: "02_Rendimiento.md"
modulo_siguiente: "04_Calidad.md"
estado: completo
---
```

### Ejemplo — Último Módulo

```yaml
---
title: "Dependencias — Mi Proyecto API"
tags:
  - auditoria
  - dependencias
  - mi-proyecto-api
tipo: auditoria-eje
eje: Dependencias
proyecto: mi-proyecto-api
score_eje: 9.00
hallazgos_count: 1
severidades:
  critico: 0
  alto: 0
  medio: 0
  bajo: 1
modulo_anterior: "05_Testing.md"
modulo_siguiente: null
estado: completo
---
```

---

## 3. Reporte Estándar (archivo único)

Para análisis que no requieren la estructura modular por ejes, se genera un reporte consolidado en un solo archivo.

### Esquema

| Campo | Tipo | Requerido | Descripción |
|-------|------|-----------|-------------|
| `title` | string | ✅ | Título del reporte de auditoría |
| `tags` | list[string] | ✅ | Tags para búsqueda en Obsidian |
| `tipo` | string | ✅ | Siempre `"auditoria-reporte"` |
| `proyecto` | string | ✅ | Nombre del proyecto auditado |
| `score_global` | float | ✅ | Score ponderado global (1.0 – 10.0) |
| `total_hallazgos` | integer | ✅ | Número total de hallazgos encontrados |
| `archivos_analizados` | integer | ✅ | Cantidad de archivos de código analizados |
| `estado` | string | ✅ | Estado de la auditoría: `"completo"`, `"parcial"` o `"en-progreso"` |

### Ejemplo Completo

```yaml
---
title: "Reporte de Auditoría — Mi Proyecto API"
tags:
  - auditoria
  - code-review
  - reporte
  - mi-proyecto-api
tipo: auditoria-reporte
proyecto: mi-proyecto-api
score_global: 6.45
total_hallazgos: 23
archivos_analizados: 47
estado: completo
---
```

---

## Notas de Uso

- **Todos los campos son requeridos** salvo que se indique lo contrario. Los campos opcionales se marcan como `null` cuando no aplican.
- **Los scores** usan un decimal (e.g., `6.45`, `2.50`, `10.0`) y están en el rango `[1.0, 10.0]`.
- **El campo `tipo`** es el discriminador principal que permite a Obsidian (vía Dataview o templates) identificar y filtrar los diferentes tipos de archivos de auditoría.
- **Los tags** siempre incluyen `auditoria` como tag base, más el nombre del proyecto y tags específicos del contexto.
- **La navegación entre módulos** (`modulo_anterior` / `modulo_siguiente`) usa nombres de archivo relativos dentro del mismo directorio de auditoría.
