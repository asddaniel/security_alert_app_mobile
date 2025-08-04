import 'package:flutter/material.dart';
// import 'package:riverpod/riverpod.dart';
import 'package:security_alert_app_mobile/screens/wrapper.dart';
import 'package:security_alert_app_mobile/theme/app_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:security_alert_app_mobile/services/background_survival_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:fluttertoast/fluttertoast.dart';


final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();
void main() async {

    WidgetsFlutterBinding.ensureInitialized();
  
  // Initialiser le service en arrière-plan
  await initializeBackgroundService();
  // 4. Créez le canal de notification de manière robuste
  const AndroidNotificationChannel channel = AndroidNotificationChannel(
    'survival_mode_channel', // id (doit correspondre à celui dans la config du service)
    'Mode Survie', // title
    description: 'Notifications pour le service du mode survie actif.', // description
    importance: Importance.high, // Importance cruciale pour un service de premier plan
  );

  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(channel);
      FlutterBackgroundService().on("showToast").listen((event){
        if(event!=null){
          Fluttertoast.showToast(msg: event!['message']);
        }
      });
  runApp(
    // ProviderScope est essentiel pour que Riverpod fonctionne
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Security Alert',
      theme: AppTheme.darkTheme,
      debugShowCheckedModeBanner: false,
      home: const Wrapper(),
    );
  }
}