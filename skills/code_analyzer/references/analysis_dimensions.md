# Dimensiones de Análisis

Guía detallada de los 6 ejes de evaluación del Code Analyzer.

Cada eje incluye su objetivo, checklist de verificación, anti-patrones comunes con ejemplos de código, indicadores positivos y técnicas/herramientas para detectar problemas.

---

## 1. 🔒 Seguridad

### Objetivo

Identificar vulnerabilidades de seguridad que puedan ser explotadas por atacantes, incluyendo las categorías del OWASP Top 10, exposición de secretos, inyecciones y fallos de autenticación/autorización. Para un checklist exhaustivo del OWASP Top 10, consultar [`owasp_top10_checklist.md`](./owasp_top10_checklist.md).

### Checklist

- [ ] **Injection (SQL, NoSQL, OS, LDAP):** ¿Se parametrizan todas las queries y comandos?
- [ ] **Broken Authentication:** ¿Se usan mecanismos robustos de autenticación (MFA, rate limiting, password hashing con bcrypt/argon2)?
- [ ] **Sensitive Data Exposure:** ¿Se cifran datos sensibles en reposo y en tránsito (TLS 1.2+)?
- [ ] **Broken Access Control:** ¿Cada endpoint verifica permisos del usuario? ¿Existe IDOR?
- [ ] **Security Misconfiguration:** ¿Se deshabilitan headers innecesarios, directory listing, y stack traces en producción?
- [ ] **Cross-Site Scripting (XSS):** ¿Se sanitiza y escapa todo input del usuario antes de renderizarlo?
- [ ] **Secrets Management:** ¿Los secretos (API keys, passwords, tokens) están fuera del código fuente?
- [ ] **Insecure Deserialization:** ¿Se validan los datos deserializados antes de usarlos?
- [ ] **CSRF Protection:** ¿Se implementan tokens anti-CSRF en formularios y mutaciones?
- [ ] **Logging & Monitoring:** ¿Se registran eventos de seguridad sin exponer datos sensibles en los logs?

### Anti-patrones comunes

**SQL Injection — Concatenación directa de input del usuario:**
```python
# ❌ VULNERABLE: concatenación directa
query = "SELECT * FROM users WHERE name = '" + user_input + "'"
cursor.execute(query)

# ✅ SEGURO: consulta parametrizada
query = "SELECT * FROM users WHERE name = %s"
cursor.execute(query, (user_input,))
```

**Hardcoded Secrets — Credenciales en el código fuente:**
```python
# ❌ VULNERABLE: secret en código
API_KEY = "sk-live-abc123xyz789"
db_password = "SuperSecret123!"

# ✅ SEGURO: variables de entorno o secret manager
API_KEY = os.environ.get("API_KEY")
db_password = vault.get_secret("db/production/password")
```

**Missing Authorization — Endpoint sin verificación de permisos:**
```python
# ❌ VULNERABLE: sin verificación de ownership
@app.route("/api/users/<user_id>/data")
def get_user_data(user_id):
    return db.get_data(user_id)  # Cualquiera accede a datos de otro

# ✅ SEGURO: verificación de autorización
@app.route("/api/users/<user_id>/data")
@login_required
def get_user_data(user_id):
    if current_user.id != user_id and not current_user.is_admin:
        abort(403)
    return db.get_data(user_id)
```

**XSS — Renderizado de HTML sin sanitizar:**
```javascript
// ❌ VULNERABLE: innerHTML con datos del usuario
element.innerHTML = userComment;

// ✅ SEGURO: usar textContent o sanitizar
element.textContent = userComment;
// O usar una librería de sanitización
element.innerHTML = DOMPurify.sanitize(userComment);
```

### Indicadores positivos

- Uso consistente de **prepared statements** / **parameterized queries** en toda la capa de datos.
- **Secrets** gestionados mediante variables de entorno, `.env` (con `.gitignore`), o servicios como AWS Secrets Manager / HashiCorp Vault.
- Middleware de **autorización centralizado** que verifica permisos antes de cada operación.
- **Content Security Policy (CSP)** headers configurados correctamente.
- **Input validation** con schemas (Zod, Joi, Pydantic) en los bordes del sistema.
- Uso de **HTTPS everywhere** y **HSTS** headers.
- **Audit logging** de acciones críticas sin datos sensibles en los logs.

### Herramientas y técnicas

**Patrones grep para detección:**
```bash
# Buscar posibles SQL injections
grep -rnE "(execute|query)\s*\(.*(\+|f\"|\.format|%)" --include="*.py"
grep -rnE "(\$\{.*\}|' ?\+)" --include="*.js" --include="*.ts"

# Buscar hardcoded secrets
grep -rnEi "(api[_-]?key|password|secret|token)\s*=\s*['\"][^'\"]{8,}" --include="*.py" --include="*.js" --include="*.env"
grep -rnE "(sk-live|sk-test|AKIA[0-9A-Z]{16}|ghp_[a-zA-Z0-9]{36})" .

# Buscar innerHTML sin sanitizar
grep -rn "innerHTML\s*=" --include="*.js" --include="*.ts" --include="*.jsx" --include="*.tsx"

# Buscar eval() y funciones peligrosas
grep -rnE "(eval|exec|subprocess\.call|os\.system|child_process\.exec)\s*\(" .

# Buscar archivos .env comprometidos
find . -name ".env" -not -path "./.git/*" | head -20
grep -l "\.env" .gitignore  # Verificar que .env está en .gitignore
```

