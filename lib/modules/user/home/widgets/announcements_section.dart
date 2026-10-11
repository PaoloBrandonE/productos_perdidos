import 'package:flutter/material.dart';
import '../../../../shared/theme/user_theme.dart';
import '../models/campus_announcement.dart';
import 'listing_labels.dart';

/// Public announcement section ready for repository projections.
class AnnouncementsSection extends StatelessWidget {
  const AnnouncementsSection({required this.announcements, super.key});
  final List<CampusAnnouncement> announcements;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: UserTheme.surface,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.school_outlined, size: 22, color: UserTheme.navy),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'En la universidad',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: UserTheme.navy,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'Un espacio para noticias y encuentros de nuestra comunidad.',
        ),
        const SizedBox(height: 20),
        if (announcements.isEmpty) const Text('No hay anuncios por ahora.'),
        for (final announcement in announcements)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => showDialog<void>(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text(announcement.title),
                  content: Text(
                    '${shortDate(announcement.date)}\n\n'
                    '${announcement.description}',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cerrar'),
                    ),
                  ],
                ),
              ),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            shortDate(announcement.date),
                            style: const TextStyle(
                              fontSize: 12,
                              color: UserTheme.muted,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            announcement.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: UserTheme.navy,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Icon(
                      Icons.arrow_forward,
                      size: 18,
                      color: UserTheme.navy,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
