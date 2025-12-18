import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/features/recipes/controllers/recipe_draft_controller.dart';

class CookPreviewScreen extends StatelessWidget {
  const CookPreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final draft = context.watch<RecipeDraftController>().draft;

    return Scaffold(
      backgroundColor: ColorTokens.surfacePrimary,
      appBar: AppBar(title: const Text("Cook Preview")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(draft.title.isEmpty ? "Untitled" : draft.title, style: TypeTokens.heading),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            const Text("Ingredients", style: TypeTokens.heading),
            const SizedBox(height: 8),
            ...draft.ingredients.map((e) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_outline, color: ColorTokens.accentWarm, size: 20),
                  const SizedBox(width: 8),
                  Text(e.text, style: TypeTokens.body),
                ],
              ),
            )),
            const SizedBox(height: 24),
             const Text("Directions", style: TypeTokens.heading),
             const SizedBox(height: 16),
            ...draft.steps.asMap().entries.map((entry) {
              final step = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("${entry.key + 1}.", style: TypeTokens.heading.copyWith(color: ColorTokens.accentWarm)),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(step.text, style: TypeTokens.body),
                           if (step.heatLevel != null || step.timerDuration != null) ...[
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                children: [
                                  if (step.heatLevel != null) Chip(label: Text(step.heatLevel!), labelStyle: const TextStyle(fontSize: 12)),
                                  if (step.timerDuration != null) Chip(label: Text(step.timerDuration!), labelStyle: const TextStyle(fontSize: 12)),
                                ],
                              )
                           ]
                        ],
                      ),
                    ),
                  ],
                ),
              );
            })
          ],
        ),
      ),
    );
  }
}
