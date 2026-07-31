# Ejemplo de Hallazgo Individual

Este archivo muestra la estructura de un hallazgo bien documentado. Úsalo como plantilla interna al generar reportes.

---

## Estructura de un Hallazgo

```markdown
### [emoji_severidad] [Severidad]: [Título descriptivo del hallazgo]

- **Archivo:** `ruta/al/archivo.ext` (líneas XX-YY)
- **Descripción:** Explicación clara y concisa del problema detectado. Debe ser comprensible sin necesidad de ver el código.
- **Impacto:** Qué consecuencias tiene este problema en producción, seguridad, rendimiento o mantenibilidad.
- **Referencia:** CWE-XXX (Nombre) / OWASP AXX:2021 *(solo si aplica al eje de seguridad)*

**Código problemático:**
[bloque de código con el fragmento afectado, indicando archivo y líneas]

**Sugerencia:**
Explicación narrativa de cómo abordar el problema, seguida opcionalmente de un bloque de código ilustrativo cuando aporte claridad.
```

---

## Ejemplo Completo: Hallazgo Crítico de Seguridad

### 🔴 Crítico: SQL Injection (Inyección SQL) en búsqueda de productos

- **Archivo:** `src/repositories/productRepository.ts` (líneas 42-47)
- **Descripción:** La función `searchProducts()` construye una query SQL concatenando directamente el parámetro de búsqueda del usuario sin sanitización ni uso de prepared statements (sentencias preparadas). Esto permite que un atacante inyecte SQL arbitrario.
- **Impacto:** Un atacante puede extraer datos de cualquier tabla, modificar registros, eliminar datos o, dependiendo de la configuración del servidor de base de datos, ejecutar comandos del sistema operativo.
- **Referencia:** CWE-89 (Improper Neutralization of Special Elements used in an SQL Command) / OWASP A03:2021 — Injection (Inyección)

**Código problemático:**
```typescript
// src/repositories/productRepository.ts — líneas 42-47
async searchProducts(term: string): Promise<Product[]> {
  // ❌ VULNERABLE: concatenación directa de input del usuario
  const sql = `SELECT * FROM products WHERE name LIKE '%${term}%' OR description LIKE '%${term}%'`;
  const result = await this.pool.query(sql);
  return result.rows;
}
```

**Sugerencia:** Reemplazar la concatenación de strings con parameterized queries (consultas parametrizadas). La librería `pg` de Node.js soporta esto nativamente con placeholders `$1`, `$2`, etc.:

```typescript
async searchProducts(term: string): Promise<Product[]> {
  // ✅ SEGURO: parámetro preparado
  const sql = 'SELECT * FROM products WHERE name LIKE $1 OR description LIKE $1';
  const result = await this.pool.query(sql, [`%${term}%`]);
  return result.rows;
}
```

Adicionalmente, considerar implementar una capa de validación de input en el controlador que limite los caracteres permitidos en el término de búsqueda (por ejemplo, solo alfanuméricos y espacios).

---

## Ejemplo Completo: Hallazgo Medio de Calidad

### 🟡 Medio: Función con complejidad ciclomática excesiva

- **Archivo:** `src/services/pricingService.ts` (líneas 88-145)
- **Descripción:** La función `calculateDiscount()` tiene una complejidad ciclomática estimada de 18 (más de 12 branches con `if/else` anidados). La función maneja 6 tipos de descuento diferentes con lógica entrelazada.
- **Impacto:** Alta dificultad para entender, testear y mantener. Cada nuevo tipo de descuento incrementa la complejidad exponencialmente. Alto riesgo de introducir bugs al modificar.

**Sugerencia:** Aplicar el Strategy Pattern (Patrón Estrategia) — extraer cada tipo de descuento a su propia clase/función con una interfaz común. Esto convierte los branches en polimorfismo, haciendo la función principal trivial de leer y cada estrategia trivial de testear de forma aislada.

---

## Ejemplo Completo: Hallazgo Bajo de Calidad

### 🟢 Bajo: Imports no utilizados

- **Archivos afectados:** 5 archivos (ver lista abajo)
  - `src/controllers/authController.ts` — `import { Logger }` (no usado)
  - `src/services/emailService.ts` — `import path from 'path'` (no usado)
  - `src/utils/validators.ts` — `import { Request }` (no usado)
  - `src/middleware/cors.ts` — `import { NextFunction }` (no usado)
  - `src/models/order.ts` — `import { v4 }` (no usado)
- **Descripción:** Se encontraron imports que no se utilizan en ninguna parte del archivo.
- **Impacto:** Ruido visual, potencial confusión sobre las dependencias reales del módulo. Impacto mínimo en rendimiento (tree-shaking los elimina en build).

**Sugerencia:** Configurar una regla de ESLint (`no-unused-imports` o `@typescript-eslint/no-unused-vars`) para detectarlos automáticamente en el pipeline de CI.
