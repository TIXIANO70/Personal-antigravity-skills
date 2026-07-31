# Formato Obsidian para Reportes de Auditoría

Guía de formato específica para generar reportes de auditoría compatibles con Obsidian.

---

## 1. YAML Frontmatter para Auditorías

Cada reporte de auditoría DEBE incluir un bloque YAML frontmatter con el siguiente esquema:

```yaml
---
title: "Auditoría de Seguridad — MiProyecto v2.1"
tags:
  - auditoria
  - seguridad
  - code-review
tipo: auditoria
proyecto: mi-proyecto
fecha_auditoria: 2026-06-30
score_global: 7.2
ejes_analizados:
  - seguridad
  - arquitectura
  - rendimiento
  - mantenibilidad
  - errores_logicos
severidades:
  critico: 2
  alto: 5
  medio: 8
  bajo: 3
archivos_analizados: 42
estado: completado  # completado | en_progreso | pendiente_revision
---
```

### Descripción de campos

| Campo                | Tipo       | Requerido | Descripción                                                    |
| -------------------- | ---------- | --------- | -------------------------------------------------------------- |
| `title`              | string     | ✅         | Título descriptivo de la auditoría                             |
| `tags`               | list       | ✅         | Etiquetas para búsqueda y filtrado en Obsidian                 |
| `tipo`               | string     | ✅         | Siempre `auditoria`                                            |
| `proyecto`           | string     | ✅         | Nombre o slug del proyecto auditado                            |
| `fecha_auditoria`    | date       | ✅         | Fecha de ejecución (formato ISO 8601: `YYYY-MM-DD`)            |
| `score_global`       | float      | ✅         | Puntuación global de 0 a 10                                    |
| `ejes_analizados`    | list       | ✅         | Lista de ejes/dimensiones evaluados                            |
| `severidades`        | object     | ✅         | Conteo de hallazgos por nivel de severidad                     |
| `archivos_analizados`| integer    | ✅         | Número total de archivos revisados                             |
| `estado`             | string     | ✅         | Estado actual: `completado`, `en_progreso`, `pendiente_revision` |

---

## 2. Callouts de Severidad

Cada nivel de severidad se mapea a un callout nativo de Obsidian para máxima legibilidad visual:

| Severidad     | Emoji | Callout Obsidian  | Uso                                                  |
| ------------- | ----- | ----------------- | ---------------------------------------------------- |
| 🔴 Crítico    | 🔴    | `> [!danger]`     | Vulnerabilidades explotables, fallos de seguridad graves |
| 🟠 Alto       | 🟠    | `> [!warning]`    | Riesgos significativos, malas prácticas de alto impacto  |
| 🟡 Medio      | 🟡    | `> [!note]`       | Problemas moderados, deuda técnica considerable          |
| 🟢 Bajo       | 🟢    | `> [!tip]`        | Sugerencias de mejora, optimizaciones menores            |

### Ejemplos de uso

#### 🔴 Crítico

```markdown
> [!danger] 🔴 Crítico — Inyección SQL en módulo de autenticación
> **Archivo:** `src/auth/login.py` (líneas 45-52)
> **CWE:** CWE-89
>
> Se detectó concatenación directa de entrada del usuario en consultas SQL sin sanitización.
>
> ```python
> # ❌ Código vulnerable
> query = f"SELECT * FROM users WHERE username = '{username}'"
> ```
>
> **Recomendación:**
> ```python
> # ✅ Código corregido
> cursor.execute("SELECT * FROM users WHERE username = %s", (username,))
> ```
```

#### 🟠 Alto

```markdown
> [!warning] 🟠 Alto — Secretos hardcodeados en código fuente
> **Archivo:** `config/settings.py` (línea 12)
>
> API keys y contraseñas están embebidas directamente en el código fuente.
>
> **Recomendación:** Migrar a variables de entorno o un gestor de secretos.
```

#### 🟡 Medio

```markdown
> [!note] 🟡 Medio — Función con complejidad ciclomática excesiva
> **Archivo:** `core/processor.py` (líneas 120-210)
> **Complejidad:** 25 (umbral recomendado: ≤10)
>
> La función `process_data()` tiene demasiadas ramas condicionales, dificultando el testing y mantenimiento.
>
> **Recomendación:** Refactorizar en subfunciones con responsabilidad única.
```

#### 🟢 Bajo

