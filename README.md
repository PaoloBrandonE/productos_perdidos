# Campus Encuentra — MVP Flutter Android y Web + Firebase

Sistema universitario de objetos perdidos y encontrados. El arranque real inicializa Firebase Authentication y Cloud Firestore del proyecto objetos-perdidos-a8668. No utiliza Supabase ni Cloud Storage. Los datos de demostración se conservan únicamente para pruebas de componentes aislados; el arranque normal consulta la base real.

## Funcionalidades conectadas

- Registro por correo/contraseña, inicio/cierre de sesión, recuperación de contraseña y edición de nombre.
- Publicación de objetos perdidos o encontrados, fotografía opcional, detalle y contacto público.
- Edición y eliminación por el propietario. Cada creación o edición vuelve a revisión; una publicación aprobada puede marcarse como resuelta.
- Inicio con las últimas 60 publicaciones aprobadas/resueltas y filtros combinables por texto (título, descripción, lugar), tipo, categoría, estado y fecha.
- Historial y publicaciones propias: últimas 100, ordenadas por fecha.
- Administración por rol: aprobar/rechazar, conteos reales por estado, anuncios académicos y revisión de reportes de errores.
- Estados de carga, error, reintento y ausencia de resultados; navegación responsive.

La búsqueda textual y los filtros del home se aplican en memoria sobre la consulta acotada a las últimas 60 publicaciones. No es un motor de búsqueda global ni incluye paginación avanzada. La moderación muestra las últimas 100 publicaciones y los anuncios administrativos los últimos 50. El contacto se muestra solo cuando el autor acepta que sea público. No hay chat interno ni custodia de objetos.

## Android

La app también se compila como APK nativa de Android, con las mismas cuentas y datos de Firebase. Paquete com.campusencuentra.app. Incluye cámara, galería y recuperación de fotografías tras cierre de actividad. Ver android/README.md para compilación, instalación y conservación de la firma local. No se agregó iOS.

```powershell
flutter build apk --release --dart-define-from-file=config/dev.local.json
```

## Configuración local de Firebase

Después de autenticar Firebase CLI con una cuenta autorizada:

```powershell
npx firebase-tools login
./scripts/configure_firebase.ps1
```

El script guarda config/dev.local.json y android/app/google-services.json, excluidos de Git. No reemplazar estos archivos existentes con plantillas vacías. Para configuración manual, usar las plantillas y completar los valores obtenidos del proyecto Firebase. Ver SECURITY.md para restricciones y alertas de claves cliente.

## Ejecutar en web

Requiere Flutter con Dart compatible con pubspec.yaml. Desde la raíz:

```powershell
flutter pub get
# Configurar primero los archivos locales con scripts/configure_firebase.ps1
flutter run -d chrome --web-port 8099 --dart-define-from-file=config/dev.local.json
```

Los valores de las API keys no tienen valor predeterminado en Dart ni están en las plantillas versionadas. Completar config/dev.local.json y el archivo local android/app/google-services.json desde la consola Firebase; ambos están excluidos de Git. Si ya existen, no reemplazarlos con los ejemplos vacíos. La API key web de Firebase identifica la aplicación; no es una credencial administrativa. Los permisos se aplican en firestore.rules, nunca mediante secretos incrustados en Flutter.

Si hay problemas de conexión o índices aún en construcción, la aplicación muestra el error y ofrece reintento; no sustituye los datos reales por ejemplos. Sin sesión se puede explorar y consultar publicaciones públicas; crear, editar, perfil e historial requieren autenticación.

## Base de datos

| Colección | Campos | Acceso |
| --- | --- | --- |
| users/{uid} | displayName, email, role | Propietario y administradores; creación con rol user |
| publications/{id} | authorId, title, description, kind, status, createdAt, place, category, contact, imageBase64 | approved/resolved públicos; pending/rejected solo propietario o admin |
| announcements/{id} | title, body, published, publishedAt | Publicados públicos; escritura administrativa |
| error_reports/{id} | authorId, summary, occurredAt, reviewed | Creación autenticada con códigos permitidos; lectura y revisión administrativa |

Firestore crea las colecciones al escribir el primer documento. No se incluyen publicaciones ni anuncios ficticios en la base de producción.

