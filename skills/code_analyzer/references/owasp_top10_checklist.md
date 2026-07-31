# Checklist OWASP Top 10 (2021)

Referencia accionable para el eje de Seguridad del Code Analyzer. Consulta este documento durante la Fase 2 del análisis para verificar cada categoría sistemáticamente.

---

## A01:2021 – Broken Access Control

**Descripción:** Fallas en la aplicación de restricciones sobre qué pueden hacer los usuarios autenticados. Permite que usuarios actúen fuera de sus permisos previstos, accediendo a datos o funciones no autorizadas.

### CWEs Mapeados

| CWE ID | Nombre (EN) | Explicación (ES) |
|--------|-------------|-------------------|
| CWE-200 | Exposure of Sensitive Information | Exposición de información sensible a actores no autorizados |
| CWE-201 | Insertion of Sensitive Information Into Sent Data | Inclusión de datos sensibles en respuestas enviadas al cliente |
| CWE-352 | Cross-Site Request Forgery (CSRF) | Falsificación de solicitudes entre sitios; acciones no autorizadas en nombre del usuario |
| CWE-285 | Improper Authorization | Autorización incorrecta o ausente antes de ejecutar operaciones |
| CWE-639 | Authorization Bypass Through User-Controlled Key | Evasión de autorización mediante claves controladas por el usuario (IDOR) |
| CWE-862 | Missing Authorization | Ausencia total de verificación de autorización |
| CWE-863 | Incorrect Authorization | Lógica de autorización implementada de forma incorrecta |

### Qué buscar en el código

**Patrones vulnerables (anti-patterns):**

- Acceso directo a objetos mediante IDs proporcionados por el usuario sin verificación de propiedad (IDOR).
- Endpoints que no verifican roles/permisos antes de ejecutar acciones.
- Ausencia de middleware de autorización en rutas sensibles.
- Modificación de datos de otros usuarios cambiando parámetros (`userId`, `accountId`).

**Strings grep-ables:**
```
req.params.id
req.query.userId
req.body.accountId
@app.route  (sin decorador de autorización)
router.get  (sin middleware de auth)
```

**Ejemplo vulnerable (JavaScript / Express):**
```javascript
// ❌ VULNERABLE: No verifica que el usuario sea dueño del recurso
app.get('/api/orders/:orderId', async (req, res) => {
  const order = await Order.findById(req.params.orderId);
  res.json(order); // Cualquier usuario autenticado puede ver cualquier orden
});
```

**Ejemplo seguro (JavaScript / Express):**
```javascript
// ✅ SEGURO: Verifica propiedad del recurso
app.get('/api/orders/:orderId', authenticate, async (req, res) => {
  const order = await Order.findOne({
    _id: req.params.orderId,
    userId: req.user.id  // Filtra por el usuario autenticado
  });
  if (!order) return res.status(404).json({ error: 'Not found' });
  res.json(order);
});
```

**Ejemplo vulnerable (Python / Flask):**
```python
# ❌ VULNERABLE: Cualquier usuario puede eliminar cualquier cuenta
@app.route('/api/users/<user_id>', methods=['DELETE'])
@login_required
def delete_user(user_id):
    user = User.query.get(user_id)
    db.session.delete(user)
    db.session.commit()
    return jsonify({"msg": "deleted"})
```

**Ejemplo seguro (Python / Flask):**
```python
# ✅ SEGURO: Verifica que el usuario solo pueda eliminar su propia cuenta o sea admin
@app.route('/api/users/<user_id>', methods=['DELETE'])
@login_required
def delete_user(user_id):
    if current_user.id != int(user_id) and not current_user.is_admin:
        abort(403)
    user = User.query.get_or_404(user_id)
    db.session.delete(user)
    db.session.commit()
    return jsonify({"msg": "deleted"})
```

### Señales de riesgo (Risk Signals)

- API REST sin middleware de autorización global.
- Rutas administrativas accesibles sin verificación de rol.
- Ausencia de tests de autorización en la suite de pruebas.
- Frontend que oculta elementos de UI en lugar de restringir en backend.
- Uso de `cors({ origin: '*' })` en producción.

---

## A02:2021 – Cryptographic Failures

**Descripción:** Fallas relacionadas con la criptografía (o su ausencia), que frecuentemente resultan en la exposición de datos sensibles. Incluye uso de algoritmos débiles, gestión insegura de claves y transmisión de datos sin cifrar.

### CWEs Mapeados

| CWE ID | Nombre (EN) | Explicación (ES) |
|--------|-------------|-------------------|
| CWE-259 | Use of Hard-coded Password | Contraseñas codificadas directamente en el código fuente |
| CWE-261 | Weak Encoding for Password | Uso de codificación débil (no cifrado) para almacenar contraseñas |
| CWE-327 | Use of a Broken or Risky Cryptographic Algorithm | Uso de algoritmos criptográficos rotos o riesgosos (MD5, SHA1, DES) |
| CWE-328 | Use of Weak Hash without Salt | Uso de hash débil sin sal (salt) para almacenar contraseñas |
| CWE-330 | Use of Insufficiently Random Values | Uso de valores insuficientemente aleatorios para operaciones de seguridad |
| CWE-311 | Missing Encryption of Sensitive Data | Ausencia de cifrado para datos sensibles en tránsito o reposo |
| CWE-312 | Cleartext Storage of Sensitive Information | Almacenamiento en texto plano de información sensible |
| CWE-798 | Use of Hard-coded Credentials | Credenciales (API keys, tokens) embebidas en el código |

