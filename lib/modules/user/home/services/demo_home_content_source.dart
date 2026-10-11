import '../../../../domain/models/publication.dart';
import '../models/home_listing.dart';
import '../models/campus_announcement.dart';
import 'home_content_source.dart';

/// Fictional demonstration content only, never real university records.
class DemoHomeContentSource implements HomeContentSource {
  DemoHomeContentSource({DateTime? now}) : now = now ?? DateTime.now();
  final DateTime now;
  @override
  Future<List<HomeListing>> loadListings() async => [
    _listing(
      'demo-backpack',
      'Mochila negra',
      'Mochila de tela con bolsillo frontal.',
      'Biblioteca central',
      'Accesorios',
      'backpack',
      PublicationKind.lost,
      PublicationStatus.approved,
      0,
    ),
    _listing(
      'demo-headphones',
      'Audífonos inalámbricos',
      'Audífonos negros de diadema.',
      'Pabellón de Ingeniería',
      'Tecnología',
      'headphones',
      PublicationKind.found,
      PublicationStatus.approved,
      1,
    ),
    _listing(
      'demo-bottle',
      'Botella térmica',
      'Botella reutilizable de acero.',
      'Cafetería universitaria',
      'Accesorios',
      'bottle',
      PublicationKind.found,
      PublicationStatus.resolved,
      3,
    ),
    _listing(
      'demo-laptop',
      'Laptop plateada',
      'Computadora portátil con funda.',
      'Sala de estudio',
      'Tecnología',
      'laptop',
      PublicationKind.lost,
      PublicationStatus.approved,
      9,
    ),
  ];
  HomeListing _listing(
    String id,
    String title,
    String description,
    String place,
    String category,
    String image,
    PublicationKind kind,
    PublicationStatus status,
    int daysAgo,
  ) => HomeListing(
    publication: Publication(
      id: id,
      authorId: 'demo-user',
      title: title,
      description: description,
      kind: kind,
      status: status,
      createdAt: now.subtract(Duration(days: daysAgo)),
    ),
    place: place,
    category: category,
    imageAsset: 'lib/modules/user/home/assets/$image.jpg',
  );
  @override
  Future<List<CampusAnnouncement>> loadAnnouncements() async => [
    CampusAnnouncement(
      title: 'Jornada de bienvenida universitaria',
      date: now.add(const Duration(days: 5)),
      description:
          'Ejemplo de anuncio: conoce los servicios y espacios del campus. '
          'Este evento es ficticio y se reemplazará por anuncios oficiales.',
    ),
    CampusAnnouncement(
      title: 'Encuentro de proyectos académicos',
      date: now.add(const Duration(days: 12)),
      description:
          'Ejemplo de anuncio: un espacio para compartir proyectos '
          'de la comunidad universitaria. No corresponde a un evento real.',
    ),
  ];
}
