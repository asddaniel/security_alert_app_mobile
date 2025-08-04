// import 'dart:math';
// import 'dart:async';
// import 'dart:ui';
// import 'package:flutter_activity_recognition/models/activity_type.dart' as actype;
// import 'package:flutter_activity_recognition/flutter_activity_recognition.dart';
// import 'package:flutter_background_service/flutter_background_service.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:security_alert_app_mobile/api/api_service.dart';
// import 'package:security_alert_app_mobile/models/profile_settings_model.dart';
// import 'package:sensors_plus/sensors_plus.dart';
// // import 'package:flutter/material.dart';

// const int COOLDOWN_SECONDS = 300;
// DateTime? _lastTriggeredTime;

// @pragma('vm:entry-point')
// void onStart(ServiceInstance service) async {
//   DartPluginRegistrant.ensureInitialized();
  
//   // Le service démarre et attend de recevoir la configuration
//   service.on('setProfile').listen((event) {
//     if (event != null) {
//       print('BACKGROUND SERVICE: Profile received.');
//       final profile = ProfileSettings(
//         activeMode: SurveillanceMode.values.firstWhere((e) => e.name == event['activeMode']),
//         guardianDetectFall: event['guardianDetectFall'] as bool,
//         guardianDetectShake: event['guardianDetectShake'] as bool,
//         sentinelInactivityDurationMinutes: event['sentinelInactivityDurationMinutes'] as int,
//         distressCodeTapCount: event['distressCodeTapCount'] as int,
//       );
      
//       _startMonitoring(service, profile);
//     }
//   });

//   service.on('stopService').listen((event) {
//     service.stopSelf();
//   });
// }

// void _startMonitoring(ServiceInstance service, ProfileSettings profile) {
//   print('BACKGROUND SERVICE: Starting monitoring for mode: ${profile.activeMode.name}');

//   StreamSubscription? activitySubscription;
//   StreamSubscription? accelerometerSubscription;
//   Timer? sentinelTimer;

//   // S'assure que les anciens listeners sont annulés avant d'en créer de nouveaux
//   void cancelAllListeners() {
//     activitySubscription?.cancel();
//     accelerometerSubscription?.cancel();
//     sentinelTimer?.cancel();
//   }

//   service.on('stopService').listen((event) {
//     cancelAllListeners();
//   });

//   switch (profile.activeMode) {
//     case SurveillanceMode.guardian:
//       activitySubscription = FlutterActivityRecognition.instance.activityStream.listen((event) {
//         service.invoke('update', {'activity_type': event.type.toString().split('.').last, 'confidence': event.confidence.index});
//         if (profile.guardianDetectShake && event.type == actype.ActivityType.RUNNING && event.confidence != ActivityConfidence.LOW) {
//           _triggerAlert(service, 'Détection de course (panique)');
//         }
//       });
//       break;

//     case SurveillanceMode.sentinel:
//       DateTime lastSignificantActivityTime = DateTime.now();
//       sentinelTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
//         if (DateTime.now().difference(lastSignificantActivityTime).inMinutes >= profile.sentinelInactivityDurationMinutes) {
//           _triggerAlert(service, 'Inactivité prolongée détectée');
//         //  cancelAllListeners();
//         }
//       });
//       activitySubscription = FlutterActivityRecognition.instance.activityStream.listen((event) {
//         if (event.type != actype.ActivityType.STILL && event.confidence != ActivityConfidence.LOW) {
//           lastSignificantActivityTime = DateTime.now();
//         }
//         service.invoke('update', {'activity_type': event.type.toString().split('.').last, 'confidence': event.confidence.index});
//       });
//       break;
    
//     case SurveillanceMode.distressCode:
//       int tapCount = 0;
//       DateTime? lastTapTime;
//       accelerometerSubscription = accelerometerEventStream(samplingPeriod: SensorInterval.uiInterval).listen((event) {
//         double magnitude = sqrt(event.x * event.x + event.y * event.y + event.z * event.z);
//         if (magnitude > 22.0) {
//           final now = DateTime.now();
//           if (lastTapTime == null || now.difference(lastTapTime!).inSeconds > 2) {
//             tapCount = 1;
//           } else if (now.difference(lastTapTime!).inMilliseconds > 200) {
//             tapCount++;
//           }
//           lastTapTime = now;
//           if (tapCount >= profile.distressCodeTapCount) {
//             _triggerAlert(service, 'Code de détresse manuel détecté');
//             tapCount = 0;
//           }
//         }
//       });
//       break;
//     default:
//       break;
//   }
// }

