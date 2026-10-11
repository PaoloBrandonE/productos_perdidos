import 'package:flutter/material.dart';
import '../../../../domain/models/publication.dart';
import '../../../../shared/theme/user_theme.dart';
import '../models/home_listing.dart';

/// Search and combinable controls. Parent owns filter state.
class SearchFilters extends StatelessWidget {
  const SearchFilters({
    required this.controller,
    required this.kind,
    required this.category,
    required this.status,
    required this.date,
    required this.categories,
    required this.onQuery,
    required this.onKind,
    required this.onCategory,
    required this.onStatus,
    required this.onDate,
    required this.onReset,
    super.key,
  });
  final TextEditingController controller;
  final PublicationKind? kind;
  final String? category;
  final PublicationStatus? status;
  final ListingDateFilter date;
  final List<String> categories;
  final ValueChanged<String> onQuery;
  final ValueChanged<PublicationKind?> onKind;
  final ValueChanged<String?> onCategory;
  final ValueChanged<PublicationStatus?> onStatus;
  final ValueChanged<ListingDateFilter?> onDate;
  final VoidCallback onReset;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: UserTheme.surface,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          key: const Key('home-search'),
          controller: controller,
          onChanged: onQuery,
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(
            labelText: 'Buscar objeto',
            hintText: 'Nombre, descripción o lugar',
            prefixIcon: Icon(Icons.search, color: UserTheme.navy),
          ),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final columns = width >= 780
                ? 4
                : width >= 450
                ? 2
                : 1;
            final controlWidth = (width - (columns - 1) * 12) / columns;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: controlWidth,
                  child: DropdownButtonFormField<PublicationKind>(
                    key: const Key('filter-kind'),
                    initialValue: kind,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Tipo'),
                    items: const [
                      DropdownMenuItem(
                        value: null,
                        child: Text('Todos los objetos'),
                      ),
                      DropdownMenuItem(
                        value: PublicationKind.lost,
                        child: Text('Perdidos'),
                      ),
                      DropdownMenuItem(
                        value: PublicationKind.found,
                        child: Text('Encontrados'),
                      ),
                    ],
                    onChanged: onKind,
                  ),
                ),
                SizedBox(
                  width: controlWidth,
                  child: DropdownButtonFormField<String>(
                    key: const Key('filter-category'),
                    initialValue: category,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Categoría'),
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('Todas las categorías'),
                      ),
                      for (final item in categories)
                        DropdownMenuItem(value: item, child: Text(item)),
                    ],
                    onChanged: onCategory,
                  ),
                ),
                SizedBox(
                  width: controlWidth,
                  child: DropdownButtonFormField<PublicationStatus>(
                    key: const Key('filter-status'),
                    initialValue: status,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Estado'),
                    items: const [
                      DropdownMenuItem(
                        value: null,
                        child: Text('Todos los estados'),
                      ),
                      DropdownMenuItem(
                        value: PublicationStatus.approved,
                        child: Text('Activo'),
                      ),
                      DropdownMenuItem(
                        value: PublicationStatus.resolved,
                        child: Text('Resuelto'),
                      ),
                    ],
                    onChanged: onStatus,
                  ),
                ),
                SizedBox(
                  width: controlWidth,
                  child: DropdownButtonFormField<ListingDateFilter>(
                    key: const Key('filter-date'),
                    initialValue: date,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Fecha'),
                    items: const [
                      DropdownMenuItem(
                        value: ListingDateFilter.any,
                        child: Text('Cualquier fecha'),
                      ),
                      DropdownMenuItem(
                        value: ListingDateFilter.week,
                        child: Text('Últimos 7 días'),
                      ),
                      DropdownMenuItem(
                        value: ListingDateFilter.month,
                        child: Text('Últimos 30 días'),
                      ),
                    ],
                    onChanged: onDate,
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 4),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: onReset,
            child: const Text('Limpiar filtros'),
          ),
        ),
      ],
    ),
  );
}
