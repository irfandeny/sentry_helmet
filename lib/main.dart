import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'pages/login_page.dart';
import 'pages/home_page.dart';
import 'pages/tracking_page.dart';
import 'pages/emergency_page.dart';
import 'pages/profile_page.dart';
import 'pages/notifications_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();
  await Firebase.initializeApp();
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
  );

  final session = Supabase.instance.client.auth.currentSession;
  runApp(MyApp(isLoggedIn: session != null));
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  const MyApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: isLoggedIn ? const HomePage() : const LoginPage(),
      routes: {
        '/home': (context) => const HomePage(),
        '/tracking': (context) => const TrackingPage(),
        '/emergency': (context) => const EmergencyPage(),
        '/login': (context) => const LoginPage(),
        '/profile': (context) => const ProfilePage(),
        '/notifications': (context) => const NotificationsPage(),
      },
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final DatabaseReference _lockRef = FirebaseDatabase.instance.ref(
    '/sentryHelmet/status/lock',
  );
  final DatabaseReference _tempRef = FirebaseDatabase.instance.ref(
    '/sentryHelmet/sensor/temperature',
  );
  final DatabaseReference _humRef = FirebaseDatabase.instance.ref(
    '/sentryHelmet/sensor/humidity',
  );
  final DatabaseReference _accidentRef = FirebaseDatabase.instance.ref(
    '/sentryHelmet/accident/detected',
  );
  final DatabaseReference _latRef = FirebaseDatabase.instance.ref(
    '/sentryHelmet/gps/latitude',
  );
  final DatabaseReference _lngRef = FirebaseDatabase.instance.ref(
    '/sentryHelmet/gps/longitude',
  );

  String? _lockStatus;
  double? _temperature;
  double? _humidity;
  bool? _accident;
  double? _latitude;
  double? _longitude;

  @override
  void initState() {
    super.initState();
    _lockRef.onValue.listen((event) {
      setState(() {
        _lockStatus = event.snapshot.value?.toString();
      });
    });
    _tempRef.onValue.listen((event) {
      setState(() {
        _temperature = (event.snapshot.value is num)
            ? (event.snapshot.value as num).toDouble()
            : double.tryParse(event.snapshot.value?.toString() ?? '');
      });
    });
    _humRef.onValue.listen((event) {
      setState(() {
        _humidity = (event.snapshot.value is num)
            ? (event.snapshot.value as num).toDouble()
            : double.tryParse(event.snapshot.value?.toString() ?? '');
      });
    });
    _accidentRef.onValue.listen((event) {
      setState(() {
        _accident =
            event.snapshot.value == true || event.snapshot.value == 'true';
      });
    });
    _latRef.onValue.listen((event) {
      setState(() {
        _latitude = (event.snapshot.value is num)
            ? (event.snapshot.value as num).toDouble()
            : double.tryParse(event.snapshot.value?.toString() ?? '');
      });
    });
    _lngRef.onValue.listen((event) {
      setState(() {
        _longitude = (event.snapshot.value is num)
            ? (event.snapshot.value as num).toDouble()
            : double.tryParse(event.snapshot.value?.toString() ?? '');
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              const SizedBox(height: 16),
              const Text('Status Kunci Helm:'),
              Text(
                _lockStatus ?? 'Memuat...',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 24),
              const Text('Suhu (°C):'),
              Text(
                _temperature != null
                    ? _temperature!.toStringAsFixed(2)
                    : 'Memuat...',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 24),
              const Text('Kelembapan (%):'),
              Text(
                _humidity != null ? _humidity!.toStringAsFixed(2) : 'Memuat...',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 24),
              const Text('Deteksi Kecelakaan:'),
              Text(
                _accident == null
                    ? 'Memuat...'
                    : (_accident! ? 'TERDETEKSI' : 'AMAN'),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: _accident == true ? Colors.red : Colors.green,
                ),
              ),
              const SizedBox(height: 24),
              const Text('Lokasi GPS:'),
              Text(
                (_latitude != null && _longitude != null)
                    ? '$_latitude, $_longitude'
                    : 'Memuat...',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