// Future<void> _triggerAlert(ServiceInstance service, String reason) async {
//   if (_lastTriggeredTime != null && DateTime.now().difference(_lastTriggeredTime!).inSeconds < COOLDOWN_SECONDS) {
//     print('SURVIVAL SERVICE: Cooldown active.'); return;
//   }
//   print('SURVIVAL SERVICE: TRIGGERING ALERT! Reason: $reason');
//   _lastTriggeredTime = DateTime.now();
  
//   Position? position;
//   try {
//     position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
//     print('SURVIVAL SERVICE: Position obtained.');
//   } catch (e) { print('SURVIVAL SERVICE: Could not get location. $e'); }

//   try {
//     final apiService = ApiService();
//     await apiService.post('survival-alert/trigger', {
//       if (position != null) 'latitude': position.latitude,
//       if (position != null) 'longitude': position.longitude,
//     });
//     print('SURVIVAL SERVICE: API trigger call successful.');
//   } catch (e) {
//     print('SURVIVAL SERVICE: API trigger call FAILED. $e');
//     _lastTriggeredTime = null;
//   }
// }

// Future<void> initializeBackgroundService() async {
//   final service = FlutterBackgroundService();
//   await service.configure(
//     androidConfiguration: AndroidConfiguration(
//       onStart: onStart, isForegroundMode: true, autoStart: false,
//       notificationChannelId: 'survival_mode_channel',
//       initialNotificationTitle: 'Mode Survie Prêt',
//       initialNotificationContent: 'En attente d\'activation.',
//       foregroundServiceNotificationId: 888,
//       // notificationIcon: '@mipmap/ic_launcher',
//     ),
//     iosConfiguration: IosConfiguration(onForeground: onStart, onBackground: onIosBackground, autoStart: false),
//   );
// }

// @pragma('vm:entry-point')
// Future<bool> onIosBackground(ServiceInstance service) async {

//   // WidgetsFlutterBinding.ensureInitialized();
//   DartPluginRegistrant.ensureInitialized();
//   return true;
// }

// lib/services/background_survival_service.dart

import 'dart:async';
import 'dart:ui'; // Cet import est sûr et nécessaire pour DartPluginRegistrant

import 'package:flutter_activity_recognition/flutter_activity_recognition.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:geolocator/geolocator.dart';
import 'package:security_alert_app_mobile/api/api_service.dart';
import 'package:security_alert_app_mobile/models/profile_settings_model.dart';
// sensors_plus est toujours requis pour le mode 'Distress Code'
import 'package:sensors_plus/sensors_plus.dart';
import 'package:flutter_activity_recognition/models/activity_type.dart' as actype;
import 'dart:math';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// IMPORTANT: On n'importe PAS storage_service ici. On passe les données en paramètre.

// Constantes et variables d'état (inchangées)
const int COOLDOWN_SECONDS = 300;
DateTime? _lastTriggeredTime;

@pragma('vm:entry-point')
void onStart(ServiceInstance service) async {
  DartPluginRegistrant.ensureInitialized();

  // Le service démarre et attend de recevoir la configuration
  service.on('setProfile').listen((event) {
    if (event != null) {
      print('BACKGROUND SERVICE: Profile received.');
      // On décode les paramètres reçus
      final profile = ProfileSettings(
        activeMode: SurveillanceMode.values.firstWhere((e) => e.name == event['activeMode'], orElse: () => SurveillanceMode.none),
        guardianDetectFall: event['guardianDetectFall'] as bool,
        guardianDetectShake: event['guardianDetectShake'] as bool,
        sentinelInactivityDurationMinutes: event['sentinelInactivityDurationMinutes'] as int,
        distressCodeTapCount: event['distressCodeTapCount'] as int,
      );
      
      _startMonitoring(service, profile);
    }
  });

  service.on('stopService').listen((event) {
    service.stopSelf();
  });
    DartPluginRegistrant.ensureInitialized();


}

// Le reste de ce fichier est absolument identique à ma version précédente.
// La seule correction était la liste des imports.
// Je ré-inclus tout le reste pour la complétude.

