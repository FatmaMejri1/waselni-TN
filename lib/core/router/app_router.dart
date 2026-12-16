import 'package:flutter/material.dart';

import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/admin/presentation/screens/admin_dashboard_screen.dart';
import '../../features/admin/presentation/screens/schedule_moderation_screen.dart';
import '../../features/admin/presentation/screens/incident_moderation_screen.dart';
import '../../features/admin/presentation/screens/user_management_screen.dart';
import '../../features/admin/presentation/screens/admin_notifications_screen.dart';
import '../../features/admin/presentation/widgets/admin_route_guard.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/signup_screen.dart';
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/reports/presentation/create_report_screen.dart';
import '../../features/live_tracking/presentation/live_tracking_screen.dart';
import '../../features/itinerary/presentation/trip_planner_screen.dart';
import '../../features/transport/domain/line_model.dart';
import '../../features/transport/domain/station_model.dart';
import '../../features/transport/domain/transport_type.dart';
import '../../features/transport/presentation/line_details_screen.dart';
import '../../features/transport/presentation/station_details_screen.dart';
import '../../features/transport/presentation/transport_lines_screen.dart';
import '../../features/transport/presentation/transport_stations_screen.dart';
import '../../shared/widgets/placeholder_screen.dart';
import '../constants/routes.dart';

class AppRouter {
  AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.root:
      case Routes.login:
        return _page(const LoginScreen(), settings);

      case Routes.signup:
        return _page(const SignupScreen(), settings);

      case Routes.forgotPassword:
        return _page(const ForgotPasswordScreen(), settings);

      case Routes.home:
        return _page(const HomeScreen(), settings);

      case Routes.notifications:
        return _page(const NotificationsScreen(), settings);

      case Routes.transportLines:
        final argument = settings.arguments;

        if (argument is! TransportType) {
          return _page(
            const PlaceholderScreen(title: 'Invalid transport type'),
            settings,
          );
        }

        return _page(TransportLinesScreen(transportType: argument), settings);

      case Routes.transportStations:
        return _page(const TransportStationsScreen(), settings);

      case Routes.lineDetails:
        final argument = settings.arguments;
        if (argument is LineModel) {
          return _page(LineDetailsScreen(line: argument), settings);
        }
        if (argument is LineDetailsArguments) {
          return _page(
            LineDetailsScreen(
              line: argument.line,
              initialTabIndex: argument.initialTabIndex,
            ),
            settings,
          );
        }
        return _page(
          const PlaceholderScreen(title: 'Invalid line'),
          settings,
        );

      case Routes.stationDetails:
        final argument = settings.arguments;
        if (argument is! StationModel) {
          return _page(
            const PlaceholderScreen(title: 'Invalid station'),
            settings,
          );
        }
        return _page(StationDetailsScreen(station: argument), settings);

      case Routes.createReport:
        return _page(const CreateReportScreen(), settings);

      case Routes.liveTracking:
        return _page(const LiveTrackingScreen(), settings);

      case Routes.tripPlanner:
        return _page(const TripPlannerScreen(), settings);

      case Routes.adminDashboard:
        return _page(const AdminDashboardScreen(), settings);

      case Routes.adminScheduleModeration:
        return _page(
          const AdminRouteGuard(child: ScheduleModerationScreen()),
          settings,
        );

      case Routes.adminIncidentModeration:
        return _page(
          const AdminRouteGuard(child: IncidentModerationScreen()),
          settings,
        );

      case Routes.adminUserManagement:
        return _page(
          const AdminRouteGuard(child: UserManagementScreen()),
          settings,
        );

      case Routes.adminNotifications:
        return _page(
          const AdminRouteGuard(child: AdminNotificationCenterScreen()),
          settings,
        );

      default:
        return _page(const PlaceholderScreen(title: 'Not found'), settings);
    }
  }

  static MaterialPageRoute<dynamic> _page(
    Widget child,
    RouteSettings settings,
  ) {
    return MaterialPageRoute<dynamic>(
      builder: (_) => child,
      settings: settings,
    );
  }
}
