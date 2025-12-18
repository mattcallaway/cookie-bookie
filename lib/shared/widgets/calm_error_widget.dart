import 'package:flutter/material.dart';
import 'package:cookie_bookie/theme/color_tokens.dart';
import 'package:cookie_bookie/theme/type_tokens.dart';

class CalmErrorWidget extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  final String? retryLabel;

  const CalmErrorWidget({
    super.key,
    this.message = "Couldn't reach the kitchen.",
    this.onRetry,
    this.retryLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off_outlined, size: 48, color: ColorTokens.inkMuted),
            const SizedBox(height: 16),
            Text(
              message,
              style: TypeTokens.body.copyWith(color: ColorTokens.inkMuted),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 24),
              TextButton(
                onPressed: onRetry,
                child: Text(retryLabel ?? "Try again"),
              ),
            ]
          ],
        ),
      ),
    );
  }
}
