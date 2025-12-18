import 'package:flutter/material.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/shared/copy_primitives.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.home_outlined, size: 64, color: ColorTokens.inkMuted),
          const SizedBox(height: 24),
          const Text("Home", style: TypeTokens.heading),
          const SizedBox(height: 8),
          const Text(
            CopyPrimitives.emptyHome,
            style: TypeTokens.body,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          FilledButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.add),
            label: const Text("Start Collection"),
          ),
        ],
      ),
    );
  }
}
