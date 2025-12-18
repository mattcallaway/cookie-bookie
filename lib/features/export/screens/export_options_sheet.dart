import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cookie_bookie/features/export/services/export_service.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/shared/widgets/primary_button.dart';

class ExportOptionsSheet extends StatefulWidget {
  const ExportOptionsSheet({super.key});

  @override
  State<ExportOptionsSheet> createState() => _ExportOptionsSheetState();
}

class _ExportOptionsSheetState extends State<ExportOptionsSheet> {
  // Defaults
  bool _includeRecipes = true;
  bool _includeFeedback = true;
  bool _exporting = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: ColorTokens.surfacePrimary,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Export Your Data", style: TypeTokens.heading),
          const SizedBox(height: 8),
          const Text(
            "Create a file with your recipes and contributions. You own your data.",
            style: TypeTokens.body,
          ),
          const SizedBox(height: 24),
          
          SwitchListTile.adaptive(
            title: const Text("My Recipes"),
            value: _includeRecipes,
            onChanged: (v) => setState(() => _includeRecipes = v),
            activeColor: ColorTokens.interactivePrimary,
          ),
          SwitchListTile.adaptive(
            title: const Text("My Contributions (Notes, Feedback)"),
            value: _includeFeedback,
            onChanged: (v) => setState(() => _includeFeedback = v),
            activeColor: ColorTokens.interactivePrimary,
          ),
          
          const SizedBox(height: 32),
          
          if (_exporting)
            const Center(child: CircularProgressIndicator())
          else
            PrimaryButton(
              label: "Create Export File",
              onPressed: _startExport,
            ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Future<void> _startExport() async {
    setState(() => _exporting = true);
    try {
      final exportService = context.read<ExportService>();
      await exportService.exportData(
        includeRecipes: _includeRecipes,
        includeFeedback: _includeFeedback,
      );
      if (mounted) Navigator.pop(context); // Close sheet on success
    } catch (e) {
      if (mounted) {
         ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Export failed: $e")));
         setState(() => _exporting = false);
      }
    }
  }
}
