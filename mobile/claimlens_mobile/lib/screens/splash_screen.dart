// File purpose: Shows a loading screen while the saved session is checked.

import 'package:flutter/material.dart';
import '../widgets/claimlens_logo.dart';

// Defines the splash screen used in this part of the app.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  // Build the visible layout from the current values and connect its user actions.
  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ClaimLensLogo(size: 72),
              const SizedBox(height: 18),
              Text(
                'ClaimLens',
                style: Theme.of(
                  context,
                )
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 18),
              const CircularProgressIndicator(),
              const SizedBox(height: 12),
              const Text('Restoring your secure session...'),
            ],
          ),
        ),
      );
}
