// lib/src/providers/providers.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'cart_provider.dart';

/// AppProviders wraps your app and registers all top-level providers.
/// Add more providers to the `providers` list as your app grows.
class AppProviders extends StatelessWidget {
  final Widget child;
  const AppProviders({required this.child, super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        // Add other providers here, e.g.:
        // ChangeNotifierProvider(create: (_) => SomeOtherProvider()),
      ],
      child: child,
    );
  }
}