**Qué buscar manualmente:**
- Endpoints sin decoradores/middleware de autenticación.
- Funciones que aceptan input del usuario y lo pasan directamente a queries, comandos del sistema o templates.
- Archivos de configuración con valores por defecto inseguros (`DEBUG=True`, `CORS: *`).
- Algoritmos criptográficos débiles (MD5, SHA1 para passwords, DES).

---

## 2. ⚡ Rendimiento

### Objetivo

Detectar cuellos de botella, ineficiencias de recursos y patrones que degradan la velocidad o escalabilidad del sistema, incluyendo problemas de consultas a base de datos, gestión de memoria, operaciones bloqueantes y estrategias de caching.

### Checklist

- [ ] **N+1 Queries:** ¿Se usan eager loading / joins en lugar de queries dentro de loops?
- [ ] **Memory Leaks:** ¿Se liberan recursos (conexiones, file handles, event listeners) correctamente?
- [ ] **Blocking Operations:** ¿Las operaciones de I/O son asíncronas donde corresponde?
- [ ] **Caching Strategy:** ¿Se cachean datos que se leen frecuentemente y cambian poco?
- [ ] **Pagination:** ¿Las queries que devuelven colecciones grandes usan paginación?
- [ ] **Índices de DB:** ¿Existen índices para las columnas usadas en WHERE, JOIN y ORDER BY?
- [ ] **Lazy Loading:** ¿Se cargan recursos pesados (imágenes, módulos) bajo demanda?
- [ ] **Connection Pooling:** ¿Se reutilizan conexiones a DB/servicios externos?
- [ ] **Batch Processing:** ¿Se agrupan operaciones repetitivas en lotes?
- [ ] **Algoritmos:** ¿La complejidad temporal es adecuada para el volumen de datos esperado?

### Anti-patrones comunes

**N+1 Queries — Query dentro de un loop:**
```python
# ❌ LENTO: 1 query para posts + N queries para autores
posts = Post.objects.all()  # Query 1
for post in posts:
    print(post.author.name)  # Query N (1 por cada post)

# ✅ RÁPIDO: eager loading con select_related
posts = Post.objects.select_related('author').all()  # 1 sola query con JOIN
for post in posts:
    print(post.author.name)  # Sin query adicional
```

**Memory Leak — Event listeners no removidos:**
```javascript
// ❌ LEAK: listener acumulándose en cada render
function MyComponent() {
    useEffect(() => {
        window.addEventListener('resize', handleResize);
        // Falta cleanup!
    });
}

// ✅ CORRECTO: cleanup en el return del useEffect
function MyComponent() {
    useEffect(() => {
        window.addEventListener('resize', handleResize);
        return () => window.removeEventListener('resize', handleResize);
    }, []);
}
```

**Blocking Operation — I/O síncrono en servidor async:**
```python
# ❌ BLOQUEANTE: lectura síncrona en contexto async
async def handle_request(request):
    data = open("large_file.csv").read()  # Bloquea el event loop
    result = heavy_computation(data)       # Bloquea el event loop
    return Response(result)

# ✅ NO BLOQUEANTE: usar async I/O y executor para CPU-bound
async def handle_request(request):
    async with aiofiles.open("large_file.csv") as f:
        data = await f.read()
    result = await asyncio.to_thread(heavy_computation, data)
    return Response(result)
```

**Sin paginación — Cargando todos los registros:**
```python
# ❌ PELIGROSO: carga TODOS los registros en memoria
def get_users(request):
    users = User.objects.all()  # Puede ser millones de registros
    return JsonResponse({"users": serialize(users)})

# ✅ SEGURO: paginación con límite
def get_users(request):
    page = int(request.GET.get('page', 1))
    page_size = min(int(request.GET.get('size', 20)), 100)
    offset = (page - 1) * page_size
    users = User.objects.all()[offset:offset + page_size]
    return JsonResponse({"users": serialize(users), "page": page})
```

### Indicadores positivos

- Uso de **eager loading** (`select_related`, `prefetch_related`, `include`, `JOIN`) para relaciones.
- **Connection pool** configurado (SQLAlchemy pool, pg-pool, HikariCP).
- **Cache layers** implementados (Redis, Memcached) con TTL y estrategia de invalidación clara.
- **Índices** definidos en migraciones para columnas consultadas frecuentemente.
- **Async/await** correctamente implementado para operaciones de I/O.
- Uso de **streaming** para respuestas grandes en lugar de buffering completo.
- **Profiling** y **benchmarks** documentados o integrados en CI.

