import 'package:flutter/material.dart';

/// Asks "Bỏ nội dung đang nhập?" before Back / back-swipe leaves a form that
/// has unsaved input (UX-02). [dirty] is read on every pop attempt.
///
/// Saving code pops with `Navigator.pop`/`context.pop`, which this does not
/// block; set [dirty] false while saving anyway so nothing asks twice.
class DiscardGuard extends StatelessWidget {
  const DiscardGuard({super.key, required this.dirty, required this.child});

  final bool dirty;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: !dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final leave = await confirmDiscard(context);
        if (leave && context.mounted) Navigator.of(context).pop();
      },
      child: child,
    );
  }
}

Future<bool> confirmDiscard(BuildContext context) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Bỏ nội dung đang nhập?'),
      content: const Text('Những gì bạn vừa nhập sẽ không được lưu.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Bỏ'),
        ),
        FilledButton(
          autofocus: true,
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Tiếp tục nhập'),
        ),
      ],
    ),
  );
  return ok ?? false;
}
