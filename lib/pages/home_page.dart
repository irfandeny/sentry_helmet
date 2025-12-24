import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:async';
import 'setting_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? fullName;
  String? initial;
  String? lockStatus;
  double? temperature;
  double? humidity;
  bool? accident;
  bool? helmetWorn;
  double? latitude;
  double? longitude;
  DateTime? lastUpdate;

  bool? _lastAccidentState;

  String? emergencyPhone; // nomor WA kontak darurat dari Supabase

  final List<StreamSubscription> _sensorSubscriptions = [];

  @override
  void initState() {
    super.initState();
    _fetchUserData();
    _fetchEmergencyContact();
    _listenSensorData();
  }

  Future<void> _fetchUserData() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    final res = await Supabase.instance.client
        .from('users')
        .select('full_name')
        .eq('id', user.id)
        .single();
    setState(() {
      fullName = res['full_name'] ?? '-';
      initial = (fullName != null && fullName!.isNotEmpty)
          ? fullName![0].toUpperCase()
          : '-';
    });
  }

  // ambil kontak darurat pertama user dari tabel emergency_contacts
  Future<void> _fetchEmergencyContact() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    final res = await Supabase.instance.client
        .from('emergency_contacts')
        .select('phone_number')
        .eq('user_id', user.id)
        .order('created_at')
        .limit(1)
        .maybeSingle(); // null kalau tidak ada baris [web:254]

    print('Emergency contact result: $res');

    setState(() {
      emergencyPhone = res != null ? res['phone_number'] as String? : null;
      print('Emergency phone set to: $emergencyPhone');
    });
  }

  void _listenSensorData() {
    final db = FirebaseDatabase.instance;

    _sensorSubscriptions.add(
      db.ref('/sentryHelmet/status/lock').onValue.listen((event) {
        if (!mounted) return;
        setState(() {
          lockStatus = event.snapshot.value?.toString();
        });
      }),
    );

    _sensorSubscriptions.add(
      db.ref('/sentryHelmet/sensor/temperature').onValue.listen((event) {
        if (!mounted) return;
        setState(() {
          temperature = (event.snapshot.value is num)
              ? (event.snapshot.value as num).toDouble()
              : double.tryParse(event.snapshot.value?.toString() ?? '');
        });
      }),
    );

    _sensorSubscriptions.add(
      db.ref('/sentryHelmet/sensor/humidity').onValue.listen((event) {
        if (!mounted) return;
        setState(() {
          humidity = (event.snapshot.value is num)
              ? (event.snapshot.value as num).toDouble()
              : double.tryParse(event.snapshot.value?.toString() ?? '');
        });
      }),
    );

    _sensorSubscriptions.add(
      db.ref('/sentryHelmet/accident/detected').onValue.listen((event) async {
        final newAccident =
            event.snapshot.value == true || event.snapshot.value == 'true';
        if (_lastAccidentState != true && newAccident == true) {
          if (!mounted) return;
          await _insertAccidentHistory();
        }
        if (!mounted) return;
        setState(() {
          accident = newAccident;
          _lastAccidentState = newAccident;
        });
      }),
    );

    _sensorSubscriptions.add(
      db.ref('/sentryHelmet/status/helmetWorn').onValue.listen((event) {
        if (!mounted) return;
        setState(() {
          helmetWorn =
              event.snapshot.value == true || event.snapshot.value == 'true';
        });
      }),
    );

    _sensorSubscriptions.add(
      db.ref('/sentryHelmet/gps/latitude').onValue.listen((event) {
        if (!mounted) return;
        setState(() {
          latitude = (event.snapshot.value is num)
              ? (event.snapshot.value as num).toDouble()
              : double.tryParse(event.snapshot.value?.toString() ?? '');
          lastUpdate = DateTime.now();
        });
      }),
    );

    _sensorSubscriptions.add(
      db.ref('/sentryHelmet/gps/longitude').onValue.listen((event) {
        if (!mounted) return;
        setState(() {
          longitude = (event.snapshot.value is num)
              ? (event.snapshot.value as num).toDouble()
              : double.tryParse(event.snapshot.value?.toString() ?? '');
        });
      }),
    );
  }

  @override
  void dispose() {
    for (final sub in _sensorSubscriptions) {
      sub.cancel();
    }
    super.dispose();
  }

  Future<void> _insertAccidentHistory() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    if (latitude == null ||
        longitude == null ||
        temperature == null ||
        humidity == null) return;

    double impactForce = 0.0;
    try {
      await Supabase.instance.client.from('accident_history').insert({
        'user_id': user.id,
        'latitude': latitude,
        'longitude': longitude,
        'temperature': temperature,
        'humidity': humidity,
        'impact_force': impactForce,
        'detected_at': DateTime.now().toIso8601String(),
        'emergency_notified': true,
      });
    } catch (e) {
      debugPrint('Failed to insert accident history: $e');
    }
  }

  Future<void> _sendWhatsAppEmergency() async {
    if (emergencyPhone == null || emergencyPhone!.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nomor kontak darurat belum diset')),
      );
      return;
    }

    // sanitasi: buang spasi dan +
    final phoneNumber = emergencyPhone!
        .replaceAll(' ', '')
        .replaceAll('+', ''); // [web:320]

    final name = fullName ?? 'pengguna';
    final latText =
        (latitude != null) ? latitude!.toStringAsFixed(6) : 'unknown';
    final lngText =
        (longitude != null) ? longitude!.toStringAsFixed(6) : 'unknown';
    final tempText =
        (temperature != null) ? '${temperature!.toStringAsFixed(1)}°C' : '-';
    final humText =
        (humidity != null) ? '${humidity!.toStringAsFixed(1)}%' : '-';

    final mapsUrl = (latitude != null && longitude != null)
        ? 'https://www.google.com/maps?q=$latText,$lngText'
        : '-';

    final rawMessage = '''
Emergency! Helmet accident detected.

User : $name
Lat  : $latText
Lng  : $lngText
Temp : $tempText
Hum  : $humText

Lokasi di Maps:
$mapsUrl
''';

    final encodedMessage = Uri.encodeComponent(rawMessage);
    final url = 'https://wa.me/$phoneNumber?text=$encodedMessage';
    final uri = Uri.parse(url);
    print('WhatsApp launch url: $url');

    try {
      final can = await canLaunchUrl(uri);
      if (can) {
        final launched = await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
        if (!launched && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Gagal membuka WhatsApp. Pastikan WhatsApp terpasang.',
              ),
            ),
          );
        }
        return;
      }

      final intentUrl = Uri.parse(
        'intent://send/?phone=$phoneNumber&text=$encodedMessage#Intent;scheme=smsto;package=com.whatsapp;end',
      );
      print('WhatsApp fallback intent: $intentUrl');

      final canIntent = await canLaunchUrl(intentUrl);
      if (canIntent) {
        await launchUrl(intentUrl, mode: LaunchMode.externalApplication);
        return;
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('WhatsApp tidak terpasang atau tidak bisa dibuka!'),
        ),
      );
    } catch (e) {
      print('WhatsApp launch error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF211C26),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: const Color(0xFFE74C3C),
                      child: Text(
                        initial ?? '-',
                        style: const TextStyle(
                          fontSize: 28,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hello, ${fullName ?? '-'}!',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Stay safe on the road',
                            style:
                                TextStyle(color: Colors.white70, fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.notifications,
                        color: Color(0xFFE74C3C),
                      ),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),

              // Kontrol Lock/Unlock
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF2D2536),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: SizedBox(
                    width: double.infinity,
                    height: 40,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: lockStatus == 'LOCKED'
                            ? Colors.green
                            : Colors.red,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      onPressed: () async {
                        final db = FirebaseDatabase.instance;
                        final newStatus =
                            lockStatus == 'LOCKED' ? 'UNLOCKED' : 'LOCKED';
                        await db
                            .ref('/sentryHelmet/status/lock')
                            .set(newStatus);
                        setState(() {
                          lockStatus = newStatus;
                        });
                      },
                      child: Text(
                        lockStatus == 'LOCKED' ? 'Buka Kunci' : 'Kunci',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Status Cards
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _StatusCard(
                      icon: lockStatus == 'LOCKED'
                          ? Icons.lock
                          : Icons.lock_open,
                      color:
                          lockStatus == 'LOCKED' ? Colors.red : Colors.green,
                      label: 'Helmet Lock',
                      value: lockStatus ?? '-',
                    ),
                    _StatusCard(
                      icon: Icons.thermostat,
                      color: Colors.red,
                      label: 'Temperature',
                      value: temperature != null
                          ? '${temperature!.toStringAsFixed(1)}°C'
                          : '-',
                    ),
                    _StatusCard(
                      icon: Icons.water_drop,
                      color: Colors.blue,
                      label: 'Humidity',
                      value: humidity != null
                          ? '${humidity!.toStringAsFixed(1)}%'
                          : '-',
                    ),
                    _StatusCard(
                      icon: Icons.warning,
                      color:
                          (accident == true) ? Colors.amber : Colors.green,
                      label: 'Accident Detection',
                      value: (accident == null)
                          ? '-'
                          : (accident! ? 'Active' : 'Safe'),
                    ),
                    _StatusCard(
                      icon: helmetWorn == true
                          ? Icons.check_circle
                          : Icons.error_outline,
                      color:
                          helmetWorn == true ? Colors.green : Colors.red,
                      label: 'Helmet Usage',
                      value: helmetWorn == null
                          ? '-'
                          : (helmetWorn! ? 'Dipakai' : 'Tidak dipakai'),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              if (accident == true)
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 0),
                  child: SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE74C3C),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      onPressed: _sendWhatsAppEmergency,
                      icon: const Icon(Icons.send),
                      label: const Text(
                        'Kirim pesan darurat via WhatsApp',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),

              const SizedBox(height: 16),

              // GPS Tracking
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: GestureDetector(
                  onTap: () {
                    Navigator.pushNamed(context, '/tracking');
                  },
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2D2536),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'GPS Tracking',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const Spacer(),
                            Builder(
                              builder: (context) {
                                bool gpsActive = false;
                                if (latitude != null &&
                                    longitude != null &&
                                    lastUpdate != null) {
                                  final diff =
                                      DateTime.now().difference(lastUpdate!);
                                  gpsActive =
                                      diff < const Duration(minutes: 1);
                                }
                                return Chip(
                                  label: Text(
                                    gpsActive ? 'ACTIVE' : 'INACTIVE',
                                    style: const TextStyle(
                                        color: Colors.white),
                                  ),
                                  backgroundColor: gpsActive
                                      ? Colors.green
                                      : Colors.grey,
                                  labelPadding:
                                      const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: Column(
                            children: [
                              const Icon(
                                Icons.map,
                                color: Color(0xFFE74C3C),
                                size: 48,
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Tap to view full map',
                                style:
                                    TextStyle(color: Colors.white70),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                (latitude != null && longitude != null)
                                    ? 'Lat: ${latitude!.toStringAsFixed(4)}\nLng: ${longitude!.toStringAsFixed(4)}'
                                    : '-',
                                style: const TextStyle(
                                    color: Colors.white54),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF2D2536),
        selectedItemColor: const Color(0xFFE74C3C),
        unselectedItemColor: Colors.white54,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.map), label: 'Tracking'),
          BottomNavigationBarItem(
            icon: Icon(Icons.warning),
            label: 'Emergency',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
        currentIndex: 0,
        onTap: (i) {
          if (i == 1) {
            Navigator.pushNamed(context, '/tracking');
          } else if (i == 2) {
            Navigator.pushNamed(context, '/emergency');
          } else if (i == 3) {
            showDialog(
              context: context,
              barrierDismissible: true,
              builder: (_) {
                return Dialog(
                  backgroundColor: Colors.transparent,
                  insetPadding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 24,
                  ),
                  child: SettingsPage(onProfileUpdated: _fetchUserData),
                );
              },
            );
          }
        },
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  const _StatusCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2D2536),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 12),
          Text(label, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }
}
