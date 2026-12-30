import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/app_state.dart';

void logoutToLogin(BuildContext context) {
  final navigator = Navigator.of(context, rootNavigator: true);
  context.read<AppState>().logout();
  navigator.popUntil((route) => route.isFirst);
}

void pushScreen(BuildContext context, Widget screen) {
  Navigator.of(
    context,
    rootNavigator: true,
  ).push<void>(MaterialPageRoute<void>(builder: (_) => screen));
}
