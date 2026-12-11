import 'package:flutter/material.dart';

import 'app.dart';
import 'injection.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dependencies = await buildDependencies();
  runApp(ComicFinderApp(dependencies: dependencies));
}
