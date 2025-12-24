import 'package:flutter/material.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({Key? key}) : super(key: key);

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  bool accidentAlerts = true; // notif kecelakaan
  bool lockAlerts = false; // notif kunci dibuka/dikunci
  bool gpsInactiveAlerts = false; // notif GPS lama tidak aktif

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF211C26),
      appBar: AppBar(
        backgroundColor: const Color(0xFF211C26),
        foregroundColor: Colors.white,
        title: const Text('Notifications'),
        elevation: 0,
      ),
      body: ListView(
        children: [
          const SizedBox(height: 8),
          _SectionTitle('General'),
          SwitchListTile(
            title: const Text(
              'Accident alerts',
              style: TextStyle(color: Colors.white),
            ),
            subtitle: const Text(
              'Notify when an accident is detected',
              style: TextStyle(color: Colors.white70),
            ),
            activeColor: const Color(0xFFE74C3C),
            value: accidentAlerts,
            onChanged: (v) {
              setState(() => accidentAlerts = v);
              // TODO: simpan ke Supabase / FCM topic
            },
          ),
          SwitchListTile(
            title: const Text(
              'Lock / unlock alerts',
              style: TextStyle(color: Colors.white),
            ),
            subtitle: const Text(
              'Notify when helmet is locked or unlocked',
              style: TextStyle(color: Colors.white70),
            ),
            activeColor: const Color(0xFFE74C3C),
            value: lockAlerts,
            onChanged: (v) {
              setState(() => lockAlerts = v);
            },
          ),
          SwitchListTile(
            title: const Text(
              'GPS inactive alerts',
              style: TextStyle(color: Colors.white),
            ),
            subtitle: const Text(
              'Notify when GPS tracking stops sending data',
              style: TextStyle(color: Colors.white70),
            ),
            activeColor: const Color(0xFFE74C3C),
            value: gpsInactiveAlerts,
            onChanged: (v) {
              setState(() => gpsInactiveAlerts = v);
            },
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white70,
          fontSize: 13,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
