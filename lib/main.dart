import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:movie_app/core/di/di.dart';
import 'package:movie_app/core/shared_ui/switch_language.dart';
import 'package:movie_app/core/theme/app_colors.dart';
import 'package:movie_app/core/theme/app_theme.dart';
import 'package:movie_app/core/utils/app_toaster.dart';
import 'package:movie_app/domain/usecases/init_movie_lists_usecase.dart';
import 'package:movie_app/firebase_options.dart';
import 'package:movie_app/l10n/app_localizations.dart';
import 'package:movie_app/models/user_model.dart';
import 'package:movie_app/ui/auth/forget_password/forget_password_screen.dart';
import 'package:movie_app/ui/auth/login/login_screen.dart';
import 'package:movie_app/ui/auth/register/register_screen.dart';
import 'package:movie_app/ui/home/home_screen.dart';
import 'package:movie_app/ui/movie_details/movie_details_tab.dart';
import 'package:movie_app/ui/onboarding/onboarding_screen.dart';
import 'package:movie_app/ui/profile/profile_screen.dart';
import 'package:movie_app/ui/profile/update_profile/update_profile_screen.dart';
import 'package:movie_app/ui/splash_screen/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  configureDependencies();
  await getIt<InitMovieListsUseCase>()();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: SwitchLanguage.localeNotifier,
      builder: (context, locale, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          scaffoldMessengerKey: AppToaster.messengerKey,
          theme: AppTheme(DarkAppColors()).theme,
          locale: locale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          routes: {
            SplashScreen.routeName: (context) => const SplashScreen(),
            OnboardingScreen.routeName: (context) => const OnboardingScreen(),
            LoginScreen.routeName: (context) => const LoginScreen(),
            RegisterScreen.routeName: (context) => const RegisterScreen(),
            ForgetPasswordScreen.routeName: (context) =>
                const ForgetPasswordScreen(),
            HomeScreen.routeName: (context) => const HomeScreen(),
            MovieDetailsTab.routeName: (context) => const MovieDetailsTab(),
            ProfileScreen.routeName: (context) => const ProfileScreen(),
          },
          onGenerateRoute: (settings) {
            if (settings.name == UpdateProfileScreen.routeName) {
              final args = settings.arguments;
              if (args is UserModel) {
                return MaterialPageRoute<UserModel>(
                  settings: settings,
                  builder: (_) => UpdateProfileScreen(user: args),
                );
              }
            }
            return null;
          },
          initialRoute: SplashScreen.routeName,
        );
      },
    );
  }
}
