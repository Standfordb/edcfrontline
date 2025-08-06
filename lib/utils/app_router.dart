import 'package:flutter/material.dart';
import 'package:edc_frontline/screens/dashboard_screen.dart';
import 'package:edc_frontline/screens/season_form_screen.dart';
import 'package:edc_frontline/screens/dancer_list_screen.dart';
import 'package:edc_frontline/screens/dancer_form_screen.dart';
import 'package:edc_frontline/screens/choreographer_list_screen.dart';
import 'package:edc_frontline/screens/choreographer_form_screen.dart';
import 'package:edc_frontline/screens/dance_list_screen.dart';
import 'package:edc_frontline/screens/dance_form_screen.dart';
import 'package:edc_frontline/screens/studio_config_screen.dart';
import 'package:edc_frontline/screens/splash_screen.dart';
import 'package:edc_frontline/screens/studio_setup_screen.dart';
import 'package:edc_frontline/screens/login_screen.dart';
import 'package:edc_frontline/screens/registration_screen.dart';
import 'package:edc_frontline/screens/pdf_customization_screen.dart';
import 'package:edc_frontline/screens/share_screen.dart';
import 'package:edc_frontline/screens/pdf_screen.dart';

class AppRouter {
  static const String splashRoute = '/';
  static const String dashboardRoute = '/dashboard';
  static const String loginRoute = '/login';
  static const String registrationRoute = '/register';
  static const String seasonFormRoute = '/season_form';
  static const String dancerListRoute = '/dancers';
  static const String dancerFormRoute = '/dancer_form';
  static const String choreographerListRoute = '/choreographers';
  static const String choreographerFormRoute = '/choreographer_form';
  static const String danceListRoute = '/dances';
  static const String danceFormRoute = '/dance_form';
  static const String studioConfigRoute = '/studio_config';
  static const String studioSetupRoute = '/studio_setup';
  static const String pdfCustomizationRoute = '/pdf_customization';
  static const String shareRoute = '/share';
  static const String pdfRoute = '/pdf';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case shareRoute:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(builder: (_) => ShareScreen(studioId: args['studioId'], seasonId: args['seasonId']));
      case pdfRoute:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(builder: (_) => PdfScreen(studioId: args['studioId'], seasonId: args['seasonId']));
      case splashRoute:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case dashboardRoute:
        return MaterialPageRoute(builder: (_) => const DashboardScreen());
      case loginRoute:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case registrationRoute:
        return MaterialPageRoute(builder: (_) => const RegistrationScreen());
      
      case seasonFormRoute:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => SeasonFormScreen(season: args?['season'], studioId: args!['studioId']),
        );
      case dancerListRoute:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => DancerListScreen(studioId: args['studioId'], seasonId: args['seasonId']),
        );
      case dancerFormRoute:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => DancerFormScreen(dancer: args['dancer'], studioId: args['studioId'], seasonId: args['seasonId']),
        );
      case choreographerListRoute:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => ChoreographerListScreen(studioId: args['studioId'], seasonId: args['seasonId']),
        );
      case choreographerFormRoute:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => ChoreographerFormScreen(choreographer: args['choreographer'], studioId: args['studioId'], seasonId: args['seasonId']),
        );
      case danceListRoute:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => DanceListScreen(studioId: args['studioId'], seasonId: args['seasonId']),
        );
      case danceFormRoute:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => DanceFormScreen(dance: args['dance'], studioId: args['studioId'], seasonId: args['seasonId']),
        );
      case studioConfigRoute:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(builder: (_) => StudioConfigScreen(studioId: args['studioId']));
      case studioSetupRoute:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => StudioSetupScreen(config: args?['config']),
        );
      case pdfCustomizationRoute:
        return MaterialPageRoute(builder: (_) => const PdfCustomizationScreen());
      default:
        return MaterialPageRoute(builder: (_) => const Text('Error: Unknown route'));
    }
  }
}
