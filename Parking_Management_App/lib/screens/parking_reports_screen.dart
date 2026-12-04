import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/report_service.dart';
import '../widgets/stat_card.dart';

class ParkingReportsScreen extends StatefulWidget {
  const ParkingReportsScreen({super.key});

  @override
  State<ParkingReportsScreen> createState() => ParkingReportsScreenState();
}

class ParkingReportsScreenState extends State<ParkingReportsScreen> {
  final ReportService _reportService = ReportService();

  Map<String, dynamic> _reportData = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    loadReport();
  }

  Future<void> loadReport() async {
    setState(() => _isLoading = true);
    try {
      final data = await _reportService.getComprehensiveReportData();
      if (mounted) {
        setState(() {
          _reportData = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(symbol: 'Rs. ', decimalDigits: 0);

    final dailyRev = _reportData['dailyRevenue'] as double? ?? 0.0;
    final monthlyRev = _reportData['monthlyRevenue'] as double? ?? 0.0;
    final totalRev = _reportData['totalRevenue'] as double? ?? 0.0;

    final totalSessions = _reportData['totalSessions'] as int? ?? 0;
    final activeSessions = _reportData['activeSessions'] as int? ?? 0;
    final completedSessions = _reportData['completedSessions'] as int? ?? 0;
    final occupancyPercent = _reportData['occupancyPercent'] as double? ?? 0.0;

    final vehicleStats = _reportData['vehicleTypeStats'] as Map<String, Map<String, dynamic>>? ?? {};
    final mostUsedSlots = _reportData['mostUsedSlots'] as List<Map<String, dynamic>>? ?? [];

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),
      appBar: AppBar(
        title: const Text('Reports & Analytics'),
        backgroundColor: const Color(0xFF17365D),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: loadReport,
            tooltip: 'Refresh Reports',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Revenue Overview Section
                  const Text(
                    'Revenue Breakdown',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF17365D)),
                  ),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 1.1,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      StatCard(
                        title: "Today",
                        value: currencyFormatter.format(dailyRev),
                        icon: Icons.today,
                        iconColor: Colors.green.shade800,
                      ),
                      StatCard(
                        title: "This Month",
                        value: currencyFormatter.format(monthlyRev),
                        icon: Icons.calendar_month,
                        iconColor: const Color(0xFF17365D),
                      ),
                      StatCard(
                        title: "All-Time",
                        value: currencyFormatter.format(totalRev),
                        icon: Icons.account_balance_wallet,
                        iconColor: const Color(0xFFED6C02),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Session & Occupancy Metrics
                  const Text(
                    'Session Statistics',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF17365D)),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _metricItem('Total Sessions', '$totalSessions', Icons.receipt_long, Colors.blue),
                              _metricItem('Active Now', '$activeSessions', Icons.drive_eta, Colors.orange),
                              _metricItem('Completed', '$completedSessions', Icons.check_circle, Colors.green),
                            ],
                          ),
                          const Divider(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Current Occupancy Rate:', style: TextStyle(fontWeight: FontWeight.bold)),
                              Text(
                                '${occupancyPercent.toStringAsFixed(1)}%',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: occupancyPercent > 80 ? Colors.red : Colors.green,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Vehicle Type Category Analytics
                  const Text(
                    'Vehicle Type Breakdown',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF17365D)),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: vehicleStats.entries.map((entry) {
                          final type = entry.key;
                          final count = entry.value['count'] as int;
                          final rev = entry.value['revenue'] as double;
                          final totalCount = totalSessions > 0 ? totalSessions : 1;
                          final ratio = count / totalCount;

                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('$type ($count sessions)', style: const TextStyle(fontWeight: FontWeight.bold)),
                                    Text(currencyFormatter.format(rev), style: const TextStyle(color: Color(0xFF2E7D32), fontWeight: FontWeight.bold)),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                LinearProgressIndicator(
                                  value: ratio,
                                  backgroundColor: Colors.grey.shade200,
                                  color: const Color(0xFF17365D),
                                  minHeight: 6,
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Top Most Used Slots Ranking
                  const Text(
                    'Most Frequently Used Slots',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF17365D)),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: mostUsedSlots.isEmpty
                          ? const Center(child: Padding(padding: EdgeInsets.all(16.0), child: Text('No slot activity recorded yet.')))
                          : Column(
                              children: mostUsedSlots.asMap().entries.map((e) {
                                final rank = e.key + 1;
                                final slotNum = e.value['slot_number'] as String;
                                final usageCount = e.value['usage_count'] as int;

                                return ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: const Color(0xFF17365D).withValues(alpha: 0.1),
                                    child: Text('#$rank', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF17365D))),
                                  ),
                                  title: Text('Slot $slotNum', style: const TextStyle(fontWeight: FontWeight.bold)),
                                  subtitle: Text('Used $usageCount times'),
                                  trailing: const Icon(Icons.star, color: Colors.amber),
                                );
                              }).toList(),
                            ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _metricItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 6),
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF17365D))),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ],
    );
  }
}
