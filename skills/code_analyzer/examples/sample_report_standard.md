# 🔍 Auditoría de Código: mi-api-rest

## Metadata

| Campo | Valor |
|---|---|
| **Fecha** | 2026-06-30 |
| **Proyecto** | mi-api-rest |
| **Stack** | Node.js 20, Express 4.18, TypeScript 5.3, PostgreSQL (pg), Jest |
| **Tipo** | Backend / API |
| **Archivos analizados** | 47 |
| **Complejidad** | Estándar |

---

## 📊 Scorecard

| Eje | Score | Estado |
|---|---|---|
| 🔒 Seguridad | 4.5/10 | 🟩🟩🟩🟩🟨⬜⬜⬜⬜⬜ |
| ⚡ Rendimiento | 6.8/10 | 🟩🟩🟩🟩🟩🟩🟨⬜⬜⬜ |
| 🏗️ Arquitectura | 7.2/10 | 🟩🟩🟩🟩🟩🟩🟩🟨⬜⬜ |
| 🧹 Calidad | 6.0/10 | 🟩🟩🟩🟩🟩🟩⬜⬜⬜⬜ |
| 🧪 Testing | 5.5/10 | 🟩🟩🟩🟩🟩🟨⬜⬜⬜⬜ |
| 📦 Dependencias | 7.8/10 | 🟩🟩🟩🟩🟩🟩🟩🟨⬜⬜ |
| **🎯 Global** | **6.1/10** | **🟩🟩🟩🟩🟩🟩🟨⬜⬜⬜** |

---

## 🎯 Resumen Ejecutivo

### Hallazgos Principales

El proyecto presenta **vulnerabilidades críticas en el eje de seguridad** que requieren atención inmediata, particularmente en la construcción de queries SQL y el manejo de secretos. La arquitectura es razonable pero tiene oportunidades de mejora en la separación de capas. El testing existe pero es insuficiente en cobertura de edge cases.

### Fortalezas
- Uso correcto de TypeScript con strict mode habilitado
- Estructura de directorios clara y convencional (`src/controllers`, `src/services`, `src/models`)
- Manejo de errores centralizado con middleware de Express
- CI/CD configurado con GitHub Actions

### Top 3 Prioridades
1. **Corregir SQL Injection** en `src/services/userService.ts` (Crítico)
2. **Remover secrets hardcodeados** en `src/config/database.ts` (Crítico)
3. **Agregar rate limiting** a endpoints públicos (Alto)

---

## 🔒 Seguridad

### 🔴 Crítico: SQL Injection (Inyección SQL) en UserService

- **Archivo:** `src/services/userService.ts` (líneas 34-38)
- **Descripción:** La función `findByEmail()` concatena input del usuario directamente en la query SQL sin sanitizar ni usar parámetros preparados.
- **Impacto:** Un atacante puede ejecutar queries SQL arbitrarias, acceder a datos de otros usuarios, modificar o eliminar registros, o escalar privilegios.
- **Referencia:** CWE-89 (SQL Injection) / OWASP A03:2021

**Código vulnerable:**
```typescript
// src/services/userService.ts — líneas 34-38
async findByEmail(email: string): Promise<User | null> {
  const query = `SELECT * FROM users WHERE email = '${email}'`;  // ❌ Inyección SQL
  const result = await this.db.query(query);
  return result.rows[0] || null;
}
```

**Sugerencia:** Usar parameterized queries (consultas parametrizadas) que es el estándar en la librería `pg`:
```typescript
async findByEmail(email: string): Promise<User | null> {
  const query = 'SELECT * FROM users WHERE email = $1';  // ✅ Parámetro preparado
  const result = await this.db.query(query, [email]);
  return result.rows[0] || null;
}
```

---

### 🔴 Crítico: Secrets Hardcodeados (Secretos en texto plano)

- **Archivo:** `src/config/database.ts` (líneas 5-8)
- **Descripción:** Las credenciales de la base de datos están hardcodeadas directamente en el código fuente, incluyendo el password de producción.
- **Impacto:** Cualquier persona con acceso al repositorio (incluyendo histórico de Git) puede obtener las credenciales de la base de datos.
- **Referencia:** CWE-259 (Use of Hard-coded Password) / OWASP A02:2021

**Sugerencia:** Usar variables de entorno con un archivo `.env` (excluido de Git vía `.gitignore`) y validarlas al iniciar la aplicación.

---

### 🟠 Alto: Ausencia de Rate Limiting (Limitación de tasa)

- **Archivo:** `src/app.ts` (configuración global)
- **Descripción:** No se encontró ningún middleware de rate limiting en la aplicación. Los endpoints de autenticación (`/auth/login`, `/auth/register`) son especialmente vulnerables.
- **Impacto:** Susceptible a ataques de fuerza bruta contra credenciales y a ataques de denegación de servicio (DoS).
- **Referencia:** CWE-307 (Improper Restriction of Excessive Authentication Attempts) / OWASP A07:2021

