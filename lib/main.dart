import 'package:material_ui/material_ui.dart';
import 'package:godam/screens/home_screen.dart';
import 'package:godam/screens/onboarding_screen.dart';
import 'package:godam/screens/registration_screen.dart';
import 'package:godam/screens/splash_screen.dart';
import 'package:godam/data/godam_repository.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.startupLoading});

  final Future<void>? startupLoading;

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF008081);
    const background = Color(0xFFFBFAF6);

    return MaterialApp(
      title: 'Godam',
      debugShowCheckedModeBanner: false,
      initialRoute: SplashScreen.routeName,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: primary),
        scaffoldBackgroundColor: background,
        useMaterial3: true,
      ),
      routes: {
        SplashScreen.routeName: (_) => SplashScreen(
          dataLoading: startupLoading,
          profileLoading: GodamRepository().profile(),
        ),
        OnboardingScreen.routeName: (_) => const OnboardingScreen(),
        RegistrationScreen.routeName: (_) => const RegistrationScreen(),
        HomeScreen.routeName: (context) {
          final arguments = ModalRoute.of(context)?.settings.arguments;
          final profile = arguments is Map ? arguments : const {};
          return HomeScreen(
            userName: profile['userName'] as String? ??
                (arguments is String ? arguments : null),
            shopName: profile['shopName'] as String?,
          );
        },
      },
    );
  }
}
