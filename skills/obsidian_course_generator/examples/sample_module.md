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
---

# Módulo 3: El Sistema de Middleware

> [!note] Contexto
> Este módulo explora cómo Express.js implementa su sistema de middleware — el patrón arquitectónico central que permite componer funcionalidad de forma modular. Antes de continuar, asegúrate de haber completado [[02_Sistema_de_Rutas]].

---

## 🔄 Repaso Rápido (Spaced Repetition)

> [!question]- ¿Recuerdas cómo el Router registra rutas? (Módulo 2)
> En el [[02_Sistema_de_Rutas]] vimos que `Router.prototype.route()` crea un objeto `Route` y lo almacena en el stack del router como una `Layer`. Cada `Layer` contiene un patrón de path y una referencia al `Route`.
> 
> **¿Por qué importa aquí?** Porque el middleware usa exactamente el mismo mecanismo de `Layer` — la diferencia es que un middleware no tiene un `Route` asociado, solo una función handler.

---

## 1. ¿Qué es un Middleware en Express?

Un middleware es una función que tiene acceso al objeto `request`, al objeto `response`, y a la siguiente función middleware en el ciclo de solicitud-respuesta (`next`).

### Anatomía en el Código Fuente

El corazón del sistema de middleware vive en `lib/router/index.js`. Veamos cómo Express almacena un middleware cuando llamas a `app.use()`:

```javascript
// Archivo: lib/router/index.js — líneas 428-454
proto.use = function use(fn) {
  var offset = 0;
  var path = '/';

  // Si el primer argumento es un path y no una función
  if (typeof fn !== 'function') {
    var arg = fn;
    while (Array.isArray(arg) && arg.length !== 0) {
      arg = arg[0];
    }
    if (typeof arg !== 'function') {
      offset = 1;
      path = fn;
    }
  }

  var callbacks = flatten(slice.call(arguments, offset));

  for (var i = 0; i < callbacks.length; i++) {
    var fn = callbacks[i];
    // Crea una Layer SIN route (esto es lo que distingue
    // un middleware de una ruta)
    var layer = new Layer(path, {
      sensitive: this.caseSensitive,
      strict: false,
      end: false  // ← Importante: false permite matching parcial
    }, fn);

    layer.route = undefined; // ← Sin Route asociado = middleware
    this.stack.push(layer);
  }

  return this;
};
```

> [!tip] Observación Clave
> Nota la diferencia: cuando se registra una **ruta** (módulo anterior), `layer.route` apunta a un objeto `Route`. Cuando se registra un **middleware**, `layer.route = undefined`. Esta es la distinción fundamental en la implementación.

---

## 2. El Ciclo de Ejecución: `next()`

El verdadero mecanismo que hace funcionar el pipeline de middleware es la función `next()`. Veamos su implementación simplificada:

```mermaid
flowchart TD
    A["Request entrante"] --> B["Router.handle()"]
    B --> C{"¿Hay más Layers\nen el stack?"}
    C -->|Sí| D["Obtener Layer[idx]"]
    D --> E{"¿El path\nhace match?"}
    E -->|No| C
    E -->|Sí| F{"¿layer.route\nes undefined?"}
    F -->|"Sí (Middleware)"| G["Ejecutar handler(req, res, next)"]
    F -->|"No (Ruta)"| H["Verificar método HTTP"]
    H -->|Match| I["Ejecutar route.dispatch()"]
    H -->|No match| C
    G --> J{"¿Se llamó\nnext()?"}
    J -->|Sí| C
    J -->|"No"| K["Response enviada\n(fin del ciclo)"]
    I --> K
    C -->|"No quedan Layers"| L["404 / finalHandler"]

    style A fill:#4CAF50,color:#fff
    style K fill:#2196F3,color:#fff
    style L fill:#f44336,color:#fff
```

### Implementación Real de `next()`

