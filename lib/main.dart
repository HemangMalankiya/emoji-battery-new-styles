import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/localization/app_strings.dart';
import 'core/services/app_state.dart';
import 'core/theme/app_theme.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  final state = AppState();
  await state.init();
  runApp(VoltMoodApp(state: state));
}

class VoltMoodApp extends StatelessWidget {
  final AppState state;
  const VoltMoodApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final isRtl = AppStrings.isRtlCode(state.languageCode);
        return MaterialApp(
          title: 'Emoji Battery New Styles',
          debugShowCheckedModeBanner: false,
          theme: buildVoltMoodTheme(Brightness.light),
          darkTheme: buildVoltMoodTheme(Brightness.dark),
          themeMode: state.themeMode,
          builder: (context, child) {
            return Directionality(
              textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: SplashScreen(state: state),
        );
      },
    );
  }
}
