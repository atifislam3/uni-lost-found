import 'package:flutter/material.dart';
import 'presentation/screens/splash_screen.dart';
import 'presentation/screens/home_screen.dart';
import 'presentation/screens/report_item_screen.dart';
import 'presentation/screens/item_detail_screen.dart';
import 'presentation/screens/admin_login_screen.dart';
import 'presentation/screens/admin_dashboard_screen.dart';
import 'data/models/item_model.dart';

class AppRoutes {
  static const splash = '/';
  static const home = '/home';
  static const report = '/report';
  static const detail = '/detail';
  static const adminLogin = '/adminLogin';
  static const adminDashboard = '/adminDashboard';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case report:
        return MaterialPageRoute(builder: (_) => const ReportItemScreen());
      case detail:
        final item = settings.arguments as ItemModel;
        return MaterialPageRoute(builder: (_) => ItemDetailScreen(item: item));
      case adminLogin:
        return MaterialPageRoute(builder: (_) => const AdminLoginScreen());
      case adminDashboard:
        return MaterialPageRoute(builder: (_) => const AdminDashboardScreen());
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Error')),
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }
}
