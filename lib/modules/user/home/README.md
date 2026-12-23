# Home del MVP

HomePage recibe un HomeContentSource. El arranque real utiliza FirestoreHomeContentSource a través de AppServices. DemoHomeContentSource solo permite probar componentes sin inicializar Firebase.

- Consulta pública: últimas 60 publicaciones con status approved o resolved.
- Busca título, descripción y lugar, ignorando mayúsculas y tildes.
- Combina tipo, categoría, estado y últimos 7/30 días calendario.
- Muestra fotografías base64 mediante el widget compartido PublicationImage.
- Consulta los últimos 10 anuncios publicados mediante el repositorio administrativo.
- Permite actualizar, reintentar y limpiar filtros.
- Publicar lleva al formulario modular con tipo preseleccionado; las tarjetas abren detalles reales.
- El contacto, las ediciones y la moderación pertenecen a sus módulos, no al home.

Las fotografías locales de assets pertenecen únicamente al contenido ficticio de pruebas. Fuentes ilustrativas:
https://images.unsplash.com/photo-1553062407-98eeb64c6a62
https://images.unsplash.com/photo-1505740420928-5e560c06d30e
https://images.unsplash.com/photo-1602143407151-7111542de6e8
https://images.unsplash.com/photo-1517336714731-489689fd1ca8

El inicio en producción no contiene objetos ficticios. Para que una publicación nueva aparezca, un administrador debe aprobarla.