import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'visitor_list_screen.dart';
import 'checkout_screen.dart';
import 'reports_screen.dart';
import 'guard_scan_screen.dart';
import 'settings_screen.dart';
import 'host_approval_screen.dart';
import 'visitor_self_register_screen.dart';
import 'host_management_screen.dart';
import 'notifications_screen.dart';
import 'user_registration_screen.dart';
import 'all_visitor_history_screen.dart';
import 'admin_checkout_approval_screen.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../services/visitor_service.dart';
import 'pre_register_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  bool get _isMobile => MediaQuery.of(context).size.width < 600;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _initializeScreens();
  }

  void _initializeScreens() {
    final auth = context.read<AuthService>();
    final role = auth.role?.toLowerCase() ?? 'guest';

    _screens = [
      const VisitorListScreen(),
      if (role == 'admin' || role == 'host') const HostApprovalScreen(),
      if (role == 'admin' || role == 'guard') const CheckoutScreen(),
      if (role == 'admin') const AdminCheckoutApprovalScreen(),
      if (role == 'admin') const UserRegistrationScreen(),
      if (role == 'admin') const HostManagementScreen(),
      if (role == 'admin') const ReportsScreen(),
      if (role == 'admin' || role == 'guard') const GuardScanScreen(),
      const SettingsScreen(),
    ];
  }

  Widget _buildNotificationButton(BuildContext context, String role) {
    final FirebaseServices firebaseServices = FirebaseServices();

    if (role == 'admin' || role == 'host') {
      return StreamBuilder(
        stream: firebaseServices.getAllPendingVisitors(),
        builder: (context, snapshot) {
          int pendingCount = snapshot.data?.length ?? 0;

          return Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const NotificationsScreen()),
                  );
                },
              ),
              if (pendingCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      '$pendingCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          );
        },
      );
    } else {
      return IconButton(
        icon: const Icon(Icons.notifications),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const NotificationsScreen()),
          );
        },
      );
    }
  }

  Widget _buildNavigationRail(bool isDesktop, ThemeData theme) {
    return NavigationRail(
      selectedIndex: _selectedIndex,
      onDestinationSelected: (index) {
        setState(() {
          _selectedIndex = index;
        });
      },
      labelType: NavigationRailLabelType.all,
      leading: Column(
        children: [
          const SizedBox(height: 20),
          Image.asset(
            'assets/logo.png',
            width: 48,
            height: 48,
            errorBuilder: (_, __, ___) => const Icon(Icons.account_circle, size: 48),
          ),
          const SizedBox(height: 8),
          Text(
            'VMS',
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
        ],
      ),
      destinations: const [
        NavigationRailDestination(
          icon: Icon(Icons.people),
          label: Text("Visitors"),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.settings),
          label: Text("Settings"),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.logout),
          label: Text("Logout"),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final role = auth.role?.toLowerCase() ?? 'guest';
    final theme = Theme.of(context);

    NotificationService().initialize();
    if (role == 'admin') NotificationService().startAdminEventListeners();

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('VMS Dashboard'),
        backgroundColor: Colors.black,
        elevation: 0,
        actions: [
          _buildNotificationButton(context, role),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.grey[700],
                  child: Text(
                    auth.username?.isNotEmpty == true
                        ? auth.username![0].toUpperCase()
                        : 'U',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  auth.username ?? 'User',
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login',
                (route) => false,
              );
            },
          ),
        ],
      ),

      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.black, Colors.grey[900]!, Colors.black],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: GridView.count(
          crossAxisCount: 2,
          padding: const EdgeInsets.all(20),
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          children: [
            if (role == 'admin' || role == 'receptionist')
              _buildDashboardItem(
                context,
                Icons.calendar_today,
                'Pre-register',
                const PreRegisterScreen(),
              ),

            if (role == 'admin' || role == 'receptionist')
              _buildDashboardItem(
                context,
                Icons.people,
                'Visitor List',
                const VisitorListScreen(),
              ),

            if (role == 'admin' || role == 'receptionist')
              _buildDashboardItem(
                context,
                Icons.history,
                'Visitor History',
                const AllVisitorHistoryScreen(),
              ),

            _buildDashboardItem(
              context,
              Icons.exit_to_app,
              'Check-out',
              const CheckoutScreen(),
            ),

            if (role == 'guard' || role == 'admin')
              _buildDashboardItem(
                context,
                Icons.qr_code_scanner,
                'Guard Scan',
                const GuardScanScreen(),
              ),

            if (role == 'admin' || role == 'host')
              _buildDashboardItem(
                context,
                Icons.verified_user,
                'Approvals',
                const HostApprovalScreen(),
              ),

            if (role == 'admin')
              _buildDashboardItem(
                context,
                Icons.analytics,
                'Reports',
                const ReportsScreen(),
              ),

            if (role == 'admin')
              _buildDashboardItem(
                context,
                Icons.people_alt,
                'Host Management',
                const HostManagementScreen(),
              ),

            if (role == 'admin')
              _buildDashboardItem(
                context,
                Icons.person_add_alt,
                'Register User',
                const UserRegistrationScreen(),
              ),

            if (role == 'admin')
              _buildDashboardItem(
                context,
                Icons.approval,
                'Checkout Approvals',
                const AdminCheckoutApprovalScreen(),
              ),

            _buildDashboardItem(
              context,
              Icons.qr_code,
              'Self Register',
              const VisitorSelfRegisterScreen(),
            ),

            if (role == 'visitor')
              _buildDashboardItem(
                context,
                Icons.list_alt,
                'My Visits',
                const VisitorListScreen(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardItem(
      BuildContext context, IconData icon, String title, Widget screen) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => screen),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey[900],
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 42, color: Colors.blue[300]),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                color: Colors.grey[100],
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}