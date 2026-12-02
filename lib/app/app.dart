import 'package:material_ui/material_ui.dart';
import 'package:wristern_app/app/startup/app_startup.dart';
import 'package:wristern_app/app/theme/app_theme.dart';

class WristernApp extends StatelessWidget {
  const WristernApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WRISTERN',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const AppStartup(),
    );
  }
}