### Herramientas y técnicas

**Patrones grep para detección:**
```bash
# Buscar N+1 queries: acceso a atributos dentro de loops
grep -rnE "for .+ in .+:" -A5 --include="*.py" | grep -E "\.\w+\.\w+"

# Buscar queries sin paginación (all() sin slice ni limit)
grep -rnE "\.all\(\)\s*$" --include="*.py"
grep -rnE "SELECT .+ FROM .+ (?!.*LIMIT)" --include="*.sql"

# Buscar operaciones síncronas en contexto async
grep -rnE "async def" -A10 --include="*.py" | grep -E "(open\(|requests\.|time\.sleep)"

# Buscar event listeners sin cleanup
grep -rnE "addEventListener" --include="*.js" --include="*.ts" --include="*.jsx" --include="*.tsx"
grep -rnE "removeEventListener" --include="*.js" --include="*.ts"  # Comparar cantidad

# Buscar falta de connection pooling
grep -rnEi "(create_connection|new Connection|DriverManager\.getConnection)" .

# Buscar algoritmos O(n²) potenciales (loops anidados)
grep -rnE "for .+ in .+:" -A3 --include="*.py" | grep -E "^\s+for .+ in .+:"
```

**Qué buscar manualmente:**
- Queries ejecutadas dentro de loops (verificar con `django-debug-toolbar`, `EXPLAIN ANALYZE`).
- Falta de índices en columnas usadas en `WHERE`, `JOIN`, `ORDER BY`.
- Objetos grandes retenidos en closures o variables globales.
- Ausencia de timeouts en llamadas a servicios externos.
- Serialización/deserialización repetida de los mismos datos.

---

## 3. 🏗️ Arquitectura

### Objetivo

Evaluar la estructura del sistema verificando adhesión a principios SOLID, niveles de coupling/cohesion, uso adecuado de design patterns y detección de anti-patrones arquitectónicos como God Objects o capas con responsabilidades mezcladas.

### Checklist

- [ ] **Single Responsibility (SRP):** ¿Cada clase/módulo tiene una sola razón para cambiar?
- [ ] **Open/Closed (OCP):** ¿Se puede extender el comportamiento sin modificar código existente?
- [ ] **Liskov Substitution (LSP):** ¿Las subclases son sustituibles por sus clases base?
- [ ] **Interface Segregation (ISP):** ¿Las interfaces son específicas y no fuerzan implementaciones innecesarias?
- [ ] **Dependency Inversion (DIP):** ¿Los módulos de alto nivel dependen de abstracciones, no de implementaciones?
- [ ] **Low Coupling:** ¿Los módulos tienen mínimas dependencias entre sí?
- [ ] **High Cohesion:** ¿Los elementos dentro de un módulo están fuertemente relacionados?
- [ ] **Separation of Concerns:** ¿La lógica de negocio, presentación y datos están separadas?
- [ ] **God Object:** ¿Existe alguna clase/archivo con demasiadas responsabilidades (>300-500 LOC)?
- [ ] **Circular Dependencies:** ¿Existen importaciones circulares entre módulos?

### Anti-patrones comunes

**God Object — Clase con demasiadas responsabilidades:**
```python
# ❌ GOD OBJECT: una clase que hace todo
class UserManager:
    def create_user(self, data): ...
    def authenticate(self, email, password): ...
    def send_welcome_email(self, user): ...
    def generate_report(self, user): ...
    def process_payment(self, user, amount): ...
    def upload_avatar(self, user, file): ...
    def export_to_csv(self, users): ...
    def sync_with_crm(self, user): ...
    # 2000+ líneas más...

# ✅ SEPARADO: responsabilidades distribuidas
class UserRepository:
    def create(self, data): ...
    def find_by_email(self, email): ...

class AuthService:
    def authenticate(self, email, password): ...
    def generate_token(self, user): ...

class NotificationService:
    def send_welcome_email(self, user): ...

class PaymentService:
    def process_payment(self, user, amount): ...
```

**High Coupling — Dependencias directas entre módulos:**
```python
# ❌ ACOPLADO: módulo de pedidos conoce detalles de envío y pagos
class OrderService:
    def place_order(self, order_data):
        # Acoplamiento directo a implementaciones concretas
        stripe = StripePaymentGateway()
        stripe.charge(order_data.total)
        fedex = FedExShippingProvider()
        fedex.create_shipment(order_data.address)

# ✅ DESACOPLADO: dependency injection con abstracciones
class OrderService:
    def __init__(self, payment_gateway: PaymentGateway, shipping: ShippingProvider):
        self._payment = payment_gateway
        self._shipping = shipping

    def place_order(self, order_data):
        self._payment.charge(order_data.total)
        self._shipping.create_shipment(order_data.address)
```

