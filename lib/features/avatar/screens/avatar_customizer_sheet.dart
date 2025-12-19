
import 'package:flutter/material.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';
import 'package:cookie_bookie/features/avatar/models/avatar_config.dart';
import 'package:cookie_bookie/features/avatar/models/avatar_catalog.dart';

class AvatarEditorSheet extends StatefulWidget {
  final AvatarConfig initialConfig;
  final ValueChanged<AvatarConfig> onChanged;

  const AvatarEditorSheet({super.key, required this.initialConfig, required this.onChanged});

  @override
  State<AvatarEditorSheet> createState() => _AvatarEditorSheetState();
}

class _AvatarEditorSheetState extends State<AvatarEditorSheet> {
  late AvatarConfig _config;
  int _selectedTab = 0; // 0=Body, 1=Hair, 2=Gear

  @override
  void initState() {
    super.initState();
    _config = widget.initialConfig;
  }

  void _update(AvatarConfig newConfig) {
    setState(() => _config = newConfig);
    widget.onChanged(newConfig);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 40, height: 4,
              decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
            ),
          ),
          
          // Tabs
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildTab(0, "Body"),
              _buildTab(1, "Hair"),
              _buildTab(2, "Gear"),
            ],
          ),
          const Divider(),
          
          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: _buildContent(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(int index, String label) {
    final isSelected = _selectedTab == index;
    return TextButton(
      onPressed: () => setState(() => _selectedTab = index),
      child: Text(label, style: TextStyle(
        color: isSelected ? ColorTokens.accentWarm : ColorTokens.inkMuted,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        fontSize: 16
      )),
    );
  }

  Widget _buildContent() {
    switch (_selectedTab) {
      case 0: // Body
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Skin Tone", style: TypeTokens.label),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12, runSpacing: 12,
              children: AvatarCatalog.skinTones.map((opt) => _ColorSwatch(
                color: opt.color!,
                isSelected: _config.skinToneId == opt.id,
                onTap: () => _update(_config.copyWith(skinToneId: opt.id)),
              )).toList(),
            ),
          ],
        );
      case 1: // Hair
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
             const Text("Style", style: TypeTokens.label),
             const SizedBox(height: 8),
             Wrap(
               spacing: 8, runSpacing: 8,
               children: AvatarCatalog.hairStyles.map((opt) => ActionChip(
                 label: Text(opt.label),
                 backgroundColor: _config.hairStyleId == opt.id ? ColorTokens.accentWarm.withOpacity(0.2) : Colors.grey[100],
                 onPressed: () => _update(_config.copyWith(hairStyleId: opt.id)),
               )).toList(),
             ),
             const SizedBox(height: 16),
             const Text("Color", style: TypeTokens.label),
             const SizedBox(height: 8),
             Wrap(
              spacing: 12, runSpacing: 12,
              children: AvatarCatalog.hairColors.map((opt) => _ColorSwatch(
                color: opt.color!,
                isSelected: _config.hairColorId == opt.id,
                onTap: () => _update(_config.copyWith(hairColorId: opt.id)),
              )).toList(),
            ),
          ],
        );
      case 2: // Gear
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
             const Text("Apron Style", style: TypeTokens.label),
             const SizedBox(height: 8),
             Wrap(
               spacing: 8, runSpacing: 8,
               children: [
                 ActionChip(
                   label: const Text("None"),
                   backgroundColor: _config.apronId == null ? ColorTokens.accentWarm.withOpacity(0.2) : Colors.grey[100],
                   onPressed: () => _update(_config.copyWith(apronId: null)),
                 ),
                 ...AvatarCatalog.apronStyles.map((opt) => ActionChip(
                   label: Text(opt.label),
                   backgroundColor: _config.apronId == opt.id ? ColorTokens.accentWarm.withOpacity(0.2) : Colors.grey[100],
                   onPressed: () => _update(_config.copyWith(apronId: opt.id)),
                 )),
               ],
             ),
             const SizedBox(height: 16),
             const Text("Apron Color", style: TypeTokens.label),
             const SizedBox(height: 8),
             Wrap(
              spacing: 12, runSpacing: 12,
              children: AvatarCatalog.apronColors.map((opt) => _ColorSwatch(
                color: opt.color!,
                isSelected: _config.apronColorId == opt.id,
                onTap: () => _update(_config.copyWith(apronColorId: opt.id)),
              )).toList(),
            ),
            const SizedBox(height: 24),
            const Text("Held Item", style: TypeTokens.label),
             const SizedBox(height: 8),
             Wrap(
               spacing: 8, runSpacing: 8,
               children: [
                 ActionChip(
                   label: const Text("Empty Hands"),
                   backgroundColor: _config.equippedAccessoryId == null ? ColorTokens.accentWarm.withOpacity(0.2) : Colors.grey[100],
                   onPressed: () => _update(_config.copyWith(equippedAccessoryId: null)),
                 ),
                 ...AvatarCatalog.accessories.map((opt) => ActionChip(
                   label: Text(opt.label),
                   backgroundColor: _config.equippedAccessoryId == opt.id ? ColorTokens.accentWarm.withOpacity(0.2) : Colors.grey[100],
                   onPressed: () => _update(_config.copyWith(equippedAccessoryId: opt.id)),
                 )),
               ],
             ),
          ],
        );
      default: return const SizedBox();
    }
  }
}

class _ColorSwatch extends StatelessWidget {
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _ColorSwatch({required this.color, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40, height: 40,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: isSelected ? Border.all(color: Colors.black, width: 3) : Border.all(color: Colors.black12),
        ),
      ),
    );
  }
}
