# Sistema universitario de objetos perdidos y encontrados

Base Flutter Web modular con página principal funcional sobre datos de demostración. Los demás módulos conservan pantallas de prueba y contratos; no se realizan autenticación, consultas, cargas de imágenes ni operaciones remotas. Véase lib/modules/user/home/README.md para la implementación, fotografías ilustrativas y dependencias pendientes.

## Puesta en marcha

Requiere Flutter estable y el SDK Dart incluido. Desde esta carpeta:

```powershell
flutter pub get
Copy-Item config/dev.example.json config/dev.local.json
flutter run -d chrome --dart-define-from-file=config/dev.local.json
```

Cada desarrollador mantiene su propio dev.local.json, excluido de Git. El ejemplo usa valores vacíos de forma intencional. Se pueden agregar SUPABASE_URL y SUPABASE_ANON_KEY públicos cuando se integre el SDK. Nunca incluir service_role, contraseñas de base de datos ni otras claves privadas. Los valores dart-define se incorporan al cliente web y son públicos. En esta etapa incluso con configuración presente no se abre ninguna conexión.

## Responsabilidades

- lib/main.dart: ejecuta la aplicación.
- lib/app/app.dart: MaterialApp.router y tema.
- lib/app/app_router.dart: integración estática de ShellRoute y autenticación.
- lib/layouts: estructura visual de usuario y administración.
- lib/modules/user: inicio, publicaciones, búsqueda, historial y perfil.
- lib/modules/admin: dashboard, moderación, estadísticas, anuncios y errores.
- lib/modules/auth: pantalla inicial, rutas y contrato de autenticación.
- lib/domain/models y repositories: modelos y contratos compartidos; requieren coordinación.
- lib/data: límites de almacenamiento y adaptadores futuros. El repositorio Supabase es abstracto; no se instancia.
- lib/shared: componentes reutilizables, navegación visual, tema y breakpoints.
- lib/config: lectura de configuración de compilación, sin conexiones.
- config: configuración compartida de ejemplo y copia local ignorada.
- test/app y test/modules: pruebas de navegación, layouts y configuración ausente.

Cada módulo expone únicamente routes.dart para integración. No se importan pantallas internas de otros módulos. Las pantallas presentan contenido dentro del Scaffold del layout; autenticación tiene su propio Scaffold. pages y routes.dart son suficientes para las pantallas iniciales. Crear widgets, models, repositories o services dentro del módulo cuando exista una responsabilidad concreta; no crear carpetas vacías ni duplicar contratos compartidos.

## Navegación y responsive

Entrada: /user/home. Pantallas públicas bajo /user; administrativas bajo /admin; autenticación en /auth/login. Se puede abrir cada ruta directamente o navegar por el menú del layout. Los menús muestran destinos de su propia interfaz. No hay controles de rol todavía: las rutas administrativas son pantallas de prueba accesibles.

Los ShellRoute reciben las listas agregadas de modules/user/routes.dart y modules/admin/routes.dart. La interfaz pública usa una barra horizontal en pantallas amplias y menú Drawer en móvil, tablet y escritorios compactos. El home muestra 1, 2, 3 o 4 tarjetas según el ancho. Administración conserva AppBar y Drawer en móvil, NavigationRail compacto en tablet y extendido en escritorio.

## Extender módulos

Para agregar una pantalla a un módulo existente, crear su StatelessWidget en pages y un GoRoute hijo en el routes.dart de ese módulo (por ejemplo, path: 'new' dentro de publications). Los hijos heredan la ruta y el layout. No se modifican main.dart, app.dart, app_router.dart ni los layouts.

Para registrar un módulo nuevo, crear modules/user/nombre/pages/nombre_page.dart y routes.dart; importar su archivo público y expandir sus rutas en modules/user/routes.dart. Agregar NavigationItem al agregador si debe aparecer en el menú. Administración sigue el mismo patrón. El enrutador central no descubre módulos automáticamente ni necesita cambios. La lógica y los datos se inyectarán posteriormente; los layouts solo reciben contenido.

## Distribución del equipo

| Responsable | Directorios y alcance futuro |
| --- | --- |
| Desarrollador 1 | user/home, user/search: inicio, búsqueda, filtros; estructura pública responsive en coordinación con shared |
| Desarrollador 2 | user/publications, user/history, user/profile: formularios, historial, perfil; integración de imágenes con data/services |
| Desarrollador 3 | admin/dashboard, moderation, statistics, announcements, errors |
| Coordinación | domain, shared, config, auth, agregadores de rutas, pubspec.yaml y contratos de data |

Acordar cambios de modelos, firmas de repositorios, rutas compartidas y autenticación antes de modificar esos archivos. Cada desarrollador puede extender las pantallas y rutas de su módulo de forma independiente.

## Verificación

```powershell
flutter pub get
dart format .
flutter analyze
flutter test
flutter build web
```

El resultado web se genera en build/web. Se conserva la infraestructura creada por Flutter y su pubspec.lock. Solo se agrega go_router para la navegación requerida. No se añade SDK Supabase hasta implementar los adaptadores.