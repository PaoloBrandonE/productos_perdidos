import 'package:flutter/material.dart';
import '../../../shared/widgets/module_placeholder.dart';

/// Authentication placeholder; no login requests are issued.
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});
  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: ModulePlaceholder(title: 'Autenticación'));
}