**Circular Dependency — Módulos que se importan mutuamente:**
```python
# ❌ CIRCULAR: A importa B, B importa A
# archivo: services/user_service.py
from services.order_service import OrderService  # → importa user_service
class UserService:
    def get_user_orders(self, user_id):
        return OrderService().get_orders(user_id)

# archivo: services/order_service.py
from services.user_service import UserService  # → importa order_service ⚡ CIRCULAR
class OrderService:
    def get_orders(self, user_id):
        user = UserService().get_user(user_id)
        ...

# ✅ SOLUCIÓN: extraer a un tercer módulo o usar eventos/mediator
# archivo: services/order_service.py
class OrderService:
    def get_orders(self, user_id):
        # Recibir user_data como parámetro en lugar de importar UserService
        ...
```

**Leaky Abstraction — Detalles de implementación expuestos:**
```python
# ❌ LEAKY: la capa de presentación conoce detalles de DB
def get_users_view(request):
    users = db.session.execute(
        text("SELECT * FROM users WHERE active = 1 ORDER BY created_at DESC")
    )
    return render_template("users.html", users=users)

# ✅ LIMPIO: la vista solo conoce el repositorio
def get_users_view(request):
    users = user_repository.get_active_users()
    return render_template("users.html", users=users)
```

### Indicadores positivos

- **Estructura de carpetas** que refleja dominios de negocio (no capas técnicas genéricas).
- **Dependency Injection** implementado consistentemente (constructores, contenedores DI).
- **Interfaces/Protocols** definidos para abstracciones clave.
- Archivos con **menos de 300 LOC** y clases con **menos de 10 métodos públicos**.
- **Patrón Repository** para acceso a datos, separando lógica de negocio de persistencia.
- **Event-driven** o **pub/sub** para comunicación entre módulos desacoplados.
- **Clear boundaries** entre capas (domain, application, infrastructure, presentation).

### Herramientas y técnicas

**Patrones grep para detección:**
```bash
# Buscar God Objects (archivos muy grandes)
find . -name "*.py" -o -name "*.js" -o -name "*.ts" | xargs wc -l | sort -rn | head -20

# Buscar clases con muchos métodos
grep -rnE "def \w+" --include="*.py" | awk -F: '{print $1}' | sort | uniq -c | sort -rn | head -20

# Buscar importaciones circulares potenciales
grep -rnE "^from \." --include="*.py" | awk -F: '{print $1, $2}' | head -50

# Buscar acoplamiento directo (instanciación directa de servicios)
grep -rnE "= (new )?[A-Z]\w+(Service|Repository|Gateway|Provider|Client)\(" .

# Buscar violaciones de separación de capas (SQL en vistas/controladores)
grep -rnE "(SELECT|INSERT|UPDATE|DELETE)\s" --include="*.py" | grep -i "(view|controller|handler)"

# Buscar archivos con demasiadas importaciones (alto coupling)
grep -cE "^(import|from)" --include="*.py" -r . | awk -F: '$2 > 15' | sort -t: -k2 -rn
```

**Qué buscar manualmente:**
- Archivos "util" o "helpers" que crecen sin control (señal de falta de diseño).
- Clases que necesitan muchos parámetros en el constructor (>5 dependencias).
- Cambios en un módulo que frecuentemente requieren cambios en otros módulos (shotgun surgery).
- Falta de abstracciones: código de infraestructura (HTTP, DB, filesystem) mezclado con lógica de negocio.

---

## 4. 🧹 Calidad de Código

### Objetivo

Evaluar la legibilidad, mantenibilidad y limpieza del código, identificando code smells, violaciones del principio DRY, nombres poco descriptivos, complejidad ciclomática excesiva y código muerto que incrementan la deuda técnica.

### Checklist

