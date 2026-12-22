import 'package:flutter/material.dart';

import '../../../core/theme/app_text_style.dart';

class StateMessage extends StatelessWidget {
  const StateMessage({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title, message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 44,
            backgroundColor: s.primary.withOpacity(0.1),
            child: Icon(icon, size: 40, color: s.primary),
          ),
          const SizedBox(height: 16),
          Text(title, style: titleStyle(size: 21, c: s.onSurface)),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: bodyStyle(
              size: 14,
              w: FontWeight.w500,
              c: s.onSurfaceVariant,
            ),
          ),
          if (actionLabel != null) ...[
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onAction,
              icon: const Icon(Icons.refresh),
              label: Text(actionLabel!, style: bodyStyle(w: FontWeight.w800)),
            ),
          ],
        ],
      ),
    );
  }
}
