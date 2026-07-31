# Matriz de Severidad

Criterios objetivos para clasificar hallazgos y calcular el scorecard.

---

## 1. Criterios de Clasificación

| Severidad | Criterio | Impacto | Urgencia | Ejemplos |
|-----------|----------|---------|----------|----------|
| 🔴 **Crítico** | Vulnerabilidad explotable, pérdida de datos o fallo catastrófico | Compromiso total del sistema, exposición de datos sensibles, indisponibilidad completa | Inmediata — debe resolverse antes de cualquier deploy | RCE (ejecución remota de código), pérdida/corrupción de datos, bypass de autenticación/autorización, inyección SQL sin sanitizar, credenciales hardcodeadas en código fuente |
| 🟠 **Alto** | Vulnerabilidad significativa, degradación severa o violación arquitectónica grave | Degradación importante de seguridad, rendimiento o mantenibilidad | Alta — resolver en el sprint actual | XSS persistente, N+1 queries en rutas críticas, violaciones mayores de SOLID (god classes, dependencias circulares), ausencia total de tests en módulos críticos, dependencias con CVEs conocidos de severidad alta |
| 🟡 **Medio** | Riesgo moderado, deuda técnica acumulable o práctica subóptima | Afecta mantenibilidad, legibilidad o rendimiento de forma no-crítica | Media — planificar para próximas iteraciones | Código duplicado significativo, falta de validación en inputs no críticos, complejidad ciclomática elevada, tests frágiles o con cobertura parcial, dependencias desactualizadas sin CVEs activos |
| 🟢 **Bajo** | Convención de estilo, optimización menor o mejora cosmética | Mínimo — afecta legibilidad o consistencia | Baja — resolver cuando sea conveniente | Naming inconsistente, imports no utilizados, comentarios obsoletos, ordenamiento de métodos, optimizaciones micro sin impacto medible |

---

## 2. Severidad por Eje de Análisis

### 🛡️ Seguridad

| Severidad | Ejemplos |
|-----------|----------|
| 🔴 Crítico | Inyección SQL/NoSQL sin parametrizar, RCE vía deserialización insegura, bypass de autenticación, credenciales en texto plano en el código |
| 🟠 Alto | XSS persistente, CSRF sin protección, exposición de stack traces en producción |
| 🟡 Medio | Headers de seguridad faltantes (CSP, HSTS), rate limiting ausente, logging insuficiente de eventos de seguridad |
| 🟢 Bajo | Uso de algoritmo de hash no-óptimo pero aún seguro, cookies sin flag `SameSite` explícito |

### ⚡ Rendimiento

| Severidad | Ejemplos |
|-----------|----------|
| 🔴 Crítico | Memory leaks que causan OOM en producción, queries sin índice en tablas con millones de registros, bucles infinitos en condiciones de borde |
| 🟠 Alto | N+1 queries en endpoints de alto tráfico, ausencia de caché en datos frecuentemente consultados, operaciones bloqueantes en event loop |
| 🟡 Medio | Consultas sin paginación, serialización ineficiente, assets sin compresión ni minificación |
| 🟢 Bajo | Concatenación de strings en lugar de template literals, iteraciones que podrían usar métodos funcionales más eficientes |

### 🏗️ Arquitectura

| Severidad | Ejemplos |
|-----------|----------|
| 🔴 Crítico | Dependencias circulares entre módulos core, acoplamiento directo a infraestructura sin abstracción, violación completa de separación de capas |
| 🟠 Alto | God classes (>500 líneas con múltiples responsabilidades), violación de Dependency Inversion en componentes críticos, ausencia de patrones de error handling consistentes |
| 🟡 Medio | Feature envy entre clases, código duplicado entre módulos (>30 líneas), abstracciones prematuras o innecesarias |
| 🟢 Bajo | Organización de archivos mejorable, naming de módulos poco descriptivo, estructura de carpetas inconsistente |

### 📐 Calidad de Código

| Severidad | Ejemplos |
|-----------|----------|
| 🔴 Crítico | Lógica de negocio con resultados incorrectos en flujos principales, condiciones de carrera en operaciones concurrentes, manejo de errores que silencia excepciones críticas |
| 🟠 Alto | Complejidad ciclomática >20 en funciones críticas, funciones de >200 líneas, uso extensivo de `any` en TypeScript eliminando type safety |
| 🟡 Medio | Magic numbers sin constantes, bloques try-catch demasiado amplios, código muerto o inalcanzable |
| 🟢 Bajo | Inconsistencias de estilo (spacing, quotes), imports desordenados, comentarios TODO sin tracking |

