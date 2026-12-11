import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'providers/hospital.dart';
import 'screens/auth.dart';
import 'screens/shell.dart';
import 'utils/theme.dart';

void main() => runApp(ChangeNotifierProvider(create: (_) => Hospital(), child: const App()));

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Barakat Hospital',
        debugShowCheckedModeBanner: false,
        theme: appTheme,
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: context.watch<Hospital>().user == null ? const AuthScreen() : const Shell(),
      );
}
