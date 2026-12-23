import 'dart:convert';
import 'package:flutter/material.dart';

/// Shared local/base64 rendering with a safe fallback for missing/corrupt images.
class PublicationImage extends StatelessWidget {
  const PublicationImage({
    this.encoded = '',
    this.asset = '',
    this.label = 'Imagen del objeto',
    super.key,
  });
  final String encoded, asset, label;
  Widget fallback() => const ColoredBox(
    color: Color(0xFFF3F4F6),
    child: Center(child: Icon(Icons.image_outlined, size: 40)),
  );
  @override
  Widget build(BuildContext context) {
    try {
      if (encoded.isNotEmpty) {
        return Image.memory(
          base64Decode(encoded),
          fit: BoxFit.cover,
          semanticLabel: label,
          errorBuilder: (context, error, stack) => fallback(),
        );
      }
      if (asset.isNotEmpty) {
        return Image.asset(
          asset,
          fit: BoxFit.cover,
          semanticLabel: label,
          errorBuilder: (context, error, stack) => fallback(),
        );
      }
    } catch (_) {
      return fallback();
    }
    return fallback();
  }
}