**Sugerencia:** Implementar `express-rate-limit` con configuración diferenciada para endpoints de autenticación (más restrictivo) y endpoints generales.

---

## ⚡ Rendimiento

### 🟠 Alto: N+1 Query en listado de pedidos

- **Archivo:** `src/services/orderService.ts` (líneas 22-30)
- **Descripción:** La función `getAllOrders()` ejecuta una query para obtener los pedidos y luego, dentro de un loop, ejecuta una query adicional por cada pedido para obtener sus items. Con 100 pedidos, esto genera 101 queries.
- **Impacto:** Latencia que crece linealmente con la cantidad de registros. En producción con volumen, puede degradar significativamente el tiempo de respuesta.

**Sugerencia:** Usar un JOIN o una query separada con `WHERE order_id IN (...)` para cargar todos los items en una sola consulta.

---

### 🟡 Medio: Ausencia de caché en endpoint de configuración

- **Archivo:** `src/controllers/configController.ts` (líneas 10-15)
- **Descripción:** El endpoint `GET /config` lee configuración de la base de datos en cada request. Esta configuración cambia rara vez (semanal o menos).
- **Impacto:** Carga innecesaria en la base de datos para datos que raramente cambian.

**Sugerencia:** Implementar caché en memoria con TTL (Time To Live) de 5-10 minutos para datos de configuración que cambian infrecuentemente.

---

## 🏗️ Arquitectura

### 🟡 Medio: Controller con lógica de negocio

- **Archivo:** `src/controllers/userController.ts` (líneas 45-78)
- **Descripción:** El controlador `updateUser` contiene validación de reglas de negocio, transformación de datos y lógica de notificación que debería residir en la capa de servicio.
- **Impacto:** Viola el Single Responsibility Principle (Principio de Responsabilidad Única). Dificulta testing unitario y reutilización de lógica.
- **Referencia:** SOLID — SRP

**Sugerencia:** Extraer la lógica de negocio a `UserService.updateUser()` y dejar el controlador solo como orquestador de request/response.

---

## 🧹 Calidad

### 🟡 Medio: Funciones excesivamente largas

- **Archivos afectados:**
  - `src/services/orderService.ts` → `processOrder()` — 120 líneas
  - `src/controllers/reportController.ts` → `generateReport()` — 95 líneas
- **Descripción:** Funciones que superan las 50 líneas indican oportunidades de extracción. Ambas funciones mezclan múltiples responsabilidades.
- **Impacto:** Baja legibilidad, difícil de testear, alta complejidad ciclomática.

**Sugerencia:** Descomponer en funciones auxiliares con nombres descriptivos que documenten la intención de cada paso.

---

### 🟢 Bajo: Naming inconsistente en variables booleanas

- **Archivos afectados:** Múltiples (encontrados 8 instancias)
- **Descripción:** Algunas variables booleanas no siguen la convención `is`/`has`/`should` (ej: `active` en vez de `isActive`, `admin` en vez de `isAdmin`).
- **Impacto:** Menor legibilidad al leer condicionales.

---

## 🧪 Testing

### 🟠 Alto: Sin tests para error paths (caminos de error)

- **Archivo:** `src/__tests__/` (directorio completo)
- **Descripción:** Los tests existentes solo cubren el "happy path" (camino exitoso). No se encontraron tests para: inputs inválidos, errores de base de datos, timeouts, ni edge cases.
- **Impacto:** Los errores en producción no son detectados antes del deploy. La aplicación puede fallar de formas inesperadas.

**Sugerencia:** Para cada test existente, agregar al menos: un test con input inválido, un test con error de dependencia (mock de DB fallida), y un test de boundary (valores límite).

---

## 📦 Dependencias

### 🟡 Medio: Dependencia `lodash` completa importada

- **Archivo:** `package.json` + múltiples imports
- **Descripción:** Se importa el paquete completo `lodash` (72KB minified) pero solo se usan 3 funciones (`get`, `merge`, `debounce`).
- **Impacto:** Bundle size innecesariamente grande.

**Sugerencia:** Reemplazar con imports específicos (`lodash.get`, `lodash.merge`) o con equivalentes nativos de ES2020+.

---

## 📈 Resumen Estadístico

| Severidad | Cantidad |
|---|---|
| 🔴 Crítico | 2 |
| 🟠 Alto | 3 |
| 🟡 Medio | 4 |
| 🟢 Bajo | 1 |
| **Total** | **10** |

### Distribución por Eje

| Eje | 🔴 | 🟠 | 🟡 | 🟢 | Total |
|---|---|---|---|---|---|
| 🔒 Seguridad | 2 | 1 | 0 | 0 | 3 |
| ⚡ Rendimiento | 0 | 1 | 1 | 0 | 2 |
| 🏗️ Arquitectura | 0 | 0 | 1 | 0 | 1 |
| 🧹 Calidad | 0 | 0 | 1 | 1 | 2 |
| 🧪 Testing | 0 | 1 | 0 | 0 | 1 |
| 📦 Dependencias | 0 | 0 | 1 | 0 | 1 |