```markdown
> [!tip] 🟢 Bajo — Imports no utilizados
> **Archivos:** `utils/helpers.py`, `models/user.py`
>
> Se encontraron módulos importados que no se utilizan en el código.
>
> **Recomendación:** Eliminar imports innecesarios o configurar un linter automático.
```

---

## 3. Plantilla de Hallazgo (Finding Template)

Cada hallazgo individual DEBE seguir esta estructura como callout anidado:

```markdown
> [!danger|warning|note|tip] EMOJI SEVERIDAD — Título descriptivo del hallazgo
> **ID:** HAL-001
> **Archivo(s):** `ruta/al/archivo.ext` (líneas XX-YY)
> **Categoría:** Seguridad | Arquitectura | Rendimiento | Mantenibilidad | Lógica
> **CWE/OWASP:** CWE-XXX / OWASP A01:2021 *(si aplica)*
> **Esfuerzo de corrección:** 🟢 Bajo | 🟡 Medio | 🟠 Alto
>
> ### Descripción
> Explicación clara y concisa del problema encontrado.
>
> ### Evidencia
> ```lenguaje
> // Fragmento de código problemático
> ```
>
> ### Impacto
> Descripción del impacto potencial en el sistema.
>
> ### Recomendación
> ```lenguaje
> // Código corregido o enfoque sugerido
> ```
>
> ### Referencias
> - [[enlace_a_recurso_interno]]
> - [Recurso externo](https://ejemplo.com)
```

### Ejemplo completo

```markdown
> [!danger] 🔴 Crítico — Path Traversal en descarga de archivos
> **ID:** HAL-003
> **Archivo(s):** `api/download.js` (líneas 34-41)
> **Categoría:** Seguridad
> **CWE/OWASP:** CWE-22 / OWASP A01:2021
> **Esfuerzo de corrección:** 🟡 Medio
>
> ### Descripción
> El endpoint de descarga no valida la ruta solicitada, permitiendo acceso a archivos
> fuera del directorio permitido mediante secuencias `../`.
>
> ### Evidencia
> ```javascript
> app.get('/download', (req, res) => {
>   const filePath = path.join(uploadsDir, req.query.file); // ❌ Sin validación
>   res.sendFile(filePath);
> });
> ```
>
> ### Impacto
> Un atacante podría leer archivos sensibles del servidor como `/etc/passwd`
> o archivos de configuración con credenciales.
>
> ### Recomendación
> ```javascript
> app.get('/download', (req, res) => {
>   const fileName = path.basename(req.query.file); // ✅ Sanitización
>   const filePath = path.join(uploadsDir, fileName);
>   if (!filePath.startsWith(uploadsDir)) {
>     return res.status(403).send('Acceso denegado');
>   }
>   res.sendFile(filePath);
> });
> ```
>
> ### Referencias
> - [[01_Seguridad#Path Traversal]]
> - [OWASP Path Traversal](https://owasp.org/www-community/attacks/Path_Traversal)
```

---

## 4. Visualización del Scorecard

Utilizar barras de progreso con emojis para representar puntuaciones de cada eje de forma visual e intuitiva.

### Escala de colores

| Rango     | Representación | Significado        |
| --------- | -------------- | ------------------ |
| 9-10      | 🟩             | Excelente          |
| 7-8       | 🟩             | Bueno              |
| 5-6       | 🟨             | Aceptable / Medio  |
| 3-4       | 🟧             | Deficiente         |
| 0-2       | 🟥             | Crítico            |
| (vacío)   | ⬜             | Sin puntuar        |

### Formato de barra

```
EMOJI_LLENOS + EMOJI_VACÍOS  PUNTUACIÓN/10
```

### Ejemplo de Scorecard completo

```markdown
## 📊 Scorecard de Auditoría

| Eje               | Puntuación | Barra                          |
| ----------------- | ---------- | ------------------------------ |
| 🔒 Seguridad      | 4/10       | 🟧🟧🟧🟧⬜⬜⬜⬜⬜⬜ |
| 🏗️ Arquitectura   | 7/10       | 🟩🟩🟩🟩🟩🟩🟩⬜⬜⬜ |
| ⚡ Rendimiento    | 6/10       | 🟩🟩🟩🟩🟩🟨⬜⬜⬜⬜ |
| 🧹 Mantenibilidad | 8/10       | 🟩🟩🟩🟩🟩🟩🟩🟩⬜⬜ |
| 🧠 Lógica         | 9/10       | 🟩🟩🟩🟩🟩🟩🟩🟩🟩⬜ |
| **🎯 Global**     | **6.8/10** | 🟩🟩🟩🟩🟩🟨🟨⬜⬜⬜ |
```

