import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/notifications/domain/pending_notification_action.dart';
import 'features/notifications/presentation/notification_deep_link.dart';
import 'l10n/app_localizations.dart';

export 'core/router/app_router.dart' show rootNavigatorKey;

final routerProvider = Provider<GoRouter>((ref) => createAppRouter());

class TodayApp extends ConsumerStatefulWidget {
  const TodayApp({super.key});

  @override
  ConsumerState<TodayApp> createState() => _TodayAppState();
}

class _TodayAppState extends ConsumerState<TodayApp> {
  var _handledLaunchPayload = false;

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Today',
      debugShowCheckedModeBanner: false,
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      themeMode: ThemeMode.system,
      routerConfig: router,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) {
        if (!_handledLaunchPayload) {
          _handledLaunchPayload = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final payload = PendingNotificationAction.take();
            final navContext = rootNavigatorKey.currentContext;
            if (payload != null && navContext != null) {
              handleNotificationPayload(navContext, payload);
            }
          });
        }
        return child ?? const SizedBox.shrink();
      },
    );
  }
}
