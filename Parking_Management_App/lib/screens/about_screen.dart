import 'package:flutter/material.dart';
import '../utils/app_constants.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),
      appBar: AppBar(
        title: const Text('About ParkFlow Mobility'),
        backgroundColor: const Color(0xFF17365D),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Color(0xFF17365D),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.local_parking_rounded,
                size: 64,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              AppConstants.appName,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF17365D),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              AppConstants.appTagline,
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF17365D).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Version ${AppConstants.appVersion}',
                style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF17365D), fontSize: 12),
              ),
            ),
            const SizedBox(height: 24),

            // Academic Project Card
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: const Padding(
                padding: EdgeInsets.all(18.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'BS Software Engineering Mid-Term Project',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF17365D)),
                    ),
                    Divider(height: 16),
                    Text(
                      'This application was engineered to digitize parking operations for universities, commercial centers, and healthcare facilities. It automates parking slot availability tracking, vehicle registration, entry/exit check-in, duration billing, and statistical reporting using SQLite.',
                      style: TextStyle(fontSize: 13, color: Colors.black87, height: 1.4),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Technology Stack Card
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: const Padding(
                padding: EdgeInsets.all(18.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Technology Stack & Specs',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF17365D)),
                    ),
                    Divider(height: 16),
                    _TechSpecRow('Framework:', 'Flutter (Dart)'),
                    _TechSpecRow('Local Database:', 'SQLite (sqflite)'),
                    _TechSpecRow('Date & Time:', 'intl package'),
                    _TechSpecRow('Design Reference:', 'Google Stitch UI'),
                    _TechSpecRow('Cloud Sync:', 'Google Drive API (JSON)'),
                    _TechSpecRow('Platform Target:', 'Android Mobile & Cross-platform Desktop'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              '© 2025 ParkFlow Mobility. All rights reserved.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

class _TechSpecRow extends StatelessWidget {
  final String label;
  final String value;

  const _TechSpecRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF17365D), fontSize: 13)),
        ],
      ),
    );
  }
}
