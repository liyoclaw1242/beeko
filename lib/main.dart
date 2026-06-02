import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // DB / 通知 / 時區初始化之後在這裡接（保持 main 精簡）。
  runApp(const ProviderScope(child: BeekoApp()));
}
