import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../prototype/mock_pantry.dart';
import 'use_soon_screen.dart';

/// The screen of a signed-in person. For now it shows the prototype pantry.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    return UseSoonScreen(places: mockPlaces, items: mockItems(now), now: now);
  }
}
