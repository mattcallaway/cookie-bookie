import 'package:flutter/material.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';

class QuickAddBar extends StatefulWidget {
  final String hint;
  final Function(String) onSubmitted;
  final VoidCallback? onPaste;

  const QuickAddBar({
    super.key,
    required this.hint,
    required this.onSubmitted,
    this.onPaste,
  });

  @override
  State<QuickAddBar> createState() => _QuickAddBarState();
}

class _QuickAddBarState extends State<QuickAddBar> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  void _submit() {
    if (_controller.text.trim().isNotEmpty) {
      widget.onSubmitted(_controller.text);
      _controller.clear();
      // Keep focus for rapid entry? Maybe not for mobile, keyboard dismisses usually.
      // But for "Game Night" vibe, let's keep it easy.
      _focusNode.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: ColorTokens.surfacePrimary,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              decoration: InputDecoration(
                hintText: widget.hint,
                hintStyle: const TextStyle(color: ColorTokens.inkMuted),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: const BorderSide(color: ColorTokens.surfaceSecondary),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                isDense: true,
                filled: true,
                fillColor: ColorTokens.surfaceElevated,
              ),
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.add_circle, color: ColorTokens.accentWarm),
            onPressed: _submit,
          ),
          if (widget.onPaste != null)
             IconButton(
              icon: const Icon(Icons.paste, color: ColorTokens.inkSecondary),
              onPressed: widget.onPaste,
              tooltip: "Paste list",
            ),
        ],
      ),
    );
  }
}
