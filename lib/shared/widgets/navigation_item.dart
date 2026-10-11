import 'package:flutter/material.dart';

/// Minimal visual metadata exposed by route aggregators to layouts.
class NavigationItem {
  const NavigationItem(this.label, this.path, this.icon);
  final String label;
  final String path;
  final IconData icon;
}
