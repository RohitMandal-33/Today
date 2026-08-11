import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/gamification/domain/gamification_service.dart';
import 'database_provider.dart';

final gamificationServiceProvider = Provider<GamificationService>((ref) {
  return GamificationService(ref.watch(databaseProvider));
});
