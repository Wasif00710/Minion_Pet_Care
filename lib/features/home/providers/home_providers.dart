import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/home_content_state.dart';
import '../data/repositories/home_repository.dart';

final homeRepositoryProvider = Provider<HomeRepository>((ref) => HomeRepository());

final homeContentProvider = FutureProvider<HomeContentState>((ref) {
  return ref.watch(homeRepositoryProvider).loadHome();
});
