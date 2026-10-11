import 'package:flutter/material.dart';
import '../../../../shared/widgets/module_placeholder.dart';

/// Entry screen for the search module; contains no data access.
class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const ModulePlaceholder(title: 'Buscador');
}
