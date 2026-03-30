import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'package:heartcare/model/provider/profile_setup_provider.dart';
import 'view/splash_screen.dart';
import 'package:heartcare/model/provider/user_provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:heartcare/services/location_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; 
import 'package:heartcare/services/firebase_messaging_service.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
Position? globalTempLocation;
String? globalFcmToken;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env"); 
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  
  final fcmService = FirebaseMessagingService.instance();
  await fcmService.init();
  try {
    globalFcmToken = await fcmService.getToken();
    print("Global FCM Token Loaded: $globalFcmToken");
  } catch (e) {
    print("Failed to get FCM Token: $e");
  }

  final userProvider = UserProvider();
  await userProvider.loadAuthFromPrefs();

  try {
    globalTempLocation = await LocationService.determinePosition();
    print("Initial Location Fetched: Lat: ${globalTempLocation?.latitude}, Lng: ${globalTempLocation?.longitude}");
  } catch (e) {
    print("Could not fetch initial location: $e");
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<UserProvider>.value(value: userProvider),
        ChangeNotifierProvider(create: (_) => ProfileSetupProvider()),
      ],
      child: const MyApp(), 
    ),
  );
}

// Notice how clean this is now! No more database lifecycle listening.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Inter',
      ),
      home: const SplashScreen(
        fromNotification: false,
        notificationId: null,
      ),
    );
  }
}