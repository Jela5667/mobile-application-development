import 'package:flutter/material.dart';
import 'models/parking_slot.dart';
import 'models/vehicle.dart';
import 'screens/about_screen.dart';
import 'screens/api_sync_settings_screen.dart';
import 'screens/backup_restore_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/parking_history_screen.dart';
import 'screens/parking_reports_screen.dart';
import 'screens/parking_slot_details_screen.dart';
import 'screens/parking_slots_screen.dart';
import 'screens/security_lock_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/vehicle_details_screen.dart';
import 'screens/vehicle_entry_screen.dart';
import 'screens/vehicle_exit_screen.dart';
import 'screens/vehicle_list_screen.dart';
import 'screens/vehicle_registration_screen.dart';
import 'services/auth_service.dart';
import 'utils/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ParkFlowApp());
}

class ParkFlowApp extends StatelessWidget {
  const ParkFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ParkFlow Mobility',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const RootScreen(),
    );
  }
}

class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  bool _showSplash = true;
  bool _isLocked = false;
  bool _checkingLock = false;

  Future<void> _checkAppLock() async {
    setState(() => _checkingLock = true);
    final isLockEnabled = await AuthService.instance.isAppLockEnabled();
    if (mounted) {
      setState(() {
        _isLocked = isLockEnabled;
        _showSplash = false;
        _checkingLock = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_showSplash) {
      return SplashScreen(
        onInitComplete: _checkAppLock,
      );
    }

    if (_checkingLock) {
      return const Scaffold(
        backgroundColor: Color(0xFF17365D),
        body: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }

    if (_isLocked) {
      return SecurityLockScreen(
        onUnlocked: () {
          setState(() => _isLocked = false);
        },
      );
    }

    return const MainNavigationScreen();
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => MainNavigationScreenState();
}

class MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  final GlobalKey<DashboardScreenState> _dashboardKey = GlobalKey();
  final GlobalKey<ParkingSlotsScreenState> _slotsKey = GlobalKey();
  final GlobalKey<VehicleListScreenState> _vehiclesKey = GlobalKey();
  final GlobalKey<ParkingHistoryScreenState> _historyKey = GlobalKey();
  final GlobalKey<ParkingReportsScreenState> _reportsKey = GlobalKey();

  void _onTabTapped(int index) {
    setState(() => _currentIndex = index);
    _refreshCurrentTab(index);
  }

  void _refreshCurrentTab(int index) {
    switch (index) {
      case 0:
        _dashboardKey.currentState?.loadDashboardData();
        break;
      case 1:
        _slotsKey.currentState?.loadSlots();
        break;
      case 2:
        _vehiclesKey.currentState?.loadVehicles();
        break;
      case 3:
        _historyKey.currentState?.loadHistory();
        break;
      case 4:
        _reportsKey.currentState?.loadReport();
        break;
    }
  }

  void refreshAll() {
    _dashboardKey.currentState?.loadDashboardData();
    _slotsKey.currentState?.loadSlots();
    _vehiclesKey.currentState?.loadVehicles();
    _historyKey.currentState?.loadHistory();
    _reportsKey.currentState?.loadReport();
  }

  void _navigateToRegisterVehicle() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VehicleRegistrationScreen(
          onSaved: refreshAll,
        ),
      ),
    );
  }

  void _navigateToVehicleEntry({Vehicle? vehicle, ParkingSlot? slot}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VehicleEntryScreen(
          preselectedVehicle: vehicle,
          preselectedSlot: slot,
          onEntryCompleted: refreshAll,
        ),
      ),
    );
  }

  void _navigateToVehicleExit({String? vehicleNumber}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VehicleExitScreen(
          preselectedVehicleNumber: vehicleNumber,
          onExitCompleted: refreshAll,
        ),
      ),
    );
  }

  void _navigateToSlotDetails(ParkingSlot slot) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ParkingSlotDetailsScreen(
          slot: slot,
          onSlotUpdated: refreshAll,
          onEntryTriggered: (s) => _navigateToVehicleEntry(slot: s),
          onExitTriggered: (vNum) => _navigateToVehicleExit(vehicleNumber: vNum),
        ),
      ),
    );
  }

  void _navigateToVehicleDetails(Vehicle vehicle) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VehicleDetailsScreen(
          vehicle: vehicle,
          onVehicleUpdated: refreshAll,
          onParkTriggered: (v) => _navigateToVehicleEntry(vehicle: v),
        ),
      ),
    );
  }

  void _navigateToBackupRestore() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BackupRestoreScreen(
          onDataRestored: refreshAll,
        ),
      ),
    );
  }

  void _navigateToApiSync() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ApiSyncSettingsScreen(
          onSyncComplete: refreshAll,
        ),
      ),
    );
  }

  void _navigateToAbout() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AboutScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      DashboardScreen(
        key: _dashboardKey,
        onNavigateToTab: _onTabTapped,
        onRegisterVehicle: _navigateToRegisterVehicle,
        onVehicleEntry: () => _navigateToVehicleEntry(),
        onVehicleExit: () => _navigateToVehicleExit(),
      ),
      ParkingSlotsScreen(
        key: _slotsKey,
        onSlotSelectedForEntry: (slot) => _navigateToSlotDetails(slot),
        onSlotSelectedForExit: (vNumber) => _navigateToVehicleExit(vehicleNumber: vNumber),
      ),
      VehicleListScreen(
        key: _vehiclesKey,
        onSelectForEntry: (vehicle) => _navigateToVehicleDetails(vehicle),
      ),
      ParkingHistoryScreen(
        key: _historyKey,
      ),
      ParkingReportsScreen(
        key: _reportsKey,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('ParkFlow Mobility'),
        actions: [
          IconButton(
            icon: const Icon(Icons.cloud_sync_outlined),
            tooltip: 'Multi-Device API Sync',
            onPressed: _navigateToApiSync,
          ),
          IconButton(
            icon: const Icon(Icons.backup_outlined),
            tooltip: 'Backup & Restore',
            onPressed: _navigateToBackupRestore,
          ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'About App',
            onPressed: _navigateToAbout,
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SettingsScreen(
                    onDataChanged: refreshAll,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.grid_view),
            label: 'Slots Grid',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.directions_car),
            label: 'Vehicles',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'History',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Reports',
          ),
        ],
      ),
    );
  }
}
