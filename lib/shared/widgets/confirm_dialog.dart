import 'package:flutter/material.dart';

/// Shows a reusable confirmation dialog and returns `true` if the user
/// taps the confirm button, `false` otherwise.
///
/// Use for delete confirmations, sign out, or any destructive action:
/// ```dart
/// final confirmed = await showConfirmDialog(
///   context: context,
///   title: 'Supprimer',
///   message: 'Voulez-vous vraiment supprimer cet \u00e9l\u00e9ment ?',
/// );
/// if (confirmed) { /* proceed */ }
/// ```
Future<bool> showConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  String confirmText = 'Confirmer',
  String cancelText = 'Annuler',
  bool isDestructive = false,
  IconData? icon,
}) async {
  final theme = Theme.of(context);

  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) {
      return AlertDialog(
        icon: icon != null
            ? Icon(
                icon,
                color: isDestructive ? theme.colorScheme.error : null,
                size: 32,
              )
            : isDestructive
                ? Icon(
                    Icons.warning_amber_rounded,
                    color: theme.colorScheme.error,
                    size: 32,
                  )
                : null,
        title: Text(title),
        content: Text(
          message,
          style: theme.textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(cancelText),
          ),
          if (isDestructive)
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: theme.colorScheme.error,
                foregroundColor: theme.colorScheme.onError,
              ),
              child: Text(confirmText),
            )
          else
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(confirmText),
            ),
        ],
      );
    },
  );

  return result ?? false;
}