### Reglas de construcción

1. Redondear la puntuación al entero más cercano para la cantidad de bloques llenos.
2. Usar el color correspondiente al rango de la puntuación (ver tabla de escala).
3. Si la puntuación está en el límite entre dos colores (ej: 6.5), usar el color del rango inferior para los bloques que excedan ese rango. Ejemplo para 6/10: `🟩🟩🟩🟩🟩🟨⬜⬜⬜⬜` (5 verdes + 1 amarillo).
4. El total siempre suma 10 bloques.

---

## 5. Diagramas Mermaid

Obsidian soporta diagramas Mermaid nativamente. Usar para visualizar arquitectura, dependencias y distribución de severidades.

### 5.1 Diagrama de Arquitectura

```markdown
```mermaid
graph TD
    A["🌐 Cliente"] --> B["⚙️ API Gateway"]
    B --> C["🔐 Auth Service"]
    B --> D["📦 Core Service"]
    D --> E["🗄️ Base de Datos"]
    D --> F["📁 File Storage"]
    C --> E

    style A fill:#4CAF50,color:#fff
    style B fill:#2196F3,color:#fff
    style C fill:#f44336,color:#fff
    style D fill:#FF9800,color:#fff
    style E fill:#9C27B0,color:#fff
    style F fill:#607D8B,color:#fff
`` `
```

### 5.2 Grafo de Dependencias

```markdown
```mermaid
graph LR
    A["auth.py"] --> B["database.py"]
    A --> C["crypto.py"]
    D["api.py"] --> A
    D --> E["validators.py"]
    E --> F["schemas.py"]
    B --> G["config.py"]
    C --> G

    style A fill:#f44336,color:#fff
    style D fill:#FF9800,color:#fff
    style G fill:#4CAF50,color:#fff
`` `
```

> [!tip] Consejo
> Resaltar en rojo los módulos con hallazgos críticos, naranja para altos, y verde para los que pasaron la auditoría sin problemas.

### 5.3 Gráfico de Severidades (Pie Chart)

```markdown
```mermaid
pie title Distribución de Hallazgos por Severidad
    "🔴 Crítico" : 2
    "🟠 Alto" : 5
    "🟡 Medio" : 8
    "🟢 Bajo" : 3
`` `
```

### 5.4 Timeline de Hallazgos

```markdown
```mermaid
timeline
    title Línea de Tiempo de Hallazgos
    section Seguridad
        SQL Injection : HAL-001 : Crítico
        Path Traversal : HAL-003 : Crítico
        Secretos hardcodeados : HAL-005 : Alto
    section Arquitectura
        Acoplamiento excesivo : HAL-007 : Medio
        Dependencias circulares : HAL-008 : Alto
    section Rendimiento
        Consultas N+1 : HAL-010 : Alto
`` `
```

---

## 6. Tabla de Navegación

Incluir al inicio del reporte índice (o `00_Indice.md`) una tabla de navegación adaptada a los módulos de auditoría:

```markdown
## 🗂️ Módulos de Auditoría

| #  | Módulo              | Archivo                                   | Score  | Hallazgos | Estado |
| -- | ------------------- | ----------------------------------------- | ------ | --------- | ------ |
| 00 | Índice              | [[00_Indice]]                             | —      | —         | ✅      |
| 01 | Seguridad           | [[01_Seguridad]]                          | 4/10   | 🔴2 🟠3  | ✅      |
| 02 | Arquitectura        | [[02_Arquitectura]]                       | 7/10   | 🟡2 🟢1  | ✅      |
| 03 | Rendimiento         | [[03_Rendimiento]]                        | 6/10   | 🟠1 🟡3  | ✅      |
| 04 | Mantenibilidad      | [[04_Mantenibilidad]]                     | 8/10   | 🟡1 🟢2  | ✅      |
| 05 | Errores Lógicos     | [[05_Errores_Logicos]]                    | 9/10   | 🟢1      | ✅      |
| 06 | Resumen Ejecutivo   | [[06_Resumen_Ejecutivo]]                  | 6.8/10 | 18 total  | ✅      |
```

### Reglas de la tabla de navegación

