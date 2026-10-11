import 'package:flutter/material.dart';
import '../../../../shared/theme/user_theme.dart';
import '../models/home_listing.dart';
import 'listing_labels.dart';

/// Home card with consistent proportions; parent owns navigation.
class PublicationCard extends StatelessWidget {
  const PublicationCard({
    required this.listing,
    required this.onDetails,
    super.key,
  });
  final HomeListing listing;
  final VoidCallback onDetails;
  @override
  Widget build(BuildContext context) {
    final item = listing.publication;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: UserTheme.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 170,
            width: double.infinity,
            child: Image.asset(
              listing.imageAsset,
              fit: BoxFit.cover,
              semanticLabel: 'Imagen ilustrativa: ${item.title}',
              errorBuilder: (context, error, stack) => const ColoredBox(
                color: UserTheme.surface,
                child: Center(child: Icon(Icons.image_outlined, size: 40)),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: UserTheme.surface,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          kindLabel(item.kind),
                          style: const TextStyle(
                            color: UserTheme.navy,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        statusLabel(item.status),
                        style: const TextStyle(
                          fontSize: 12,
                          color: UserTheme.muted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: UserTheme.navy,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: UserTheme.muted,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          listing.place,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    shortDate(item.createdAt),
                    style: const TextStyle(fontSize: 12),
                  ),
                  const Spacer(),
                  const Divider(color: UserTheme.border),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: onDetails,
                      label: const Text('Ver detalles'),
                      icon: const Icon(Icons.arrow_forward, size: 16),
                      iconAlignment: IconAlignment.end,
                      style: TextButton.styleFrom(padding: EdgeInsets.zero),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
