import 'package:flutter/material.dart';

import 'app.dart';
import 'data/backend.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final backend = await Backend.create();
  runApp(SetPointApp(backend: backend));
}