- La columna **Score** refleja la puntuación del eje correspondiente.
- La columna **Hallazgos** muestra un resumen compacto con emojis de severidad y conteo.
- La columna **Estado** indica: ✅ completado, 🔄 en progreso, ⏳ pendiente.
- Los wikilinks deben coincidir exactamente con los nombres de archivo (sin extensión `.md`).

---

## 7. Reglas de Wikilinks

### Convenciones generales

1. **Usar wikilinks** (`[[nota]]`) para enlaces internos entre notas de la auditoría.
2. **No incluir la extensión** `.md` en los wikilinks: `[[01_Seguridad]]` ✅, no `[[01_Seguridad.md]]` ❌.
3. **Alias para legibilidad**: Usar `[[nombre_archivo|Texto visible]]` cuando el nombre de archivo no sea suficientemente descriptivo.

### Enlaces entre hallazgos y módulos

```markdown
<!-- Desde un hallazgo hacia su módulo -->
Hallazgo detallado en [[01_Seguridad#SQL Injection]]

<!-- Desde el índice hacia un módulo -->
Ver análisis completo en [[03_Rendimiento|Módulo de Rendimiento]]

<!-- Referencia cruzada entre hallazgos -->
Este hallazgo está relacionado con [[01_Seguridad#Secretos Hardcodeados|HAL-005]]
```

### Enlaces a secciones específicas

```markdown
<!-- Enlace a una sección dentro de la misma nota -->
Ver [[#Recomendaciones Generales]]

<!-- Enlace a una sección en otra nota -->
Consultar [[06_Resumen_Ejecutivo#Plan de Remediación]]
```

### Tags recomendados

Usar tags para clasificación rápida en Obsidian:

```markdown
#auditoria #seguridad #critico #hal-001
#auditoria #arquitectura #medio #hal-007
```

---

## 8. Convención de Nombres de Archivo

### Formato

```
NN_Nombre_Eje.md
```

Donde:
- **`NN`**: Número de dos dígitos que indica el orden del módulo (00-99).
- **`Nombre_Eje`**: Nombre descriptivo del eje o sección, en `PascalCase` con guiones bajos como separador de palabras.
- **`.md`**: Extensión Markdown obligatoria.

### Estructura estándar de archivos

| Archivo                     | Contenido                                           |
| --------------------------- | --------------------------------------------------- |
| `00_Indice.md`              | Índice general, scorecard, tabla de navegación       |
| `01_Seguridad.md`           | Hallazgos de seguridad (OWASP, CWE)                 |
| `02_Arquitectura.md`        | Análisis de diseño, patrones, acoplamiento           |
| `03_Rendimiento.md`         | Problemas de performance, consultas, memoria         |
| `04_Mantenibilidad.md`      | Code smells, complejidad, cobertura de tests         |
| `05_Errores_Logicos.md`     | Bugs lógicos, race conditions, edge cases            |
| `06_Resumen_Ejecutivo.md`   | Resumen para stakeholders, plan de remediación       |

### Reglas de nombrado

1. **Siempre iniciar con número de dos dígitos** para garantizar orden correcto en el explorador de archivos.
2. **No usar espacios** — sustituir por guiones bajos (`_`).
3. **No usar caracteres especiales** — evitar acentos, eñes y símbolos en nombres de archivo.
4. **Mantener consistencia** — si un proyecto usa un esquema de numeración, respetarlo.
5. **Archivos auxiliares** (si se necesitan) usar prefijo `99_`: `99_Anexo_Configuracion.md`.

### Ejemplo de estructura de vault

```
📁 auditorias/
└── 📁 mi-proyecto_2026-06-30/
    ├── 00_Indice.md
    ├── 01_Seguridad.md
    ├── 02_Arquitectura.md
    ├── 03_Rendimiento.md
    ├── 04_Mantenibilidad.md
    ├── 05_Errores_Logicos.md
    └── 06_Resumen_Ejecutivo.md
```

---

## Notas Finales

- Todos los reportes generados deben ser **autocontenidos**: cualquier persona con acceso al vault puede entender la auditoría sin contexto externo.
- Priorizar la **claridad visual**: usar callouts, tablas y diagramas en lugar de párrafos extensos.
- Mantener un **tono profesional pero accesible**: evitar jerga innecesaria y explicar términos técnicos cuando sea relevante.
- Los diagramas Mermaid deben usar **comillas en etiquetas** que contengan caracteres especiales para evitar errores de sintaxis.
