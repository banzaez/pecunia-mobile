import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/data/sql/sql_provider.dart';

/// Глобальный провайдер SQLProvider.
/// Переопределяется в main() через ProviderScope overrides.
final sqlProviderProvider = Provider<SQLProvider>((ref) {
  throw UnimplementedError('Initialize SQLProvider before use');
});
