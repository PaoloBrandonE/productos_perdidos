import 'package:flutter/material.dart';
import '../../../../shared/widgets/module_placeholder.dart';

/// Entry screen for the profile module; contains no data access.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) =>
      const ModulePlaceholder(title: 'Perfil');
}
