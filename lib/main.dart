import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'routes/app_routes.dart';
import 'models/booking_model.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/set_password_screen.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/auth/enter_otp_screen.dart';
import 'screens/auth/create_new_password_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/requests/requests_screen.dart';
import 'screens/requests/request_detail_screen.dart';
import 'screens/bookings/bookings_screen.dart';
import 'screens/jobs/jobs_screen.dart';
import 'screens/jobs/job_detail_screen.dart';

void main() {
  runApp(const PhotographerApp());
}

class PhotographerApp extends StatelessWidget {
  const PhotographerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rudimax Studio',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      initialRoute: AppRoutes.login,
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case AppRoutes.login:
            return MaterialPageRoute(builder: (_) => const LoginScreen());
          case AppRoutes.home:
            return MaterialPageRoute(builder: (_) => const HomeScreen());
          case AppRoutes.profile:
            return MaterialPageRoute(builder: (_) => const ProfileScreen());
          case AppRoutes.requests:
            return MaterialPageRoute(builder: (_) => const RequestsScreen());
          case AppRoutes.bookings:
            return MaterialPageRoute(builder: (_) => const BookingsScreen());
          case AppRoutes.jobs:
            return MaterialPageRoute(builder: (_) => const JobsScreen());
          case AppRoutes.jobDetail:
            final booking = settings.arguments as BookingModel;
            return MaterialPageRoute(
              builder: (_) => JobDetailScreen(booking: booking),
            );
          case AppRoutes.requestDetail:
            final booking = settings.arguments as BookingModel;
            return MaterialPageRoute(
              builder: (_) => RequestDetailScreen(booking: booking),
            );
          case AppRoutes.setPassword:
            final email = settings.arguments as String;
            return MaterialPageRoute(
              builder: (_) => SetPasswordScreen(email: email),
            );
          case AppRoutes.forgotPassword:
            return MaterialPageRoute(builder: (_) => const ForgotPasswordScreen());
          case AppRoutes.enterOtp:
            return MaterialPageRoute(
              builder: (_) => const EnterOtpScreen(),
              settings: settings,
            );
          case AppRoutes.createNewPassword:
            return MaterialPageRoute(
              builder: (_) => const CreateNewPasswordScreen(),
              settings: settings,
            );
          default:
            return MaterialPageRoute(builder: (_) => const LoginScreen());
        }
      },
    );
  }
}
