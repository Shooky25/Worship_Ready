import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/live_role.dart';

final livePermissionsProvider = Provider<LiveRole>((ref) {
  return LiveRole.musician;
});
