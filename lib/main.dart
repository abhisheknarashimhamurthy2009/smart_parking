import 'package:material_ui/material_ui.dart';
import 'screens/student_home_screen.dart';
import 'services/parking_service.dart';

void main() {
  runApp(const SmartParkingApp());
}

class SmartParkingApp extends StatefulWidget {
  const SmartParkingApp({super.key});

  @override
  State<SmartParkingApp> createState() => _SmartParkingAppState();
}

class _SmartParkingAppState extends State<SmartParkingApp> {
  late final ParkingService _parkingService;

  @override
  void initState() {
    super.initState();
    _parkingService = ParkingService();
  }

  @override
  void dispose() {
    _parkingService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ParkingProvider(
      service: _parkingService,
      child: ListenableBuilder(
        listenable: _parkingService,
        builder: (context, _) {
          return MaterialApp(
            title: 'Smart Parking – SSIT',
            debugShowCheckedModeBanner: false,
            themeMode: _parkingService.themeMode,
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF006688),
                brightness: Brightness.light,
              ),
              appBarTheme: const AppBarTheme(
                centerTitle: false,
                elevation: 0,
              ),
            ),
            darkTheme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF006688),
                brightness: Brightness.dark,
              ),
              appBarTheme: const AppBarTheme(
                centerTitle: false,
                elevation: 0,
              ),
            ),
            home: const StudentHomeScreen(),
          );
        },
      ),
    );
  }
}
