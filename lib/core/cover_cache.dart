import 'package:flutter_cache_manager/flutter_cache_manager.dart';

final coverCache = CacheManager(
  Config(
    'portadas',
    stalePeriod: const Duration(days: 365),
    maxNrOfCacheObjects: 3000,
  ),
);
