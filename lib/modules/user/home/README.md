# Página principal

La implementación específica está en este módulo: pages compone la interfaz; widgets contiene hero, búsqueda, filtros, tarjeta, anuncios y footer; models son proyecciones de lectura; services ofrece HomeContentSource y la implementación DemoHomeContentSource. Esta última contiene registros ficticios separados de los widgets. HomePage acepta una fuente inyectada para conectar un adaptador real posteriormente.

La búsqueda cubre título, descripción y lugar, ignorando mayúsculas y tildes. Los filtros por tipo, categoría, estado y fecha se combinan. La fecha permite cualquier fecha, últimos 7 días o últimos 30 días calendario. Los resultados se ordenan del más reciente al más antiguo. Existen estados de carga, error con reintento y búsqueda sin resultados.

La cuadrícula muestra una columna en móvil, dos en tablet, tres en escritorio y cuatro cuando el ancho de contenido lo permite. Las fotografías locales se muestran con BoxFit.cover. La interfaz pública usa un Theme acotado en UserLayout; administración conserva su tema y layout.

## Integración y dependencias pendientes

- Explorar objetos: /user/home?explore=true muestra el buscador local.
- Historial, mis publicaciones y autenticación usan las rutas públicas existentes; sus pantallas siguen siendo las bases de la arquitectura.
- Perdí / encontré un objeto: /user/publications?intent=create&type=lost o found. Publicar objeto lleva intent=create sin tipo preseleccionado.
- Ver detalles: /user/publications?object=demo-backpack (o el id seleccionado). Se informa que el detalle está pendiente; actualmente abre la pantalla base de publicaciones.
- El formulario y una página de detalle requieren modificar lib/modules/user/publications/routes.dart y agregar pantallas en lib/modules/user/publications/pages/. Estos archivos NO fueron modificados porque la tarea los restringe. El módulo de publicaciones debe consumir los parámetros documentados.
- El inicio de sesión real, perfil, persistencia y anuncios oficiales esperan sus módulos y servicios. El home no ejecuta consultas Supabase.
- Los anuncios de ejemplo abren un diálogo público de lectura; no contienen administración ni enlaces de eventos inventados.

Archivos fuera de home modificados: lib/layouts/user_layout.dart (barra visual y menú responsive), nuevo lib/shared/theme/user_theme.dart (paleta reutilizable de la interfaz pública), pubspec.yaml (declaración de imágenes), README.md y pruebas. main.dart, app.dart, app_router.dart, admin_layout.dart y todos los archivos internos de otros módulos permanecen intactos.

## Fotografías ilustrativas

Recursos de Unsplash, descargados para funcionar sin peticiones remotas al navegar. Se aplicó desaturación con el parámetro sat=-100; no representan objetos perdidos reales.

- Mochila: https://images.unsplash.com/photo-1553062407-98eeb64c6a62
- Audífonos: https://images.unsplash.com/photo-1505740420928-5e560c06d30e
- Botella: https://images.unsplash.com/photo-1602143407151-7111542de6e8
- Laptop: https://images.unsplash.com/photo-1517336714731-489689fd1ca8

## Validación

Ejecutar desde la raíz: dart format ., flutter analyze, flutter test y flutter build web.
Las pruebas cubren rutas, filtros, búsqueda sin coincidencias, restablecimiento, intenciones de publicación, selección de objeto, anuncios y los anchos 360, 599, 600, 800, 1023, 1024 y 1440 px.