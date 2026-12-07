import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

/// The one Save button of a form (UX-13), pinned under the scrolling fields so
/// it stays visible above the keyboard. [hint] says why it is disabled.
class SaveBar extends StatelessWidget {
  const SaveBar({
    super.key,
    required this.onPressed,
    this.label = 'Lưu',
    this.saving = false,
    this.hint,
  });

  final VoidCallback? onPressed;
  final String label;
  final bool saving;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.scaffoldBackgroundColor,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            Space.l,
            Space.s,
            Space.l,
            Space.m,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (hint != null) ...[
                Text(
                  hint!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: Space.s),
              ],
              FilledButton(
                onPressed: saving ? null : onPressed,
                child: Text(saving ? 'Đang lưu...' : label),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
