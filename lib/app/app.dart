import 'package:material_ui/material_ui.dart';

import '../presentation/home/home_page.dart';
import 'dependencies.dart';
import 'theme.dart';

class AirpgApp extends StatelessWidget {
  const AirpgApp({super.key, required this.deps});

  final AppDependencies deps;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      deps: deps,
      child: MaterialApp(
        title: 'Oráculo',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        darkTheme: buildAppTheme(),
        themeMode: ThemeMode.dark,
        home: const HomePage(),
      ),
    );
  }
}
