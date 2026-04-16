import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lili_store/providers/user_provider.dart';
import 'package:lili_store/providers/validator_provider.dart';
import 'package:lili_store/screens/scanner_screen.dart';
import 'package:lili_store/HomePage.dart';
import 'package:lili_store/providers/auth_provider.dart';
import 'package:lili_store/providers/model_hud.dart';
import 'package:lili_store/screens/splash_screen.dart';
import 'package:provider/provider.dart';
import 'home.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  cameras = await availableCameras();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp])
      .then((_) {
        runApp(MyApp());
      }
  );
}

List<CameraDescription>? cameras;


class MyApp extends StatelessWidget {
  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ModelHud>(
          create: (context) => ModelHud(),
        ),
        ChangeNotifierProvider<AuthProvider>(
          create: (context) => AuthProvider(),
        ),
        ChangeNotifierProvider<UserProvider>(
          create: (context) => UserProvider(),
        ),
        ChangeNotifierProvider<ValidatorProvider>(
          create: (context) => ValidatorProvider(),
        ),
      ],
      child: MaterialApp(
        title: 'Lily',
        home: SplashScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}