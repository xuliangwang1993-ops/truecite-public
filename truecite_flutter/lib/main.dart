import 'package:flutter/material.dart';

import 'app/router.dart';
import 'theme/theme.dart';

void main() {
  runApp(const TrueCiteApp());
}

class TrueCiteApp extends StatelessWidget {
  const TrueCiteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'TrueCite · Citation verification',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      routerConfig: router,
    );
  }
}
