import 'package:flutter/material.dart';
import '../../../../shared/widgets/module_placeholder.dart';

/// Entry screen for the announcements module; contains no data access.
class AnnouncementsPage extends StatelessWidget {
  const AnnouncementsPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const ModulePlaceholder(title: 'Anuncios académicos');
}
