import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/routes.dart';
import '../../reflection/presentation/reflection_sheet.dart';
import '../domain/pending_notification_action.dart';

/// Applies a notification payload to navigation (PRD Ch.15 deep links).
void handleNotificationPayload(BuildContext context, String? payload) {
  if (payload == null || payload.isEmpty) return;

  if (payload == 'action:reflect') {
    context.go(AppRoutes.today);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) showReflectionSheet(context);
    });
    return;
  }

  if (payload.startsWith('route:')) {
    final route = payload.substring('route:'.length);
    context.go(route);
  }
}

mixin NotificationDeepLinkHandler on ConsumerState {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final payload = PendingNotificationAction.take();
      if (payload != null && mounted) {
        handleNotificationPayload(context, payload);
      }
    });
  }
}