El rol admin se asigna desde una herramienta administrativa autenticada o desde la consola Firestore; los usuarios no pueden asignárselo. Para un administrador nuevo: crear primero su cuenta y luego cambiar users/{uid}.role a admin desde la consola. El propietario inicial ya fue preparado durante la instalación; si no tiene contraseña, debe elegirla mediante «Olvidé mi contraseña». No hay contraseñas predeterminadas ni secretos administrativos en el repositorio.

## Fotografías en base64

- Una fotografía opcional por publicación.
- Entrada JPEG, PNG o WebP: hasta 5 MiB y 16 megapíxeles.
- Reorientación y reducción proporcional a un máximo de 1024 px, sin ampliar imágenes pequeñas.
- Se descartan metadatos y se convierte a JPEG; máximo 180 KiB antes de base64.
- firestore.rules limita imageBase64 a 245760 caracteres y valida su tipo/alfabeto.
- El campo está excluido de los índices en firestore.indexes.json.

Es una decisión para el MVP: consultar publicaciones también descarga su fotografía. Para escalar conviene separar miniaturas/archivos y usar un almacenamiento de objetos. No se habilitó Cloud Storage ni se modificó la facturación.

## Arquitectura y trabajo en equipo

- lib/main.dart: arranque de infraestructura y ejecución.
- lib/app: MaterialApp.router, integración de rutas y política de acceso pura.
- lib/layouts: contenedores y navegación visual; no realizan consultas.
- lib/modules/user/home: composición pública, filtros y adaptación de contenido.
- lib/modules/user/publications: formularios, detalle y listado; publications.dart expone el historial como interfaz pública.
- lib/modules/user/history y search: rutas que reutilizan las interfaces funcionales existentes.
- lib/modules/auth y user/profile: acceso y perfil, usando el adaptador de sesión.
- lib/modules/admin: módulos administrativos independientes.
- lib/domain: modelos y contratos compartidos; coordinar cambios entre desarrolladores.
- lib/data: consultas, serialización Firestore, sesión, reportes y compresión de imágenes.
- lib/shared: tema y widgets realmente reutilizables.
- firestore.rules / firestore.indexes.json: validación, autorización e índices versionados.
- firebase.json / .firebaserc: emuladores, proyecto y hosting.
- config: ejemplo compartido y copia local excluida.
- test: pruebas Flutter y pruebas Node de reglas Firebase.

Desarrollador 1: home/búsqueda/filtros/responsive. Desarrollador 2: publicaciones/formularios/historial/perfil/imágenes. Desarrollador 3: administración. Coordinar cambios en domain, data, auth, shared, agregadores y configuración.

Cada módulo agrega pantallas en su propio routes.dart. Un módulo nuevo se registra en modules/user/routes.dart o modules/admin/routes.dart. Las pantallas no importan pantallas internas de otros módulos; se usan rutas o una interfaz pública explícita. No se modifican los layouts para agregar funcionalidades.

## Pruebas y despliegue

```powershell
dart format lib test
flutter analyze
flutter test --concurrency=1
flutter build web --release --dart-define-from-file=config/dev.local.json
```

Para las reglas, Node.js compatible con Firebase CLI y Java 25 o posterior (requisito de la versión usada):

```powershell
New-Item -ItemType Directory -Path work/emulators -Force
$env:FIREBASE_EMULATORS_PATH=(Resolve-Path work/emulators).Path
npm install --prefix test/firebase
npx firebase-tools emulators:exec --project demo-objetos-perdidos --only firestore,auth "npm --prefix test/firebase test"
```

Las pruebas verifican roles, privacidad, esquema, límites de base64, moderación, ediciones y un flujo de Authentication + Firestore en emuladores. No usan datos de producción.

Desplegar con una cuenta con permisos sobre el proyecto:

```powershell
npx firebase-tools login
npx firebase-tools deploy --only firestore --project objetos-perdidos-a8668
flutter build web --release --dart-define-from-file=config/dev.local.json
npx firebase-tools deploy --only hosting --project objetos-perdidos-a8668
```

Tras crear índices compuestos, Firestore puede tardar varios minutos en dejarlos listos. Hosting publica build/web y sirve index.html para rutas de Flutter. Se ignoran configuración local, credenciales, dependencias temporales, compilaciones y logs.

Si C: no dispone de espacio, se pueden dirigir los temporales a una carpeta local ignorada en E: antes de ejecutar las verificaciones, sin cambiar variables permanentes del sistema:

```powershell
New-Item -ItemType Directory -Path work/tmp -Force
$env:TEMP=(Resolve-Path work/tmp).Path
$env:TMP=$env:TEMP
```