void _startMonitoring(ServiceInstance service, ProfileSettings profile) {
  print('BACKGROUND SERVICE: Starting monitoring for mode: ${profile.activeMode.name}');

  StreamSubscription? activitySubscription;
  StreamSubscription? accelerometerSubscription;
  Timer? sentinelTimer;

  void cancelAllListeners() {
    activitySubscription?.cancel();
    accelerometerSubscription?.cancel();
    sentinelTimer?.cancel();
  }

  service.on('stopService').listen((event) {
    cancelAllListeners();
  });
  
  // Appelé au début pour s'assurer qu'un seul mode tourne
  cancelAllListeners();
service.invoke("showToast", {"message":"service monitoring invoked"});
  switch (profile.activeMode) {
    case SurveillanceMode.guardian:
      activitySubscription = FlutterActivityRecognition.instance.activityStream.listen((event) {
        service.invoke('update', {'activity_type': event.type.toString().split('.').last, 'confidence': event.confidence.index});
        if (profile.guardianDetectShake && event.type == actype.ActivityType.RUNNING && event.confidence != ActivityConfidence.LOW) {
          _triggerAlert(service, 'Détection de course (panique)');
        }
      });
      break;

    case SurveillanceMode.sentinel:
      DateTime lastSignificantActivityTime = DateTime.now();
      sentinelTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
        if (DateTime.now().difference(lastSignificantActivityTime).inMinutes >= profile.sentinelInactivityDurationMinutes) {
          _triggerAlert(service, 'Inactivité prolongée détectée');
          cancelAllListeners();
        }
      });
      activitySubscription = FlutterActivityRecognition.instance.activityStream.listen((event) {
        if (event.type != actype.ActivityType.STILL && event.confidence != ActivityConfidence.LOW) {
          lastSignificantActivityTime = DateTime.now();
        }
        service.invoke('update', {'activity_type': event.type.toString().split('.').last, 'confidence': event.confidence.index});
      });
      break;
    
    case SurveillanceMode.distressCode:
      int tapCount = 0;
      DateTime? lastTapTime;
      accelerometerSubscription = accelerometerEventStream(samplingPeriod: SensorInterval.uiInterval).listen((event) {
        double magnitude = sqrt(event.x * event.x + event.y * event.y + event.z * event.z);
        if (magnitude > 22.0) {
          final now = DateTime.now();
          if (lastTapTime == null || now.difference(lastTapTime!).inSeconds > 2) {
            tapCount = 1;
          } else if (now.difference(lastTapTime!).inMilliseconds > 200) {
            tapCount++;
          }
          lastTapTime = now;
          if (tapCount >= profile.distressCodeTapCount) {
            _triggerAlert(service, 'Code de détresse manuel détecté');
            tapCount = 0;
          }
        }
      });
      break;
    default:
      break;
  }
}

Future<void> _triggerAlert(ServiceInstance service, String reason) async {
    final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  // bring to foreground
  int random = Random().nextInt(100);
 String totext = random.toString();
    if (service is AndroidServiceInstance) {
      if (await service.isForegroundService()) {
        service.invoke("showToast", {"message":"alert mode invoked"});
        flutterLocalNotificationsPlugin.show(
          random,
          'Alerte survie envoyé',
          'Awesome ${DateTime.now()}',
          NotificationDetails(
            android: AndroidNotificationDetails(
              totext,
              'MY FOREGROUND SERVICE',
              icon: 'ic_bg_service_small',
              ongoing: true,
            ),
          ),
        );
      }
    }

  if (_lastTriggeredTime != null && DateTime.now().difference(_lastTriggeredTime!).inSeconds < COOLDOWN_SECONDS) {
    print('SURVIVAL SERVICE: Cooldown active.'); return;
  }
  print('SURVIVAL SERVICE: TRIGGERING ALERT! Reason: $reason');
  _lastTriggeredTime = DateTime.now();
  
  Position? position;
  try {
    position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
    print('SURVIVAL SERVICE: Position obtained.');
  } catch (e) { print('SURVIVAL SERVICE: Could not get location. $e'); }

  try {
    final apiService = ApiService();
    await apiService.post('survival-alert/trigger', {
      if (position != null) 'latitude': position.latitude,
      if (position != null) 'longitude': position.longitude,
    });
    print('SURVIVAL SERVICE: API trigger call successful.');
  } catch (e) {
    print('SURVIVAL SERVICE: API trigger call FAILED. $e');
    _lastTriggeredTime = null;
  }
}

Future<void> initializeBackgroundService() async {
  final service = FlutterBackgroundService();
  await service.configure(
    androidConfiguration: AndroidConfiguration(
      onStart: onStart, isForegroundMode: true, autoStart: false,
      notificationChannelId: 'survival_mode_channel',
      initialNotificationTitle: 'Mode Survie Prêt',
      initialNotificationContent: 'En attente d\'activation.',
      foregroundServiceNotificationId: 888,
      // notificationIcon: '@mipmap/ic_launcher',
    ),
    iosConfiguration: IosConfiguration(onForeground: onStart, onBackground: onIosBackground, autoStart: false),
  );
}

@pragma('vm:entry-point')
Future<bool> onIosBackground(ServiceInstance service) async {
  // WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  return true;
}