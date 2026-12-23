import 'package:flutter/material.dart';
import 'pages/publications_page.dart';

/// Minimal public interface for modules that need the owner's history.
class PublicationHistory extends StatelessWidget {
  const PublicationHistory({super.key});
  @override
  Widget build(BuildContext context) => const PublicationsPage(history: true);
}
