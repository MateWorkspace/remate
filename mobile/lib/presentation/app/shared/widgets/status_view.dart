import 'package:flutter/material.dart';

import '../../theme.dart';

class StatusView extends StatelessWidget {
  const StatusView({
    super.key,
    this.icon,
    this.imageAsset,
    this.imageHeight = 150,
    required this.message,
    this.actionLabel,
    this.onAction,
  }) : assert(icon != null || imageAsset != null);

  final IconData? icon;
  final String? imageAsset;
  final double imageHeight;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (imageAsset != null)
              Image.asset(
                imageAsset!,
                height: imageHeight,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
              )
            else
              Icon(icon, size: 48, color: RemateColors.tan),
            SizedBox(height: imageAsset != null ? 12 : 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(color: RemateColors.brown),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 20),
              OutlinedButton(
                onPressed: onAction,
                style: OutlinedButton.styleFrom(
                  foregroundColor: RemateColors.brown,
                  side: const BorderSide(color: RemateColors.brown),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
