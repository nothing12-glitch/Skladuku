import 'dart:math';

import 'package:flutter/material.dart';

/// Батьківський замок: проста задачка на множення, щоб малий не заліз
/// у налаштування чи редагування своїх наборів.
Future<bool> askParentGate(BuildContext context) async {
  final rnd = Random();
  final a = 3 + rnd.nextInt(6), b = 3 + rnd.nextInt(6);
  final correct = a * b;
  final options = [correct, correct + 2, correct - 3]..shuffle(rnd);

  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Тільки для дорослих 🔒'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Скільки буде $a × $b?'),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            children: [
              for (final o in options)
                FilledButton(
                  onPressed: () => Navigator.pop(ctx, o == correct),
                  child: Text('$o'),
                ),
            ],
          ),
        ],
      ),
    ),
  );
  return ok == true;
}
