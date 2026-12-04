import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../models/parking_session.dart';
import '../utils/app_theme.dart';
import '../widgets/stat_card.dart';

class DashboardScreen extends StatefulWidget {
  final Function(int tabIndex) onNavigateToTab;
  final VoidCallback onRegisterVehicle;
  final VoidCallback onVehicleEntry;
  final VoidCallback onVehicleExit;

  const DashboardScreen({
    super.key,
    required this.onNavigateToTab,
    required this.onRegisterVehicle,
    required this.onVehicleEntry,
    required this.onVehicleExit,
  });

  @override
  State<DashboardScreen> createState() => DashboardScreenState();
}

class DashboardScreenState extends State<DashboardScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  bool _isLoading = true;

  int _totalSlots = 0;
  int _availableSlots = 0;
  int _occupiedSlots = 0;
  double _occupancyRate = 0.0;
  int _activeSessions = 0;
  int _todayCompleted = 0;
  double _todayRevenue = 0.0;
  List<ParkingSession> _recentActivity = [];

  @override
  void initState() {
    super.initState();
    loadDashboardData();
  }

  Future<void> loadDashboardData() async {
    setState(() => _isLoading = true);
    try {
      final metrics = await _dbHelper.getDashboardMetrics();
      if (mounted) {
        setState(() {
          _totalSlots = metrics['totalSlots'] as int;
          _occupiedSlots = metrics['occupiedSlots'] as int;
          _availableSlots = metrics['availableSlots'] as int;
          _occupancyRate = metrics['occupancyRate'] as double;
          _activeSessions = metrics['activeSessions'] as int;
          _todayCompleted = metrics['todayCompleted'] as int;
          _todayRevenue = metrics['todayRevenue'] as double;
          _recentActivity = metrics['recentActivity'] as List<ParkingSession>;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading dashboard: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(symbol: 'Rs. ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Row(
          children: const [
            Icon(Icons.local_parking, color: Colors.white, size: 24),
            SizedBox(width: 8),
            Text(
              'ParkFlow Mobility',
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF17365D),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: loadDashboardData,
            tooltip: 'Refresh Live Stats',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: loadDashboardData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Modern Gradient Occupancy Hero Banner
                    Container(
                      decoration: BoxDecoration(
                        gradient: AppTheme.headerGradient,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x3317365D),
                            blurRadius: 12,
                            offset: Offset(0, 6),
                          )
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: const [
                                    Text(
                                      'Welcome, Admin',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.white70,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      'Parking Live Status',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: Colors.white24),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: _occupancyRate > 85 ? Colors.redAccent : Colors.greenAccent,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        '${_occupancyRate.toStringAsFixed(1)}% Full',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: _totalSlots > 0 ? (_occupiedSlots / _totalSlots) : 0.0,
                                minHeight: 10,
                                backgroundColor: Colors.white24,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  _occupancyRate > 85 ? const Color(0xFFEF4444) : const Color(0xFF10B981),
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '🟢 Available: $_availableSlots / $_totalSlots',
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
                                ),
                                Text(
                                  '🔴 Occupied: $_occupiedSlots',
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),

                    // Quick Actions Section
                    const Text(
                      'Quick Operations',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _QuickActionButton(
                            label: 'New Vehicle',
                            icon: Icons.add_circle,
                            color: const Color(0xFF17365D),
                            bgColor: const Color(0xFFF1F5F9),
                            onTap: widget.onRegisterVehicle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _QuickActionButton(
                            label: 'Check-In',
                            icon: Icons.login,
                            color: const Color(0xFF10B981),
                            bgColor: const Color(0xFFECFDF5),
                            onTap: widget.onVehicleEntry,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _QuickActionButton(
                            label: 'Check-Out',
                            icon: Icons.logout,
                            color: const Color(0xFFEF4444),
                            bgColor: const Color(0xFFFEF2F2),
                            onTap: widget.onVehicleExit,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),

                    // Live Statistics Overview
                    const Text(
                      'Live Metrics',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 12),
                    GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 2.1,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        StatCard(
                          title: 'Active Parked',
                          value: '$_activeSessions',
                          icon: Icons.drive_eta,
                          iconColor: const Color(0xFFF59E0B),
                          onTap: () => widget.onNavigateToTab(1),
                        ),
                        StatCard(
                          title: 'Available Slots',
                          value: '$_availableSlots',
                          icon: Icons.local_parking,
                          iconColor: const Color(0xFF10B981),
                          onTap: () => widget.onNavigateToTab(1),
                        ),
                        StatCard(
                          title: "Today's Exits",
                          value: '$_todayCompleted',
                          icon: Icons.check_circle_outline,
                          iconColor: const Color(0xFF17365D),
                          onTap: () => widget.onNavigateToTab(3),
                        ),
                        StatCard(
                          title: "Today's Revenue",
                          value: currencyFormatter.format(_todayRevenue),
                          icon: Icons.attach_money,
                          iconColor: const Color(0xFF059669),
                          onTap: () => widget.onNavigateToTab(4),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Activity Stream Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Recent Parking Stream',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        TextButton(
                          onPressed: () => widget.onNavigateToTab(3),
                          child: const Text('View All History', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _recentActivity.isEmpty
                        ? Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Center(
                              child: Text(
                                'No recent parking activity.',
                                style: TextStyle(color: Color(0xFF64748B)),
                              ),
                            ),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _recentActivity.length,
                            itemBuilder: (context, index) {
                              final session = _recentActivity[index];
                              final isActive = session.isActive;
                              return Container(
                                margin: const EdgeInsets.symmetric(vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x0A000000),
                                      blurRadius: 6,
                                      offset: Offset(0, 2),
                                    )
                                  ],
                                ),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: isActive
                                        ? const Color(0xFFFFFBEB)
                                        : const Color(0xFFECFDF5),
                                    child: Icon(
                                      isActive ? Icons.drive_eta : Icons.check,
                                      color: isActive ? const Color(0xFFD97706) : const Color(0xFF059669),
                                    ),
                                  ),
                                  title: Text(
                                    '${session.vehicleNumber ?? "Vehicle"} (Slot ${session.slotNumber ?? "Slot"})',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                  ),
                                  subtitle: Text(
                                    isActive
                                        ? 'Check-In: ${_formatTime(session.entryTime)}'
                                        : 'Check-Out: ${_formatTime(session.exitTime ?? "")}',
                                    style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                                  ),
                                  trailing: Text(
                                    isActive ? 'Active' : 'Rs. ${session.fee?.toStringAsFixed(0) ?? "0"}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: isActive ? const Color(0xFFD97706) : const Color(0xFF059669),
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ],
                ),
              ),
            ),
    );
  }

  String _formatTime(String rawIso) {
    if (rawIso.isEmpty) return '';
    try {
      final dt = DateTime.parse(rawIso);
      return DateFormat('MMM dd, hh:mm a').format(dt);
    } catch (_) {
      return rawIso;
    }
  }
}

class _QuickActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final Color bgColor;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.bgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 8.0),
            child: Column(
              children: [
                Icon(icon, color: color, size: 26),
                const SizedBox(height: 6),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
