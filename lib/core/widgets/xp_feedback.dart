import 'package:flutter/material.dart';

import '../../features/gamification/domain/level_curve.dart';

void showXpFeedback(BuildContext context, XpAwardResult result) {
  final message = result.leveledUp
      ? 'Level ${result.level}! +${result.xpGained} XP'
      : '+${result.xpGained} XP';
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
  );
}