```javascript
// Archivo: lib/router/index.js — líneas 176-235 (simplificado)
function next(err) {
  // Si hay error, busca un error handler (4 argumentos)
  var layerError = err === 'route' ? null : err;

  // Incrementa el índice para avanzar al siguiente layer
  if (idx >= stack.length) {
    // No quedan más layers
    setImmediate(done, layerError);
    return;
  }

  var layer = stack[idx++];
  
  // Verifica si el path coincide
  if (!layer.match(path)) {
    return next(layerError);
  }

  // Si hay error y el handler no es de error (4 args), skip
  if (layerError && layer.handle.length !== 4) {
    return next(layerError);
  }

  // Ejecuta el handler
  try {
    layer.handle_request(req, res, next);
  } catch (err) {
    next(err);
  }
}
```

> [!warning] Trampa Común
> Si un middleware no llama a `next()` **ni** envía una response, la petición se queda colgada indefinidamente. Express no tiene timeout por defecto.

---

## 3. Orden de Ejecución: ¿Por Qué Importa?

| Escenario | Código | Resultado |
|---|---|---|
| Middleware antes de ruta | `app.use(log); app.get('/api', handler)` | ✅ `log` se ejecuta primero |
| Middleware después de ruta | `app.get('/api', handler); app.use(log)` | ❌ `log` nunca se ejecuta (la ruta ya respondió) |
| Middleware con path específico | `app.use('/api', auth); app.get('/api/users', handler)` | ✅ `auth` solo se ejecuta para `/api/*` |

---

## 4. Repaso Integrado: Conectando Conceptos

> [!question]- ¿Qué tienen en común Layers de middleware y Layers de rutas? (Conecta Módulos 2 y 3)
> Ambos son instancias de la misma clase `Layer` (`lib/router/layer.js`). La única diferencia es:
> - **Layer de ruta:** `layer.route` → objeto `Route`
> - **Layer de middleware:** `layer.route` → `undefined`
> 
> Esto significa que Express trata middleware y rutas con el mismo mecanismo de matching y dispatching. Es un patrón de diseño elegante que veremos extenderse en el [[04_Manejo_de_Errores]].

---

## ✏️ Ejercicios Prácticos

### Ejercicio 1: Rastrear el Flujo

Dado este código del repositorio (`lib/router/index.js`, función `proto.handle`):

```javascript
// ¿Qué sucede cuando se ejecuta este código con una petición GET a '/users'?
var stack = [
  Layer({ path: '/', route: undefined, handle: loggerMiddleware }),
  Layer({ path: '/users', route: Route('GET'), handle: getUsersHandler }),
  Layer({ path: '/', route: undefined, handle: notFoundMiddleware })
];
```

**Tu tarea:**
1. Traza el flujo paso a paso: ¿qué Layers hacen match? ¿En qué orden se ejecutan?
2. ¿Se ejecuta `notFoundMiddleware`? ¿Por qué sí o por qué no?
3. ¿Qué cambiaría si `getUsersHandler` llamara a `next()` en lugar de enviar una response?

> [!question]- Ver Solución
> 1. **Layer 0** (`/`): Match ✅ → ejecuta `loggerMiddleware` → llama `next()`
> 2. **Layer 1** (`/users`): Match ✅ + método GET coincide → ejecuta `getUsersHandler` → envía response
> 3. **Layer 2** (`/`): **NO se ejecuta** porque `getUsersHandler` ya envió la response sin llamar `next()`
> 
> Si `getUsersHandler` llamara a `next()`, entonces `notFoundMiddleware` SÍ se ejecutaría.

### Ejercicio 2: Modificar el Código

Abre el archivo `lib/router/index.js` y localiza la función `proto.use` (línea ~428).

**Tu tarea:** Modifica la función para que imprima en consola cada middleware registrado:
```javascript
console.log(`[MW Registered] path="${path}" name="${fn.name || 'anonymous'}"`);
```

Luego ejecuta los tests del proyecto (`npm test`) y observa:
1. ¿Cuántos middleware se registran en total durante los tests?
2. ¿Cuántos son anónimos (sin nombre)?
3. ¿Qué te dice esto sobre las prácticas del proyecto respecto a middleware nombrados vs. anónimos?

---

## 🧭 Navegación

| ⬅️ Anterior | 📋 Índice | ➡️ Siguiente |
|---|---|---|
| [[02_Sistema_de_Rutas]] | [[INDEX]] | [[04_Manejo_de_Errores]] |
