import 'package:flutter/material.dart';
import 'package:tech_gadol_assessment/core/theme/app_theme.dart';

/// Empty state widget
class EmptyStateWidget extends StatelessWidget {
  final String message;
  final String? subMessage;
  final VoidCallback? onAction;
  final String actionButtonText;
  final IconData icon;
  final TextStyle? messageStyle;

  const EmptyStateWidget({
    super.key,
    required this.message,
    this.subMessage,
    this.onAction,
    this.actionButtonText = 'Go Back',
    this.icon = Icons.inbox_outlined,
    this.messageStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.lg),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 64, color: AppTheme.textSecondary),
            const SizedBox(height: AppTheme.lg),
            Text(
              message,
              style: messageStyle ?? Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            if (subMessage != null) ...[
              const SizedBox(height: AppTheme.md),
              Text(
                subMessage!,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: AppTheme.textSecondary),
                textAlign: TextAlign.center,
              ),
            ],
            if (onAction != null) ...[
              const SizedBox(height: AppTheme.xl),
              ElevatedButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.arrow_back),
                label: Text(actionButtonText),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