### Qué buscar en el código

**Patrones vulnerables (anti-patterns):**

- Algoritmos de hash obsoletos: `MD5`, `SHA1` para contraseñas.
- Claves, tokens o secrets hardcodeados en el código fuente.
- Transmisión de datos sensibles sobre HTTP (no HTTPS).
- Almacenamiento de contraseñas en texto plano o con cifrado reversible.
- Generadores de números aleatorios no criptográficos para tokens de seguridad.

**Strings grep-ables:**
```
md5(
sha1(
createHash('md5')
createHash('sha1')
DES
password =
secret =
api_key =
API_KEY =
"http://"
Math.random()
random.random()
base64.b64encode  (como sustituto de cifrado)
```

**Ejemplo vulnerable (JavaScript):**
```javascript
// ❌ VULNERABLE: Hash MD5 sin salt para contraseñas
const crypto = require('crypto');
const hashedPassword = crypto.createHash('md5').update(password).digest('hex');

// ❌ VULNERABLE: Secret hardcodeado
const JWT_SECRET = 'mi-super-secreto-123';
```

**Ejemplo seguro (JavaScript):**
```javascript
// ✅ SEGURO: bcrypt con salt automático
const bcrypt = require('bcrypt');
const hashedPassword = await bcrypt.hash(password, 12);

// ✅ SEGURO: Secret desde variable de entorno
const JWT_SECRET = process.env.JWT_SECRET;
if (!JWT_SECRET) throw new Error('JWT_SECRET not configured');
```

**Ejemplo vulnerable (Python):**
```python
# ❌ VULNERABLE: SHA1 sin salt
import hashlib
hashed = hashlib.sha1(password.encode()).hexdigest()

# ❌ VULNERABLE: Token predecible
import random
token = str(random.randint(100000, 999999))
```

**Ejemplo seguro (Python):**
```python
# ✅ SEGURO: Argon2 para hashing de contraseñas
from argon2 import PasswordHasher
ph = PasswordHasher()
hashed = ph.hash(password)

# ✅ SEGURO: Token criptográficamente seguro
import secrets
token = secrets.token_urlsafe(32)
```

### Señales de riesgo (Risk Signals)

- Archivos `.env` commiteados en el repositorio (verificar `.gitignore`).
- Ausencia de dependencias de hashing seguro (`bcrypt`, `argon2`, `scrypt`) en `package.json` / `requirements.txt`.
- Conexiones a bases de datos sin TLS/SSL.
- Certificados auto-firmados en producción.
- Logs que contienen datos sensibles (contraseñas, tokens, PII).

---

## A03:2021 – Injection

**Descripción:** Ocurre cuando datos no confiables se envían a un intérprete como parte de un comando o consulta. Incluye SQL injection, NoSQL injection, OS command injection, LDAP injection y XSS (Cross-Site Scripting, ahora fusionado aquí).

### CWEs Mapeados

| CWE ID | Nombre (EN) | Explicación (ES) |
|--------|-------------|-------------------|
| CWE-79 | Cross-site Scripting (XSS) | Inyección de scripts maliciosos en páginas vistas por otros usuarios |
| CWE-89 | SQL Injection | Inyección de código SQL a través de entradas no sanitizadas |
| CWE-73 | External Control of File Name or Path | Control externo del nombre o ruta de archivo (Path Traversal) |
| CWE-77 | Command Injection | Inyección de comandos del sistema operativo |
| CWE-78 | OS Command Injection | Inyección de comandos OS vía parámetros de entrada |
| CWE-94 | Code Injection | Inyección de código arbitrario que es ejecutado por la aplicación |
| CWE-917 | Expression Language Injection | Inyección en lenguajes de expresión de templates (SSTI) |
| CWE-1321 | Prototype Pollution | Contaminación del prototipo en objetos JavaScript |

### Qué buscar en el código

**Patrones vulnerables (anti-patterns):**

- Concatenación de strings para construir queries SQL/NoSQL.
- Uso de `eval()`, `exec()`, `Function()` con entrada del usuario.
- Llamadas a sistema (`child_process.exec`, `os.system`, `subprocess.shell=True`) con input del usuario.
- Renderizado de HTML sin escapar datos del usuario (XSS).
- Template engines sin auto-escaping habilitado.