### 🧪 Testing

| Severidad | Ejemplos |
|-----------|----------|
| 🔴 Crítico | Ausencia total de tests en módulos con lógica de negocio crítica, tests que siempre pasan (assertions vacías o incorrectas) |
| 🟠 Alto | Cobertura <30% en módulos críticos, tests acoplados a implementación que se rompen con cualquier refactor, sin tests de integración para flujos principales |
| 🟡 Medio | Tests sin casos de borde, fixtures/mocks excesivamente complejos, cobertura entre 30-60% en módulos importantes |
| 🟢 Bajo | Nombres de tests poco descriptivos, tests redundantes, organización de test suites mejorable |

### 📦 Dependencias

| Severidad | Ejemplos |
|-----------|----------|
| 🔴 Crítico | Dependencias con CVEs de severidad crítica (CVSS ≥9.0), uso de paquetes abandonados en funcionalidad core, dependencias sin lockfile |
| 🟠 Alto | CVEs de severidad alta (CVSS 7.0-8.9), dependencias con >2 major versions de atraso, múltiples paquetes que resuelven el mismo problema |
| 🟡 Medio | Dependencias con 1 major version de atraso, paquetes con mantenimiento esporádico, dependencias de desarrollo en producción |
| 🟢 Bajo | Minor/patch versions desactualizadas sin CVEs, dependencias que podrían reemplazarse con funcionalidad nativa |

---

## 3. Cálculo del Scorecard

### 3.1 Score por Eje

Cada eje se evalúa en una escala de **1.0 a 10.0**, partiendo de 10.0 y aplicando deducciones según los hallazgos encontrados:

| Severidad | Deducción por hallazgo |
|-----------|----------------------|
| 🔴 Crítico | **-3.0** puntos |
| 🟠 Alto | **-1.5** puntos |
| 🟡 Medio | **-0.5** puntos |
| 🟢 Bajo | **-0.1** puntos |

**Fórmula:**

```
Score_eje = max(1.0, 10.0 - Σ deducciones)
```

> **Nota:** El score mínimo por eje es **1.0**. No existen scores negativos.

**Ejemplo de cálculo:**

```
Eje: Seguridad
Hallazgos: 1 Crítico, 2 Altos, 3 Medios

Score = 10.0 - (1 × 3.0) - (2 × 1.5) - (3 × 0.5)
Score = 10.0 - 3.0 - 3.0 - 1.5
Score = 2.5
```

### 3.2 Score Global (Ponderado)

El score global se calcula como el promedio ponderado de los scores por eje:

| Eje | Peso |
|-----|------|
| 🛡️ Seguridad | **25%** |
| 🏗️ Arquitectura | **20%** |
| ⚡ Rendimiento | **15%** |
| 📐 Calidad de Código | **15%** |
| 🧪 Testing | **15%** |
| 📦 Dependencias | **10%** |

**Fórmula:**

```
Score_global = (Score_seguridad × 0.25) +
               (Score_arquitectura × 0.20) +
               (Score_rendimiento × 0.15) +
               (Score_calidad × 0.15) +
               (Score_testing × 0.15) +
               (Score_dependencias × 0.10)
```

**Ejemplo completo:**

```
Seguridad:     2.5  × 0.25 = 0.625
Arquitectura:  7.0  × 0.20 = 1.400
Rendimiento:   8.5  × 0.15 = 1.275
Calidad:       6.0  × 0.15 = 0.900
Testing:       4.0  × 0.15 = 0.600
Dependencias:  9.0  × 0.10 = 0.900

Score_global = 5.70 / 10.0
```

### 3.3 Interpretación del Score Global

| Rango | Calificación | Interpretación |
|-------|-------------|----------------|
| 9.0 – 10.0 | ✅ Excelente | Código de alta calidad con mínimos hallazgos |
| 7.0 – 8.9 | 🟢 Bueno | Código sólido con áreas menores de mejora |
| 5.0 – 6.9 | 🟡 Aceptable | Requiere atención en varias áreas |
| 3.0 – 4.9 | 🟠 Deficiente | Problemas significativos que requieren acción inmediata |
| 1.0 – 2.9 | 🔴 Crítico | Riesgo alto — intervención urgente necesaria |
