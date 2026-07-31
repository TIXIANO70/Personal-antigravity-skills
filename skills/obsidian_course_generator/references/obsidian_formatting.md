# Referencia Rápida: Formato Obsidian

Esta guía contiene la sintaxis exacta que el agente debe usar al generar módulos del curso. Consulta esta referencia para asegurar que el output sea 100% compatible con Obsidian.

---

## 1. YAML Frontmatter

Todo archivo `.md` del curso DEBE comenzar con frontmatter YAML válido:

```yaml
---
title: "Módulo N: Título Descriptivo"
tags:
  - curso
  - tag-tema-principal
  - nivel-basico | nivel-intermedio | nivel-avanzado
nivel: basico | intermedio | avanzado
modulo_numero: 1
modulo_anterior: "[[nombre_modulo_anterior]]"  # null para el primer módulo
modulo_siguiente: "[[nombre_modulo_siguiente]]"  # null para el último módulo
proyecto: "nombre-del-repositorio"
fecha_creacion: YYYY-MM-DD
estado: completo
---
```

> **Reglas:**
> - Los wikilinks dentro del frontmatter van entre comillas dobles.
> - `modulo_anterior` del primer módulo = `null`.
> - `modulo_siguiente` del último módulo = `null`.
> - Los tags deben ser en minúsculas, sin espacios (usar guiones).

---

## 2. Wikilinks

### Enlazar a otro módulo del curso
```markdown
[[02_Sistema_de_Rutas]]
[[04_Manejo_de_Errores]]
```

### Enlazar con texto alternativo (alias)
```markdown
[[02_Sistema_de_Rutas|el sistema de rutas]]
```

### Enlazar a una sección específica de otro módulo
```markdown
[[02_Sistema_de_Rutas#Implementación del Router]]
```

> **Reglas:**
> - Usar siempre el nombre exacto del archivo (sin extensión `.md`).
> - No usar rutas relativas ni absolutas, solo el nombre del archivo.
> - El nombre del archivo debe coincidir exactamente con el `title` simplificado.

---

## 3. Callouts

### Nota informativa
```markdown
> [!note] Título Opcional
> Contenido de la nota. Puede tener múltiples líneas.
> Cada línea debe comenzar con `> `.
```

### Tip / Consejo
```markdown
> [!tip] Buena Práctica
> Contenido del consejo.
```

### Advertencia
```markdown
> [!warning] Cuidado
> Contenido de la advertencia.
```

### Pregunta con respuesta colapsable (ideal para Spaced Repetition)
```markdown
> [!question]- ¿Pregunta de repaso?
> Respuesta oculta que se revela al hacer click.
> El guión `-` después del tipo hace que el callout inicie colapsado.
```

### Ejemplo
```markdown
> [!example] Ejemplo Práctico
> Contenido del ejemplo.
```

### Importante
```markdown
> [!important] Concepto Clave
> Contenido crítico.
```

### Callouts anidados
```markdown
> [!note] Nota externa
> Contenido de la nota.
> > [!tip] Tip anidado
> > Contenido del tip dentro de la nota.
```

> **Reglas:**
> - Siempre en español (tanto títulos como contenido).
> - El tipo de callout (`note`, `tip`, `warning`, etc.) NO se traduce (es sintaxis de Obsidian).
> - Para respuestas colapsables de spaced repetition, usar `> [!question]-` (con guión).
> - Para callouts abiertos por defecto, NO usar guión: `> [!note]`.

---

## 4. Bloques de Código

### Código con lenguaje especificado
~~~markdown
```javascript
function ejemplo() {
  return "hola";
}
```
~~~

### Código con título (nombre de archivo)
~~~markdown
```javascript title="lib/router/index.js"
// código aquí
```
~~~

> **Reglas:**
> - Siempre especificar el lenguaje para syntax highlighting.
> - Cuando el código viene del repositorio, incluir el path del archivo como comentario o título.
> - Indicar las líneas aproximadas del archivo original cuando sea relevante.

---

## 5. Diagramas Mermaid

### Flowchart
~~~markdown
```mermaid
flowchart TD
    A["Inicio"] --> B{"¿Condición?"}
    B -->|Sí| C["Acción A"]
    B -->|No| D["Acción B"]
    C --> E["Fin"]
    D --> E
```
~~~

### Diagrama de Secuencia
~~~markdown
```mermaid
sequenceDiagram
    participant C as Cliente
    participant S as Servidor
    participant DB as Base de Datos
    C->>S: GET /api/users
    S->>DB: SELECT * FROM users
    DB-->>S: Resultados
    S-->>C: JSON Response
```
~~~

### Diagrama de Clases
~~~markdown
```mermaid
classDiagram
    class Router {
        +stack: Layer[]
        +use(fn): void
        +route(path): Route
        +handle(req, res, done): void
    }
    class Layer {
        +path: string
        +handle: Function
        +route: Route | undefined
        +match(path): boolean
    }
    Router "1" --> "*" Layer
```
~~~

> **Reglas:**
> - Todos los textos dentro del diagrama DEBEN estar en español.
> - Siempre usar comillas dobles `["texto"]` para labels con caracteres especiales.
> - Evitar caracteres que rompan Mermaid: `(`, `)`, `<`, `>` sin escapar dentro de labels.
> - Usar `style` para colorear nodos clave cuando sea útil para la comprensión.

---

## 6. Tablas Markdown

```markdown
| Columna A | Columna B | Columna C |
|---|---|---|
| Dato 1 | Dato 2 | Dato 3 |
| Dato 4 | Dato 5 | Dato 6 |
```

> **Reglas:**
> - Usar tablas para comparativas, resúmenes rápidos, y matrices de decisión.
> - Mantener las celdas concisas — preferir bullet lists para contenido extenso.

---

## 7. Tabla de Navegación (pie de cada módulo)

Cada módulo DEBE terminar con esta tabla de navegación:

```markdown
## 🧭 Navegación

| ⬅️ Anterior | 📋 Índice | ➡️ Siguiente |
|---|---|---|
| [[modulo_anterior]] | [[INDEX]] | [[modulo_siguiente]] |
```

Para el primer módulo, reemplazar el enlace anterior con `—`.
Para el último módulo, reemplazar el enlace siguiente con `—`.
