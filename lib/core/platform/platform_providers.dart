import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package_bridge.dart';

final packageBridgeProvider = Provider<PackageBridge>((ref) {
  return PackageBridge();
});

final deviceAbisProvider = FutureProvider<List<String>>((ref) {
  return ref.watch(packageBridgeProvider).deviceAbis();
});