**Strings grep-ables:**
```
eval(
exec(
Function(
child_process
os.system(
subprocess.call(.*shell=True
.format(.*SELECT
f"SELECT
`SELECT.*${
"SELECT.*" +
innerHTML
document.write(
.html(    (jQuery)
dangerouslySetInnerHTML
$where   (MongoDB)
$regex   (MongoDB sin sanitizar)
```

**Ejemplo vulnerable (JavaScript — SQL Injection):**
```javascript
// ❌ VULNERABLE: Concatenación directa en query SQL
app.get('/api/users', (req, res) => {
  const query = `SELECT * FROM users WHERE name = '${req.query.name}'`;
  db.query(query, (err, results) => res.json(results));
});
```

**Ejemplo seguro (JavaScript — Parameterized Query):**
```javascript
// ✅ SEGURO: Consulta parametrizada
app.get('/api/users', (req, res) => {
  const query = 'SELECT * FROM users WHERE name = ?';
  db.query(query, [req.query.name], (err, results) => res.json(results));
});
```

**Ejemplo vulnerable (Python — Command Injection):**
```python
# ❌ VULNERABLE: Input del usuario directo en comando del sistema
import os
filename = request.args.get('file')
os.system(f'cat /var/data/{filename}')  # filename = "; rm -rf /"
```

**Ejemplo seguro (Python — Comando seguro):**
```python
# ✅ SEGURO: Uso de subprocess con lista de argumentos (sin shell)
import subprocess
import shlex
filename = request.args.get('file')
# Validar y sanitizar
if not re.match(r'^[a-zA-Z0-9_\-\.]+$', filename):
    abort(400)
subprocess.run(['cat', f'/var/data/{filename}'], shell=False, check=True)
```

**Ejemplo vulnerable (JavaScript — XSS):**
```javascript
// ❌ VULNERABLE: Renderizado directo de HTML del usuario
document.getElementById('output').innerHTML = userInput;
```

**Ejemplo seguro (JavaScript — XSS prevention):**
```javascript
// ✅ SEGURO: Uso de textContent o librería de sanitización
document.getElementById('output').textContent = userInput;
// O con DOMPurify:
document.getElementById('output').innerHTML = DOMPurify.sanitize(userInput);
```

### Señales de riesgo (Risk Signals)

- Ausencia de ORM o query builder; queries SQL construidas manualmente.
- Uso de `shell=True` en subprocess de Python.
- Aplicación que procesa archivos subidos sin validación de tipo/contenido.
- Ausencia de Content Security Policy (CSP) en headers HTTP.
- Templates sin auto-escaping (`| safe` en Jinja2, `{{{ }}}` en Handlebars).

---

## A04:2021 – Insecure Design

**Descripción:** Categoría enfocada en riesgos relacionados con defectos de diseño y arquitectura. No se trata de una implementación incorrecta, sino de la ausencia de controles de seguridad desde el diseño. Incluye falta de threat modeling, diseño sin principio de mínimo privilegio y ausencia de limitaciones de negocio.

### CWEs Mapeados

| CWE ID | Nombre (EN) | Explicación (ES) |
|--------|-------------|-------------------|
| CWE-209 | Generation of Error Message Containing Sensitive Information | Mensajes de error que revelan información interna del sistema |
| CWE-256 | Plaintext Storage of a Password | Almacenamiento de contraseñas sin protección criptográfica |
| CWE-501 | Trust Boundary Violation | Violación de límites de confianza; mezcla de datos confiables y no confiables |
| CWE-522 | Insufficiently Protected Credentials | Credenciales protegidas de forma insuficiente |
| CWE-602 | Client-Side Enforcement of Server-Side Security | Seguridad implementada solo en el lado del cliente |
| CWE-840 | Business Logic Errors | Errores de lógica de negocio que permiten acciones no previstas |

### Qué buscar en el código

**Patrones vulnerables (anti-patterns):**

- Validaciones críticas solo en frontend (sin validación en backend).
- Flujos de recuperación de contraseña que revelan si un email existe.
- Ausencia de rate limiting en endpoints sensibles (login, registro, reset password).
- Flujos de negocio que permiten saltear pasos (checkout sin validar stock).
- Mensajes de error que revelan stack traces o estructura interna.

**Strings grep-ables:**
```
// TODO
// FIXME
// HACK
stack:
stackTrace
.catch(err => res.json(err))
console.error(err)
if (isAdmin)   (verificación solo en frontend)
price  (calculado en el cliente)
discount  (sin validación server-side)
```

**Ejemplo vulnerable (JavaScript):**
```javascript
// ❌ VULNERABLE: Precio calculado en el cliente y confiado por el servidor
app.post('/api/checkout', (req, res) => {
  const { items, totalPrice } = req.body;
  // El servidor confía en el precio enviado por el cliente
  processPayment(totalPrice);
});
```

**Ejemplo seguro (JavaScript):**
```javascript
// ✅ SEGURO: El servidor recalcula el precio
app.post('/api/checkout', async (req, res) => {
  const { items } = req.body;
  const totalPrice = await calculateServerSidePrice(items);
  processPayment(totalPrice);
});
```

**Ejemplo vulnerable (Python):**
```python
# ❌ VULNERABLE: Revela si el email existe en el sistema
@app.route('/api/forgot-password', methods=['POST'])
def forgot_password():
    email = request.json.get('email')
    user = User.query.filter_by(email=email).first()
    if not user:
        return jsonify({"error": "Email no encontrado"}), 404  # Enumeración
    send_reset_email(user)
    return jsonify({"msg": "Email enviado"})
```

**Ejemplo seguro (Python):**
```python
# ✅ SEGURO: Respuesta genérica sin revelar existencia del email
@app.route('/api/forgot-password', methods=['POST'])
def forgot_password():
    email = request.json.get('email')
    user = User.query.filter_by(email=email).first()
    if user:
        send_reset_email(user)
    # Siempre la misma respuesta, independientemente de si el email existe
    return jsonify({"msg": "Si el email existe, recibirás instrucciones"})
```

### Señales de riesgo (Risk Signals)

- Ausencia de documentación de threat model o diagramas de arquitectura de seguridad.
- No hay tests de seguridad (solo tests funcionales).
- Monolito sin separación de dominios de confianza.
- Lógica de negocio crítica implementada solo en el frontend.
- Ausencia de rate limiting o throttling en la API.

---

## A05:2021 – Security Misconfiguration

**Descripción:** Configuraciones de seguridad incorrectas, incompletas o por defecto. Incluye servicios innecesarios habilitados, cuentas por defecto activas, error handling que revela demasiada información, features de seguridad deshabilitadas y headers HTTP faltantes.

### CWEs Mapeados

| CWE ID | Nombre (EN) | Explicación (ES) |
|--------|-------------|-------------------|
| CWE-2 | Environmental Security Flaw | Falla de seguridad ambiental por configuración incorrecta |
| CWE-11 | ASP.NET Misconfiguration: Creating Debug Binary | Binarios compilados en modo debug en producción |
| CWE-13 | ASP.NET Misconfiguration: Password in Configuration File | Contraseñas en archivos de configuración sin cifrar |
| CWE-15 | External Control of System or Configuration Setting | Control externo de configuración del sistema |
| CWE-16 | Configuration | Problemas generales de configuración de seguridad |
| CWE-388 | Error Handling | Manejo de errores que revela información sensible |
| CWE-532 | Insertion of Sensitive Information into Log File | Información sensible registrada en archivos de log |
| CWE-942 | Permissive Cross-domain Policy with Untrusted Domains | Políticas de dominio cruzado permisivas |

### Qué buscar en el código

**Patrones vulnerables (anti-patterns):**

- Debug mode habilitado en producción (`DEBUG = True`).
- CORS permisivo (`origin: '*'`).
- Headers de seguridad faltantes (CSP, HSTS, X-Frame-Options).
- Directory listing habilitado en servidores web.
- Endpoints de administración o debug expuestos.
- Versiones de dependencias con vulnerabilidades conocidas.

**Strings grep-ables:**
```
DEBUG = True
debug: true
DEBUG=true
cors({ origin: '*' })
Access-Control-Allow-Origin: *
X-Powered-By
server.enableDebugging
/admin
/debug
/swagger
/graphql  (sin autenticación)
helmet  (verificar que se usa)
app.use(helmet())  (si AUSENTE es un problema)
NODE_ENV !== 'production'  (verificar manejo correcto)
```

**Ejemplo vulnerable (JavaScript / Express):**
```javascript
// ❌ VULNERABLE: Sin headers de seguridad, CORS abierto, stack traces expuestos
const app = express();
app.use(cors()); // origin: * por defecto
app.use((err, req, res, next) => {
  res.status(500).json({
    error: err.message,
    stack: err.stack  // Stack trace expuesto
  });
});
```

**Ejemplo seguro (JavaScript / Express):**
```javascript
// ✅ SEGURO: Headers de seguridad, CORS restringido, errores genéricos
const helmet = require('helmet');
const app = express();

app.use(helmet());
app.use(cors({
  origin: ['https://miapp.com'],
  methods: ['GET', 'POST'],
  credentials: true
}));

app.use((err, req, res, next) => {
  console.error(err); // Log interno
  res.status(500).json({ error: 'Internal server error' }); // Respuesta genérica
});
```

**Ejemplo vulnerable (Python / Django):**
```python
# ❌ VULNERABLE: settings.py en producción
DEBUG = True
ALLOWED_HOSTS = ['*']
```

**Ejemplo seguro (Python / Django):**
```python
# ✅ SEGURO: settings.py para producción
DEBUG = False
ALLOWED_HOSTS = ['miapp.com', 'www.miapp.com']
SECURE_SSL_REDIRECT = True
SESSION_COOKIE_SECURE = True
CSRF_COOKIE_SECURE = True
SECURE_HSTS_SECONDS = 31536000
```

### Señales de riesgo (Risk Signals)

- Archivos de configuración con valores por defecto no modificados.
- Ausencia de `helmet` (Node.js) o middleware de seguridad equivalente.
- `docker-compose.yml` exponiendo puertos de base de datos al host.
- Swagger/OpenAPI accesible sin autenticación en producción.
- `.env.example` con credenciales reales.

---

## A06:2021 – Vulnerable and Outdated Components

**Descripción:** Uso de componentes (librerías, frameworks, módulos) con vulnerabilidades conocidas o que ya no reciben soporte. Incluye dependencias directas e indirectas (transitivas).

### CWEs Mapeados

| CWE ID | Nombre (EN) | Explicación (ES) |
|--------|-------------|-------------------|
| CWE-1035 | OWASP Top Ten 2017 Category A9 | Categoría histórica para componentes vulnerables |
| CWE-1104 | Use of Unmaintained Third Party Components | Uso de componentes de terceros sin mantenimiento activo |

### Qué buscar en el código

**Patrones vulnerables (anti-patterns):**

- Dependencias sin version pinning (uso de `*` o `latest`).
- Lock files (`package-lock.json`, `poetry.lock`) ausentes del repositorio.
- Ausencia de herramientas de auditoría de dependencias (`npm audit`, `pip-audit`, `snyk`).
- Dependencias con CVEs conocidos sin actualizar.
- Uso de versiones de runtime obsoletas (Node.js < LTS, Python 2.x).

**Strings grep-ables (en archivos de configuración):**
```
"*"           (en package.json para versión)
"latest"      (en package.json para versión)
lodash        (versiones < 4.17.21)
express       (versiones < 4.19)
django        (verificar contra versiones soportadas)
flask         (verificar contra versiones soportadas)
jsonwebtoken  (versiones < 9.0)
axios         (versiones < 1.6)
```

**Verificación automatizada:**
```bash
# Node.js
npm audit
npx npm-check-updates

# Python
pip-audit
safety check

# General
snyk test
```

**Ejemplo vulnerable (package.json):**
```json
{
  "dependencies": {
    "lodash": "4.17.11",
    "express": "4.16.0",
    "serialize-javascript": "1.9.1"
  }
}
```

**Ejemplo seguro (package.json):**
```json
{
  "dependencies": {
    "lodash": "^4.17.21",
    "express": "^4.21.0",
    "serialize-javascript": "^6.0.2"
  }
}
```

### Señales de riesgo (Risk Signals)

- Ausencia de CI/CD pipeline con auditoría de dependencias.
- `package-lock.json` o `poetry.lock` en `.gitignore`.
- Última actualización de dependencias hace más de 6 meses.
- Dependencias descargadas de fuentes no oficiales (registros privados sin verificar).
- Ausencia de Dependabot, Renovate, o herramienta equivalente.

---

## A07:2021 – Identification and Authentication Failures

**Descripción:** Fallas en la confirmación de identidad del usuario, autenticación y gestión de sesiones. Permite ataques de fuerza bruta, credential stuffing, uso de contraseñas débiles y session hijacking.

### CWEs Mapeados

| CWE ID | Nombre (EN) | Explicación (ES) |
|--------|-------------|-------------------|
| CWE-255 | Credentials Management Errors | Errores en la gestión de credenciales |
| CWE-287 | Improper Authentication | Autenticación incorrecta o ausente |
| CWE-288 | Authentication Bypass Using an Alternate Path | Evasión de autenticación usando rutas alternativas |
| CWE-290 | Authentication Bypass by Spoofing | Evasión de autenticación por suplantación de identidad |
| CWE-294 | Authentication Bypass by Capture-replay | Evasión de autenticación por captura y repetición de tokens |
| CWE-307 | Improper Restriction of Excessive Authentication Attempts | Sin restricción de intentos excesivos de autenticación |
| CWE-384 | Session Fixation | Fijación de sesión; el ID de sesión no cambia tras login |
| CWE-613 | Insufficient Session Expiration | Expiración insuficiente de sesiones |

### Qué buscar en el código

**Patrones vulnerables (anti-patterns):**

- Autenticación custom en lugar de usar librerías probadas.
- Tokens JWT sin expiración o con expiración excesiva.
- Contraseñas sin política de complejidad mínima.
- Sesiones que no se invalidan tras logout.
- Ausencia de rate limiting en el endpoint de login.
- Comparación de contraseñas no segura contra timing attacks.
- MFA (Multi-Factor Authentication) ausente para operaciones críticas.

**Strings grep-ables:**
```
expiresIn: '30d'
expiresIn: '365d'
jwt.sign(.*expiresIn
session.destroy  (verificar que se invoca en logout)
password.length > 4  (política de contraseña débil)
password.length >= 6  (sigue siendo débil)
bcrypt.compare  (verificar uso correcto)
== password    (comparación directa de contraseñas)
=== password
req.session.regenerate  (si AUSENTE tras login = session fixation)
```

**Ejemplo vulnerable (JavaScript):**
```javascript
// ❌ VULNERABLE: JWT sin expiración, sin rate limiting
app.post('/api/login', async (req, res) => {
  const { email, password } = req.body;
  const user = await User.findOne({ email });
  if (user && user.password === password) {  // Comparación directa
    const token = jwt.sign({ id: user.id }, SECRET); // Sin expiresIn
    res.json({ token });
  }
});
```

**Ejemplo seguro (JavaScript):**
```javascript
// ✅ SEGURO: bcrypt, expiración, rate limiting
const rateLimit = require('express-rate-limit');
const loginLimiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutos
  max: 5, // máximo 5 intentos
  message: 'Too many login attempts'
});

app.post('/api/login', loginLimiter, async (req, res) => {
  const { email, password } = req.body;
  const user = await User.findOne({ email });
  if (!user || !(await bcrypt.compare(password, user.hashedPassword))) {
    return res.status(401).json({ error: 'Invalid credentials' }); // Mensaje genérico
  }
  const token = jwt.sign({ id: user.id }, SECRET, { expiresIn: '1h' });
  res.json({ token });
});
```

**Ejemplo vulnerable (Python):**
```python
# ❌ VULNERABLE: Sin expiración de sesión, sin regenerar session ID
@app.route('/login', methods=['POST'])
def login():
    user = authenticate(request.form['username'], request.form['password'])
    if user:
        session['user_id'] = user.id  # Session fixation: no regenera
        session.permanent = True
        app.permanent_session_lifetime = timedelta(days=365)  # 1 año
        return redirect('/dashboard')
```

**Ejemplo seguro (Python):**
```python
# ✅ SEGURO: Regeneración de sesión, expiración razonable, rate limiting
from flask_limiter import Limiter

limiter = Limiter(app, default_limits=["200 per day"])

@app.route('/login', methods=['POST'])
@limiter.limit("5 per minute")
def login():
    user = authenticate(request.form['username'], request.form['password'])
    if user:
        session.clear()  # Limpiar sesión anterior
        session.regenerate()  # Nuevo session ID (previene session fixation)
        session['user_id'] = user.id
        session.permanent = True
        app.permanent_session_lifetime = timedelta(hours=2)
        return redirect('/dashboard')
    return render_template('login.html', error='Invalid credentials')
```

### Señales de riesgo (Risk Signals)

- Ausencia de `express-rate-limit`, `flask-limiter`, o equivalente.
- Tokens JWT con `expiresIn` mayor a 24 horas.
- Endpoint de login sin protección contra brute force.
- Ausencia de MFA para usuarios administrativos.
- Cookies de sesión sin flags `Secure`, `HttpOnly`, `SameSite`.

---

## A08:2021 – Software and Data Integrity Failures

**Descripción:** Fallas relacionadas con código e infraestructura que no protegen contra violaciones de integridad. Incluye uso de plugins, librerías o módulos de fuentes no confiables, pipelines CI/CD inseguros, y auto-update sin verificación de integridad. Incluye también deserialización insegura.

### CWEs Mapeados

| CWE ID | Nombre (EN) | Explicación (ES) |
|--------|-------------|-------------------|
| CWE-345 | Insufficient Verification of Data Authenticity | Verificación insuficiente de autenticidad de datos |
| CWE-353 | Missing Support for Integrity Check | Ausencia de verificación de integridad |
| CWE-426 | Untrusted Search Path | Ruta de búsqueda no confiable para componentes |
| CWE-494 | Download of Code Without Integrity Check | Descarga de código sin verificación de integridad |
| CWE-502 | Deserialization of Untrusted Data | Deserialización de datos no confiables |
| CWE-565 | Reliance on Cookies without Validation and Integrity Checking | Dependencia de cookies sin validación de integridad |
| CWE-829 | Inclusion of Functionality from Untrusted Control Sphere | Inclusión de funcionalidad de fuentes no controladas |
| CWE-915 | Improperly Controlled Modification of Dynamically-Determined Object Attributes | Modificación indebida de atributos de objetos (Mass Assignment) |

### Qué buscar en el código

**Patrones vulnerables (anti-patterns):**

- Deserialización de datos no confiables (`pickle.loads`, `yaml.load`, `unserialize`).
- Scripts de CDN sin SRI (Subresource Integrity).
- Pipelines CI/CD que ejecutan código de PRs sin revisión.
- Mass assignment: actualización de objetos completos desde input del usuario.
- Auto-update de dependencias sin verificación de firma.

**Strings grep-ables:**
```
pickle.loads(
pickle.load(
yaml.load(    (sin Loader=SafeLoader)
yaml.unsafe_load(
JSON.parse(   (con eval como fallback)
eval(
unserialize(
Object.assign({}, req.body)
_.merge(
<script src="http   (CDN sin integrity=)
integrity=     (verificar que ESTÁ presente en scripts externos)
mass_assignment
**request.json
```

**Ejemplo vulnerable (Python — Deserialización insegura):**
```python
# ❌ VULNERABLE: pickle deserializa datos no confiables (RCE potencial)
import pickle
data = pickle.loads(request.data)  # Ejecución remota de código

# ❌ VULNERABLE: YAML inseguro
import yaml
config = yaml.load(user_input)  # Puede ejecutar código arbitrario
```

**Ejemplo seguro (Python):**
```python
# ✅ SEGURO: Uso de JSON para datos no confiables
import json
data = json.loads(request.data)

# ✅ SEGURO: YAML con SafeLoader
import yaml
config = yaml.load(user_input, Loader=yaml.SafeLoader)
```

**Ejemplo vulnerable (JavaScript — Mass Assignment):**
```javascript
// ❌ VULNERABLE: Spread operator permite asignar campos internos
app.put('/api/users/:id', async (req, res) => {
  await User.findByIdAndUpdate(req.params.id, { ...req.body });
  // El atacante puede enviar { "role": "admin" }
});
```

**Ejemplo seguro (JavaScript):**
```javascript
// ✅ SEGURO: Whitelist de campos permitidos
app.put('/api/users/:id', async (req, res) => {
  const { name, email, avatar } = req.body; // Solo campos permitidos
  await User.findByIdAndUpdate(req.params.id, { name, email, avatar });
});
```

### Señales de riesgo (Risk Signals)

- `<script>` tags sin atributo `integrity` cargando desde CDNs.
- Uso de `pickle` en Python con datos externos.
- CI/CD sin protección de ramas (branch protection).
- Ausencia de firma de commits o artefactos.
- `Object.assign` o spread con `req.body` completo en operaciones de actualización.

---

## A09:2021 – Security Logging and Monitoring Failures

**Descripción:** Sin logging y monitoreo suficientes, las brechas de seguridad no pueden detectarse a tiempo. Incluye eventos auditables no registrados, logs que no generan alertas, logs almacenados solo localmente y ausencia de umbrales de alerta.

### CWEs Mapeados

| CWE ID | Nombre (EN) | Explicación (ES) |
|--------|-------------|-------------------|
| CWE-117 | Improper Output Neutralization for Logs | Falta de neutralización de salida en logs (log injection) |
| CWE-223 | Omission of Security-relevant Information | Omisión de información relevante para seguridad en logs |
| CWE-532 | Insertion of Sensitive Information into Log File | Información sensible insertada en archivos de log |
| CWE-778 | Insufficient Logging | Logging insuficiente para eventos de seguridad |

### Qué buscar en el código

**Patrones vulnerables (anti-patterns):**

- Eventos de autenticación (login exitoso, fallido, logout) no registrados.
- Fallos de autorización silenciosos (sin log).
- Logs que contienen contraseñas, tokens o datos personales.
- Ausencia de correlación de logs (sin request ID).
- Logs solo en `console.log` / `print` sin sistema de logging estructurado.
- Sin alertas automáticas para eventos sospechosos.

**Strings grep-ables:**
```
console.log(
console.error(
print(         (en Python, sin logging module)
logger         (verificar que EXISTE y se USA)
winston
pino
bunyan
logging.       (Python logging module)
password       (verificar que NO aparece en logs)
token          (verificar que NO aparece en logs)
credit_card    (verificar que NO aparece en logs)
```

**Ejemplo vulnerable (JavaScript):**
```javascript
// ❌ VULNERABLE: Sin logging de eventos de seguridad, datos sensibles en log
app.post('/api/login', async (req, res) => {
  const { email, password } = req.body;
  console.log(`Login attempt: ${email} with password ${password}`); // Contraseña en log
  const user = await authenticate(email, password);
  if (!user) {
    return res.status(401).json({ error: 'Invalid' });
    // No se registra el intento fallido
  }
  res.json({ token: generateToken(user) });
});
```

**Ejemplo seguro (JavaScript):**
```javascript
// ✅ SEGURO: Logging estructurado sin datos sensibles
const logger = require('pino')();

app.post('/api/login', async (req, res) => {
  const { email, password } = req.body;
  const user = await authenticate(email, password);
  if (!user) {
    logger.warn({
      event: 'auth.login.failed',
      email,
      ip: req.ip,
      userAgent: req.get('user-agent'),
      timestamp: new Date().toISOString()
    });
    return res.status(401).json({ error: 'Invalid credentials' });
  }
  logger.info({
    event: 'auth.login.success',
    userId: user.id,
    ip: req.ip,
    timestamp: new Date().toISOString()
  });
  res.json({ token: generateToken(user) });
});
```

**Ejemplo vulnerable (Python):**
```python
# ❌ VULNERABLE: print sin estructura, datos sensibles expuestos
@app.route('/api/transfer', methods=['POST'])
def transfer():
    data = request.json
    print(f"Transfer: {data}")  # Puede contener datos sensibles
    process_transfer(data)
    return jsonify({"status": "ok"})
```

**Ejemplo seguro (Python):**
```python
# ✅ SEGURO: Logging estructurado con el módulo logging
import logging

logger = logging.getLogger('security')

@app.route('/api/transfer', methods=['POST'])
@login_required
def transfer():
    data = request.json
    logger.info('transfer.initiated', extra={
        'user_id': current_user.id,
        'amount': data.get('amount'),
        'destination': data.get('destination_masked'),  # Dato enmascarado
        'ip': request.remote_addr,
        'request_id': request.headers.get('X-Request-Id')
    })
    process_transfer(data)
    return jsonify({"status": "ok"})
```

### Señales de riesgo (Risk Signals)

- Sin dependencia de logging (`winston`, `pino`, `bunyan` en Node.js; `logging` config en Python).
- Solo `console.log` / `print` para debugging, no logging real.
- Ausencia de servicio centralizado de logs (ELK, Datadog, CloudWatch).
- No hay alertas configuradas para intentos de login fallidos masivos.
- Logs sin request ID o correlation ID para trazabilidad.

---

## A10:2021 – Server-Side Request Forgery (SSRF)

**Descripción:** Ocurre cuando una aplicación web obtiene un recurso remoto sin validar la URL proporcionada por el usuario. Permite al atacante forzar al servidor a hacer solicitudes a destinos inesperados, incluso detrás de firewalls, VPNs o listas de control de acceso de red (ACLs).

### CWEs Mapeados

| CWE ID | Nombre (EN) | Explicación (ES) |
|--------|-------------|-------------------|
| CWE-918 | Server-Side Request Forgery (SSRF) | El servidor realiza solicitudes a URLs controladas por el atacante |

### Qué buscar en el código

**Patrones vulnerables (anti-patterns):**

- Endpoints que aceptan URLs como parámetros y realizan solicitudes HTTP del lado del servidor.
- Funcionalidades de "preview de URL", "importar desde URL", "webhook callback".
- Acceso a servicios internos (metadata de cloud, Redis, bases de datos) mediante URLs manipuladas.
- Sin validación de esquema (permitir `file://`, `gopher://`, `dict://`).
- Sin validación de IP de destino (permitir `127.0.0.1`, `169.254.169.254`, rangos privados).

**Strings grep-ables:**
```
fetch(req.
fetch(url
axios.get(req.
axios.get(url
axios(req.body
request(req.
requests.get(
urllib.request.urlopen(
http.get(
curl_exec(
file_get_contents(
169.254.169.254   (metadata endpoint de cloud providers)
127.0.0.1
localhost
0.0.0.0
```

**Ejemplo vulnerable (JavaScript):**
```javascript
// ❌ VULNERABLE: El servidor hace fetch a una URL proporcionada por el usuario
app.post('/api/preview', async (req, res) => {
  const { url } = req.body;
  const response = await fetch(url);  // SSRF: url = "http://169.254.169.254/latest/meta-data/"
  const data = await response.text();
  res.json({ preview: data });
});
```

**Ejemplo seguro (JavaScript):**
```javascript
// ✅ SEGURO: Validación de URL con whitelist y bloqueo de IPs internas
const { URL } = require('url');
const dns = require('dns').promises;
const ipRangeCheck = require('ip-range-check');

const BLOCKED_RANGES = [
  '127.0.0.0/8', '10.0.0.0/8', '172.16.0.0/12',
  '192.168.0.0/16', '169.254.0.0/16', '0.0.0.0/8'
];
const ALLOWED_PROTOCOLS = ['http:', 'https:'];

app.post('/api/preview', async (req, res) => {
  const { url } = req.body;
  try {
    const parsed = new URL(url);
    // Validar protocolo
    if (!ALLOWED_PROTOCOLS.includes(parsed.protocol)) {
      return res.status(400).json({ error: 'Invalid protocol' });
    }
    // Resolver DNS y verificar IP
    const { address } = await dns.lookup(parsed.hostname);
    if (ipRangeCheck(address, BLOCKED_RANGES)) {
      return res.status(403).json({ error: 'Blocked destination' });
    }
    const response = await fetch(url, { redirect: 'error' }); // Sin seguir redirects
    const data = await response.text();
    res.json({ preview: data.substring(0, 5000) }); // Limitar respuesta
  } catch (err) {
    res.status(400).json({ error: 'Invalid URL' });
  }
});
```

**Ejemplo vulnerable (Python):**
```python
# ❌ VULNERABLE: requests.get con URL del usuario sin validación
@app.route('/api/fetch-page', methods=['POST'])
def fetch_page():
    url = request.json.get('url')
    response = requests.get(url)  # SSRF
    return jsonify({"content": response.text[:5000]})
```

**Ejemplo seguro (Python):**
```python
# ✅ SEGURO: Validación estricta de URL
import ipaddress
import socket
from urllib.parse import urlparse

BLOCKED_NETWORKS = [
    ipaddress.ip_network('127.0.0.0/8'),
    ipaddress.ip_network('10.0.0.0/8'),
    ipaddress.ip_network('172.16.0.0/12'),
    ipaddress.ip_network('192.168.0.0/16'),
    ipaddress.ip_network('169.254.0.0/16'),
]

def is_safe_url(url: str) -> bool:
    parsed = urlparse(url)
    if parsed.scheme not in ('http', 'https'):
        return False
    try:
        ip = socket.gethostbyname(parsed.hostname)
        ip_obj = ipaddress.ip_address(ip)
        return not any(ip_obj in net for net in BLOCKED_NETWORKS)
    except socket.gaierror:
        return False

@app.route('/api/fetch-page', methods=['POST'])
def fetch_page():
    url = request.json.get('url')
    if not is_safe_url(url):
        abort(400, 'URL not allowed')
    response = requests.get(url, allow_redirects=False, timeout=5)
    return jsonify({"content": response.text[:5000]})
```

### Señales de riesgo (Risk Signals)

- Funcionalidad de "importar desde URL" o "preview de enlace".
- Aplicación desplegada en cloud (AWS/GCP/Azure) sin bloqueo del metadata endpoint.
- Webhooks que aceptan URLs configurables por el usuario.
- Sin egress filtering (filtrado de tráfico saliente) en la red.
- `requests.get()` o `fetch()` con URLs dinámicas sin validación previa.

---

## Resumen Rápido de Verificación

| Categoría | Pregunta Clave de Verificación |
|-----------|-------------------------------|
| A01 Broken Access Control | ¿Cada endpoint verifica autorización del usuario para el recurso específico? |
| A02 Cryptographic Failures | ¿Se usan algoritmos modernos (bcrypt/argon2) y los secrets están externalizados? |
| A03 Injection | ¿Todas las queries están parametrizadas y el input del usuario se sanitiza? |
| A04 Insecure Design | ¿Las validaciones críticas se hacen server-side y existe rate limiting? |
| A05 Security Misconfiguration | ¿DEBUG está deshabilitado, CORS restringido y headers de seguridad presentes? |
| A06 Vulnerable Components | ¿Las dependencias están actualizadas y se auditan regularmente? |
| A07 Auth Failures | ¿Hay rate limiting en login, JWT con expiración corta y MFA disponible? |
| A08 Integrity Failures | ¿Se valida la integridad de datos deserializados y scripts externos tienen SRI? |
| A09 Logging Failures | ¿Los eventos de seguridad se registran con logging estructurado sin datos sensibles? |
| A10 SSRF | ¿Las URLs proporcionadas por usuarios se validan contra IPs internas y protocolos no-HTTP? |

---

> **Nota para el agente:** Usa esta checklist como referencia durante la Fase 2 (Análisis de Seguridad) del Code Analyzer. Para cada categoría, busca los patrones grep-ables en el código bajo análisis y documenta los hallazgos con la severidad correspondiente (Critical / High / Medium / Low / Info).
