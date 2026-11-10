class Routes {
  Routes._();

  static const root = '/';
  static const login = '/login';
  static const signup = '/signup';
  static const forgotPassword = '/forgot-password';
  static const home = '/home';
  static const notifications = '/notifications';

  // Transport
  static const transportLines = '/transport/lines';
  static const transportStations = '/transport/stations';
  static const lineDetails = '/transport/line-details';
  static const stationDetails = '/transport/station-details';

  // Reports
  static const createReport = '/reports/create';

  // Live GPS Tracking
  static const liveTracking = '/live-tracking';

  // Trip Planner (Multimodal Route Finder)
  static const tripPlanner = '/trip-planner';

  // Admin Dashboard & Moderation Suite
  static const adminDashboard = '/admin/dashboard';
  static const adminScheduleModeration = '/admin/schedules';
  static const adminIncidentModeration = '/admin/incidents';
  static const adminUserManagement = '/admin/users';
  static const adminNotifications = '/admin/notifications';
}
