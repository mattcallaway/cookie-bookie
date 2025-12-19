import 'package:flutter/material.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';

class AddEntryScreen extends StatelessWidget {
  const AddEntryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // DEPRECATED: This screen is no longer reachable from the main navigation.
    // The "Add" tab now routes directly to RecipeAssemblyScreen.
    return const Center(
      child: Text(
        "Add Hub (Deprecated)", 
        style: TypeTokens.body
      )
    );
  }
}
