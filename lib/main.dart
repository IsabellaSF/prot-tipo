import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tagbot_app/screens/geometry_page.dart';
import 'package:tagbot_app/screens/joystick_page.dart';
import 'package:tagbot_app/screens/timer_page.dart';
import 'screens/splash_nero.dart';
import 'screens/splash_tagbot.dart';
import 'screens/bluetooth_connect.dart';
import 'screens/menu.dart';
import 'screens/digital_page.dart';
import 'screens/gyroscope_page.dart';
import 'providers/bluetooth_provider.dart';
import 'theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  runApp(TagbotApp());
}

class TagbotApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => BluetoothProvider()),
      ],
      child: MaterialApp(
        title: 'Tagbot',
        theme: ThemeData(
          primaryColor: AppColors.primaryRed,
          scaffoldBackgroundColor: Colors.white,
          textTheme: GoogleFonts.interTextTheme().copyWith(
            displayLarge: AppTextStyles.h1(),
            displayMedium: AppTextStyles.h2(),
          ),
          appBarTheme: AppBarTheme(
            backgroundColor: AppColors.primaryRed,
            titleTextStyle: GoogleFonts.orbitron(
                textStyle: TextStyle(fontSize: 20, color: Colors.white)),
          ),
        ),
        routes: {
          '/': (context) => SplashNero(),
          '/tagbot': (context) => SplashTagbot(),
          '/bluetooth': (context) => BluetoothConnectPage(),
          '/menu': (context) => MenuPage(),
          '/digital': (context) => DigitalPage(),
          '/gyroscope': (context) => GyroscopePage(),
          '/geometry': (context) => GeometryPage(),
          '/timer': (context) => TimerPage(),
          '/joystick': (context) => JoystickPage(),
          '/pwm': (context) => TimerPage(),
        },
        initialRoute: '/',
      ),
    );
  }
}