- [ ] **Code Smells:** ¿El código está libre de long methods, feature envy, data clumps?
- [ ] **DRY (Don't Repeat Yourself):** ¿Se evita la duplicación de lógica?
- [ ] **Naming:** ¿Los nombres de variables, funciones y clases son descriptivos e intencionales?
- [ ] **Cyclomatic Complexity:** ¿Las funciones tienen baja complejidad (<10)?
- [ ] **Dead Code:** ¿Se ha eliminado código comentado, funciones sin usar e imports huérfanos?
- [ ] **Magic Numbers/Strings:** ¿Los valores literales están extraídos a constantes con nombre?
- [ ] **Error Handling:** ¿Se manejan los errores de forma específica y consistente?
- [ ] **Documentation:** ¿Las funciones públicas tienen docstrings? ¿Los "por qué" están documentados?
- [ ] **Consistency:** ¿El estilo de código es uniforme en todo el proyecto?
- [ ] **Function Length:** ¿Las funciones tienen menos de 30 LOC?

### Anti-patrones comunes

**Long Method — Función con demasiadas responsabilidades:**
```python
# ❌ LONG METHOD: función de 80+ líneas haciendo de todo
def process_order(order_data):
    # Validar datos (20 líneas)
    if not order_data.get("email"): ...
    if not order_data.get("items"): ...
    # Calcular totales (15 líneas)
    subtotal = 0
    for item in order_data["items"]:
        price = db.get_price(item["id"])
        ...
    # Aplicar descuentos (20 líneas)
    ...
    # Procesar pago (15 líneas)
    ...
    # Enviar confirmación (10 líneas)
    ...

# ✅ LIMPIO: funciones pequeñas y enfocadas
def process_order(order_data):
    validated = validate_order(order_data)
    totals = calculate_totals(validated.items)
    totals_with_discount = apply_discounts(totals, validated.coupon)
    payment = process_payment(totals_with_discount)
    send_confirmation(validated.email, payment)
```

**Magic Numbers — Valores sin contexto:**
```python
# ❌ MAGIC NUMBERS: ¿qué significan estos valores?
if user.age >= 18 and user.score > 750 and days_since < 30:
    user.status = 2

# ✅ CONSTANTES con nombre descriptivo
MINIMUM_LEGAL_AGE = 18
PREMIUM_SCORE_THRESHOLD = 750
TRIAL_PERIOD_DAYS = 30
STATUS_PREMIUM = 2

if (user.age >= MINIMUM_LEGAL_AGE
    and user.score > PREMIUM_SCORE_THRESHOLD
    and days_since < TRIAL_PERIOD_DAYS):
    user.status = STATUS_PREMIUM
```

**Pokemon Exception Handling — Catch genérico que oculta errores:**
```python
# ❌ POKEMON: atrapa todo, no distingue errores
try:
    result = complex_operation()
    save_to_db(result)
    send_notification(result)
except Exception:
    pass  # Silencia TODOS los errores

# ✅ ESPECÍFICO: manejo granular de errores
try:
    result = complex_operation()
except ValidationError as e:
    logger.warning(f"Datos inválidos: {e}")
    return ErrorResponse(400, str(e))
except DatabaseError as e:
    logger.error(f"Error de DB: {e}")
    raise  # Re-lanzar errores críticos
except ExternalServiceError as e:
    logger.error(f"Servicio externo falló: {e}")
    queue_for_retry(result)
```

**Dead Code — Código comentado y funciones sin usar:**
```python
# ❌ DEAD CODE: código que ensucia y confunde
# def old_calculate_tax(amount):
#     return amount * 0.16  # Ya no se usa desde 2023
#     # TODO: borrar esto algún día

def calculate_tax(amount):
    return amount * 0.21

def unused_helper_function():  # Nadie la llama
    """Esta función se creó para un feature que se canceló."""
    pass

import os, sys, json, re, hashlib  # ¿Se usan todos?
```

### Indicadores positivos

- **Funciones cortas** (<30 LOC) con un solo nivel de abstracción.
- **Nombres reveladores de intención** (`calculate_monthly_revenue` vs `calc`, `is_eligible_for_discount` vs `check`).
- **Constantes con nombre** para todos los valores literales significativos.
- **Error handling** específico con logging contextual.
- **Linter/Formatter** configurado y sin warnings (ESLint, Pylint, Black, Prettier).
- **Docstrings** en funciones públicas explicando el "por qué", no solo el "qué".
- **Complejidad ciclomática** medida y mantenida bajo umbral (<10 por función).
- **Cero código comentado** en la rama principal.

### Herramientas y técnicas

**Patrones grep para detección:**
```bash
# Buscar funciones muy largas (contar líneas entre def)
awk '/^def /{name=$0; count=0} /^def /,/^def /{count++} count>30{print FILENAME":"NR" "name}' *.py

# Buscar código comentado (bloques grandes)
grep -rnE "^(\s*)#.*\b(def|class|return|if|for|import)\b" --include="*.py" | head -30

# Buscar magic numbers
grep -rnE "==\s*[0-9]{2,}|>\s*[0-9]{2,}|<\s*[0-9]{2,}" --include="*.py" --include="*.js"

# Buscar except genéricos (Pokemon exception handling)
grep -rnE "except\s*(Exception|BaseException)?\s*:" --include="*.py"
grep -rnE "catch\s*\(\s*(e|err|error)?\s*\)\s*\{" --include="*.js" --include="*.ts"

# Buscar imports no usados
grep -rnE "^import |^from .+ import" --include="*.py" | head -50
# Complementar con: pylint --disable=all --enable=unused-import

# Buscar variables con nombres genéricos
grep -rnE "\b(data|temp|tmp|foo|bar|baz|x|y|z|val|res|ret)\s*=" --include="*.py"

# Buscar funciones sin docstring
grep -rnE "def \w+\(.*\):" -A1 --include="*.py" | grep -B1 -v '"""' | grep "def "

# Buscar TODO/FIXME/HACK antiguos
grep -rnEi "(TODO|FIXME|HACK|XXX|TEMP)" --include="*.py" --include="*.js" --include="*.ts"
```

**Qué buscar manualmente:**
- Funciones con más de 3-4 niveles de indentación (arrow code).
- Nombres abreviados o crípticos (`mgr`, `proc`, `util`, `misc`).
- Lógica duplicada en múltiples archivos (candidata a extracción).
- Falta de consistencia en convenciones (camelCase vs snake_case mezclados).
- Comentarios que repiten lo que el código ya dice (`i += 1  # increment i`).

---

## 5. 🧪 Testing

### Objetivo

Evaluar la calidad y efectividad de la suite de tests, verificando cobertura significativa, calidad de assertions, manejo de edge cases, ausencia de tests frágiles y que los tests realmente validen el comportamiento esperado del sistema.

### Checklist

- [ ] **Coverage:** ¿La cobertura de código es ≥80% en rutas críticas (negocio, seguridad)?
- [ ] **Assertion Quality:** ¿Los tests verifican comportamiento, no implementación?
- [ ] **Edge Cases:** ¿Se cubren valores límite, nulos, vacíos y entradas inválidas?
- [ ] **Brittle Tests:** ¿Los tests son resistentes a refactorizaciones internas?
- [ ] **Test Isolation:** ¿Cada test es independiente y no depende del orden de ejecución?
- [ ] **Naming:** ¿Los nombres de tests describen el escenario y el resultado esperado?
- [ ] **Mocking:** ¿Se mockean dependencias externas (DB, APIs, filesystem) correctamente?
- [ ] **Happy Path + Sad Path:** ¿Se prueban tanto éxitos como fallos?
- [ ] **Test Speed:** ¿La suite completa se ejecuta en tiempo razonable (<5 min)?
- [ ] **Regression Tests:** ¿Los bugs corregidos tienen tests que previenen regresión?

### Anti-patrones comunes

**Test sin assertions — Test que siempre pasa:**
```python
# ❌ INÚTIL: test que solo ejecuta código sin verificar nada
def test_create_user():
    service = UserService()
    service.create_user("John", "john@test.com")
    # No hay assert... ¿qué estamos probando?

# ✅ ÚTIL: assertions claras sobre el resultado esperado
def test_create_user_stores_in_database():
    service = UserService(db=mock_db)
    user = service.create_user("John", "john@test.com")
    assert user.name == "John"
    assert user.email == "john@test.com"
    mock_db.save.assert_called_once_with(user)
```

**Brittle Test — Test acoplado a implementación:**
```python
# ❌ FRÁGIL: se rompe si cambia el orden interno o implementación
def test_process_order():
    service = OrderService(mock_payment, mock_inventory)
    service.process_order(order_data)
    # Verifica el orden exacto de llamadas internas
    assert mock_payment.mock_calls == [
        call.validate(order_data),
        call.create_charge(100),
        call.confirm_charge("ch_123"),
    ]

# ✅ ROBUSTO: verifica el resultado observable, no la implementación
def test_process_order_charges_correct_amount():
    service = OrderService(mock_payment, mock_inventory)
    result = service.process_order(order_data)
    assert result.status == "completed"
    assert result.charged_amount == 100
    mock_payment.create_charge.assert_called_with(100)
```

**Missing Edge Cases — Solo happy path:**
```python
# ❌ INCOMPLETO: solo prueba el caso feliz
def test_divide():
    assert divide(10, 2) == 5.0

# ✅ COMPLETO: cubre edge cases y errores
def test_divide_positive_numbers():
    assert divide(10, 2) == 5.0

def test_divide_by_zero_raises_error():
    with pytest.raises(ZeroDivisionError):
        divide(10, 0)

def test_divide_negative_numbers():
    assert divide(-10, 2) == -5.0

def test_divide_with_floats():
    assert divide(1, 3) == pytest.approx(0.333, rel=1e-2)

def test_divide_with_zero_numerator():
    assert divide(0, 5) == 0.0
```

**Test Pollution — Tests que dependen del estado compartido:**
```python
# ❌ CONTAMINACIÓN: tests comparten estado global
user_list = []  # Estado global mutable

def test_add_user():
    user_list.append(User("Alice"))
    assert len(user_list) == 1

def test_add_another_user():
    user_list.append(User("Bob"))
    assert len(user_list) == 1  # ❌ FALLA: user_list ya tiene 2

# ✅ AISLADO: cada test tiene su propio estado
def test_add_user():
    user_list = []
    user_list.append(User("Alice"))
    assert len(user_list) == 1

def test_add_another_user():
    user_list = []
    user_list.append(User("Bob"))
    assert len(user_list) == 1  # ✅ Pasa correctamente
```

### Indicadores positivos

- **Estructura AAA** (Arrange, Act, Assert) clara en cada test.
- **Nombres descriptivos**: `test_expired_subscription_returns_403` en lugar de `test_sub_3`.
- **Fixtures/factories** para construir datos de test consistentes (Factory Boy, Faker).
- **Cobertura medida** en CI con umbral mínimo configurado.
- **Tests parametrizados** para probar múltiples inputs con la misma lógica.
- **Integration tests** que verifican flujos completos end-to-end.
- **Property-based testing** (Hypothesis, fast-check) para descubrir edge cases automáticamente.
- **Mutation testing** para validar la calidad de los assertions.

### Herramientas y técnicas

**Patrones grep para detección:**
```bash
# Buscar tests sin assertions
grep -rnE "def test_\w+" -A15 --include="*.py" | grep -B15 "^--$" | grep -L "assert"

# Buscar tests con nombres genéricos
grep -rnE "def test_(it|this|that|test[0-9]|check|verify)\b" --include="*.py"

# Buscar mocks excesivos (>3 mocks por test = posible smell)
grep -rnE "@(mock\.)?patch" --include="*.py" | awk -F: '{print $1}' | sort | uniq -c | sort -rn | head -10

# Buscar tests que ignoran excepciones
grep -rnE "pytest\.raises.*:\s*$" -A1 --include="*.py" | grep "pass"

# Verificar presencia de archivos de test
find . -name "test_*" -o -name "*_test.*" -o -name "*.test.*" -o -name "*.spec.*" | wc -l

# Buscar print/console.log en tests (debug olvidado)
grep -rnE "(print\(|console\.log)" --include="test_*" --include="*.test.*" --include="*.spec.*"

# Buscar tests comentados
grep -rnE "^\s*#\s*def test_|^\s*//\s*(it|describe|test)\(" .

# Ratio de código de test vs código de producción
find . -name "test_*" -o -name "*_test.py" | xargs wc -l | tail -1
find . -name "*.py" -not -name "test_*" -not -name "*_test.py" -not -path "*/test*" | xargs wc -l | tail -1
```

**Qué buscar manualmente:**
- Tests que pasan pero no verifican nada significativo ("tests de humo vacíos").
- Sobre-mocking: si un test mockea 5+ dependencias, probablemente la unidad bajo test tiene demasiadas responsabilidades.
- Tests que usan `sleep()` o dependen de timing (flaky tests).
- Ausencia total de tests para módulos críticos (autenticación, pagos, validaciones).
- Tests que solo verifican que no hay excepciones, sin validar el resultado.

---

## 6. 📦 Dependencias

### Objetivo

Auditar las dependencias del proyecto para identificar vulnerabilidades conocidas (CVEs), paquetes deprecados o sin mantenimiento, conflictos de licencias y dependencias innecesarias que incrementan la superficie de ataque y el tamaño del bundle.

### Checklist

- [ ] **Known Vulnerabilities:** ¿Se escanean las dependencias regularmente con herramientas de seguridad?
- [ ] **Deprecated Packages:** ¿Alguna dependencia está marcada como deprecated o abandonada?
- [ ] **Version Pinning:** ¿Las versiones están fijadas (lockfile actualizado)?
- [ ] **License Compliance:** ¿Las licencias de las dependencias son compatibles con el proyecto?
- [ ] **Dependency Freshness:** ¿Las dependencias están razonablemente actualizadas?
- [ ] **Bloat:** ¿Se usan todas las dependencias declaradas? ¿Hay alternativas más ligeras?
- [ ] **Transitive Dependencies:** ¿Se conocen y auditan las dependencias transitivas?
- [ ] **Supply Chain:** ¿Se verifican checksums o integridad de los paquetes?
- [ ] **Maintenance Status:** ¿Los paquetes críticos tienen mantenimiento activo (commits recientes, issues atendidos)?
- [ ] **Minimal Surface:** ¿Se importan solo los módulos necesarios (tree-shaking, selective imports)?

### Anti-patrones comunes

**Dependency Bloat — Librería pesada para una función trivial:**
```json
// ❌ BLOAT: importar lodash entero (71KB gzipped) para una función
// package.json
{
    "dependencies": {
        "lodash": "^4.17.21"  // Solo usamos _.get()
    }
}
```
```javascript
// ❌ Importación completa
import _ from 'lodash';
const value = _.get(obj, 'a.b.c', 'default');

// ✅ Importación selectiva o función nativa
import get from 'lodash/get';  // Solo la función necesaria
// O mejor aún, usar optional chaining nativo:
const value = obj?.a?.b?.c ?? 'default';
```

**Unpinned Dependencies — Versiones abiertas:**
```
# ❌ PELIGROSO: versiones sin fijar (cambios breaking inesperados)
# requirements.txt
flask
requests
sqlalchemy
celery

# ✅ SEGURO: versiones fijadas con lockfile
# requirements.txt
flask==3.0.2
requests==2.31.0
sqlalchemy==2.0.27
celery==5.3.6

# Y generar lockfile:
# pip freeze > requirements.lock
# O usar pip-tools: pip-compile requirements.in
```

**Abandoned Dependencies — Paquete sin mantenimiento:**
```python
# ❌ RIESGOSO: dependencia sin commits en 3+ años
# requirements.txt
python-jose==3.3.0        # Último release: 2021, vulnerabilidades sin parchar
pycrypto==2.6.1           # ABANDONADO, reemplazado por pycryptodome

# ✅ ACTUALIZADO: alternativas mantenidas activamente
# requirements.txt
pyjwt==2.8.0              # Activamente mantenido, alternativa a python-jose
pycryptodome==3.20.0      # Reemplazo activo de pycrypto
```

**License Conflict — Licencias incompatibles:**
```
# ❌ CONFLICTO: proyecto MIT usando dependencia AGPL
# Un proyecto con licencia MIT que incluye:
some-agpl-library==1.0.0  # AGPL-3.0: obliga a publicar TODO el código fuente

# ✅ COMPATIBLE: verificar compatibilidad de licencias
# Licencias generalmente seguras para proyectos comerciales:
# MIT, BSD-2, BSD-3, Apache-2.0, ISC, Unlicense
# Licencias que requieren atención:
# LGPL (linking), GPL (copyleft), AGPL (network copyleft)
```

### Indicadores positivos

- **Lockfile** presente y actualizado (`package-lock.json`, `poetry.lock`, `Pipfile.lock`, `go.sum`).
- **Dependabot** / **Renovate** configurado para actualizaciones automáticas de seguridad.
- **Auditoría automática** en CI (`npm audit`, `pip-audit`, `safety check`, `snyk test`).
- **Licencias documentadas** y verificadas con herramientas (`license-checker`, `pip-licenses`).
- **Dependencias mínimas**: cada dependencia tiene una justificación clara.
- **Selective imports** (`import { debounce } from 'lodash/debounce'` en lugar de `import _ from 'lodash'`).
- **Vendor policy** documentada: criterios claros para aceptar nuevas dependencias.
- `.npmrc` o `.pypirc` configurados con **registry privado** verificado.

### Herramientas y técnicas

**Patrones grep para detección:**
```bash
# Verificar presencia de lockfiles
ls -la package-lock.json yarn.lock pnpm-lock.yaml poetry.lock Pipfile.lock go.sum Cargo.lock 2>/dev/null

# Buscar dependencias sin versión fijada
grep -vE "==|~=|@" requirements.txt 2>/dev/null  # Python
grep -E '"[*^~>]' package.json 2>/dev/null | grep -v devDependencies  # Node

# Contar dependencias totales vs usadas
grep -c "." requirements.txt 2>/dev/null
grep -rnE "^(import|from)" --include="*.py" | awk -F'import ' '{print $2}' | awk '{print $1}' | sort -u

# Buscar imports de librerías completas en lugar de selectivos
grep -rnE "import \* from|from \w+ import \*|import \w+$" --include="*.py" --include="*.js"

# Verificar .npmrc / .pypirc por registries sospechosos
cat .npmrc 2>/dev/null | grep registry
cat ~/.pypirc 2>/dev/null | grep index-url

# Buscar dependencias que podrían reemplazarse con nativos
grep -rnE "require\(['\"]moment['\"]|from ['\"]moment['\"]" --include="*.js" --include="*.ts"  # moment.js → Intl/dayjs
grep -rnE "require\(['\"]underscore['\"]|from ['\"]underscore['\"]" --include="*.js"  # underscore → Array natives
grep -rnE "require\(['\"]request['\"]|from ['\"]request['\"]" --include="*.js"  # request → fetch/undici
```

**Qué buscar manualmente:**
- Dependencias duplicadas que hacen lo mismo (ej: `axios` y `node-fetch` en el mismo proyecto).
- `devDependencies` que deberían ser `dependencies` o viceversa.
- Paquetes con `0.x` que podrían no ser estables para producción.
- Cantidad total de dependencias transitivas (`npm ls --all | wc -l`): si son cientos, evaluar alternativas más ligeras.
- Fecha del último commit/release de dependencias críticas (seguridad, auth, crypto).

---

## Notas de uso

### Priorización de hallazgos

Los hallazgos de cada eje se clasifican por severidad:

| Severidad | Descripción | Acción requerida |
|-----------|-------------|------------------|
| 🔴 **Crítica** | Vulnerabilidad explotable, data loss, crash en producción | Fix inmediato |
| 🟠 **Alta** | Problema serio que afecta seguridad, rendimiento o estabilidad | Fix en el sprint actual |
| 🟡 **Media** | Mejora importante para mantenibilidad o calidad | Planificar en backlog |
| 🔵 **Baja** | Sugerencia de mejora, best practice | Considerar para refactor |
| ⚪ **Info** | Observación informativa, patrón interesante | Documentar para referencia |

### Orden de análisis recomendado

1. **🔒 Seguridad** — Siempre primero: impacto directo en usuarios y negocio.
2. **📦 Dependencias** — Complementa seguridad: vulnerabilidades en supply chain.
3. **⚡ Rendimiento** — Problemas que afectan la experiencia del usuario.
4. **🏗️ Arquitectura** — Problemas estructurales que dificultan el mantenimiento.
5. **🧹 Calidad** — Code smells y deuda técnica.
6. **🧪 Testing** — Evaluar la red de seguridad existente.
